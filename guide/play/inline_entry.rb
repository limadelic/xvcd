module Play
  class InlineEntry
    def initialize(name, text, entry)
      @name = name
      @text = text
      @entry = entry
      @command = entry.fetch('command')
    end

    def fault(box)
      at = @text.lines.index { _1.include?("`#{@command}`") }
      return "#{@name}: `#{@command}` is not in backticks in the text" unless at

      problem = play(box)
      "#{@name}:#{at + 1} `#{@command}` #{problem}" if problem
    end

    private

    def play(box)
      @entry.fetch('given', []).lazy.filter_map { given(box, _1) }.first ||
        (@entry.key?('proof') ? command(box) || proof(box) : own(box))
    end

    def given(box, command)
      out, code = run(box, command)
      "given `#{command}` exits #{code}\n#{indent(out)}" unless code.zero?
    end

    def command(box)
      out, code = run(box, @command, input(box))
      "exits #{code}\n#{indent(out)}" unless code.zero?
    end

    def own(box)
      out, code = run(box, @command, input(box))
      return "exits #{code}\n#{indent(out)}" unless code.zero?

      verdict(out)
    end

    def proof(box)
      out, code = box.run(@entry.fetch('proof'))
      return "proof exits #{code}\n#{indent(out)}" unless code.zero?

      verdict(out)
    end

    def verdict(out)
      return "proof does not show `#{shows}`\n#{indent(out)}" unless
        out.include?(shows)

      "proof shows `#{hides}`\n#{indent(out)}" if hides && out.include?(hides)
    end

    def run(box, command, input = nil)
      return box.run(command, input: input) unless command.start_with?('! ')

      box.run(
        command.delete_prefix('! '),
        session: box.session('dude'), input: input
      )
    end

    def input(box) = @entry['stdin']&.sub('SESSION', box.session('dude').to_s)

    def shows = @entry.fetch('shows')

    def hides = @entry['hides']

    def indent(text) = text.gsub(/^/, '    ')
  end
end
