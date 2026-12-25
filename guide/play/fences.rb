module Play
  class Fences
    Fence = Struct.new(:topic, :line, :lines)

    def self.of(text) = new.read(text)

    def initialize
      @all = []
    end

    def read(text)
      text.lines(chomp: true).each.with_index(1) { |line, at| take(line, at) }
      @all
    end

    private

    def take(line, at)
      return toggle(at) if line.start_with?('```')
      return @open.lines << line if @open

      @topic = line.sub(/\A#+ /, '') if line.match?(/\A#+ /)
    end

    def toggle(at)
      @all << @open if @open
      @open = @open ? nil : Fence.new(@topic, at + 1, [])
    end
  end
end
