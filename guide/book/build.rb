require 'erb'
require 'fileutils'
require_relative 'banner'
require_relative 'contents'
require_relative 'cover'
require_relative 'drawer'
require_relative 'glossary'
require_relative 'index'
require_relative 'layout'
require_relative 'manifest'
require_relative 'name'
require_relative 'pictures'
require_relative 'plan'
require_relative 'search'
require_relative 'shell'
require_relative 'source'
require_relative 'switch'
require_relative 'tapes'
require_relative 'text'
require_relative 'text_switch'
require_relative 'theme'
require_relative 'title'
require_relative 'version'

module Book
  class Build
    def initialize(root:, version:, output:, edition:)
      @root = root
      @version = version
      @output = output
      @edition = edition
      @theme = Theme.new(File.join(root, 'docs', 'theme'))
    end

    def call
      source.tall.each { |line| warn line }
      FileUtils.mkdir_p(File.dirname(@output))
      File.write(@output, page)
      @output
    end

    def places
      layout = Layout.new(units({}))
      [layout.places, layout.ids].map { |ids| ['cover', *ids, 'back'] }
    end

    private

    def page
      locals = {
        title: name.full, css: @theme.css(@version), js: @theme.js(@version),
        main: main, version: @version, theme_attr: theme_attr,
        short: Manifest::SHORT, guard: text_switch.guard,
        text_switch: text_switch.html
      }
      ERB.new(@theme.template).result_with_hash(locals)
    end

    def theme_attr
      @version.matrix? ? ' data-theme="matrix"' : ''
    end

    def text_switch
      TextSwitch.new(@version, faces)
    end

    def faces
      Version.all.map do |version|
        image = @theme.image(version.face)
        TextSwitch::Face.new(version, image, *places_of(version))
      end
    end

    def places_of(version)
      Build.new(root: @root, version: version, output: nil, edition: nil).places
    end

    def shell
      Shell.new(
        name, @edition, Banner.new(@theme.letters).of(name.title),
        dude: @theme.image('cover_matrix.webp'),
        avatar: @theme.image('author_matrix.webp'), tapes: tapes
      )
    end

    def main
      numbers = Layout.new(units({})).numbers
      list = units(numbers)
      <<~HTML
        <main id="book">
        #{Cover.new(name, @theme.image('author_classic.webp')).front}
        #{Layout.new(list).html}
        #{Cover.new(name).back}
        </main>
        #{tools(list, numbers)}
      HTML
    end

    def tools(list, numbers)
      [
        shell, Switch.new, Drawer.new(list, numbers), Search.new(list, numbers)
      ].map(&:html).join("\n")
    end

    def tapes
      Tapes.new(File.join(@root, 'tapes.json'), plan.topics) if @version.taped?
    end

    def units(numbers)
      parts = source.units(numbers)
      [
        Title.new(name, @edition).unit, Contents.new(parts, numbers).unit,
        *parts, glossary.unit,
        Index.new(parts, glossary.terms, numbers).unit
      ]
    end

    def name
      @name ||= Name.new(read('docs', 'title.md'))
    end

    def source
      @source ||= Source.new(
        plan, text, File.join(@root, 'text', @version.text), everything,
        Pictures.new(@root), front: @version.matrix?
      )
    end

    def text
      Text.new(read('text', @version.text), plan, name)
    end

    def plan
      @plan ||= Plan.new(File.join(@root, @version.plan))
    end

    def everything
      Plan.new(File.join(@root, 'index.yml')).topics
    end

    def glossary
      @glossary ||= Glossary.new(
        File.join(@root, 'text', @version.glossary), source.links
      )
    end

    def read(*path)
      File.read(File.join(@root, *path), encoding: 'UTF-8')
    end
  end
end
