module Book
  class Version
    FILES = { 'clear' => 'index.html', 'poignant' => 'poignant.html' }.freeze

    attr_reader :name

    def self.all
      FILES.keys.map { |name| new(name) }
    end

    def initialize(name)
      @name = name
    end

    def other
      self.class.new((FILES.keys - [@name]).first)
    end

    def default?
      @name == FILES.keys.first
    end

    def file
      FILES.fetch(@name)
    end

    def start
      default? ? './' : file
    end

    def text
      "#{@name}.md"
    end

    def glossary
      "#{@name}_glossary.md"
    end

    def face
      "face_#{@name}.webp"
    end

    def icon(size)
      "icon_#{@name}_#{size}.png"
    end

    def tab(size)
      "head_#{@name}_#{size}.png"
    end

    def manifest
      "#{@name}.webmanifest"
    end
  end
end
