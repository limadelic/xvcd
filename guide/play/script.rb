require_relative 'fences'

module Play
  class Script
    Step = Struct.new(:topic, :line, :command, :shown, :session)
    PROMPT = /(?:[$>]|you\$|dude:~\$) /
    TYPED =
      /\A#{PROMPT}?(! )?((?:dude|gem|git|ruby|mkdir|cd) \S.*)\z/

    def self.read(file, said)
      new(File.read(file, encoding: 'UTF-8'), said)
    end

    attr_reader :text

    def initialize(text, said)
      @text = text
      @said = said
      @fences = Fences.of(text)
    end

    def steps
      @steps ||= [*@fences, nil].each_cons(2).flat_map { of(_1, _2) }
    end

    def marks
      topic = nil
      @text.lines(chomp: true).each.with_index(1).filter_map do |line, at|
        topic = line.sub(/\A#+ /, '') if line.match?(/\A## /)
        [topic, at] if line.match?(/next release/i)
      end
    end

    def file(first)
      found = @fences.find { _1.lines.first == first }
      raise "no block starts with #{first}" unless found

      "#{found.lines.join("\n")}\n"
    end

    private

    def of(fence, after)
      steps = commands(fence)
      steps.last.shown ||= under(fence, after) if steps.any?
      steps
    end

    def commands(fence)
      starts = fence.lines.each_index.select { typed?(fence.lines[_1]) }
      [*starts, fence.lines.size].each_cons(2).map do |at, stop|
        step(fence, at, fence.lines[(at + 1)...stop])
      end
    end

    def step(fence, at, rest)
      bang, command = fence.lines[at].match(TYPED).captures
      shown = (rest - ['$']).join("\n")
      Step.new(fence.topic, fence.line + at, command, shown[/.+/m], !!bang)
    end

    def under(fence, after)
      return if fence.lines.first.match?(/\A#{PROMPT}/)
      return if after&.topic != fence.topic || said?(after.lines.first)

      after.lines.join("\n")
    end

    def said?(line)
      typed?(line) || line.start_with?('/', *@said)
    end

    def typed?(line) = line.match?(TYPED)
  end
end
