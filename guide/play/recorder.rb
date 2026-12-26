require 'etc'
require 'socket'
require 'yaml'
require_relative 'check'

module Play
  class Recorder
    MARKS = File.join(__dir__, 'marks.yml')
    GLOBAL = '.claude/CLAUDE.md'.freeze
    LS = 'dude ls'.freeze
    READ = /\Adude (?:ls|global|local|eli)\b/
    NAMES = [ENV['USER'], Etc.getlogin, Socket.gethostname.split('.').first]
      .compact.reject(&:empty?).map { Regexp.new(Regexp.escape(_1)) }.freeze
    LEAKS = [
      %r{/Users/|/private/|/var/folders}, /\S+@\S+\.\S+/,
      /\b(?:sk-|ghp_|xox[bp]-|AKIA)\w{8,}/, /\.rb:\d+|\(\w+Error\)/,
      *NAMES
    ].freeze

    def self.leaks?(text) = LEAKS.any? { text.match?(_1) }

    def initialize(sandbox, marks = YAML.load_file(MARKS))
      @sandbox = sandbox
      @marks = marks
      @world = World.new(sandbox, nil, Check::PLAN.fetch('before'))
    end

    def call
      run(format(Check::PLAN.fetch('install').fetch('book'), Check::VERSIONS))
      @marks.to_h { [_1['number'].to_s, record(_1)] }
    end

    private

    def record(mark)
      mark.fetch('before', []).each { prepare(_1) }
      @world.prepare(nil, mark['prepare'])
      takes(mark)
    end

    def takes(mark)
      steps = commands(mark)
      steps.each_with_index.flat_map do |command, at|
        [tape(mark, command), *after(mark, command, steps[at + 1])]
      end
    end

    def after(mark, command, following)
      return [] unless changes?(command) && following != LS

      [tape(mark, LS)]
    end

    def changes?(command) = !READ.match?(command)

    def commands(mark) = mark['command'].lines.map(&:strip)

    def prepare(step)
      step.each { |kind, value| send(kind, value) }
    end

    def run(command)
      out, status = @sandbox.run(command)
      raise "`#{command}` exits #{status}\n#{out}" unless status.zero?

      out
    end

    def global(text) = @sandbox.write(GLOBAL, text)

    def swap(pair) = global(@sandbox.read(GLOBAL).sub(*pair))

    def tape(mark, command)
      pieces = @sandbox.tape(command, session: session(mark))
      judge(mark, command, pieces.map(&:last).join)
      { 'topic' => mark['topic'], 'command' => command, 'pieces' => pieces }
    end

    def session(mark) = mark['session'] && @sandbox.session(mark['session'])

    def judge(mark, command, text)
      where = "#{mark['number']}: `#{command}`"
      raise "#{where} exits #{@sandbox.status}\n#{text}" unless exits?(mark)
      raise "#{where} has private text\n#{text}" if self.class.leaks?(text)
    end

    def exits?(mark) = @sandbox.status == mark.fetch('exit', 0)
  end
end
