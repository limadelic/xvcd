require 'json'

module Play
  class StatusLine
    SETTINGS = '.claude/settings.json'.freeze

    def initialize(sandbox, name)
      @sandbox = sandbox
      @name = name
    end

    def run
      out, code = @sandbox.run(command, input: input)
      raise "#{@name}: status line exits #{code}\n#{out}" unless code.zero?
    end

    private

    def command
      entry = JSON.parse(@sandbox.read(SETTINGS))['statusLine']
      return entry.fetch('command') if entry

      raise "#{@name}: no statusLine in #{SETTINGS}, dude bar on wrote none"
    end

    def input
      JSON.generate(
        session_id: @sandbox.session(@name),
        model: { id: 'claude-haiku-5-5', display_name: 'Haiku 5.5' },
        workspace: { current_dir: '/' },
        context_window: { used_percentage: 55 }
      )
    end
  end
end
