require 'yaml'
require_relative 'faults'
require_relative 'keys'
require_relative 'quiet'
require_relative 'sandbox'
require_relative 'script'
require_relative 'world'

module Play
  class Check
    PLAN = YAML.load_file(File.join(__dir__, 'play.yml')).freeze

    VERSIONS = PLAN.slice('duder', 'elint').transform_keys(&:to_sym).freeze

    def self.faults(file, release = 'book')
      Sandbox.open { |sandbox| new(file, sandbox, release).faults }
    end

    def initialize(file, sandbox, release)
      @name = File.basename(file)
      @script = Script.read(file, PLAN['said'])
      @sandbox = sandbox
      @release = release
      @world = World.new(sandbox, @script, before)
    end

    def faults
      install
      (book + quiet.faults(keys) + prose + eli + [last] + marks).compact
    end

    private

    def quiet = Quiet.new(@name, PLAN['quiet'].fetch(@name, []))

    def install
      out, code = @sandbox.run(format(PLAN['install'][@release], VERSIONS))
      raise "no gem to play on:\n#{out}" unless code.zero?
    end

    def before
      PLAN['before'].merge(PLAN['own'].fetch(@name, {}))
    end

    def next? = @release == 'next'

    def marks
      return [] unless next?

      @script.marks.map do |topic, line|
        "#{@name}:#{line} #{topic}: says next release"
      end
    end

    def steps = @script.steps.reject { skip?(_1) }

    def keys = Keys.of(steps)

    def book
      raise "#{@name}: no commands" if steps.empty?

      steps.zip(keys).map { play(*_1) }
    end

    def skip?(step)
      PLAN['skip'].fetch(step.topic, []).include?(step.command)
    end

    def play(step, key)
      @world.prepare(step, key)
      session = @sandbox.session('dude') if step.session
      out, code = @sandbox.run(step.command, session: session)
      wrong = judge(step, quiet.include?(key), out, code)
      "#{@name}:#{step.line} #{step.topic}: `#{step.command}` #{wrong}" if wrong
    end

    def judge(step, quiet, out, code)
      return early(step, out) if early?(step)
      return silent(out) if quiet && code.zero?
      return differ(step.shown, out) if step.shown

      "exits #{code}\n#{indent(out)}" unless code.zero?
    end

    def silent(out)
      "differs\n  book: (nothing)\n  gem:\n#{indent(out)}" unless out.empty?
    end

    def early?(step) = !next? && PLAN['next'].include?(step.command)

    def early(step, out)
      'is out, take its (next release) away' if step.shown&.rstrip == out
    end

    def differ(shown, out)
      return if shown.rstrip == out

      "differs\n  book:\n#{indent(shown)}\n  gem:\n#{indent(out)}"
    end

    def indent(text) = text.gsub(/^/, '    ')

    def prose
      PLAN['prose'].map do |item|
        @world.settings(item['settings']) if item['settings']
        shows(
          format(item['shows'], VERSIONS), item['run'],
          early: !next? && item['next']
        )
      end
    end

    def eli
      Faults::FILES.map do |shown, text|
        @world.global(text)
        shows(shown, 'dude eli global')
      end
    end

    def shows(shown, command, early: false)
      line = @script.text.lines.index { _1.include?(shown) }
      return missing(shown) unless line

      out, = @sandbox.run(command)
      return unless out.include?(shown) == !!early

      "#{@name}:#{line + 1} `#{command}` #{says(early)} `#{shown}`\n" +
        indent(out)
    end

    def missing(shown)
      return if PLAN['part'].include?(@name)

      "#{@name}: `#{shown}` is not in the text"
    end

    def says(early) = early ? 'now prints' : 'does not print'

    def last
      out, code = @sandbox.run(PLAN['last'])
      "#{@name}: `#{PLAN['last']}` exits #{code}\n#{indent(out)}" unless
        code.zero?
    end
  end
end
