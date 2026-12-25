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
require_relative 'text'
require_relative 'text_switch'
require_relative 'theme'
require_relative 'title'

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

    private

    def page
      locals = {
        title: name.full, css: @theme.css, js: @theme.js,
        main: main, version: @version,
        short: Manifest::SHORT, guard: text_switch.guard,
        text_switch: text_switch.html
      }
      ERB.new(@theme.template).result_with_hash(locals)
    end

    def text_switch
      TextSwitch.new(@version, @theme.image(@version.face))
    end

    def shell
      Shell.new(
        name, @edition, Banner.new(@theme.letters).of(name.title),
        dude: @theme.image('cover_matrix.webp'),
        avatar: @theme.image('author_matrix.webp')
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
      @source ||= begin
        plan = Plan.new(File.join(@root, 'index.yml'))
        text = Text.new(read('text', @version.text), plan, name)
        Source.new(
          plan, text, File.join(@root, 'text', @version.text),
          Pictures.new(@root)
        )
      end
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
