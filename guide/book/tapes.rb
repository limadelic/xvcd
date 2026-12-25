require 'json'

module Book
  class Tapes
    def initialize(file, topics)
      @file = file
      @topics = topics
    end

    def html
      %(<script type="application/json" id="tapes">#{json}</script>)
    end

    private

    def json
      JSON.generate(marks).gsub('</', '<\\/')
    end

    def marks
      JSON.parse(File.read(@file, encoding: 'UTF-8')).select do |_, takes|
        takes.any? && @topics.include?(takes.first['topic'])
      end
    end
  end
end
