module Play
  class World
    LOCAL = 'rug/.claude/dudes/dude/CLAUDE.local.md'.freeze
    GLOBAL = '.claude/CLAUDE.md'.freeze
    SETTINGS = '.claude/settings.json'.freeze

    def initialize(sandbox, script, before)
      @sandbox = sandbox
      @script = script
      @before = before
      @seen = Hash.new(0)
    end

    def prepare(step)
      count = @seen[step.command] += 1
      key = [step.command, ("##{count}" if count > 1)].compact.join(' ')
      @before.fetch(key, {}).each { |act, value| send(act, value, step) }
    end

    def global(text) = @sandbox.write(GLOBAL, text)

    def settings(text) = @sandbox.write(SETTINGS, text)

    private

    def run(command, _step) = @sandbox.run(command)

    def file(first, _step) = global(@script.file(first))

    def local(text, _step) = @sandbox.write(LOCAL, text)

    def shown(_value, step) = @sandbox.write(LOCAL, "#{step.shown}\n")

    def swap(pair, _step) = global(@sandbox.read(GLOBAL).sub(*pair))
  end
end
