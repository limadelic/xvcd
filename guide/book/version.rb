module Book
  class Version
    FILES = {
      'clear' => 'index.html', 'matrix' => 'matrix.html'
    }.freeze

    attr_reader :name

    def self.all
      FILES.keys.map { |name| new(name) }
    end

    def initialize(name)
      @name = name
    end

    def default?
      @name == FILES.keys.first
    end

    def matrix?
      @name == 'matrix'
    end

    def file
      FILES.fetch(@name)
    end

    def start
      default? ? './' : file
    end

    def text
      'clear.md'
    end

    def plan
      'index.yml'
    end

    def glossary
      'clear_glossary.md'
    end

    def icon(size)
      "dude_clear_#{size}.png"
    end

    def tab(size)
      "head_clear_#{size}.png"
    end

    def manifest
      "#{@name}.webmanifest"
    end
  end
end
