require 'fileutils'
require_relative 'frame/css'
require_relative 'frame/js'
require_relative 'frame/page'
require_relative 'name'

module Book
  class Frame
    def initialize(root:)
      @root = root
    end

    def files
      {
        'frame.html' => Page.new(name).html,
        'guide.css' => Css.new(@root).text,
        'guide.js' => Js.new(@root).text
      }
    end

    def call(output)
      FileUtils.mkdir_p(output)
      files.each { |file, text| File.write(File.join(output, file), text) }
    end

    private

    def name
      file = File.join(@root, 'docs', 'title.md')
      Name.new(File.read(file, encoding: 'UTF-8'))
    end
  end
end
