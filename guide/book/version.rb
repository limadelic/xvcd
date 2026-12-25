module Book
  class Version
    FILES = {
      'clear' => 'index.html', 'poignant' => 'poignant.html',
      'matrix' => 'matrix.html'
    }.freeze
    PLANS = { 'matrix' => 'index_matrix.yml' }.freeze
    BASE = { 'matrix' => 'clear' }.freeze
    TAPED = %w[matrix].freeze
    FIXED = %w[matrix].freeze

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

    def taped?
      TAPED.include?(@name)
    end

    def fixed?
      FIXED.include?(@name)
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

    def plan
      PLANS.fetch(@name, 'index.yml')
    end

    def glossary
      "#{base}_glossary.md"
    end

    def face
      "face_#{@name}.webp"
    end

    def icon(size)
      "dude_#{base}_#{size}.png"
    end

    def tab(size)
      "head_#{base}_#{size}.png"
    end

    def manifest
      "#{@name}.webmanifest"
    end

    private

    def base
      BASE.fetch(@name, @name)
    end
  end
end
