require 'fileutils'
require_relative 'webp'

module Book
  class Pictures
    LINE = /^!\[[^\]\n]*\]\(([^)\s]+)(?: "[^"\n]*")?\)$/
    THEME = %w[
      switch cover cover_face back_face face_clear
      author_classic cover_matrix
    ].freeze

    def initialize(root)
      @root = root
    end

    def copy(output, texts)
      texts.each do |file|
        found(file).each { |name, line| take(output, name, file, line) }
      end
    end

    def theme(output)
      FileUtils.mkdir_p(File.join(output, 'pictures'))
      THEME.each { |name| copy_theme(output, name) }
    end

    def size(name)
      Webp.size(File.binread(path(name)))
    end

    private

    def found(file)
      lines = File.readlines(file, encoding: 'UTF-8')
      lines.each_with_index.filter_map do |text, index|
        match = LINE.match(text)
        [match[1], index + 1] if match
      end
    end

    def take(output, name, file, line)
      where = "#{file.delete_prefix("#{@root}/")}:#{line}"
      raise "no picture #{name} in #{where}" unless File.exist?(path(name))

      target = File.join(output, name)
      FileUtils.mkdir_p(File.dirname(target))
      FileUtils.cp(path(name), target)
    end

    def path(name)
      File.join(@root, name)
    end

    def copy_theme(output, name)
      file = theme_path(name)
      FileUtils.cp(file, File.join(output, 'pictures')) if File.exist?(file)
    end

    def theme_path(name)
      File.join(@root, 'docs', 'theme', "#{name}.webp")
    end
  end
end
