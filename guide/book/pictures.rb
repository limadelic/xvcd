require 'fileutils'
require_relative 'webp'

module Book
  class Pictures
    LINE = /^!\[[^\]\n]*\]\(([^)\s]+)(?: "[^"\n]*")?\)$/

    def initialize(root)
      @root = root
    end

    def copy(output, texts)
      texts.each do |file|
        found(file).each { |name, line| take(output, name, file, line) }
      end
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
  end
end
