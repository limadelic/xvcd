require_relative 'status_line'

module Play
  class World
    LOCAL = '.claude/dudes/dude/CLAUDE.local.md'.freeze
    GLOBAL = '.claude/CLAUDE.md'.freeze
    SETTINGS = '.claude/settings.json'.freeze

    def initialize(sandbox, script, before)
      @sandbox = sandbox
      @script = script
      @before = before
    end

    def prepare(step, key)
      @before.fetch(key, {}).each { |act, value| send(act, value, step) }
    end

    def global(text) = @sandbox.write(GLOBAL, text)

    def settings(text) = @sandbox.write(SETTINGS, text)

    private

    def run(command, _step) = @sandbox.run(command)

    def file(first, _step) = global(@script.file(first))

    def local(text, _step) = @sandbox.here(LOCAL, text)

    def shown(_value, step) = @sandbox.here(LOCAL, "#{step.shown}\n")

    def swap(pair, _step) = global(@sandbox.read(GLOBAL).sub(*pair))

    def status_line(name, _step) = StatusLine.new(@sandbox, name).run
  end
end
