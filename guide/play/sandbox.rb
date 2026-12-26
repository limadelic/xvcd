require 'fileutils'
require 'json'
require 'open3'
require 'rbconfig'
require 'tmpdir'
require_relative 'terminal'

module Play
  class Sandbox
    COLOUR = /\e\[[\d;]*m/
    OURS = %w[claude open security].freeze
    WHERE = 'puts Dir.home, Dir.tmpdir, Gem.dir, Gem.path'.freeze
    READER = {
      'GIT_AUTHOR_NAME' => 'reader', 'GIT_COMMITTER_NAME' => 'reader',
      'GIT_AUTHOR_EMAIL' => 'reader@example.com',
      'GIT_COMMITTER_EMAIL' => 'reader@example.com',
      'LANG' => 'en_US.UTF-8', 'LC_ALL' => 'en_US.UTF-8',
      'TERM' => 'xterm-256color'
    }.freeze

    def self.open(gems = nil)
      Dir.mktmpdir('play') { |root| yield new(File.realpath(root), gems) }
    end

    def initialize(root, gems_from = nil)
      @root = root
      @dir = home
      make(gems_from)
      guard
      OURS.each { ours(_1) }
    end

    def run(command, session: nil, input: nil)
      return move(command) if command.start_with?('cd ')

      out, status = Open3.capture2e(
        env(session), 'sh', '-c', command,
        chdir: @dir, stdin_data: input || answer(command), unsetenv_others: true
      )
      [tidy(out).gsub(COLOUR, '').rstrip, status.exitstatus]
    end

    def tape(command, session: nil, size: [24, 80])
      term = Terminal.new(command, env: env(session), dir: @dir, size: size)
      pieces = term.tape
      @status = term.status
      pieces.map { |delay, text| [delay, tidy(text)] }
    end

    attr_reader :status

    def gems = File.join(@root, 'gems')

    def here(path, text) = write(path, text, @dir)

    def write(path, text, base = home)
      file = File.join(base, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, text)
    end

    def read(path) = File.read(File.join(home, path), encoding: 'UTF-8')

    def session(name)
      Dir[File.join(home, '.claude/jobs/*/state.json')]
        .map { JSON.parse(File.read(_1)) }
        .find { _1['name'] == name }&.fetch('sessionId')
    end

    private

    def home = File.join(@root, 'home')

    def tmp = File.join(@root, 'tmp')

    def make(gems_from)
      [home, gems, tmp].each { FileUtils.mkdir_p(_1) }
      FileUtils.cp_r("#{gems_from}/.", gems) if gems_from
    end

    def move(command)
      dir = File.expand_path(target(command), @dir)
      raise "not in the sandbox: #{dir}" unless inside?(dir)

      @dir = dir
      ['', Dir.exist?(@dir) ? 0 : 1]
    end

    def target(command) = command.delete_prefix('cd ').sub(/\A~(?=\/|\z)/, home)

    def inside?(dir)
      real = File.exist?(dir) ? File.realpath(dir) : dir
      real == @root || real.start_with?("#{@root}/")
    end

    def answer(command) = command.include?('uninstall') ? "y\n" : ''

    def tidy(out) = out.force_encoding('UTF-8').gsub(home, '~')

    def env(session = nil)
      READER.merge(
        'HOME' => home, 'TMPDIR' => tmp, 'PATH' => path,
        'GEM_HOME' => gems, 'GEM_PATH' => gems,
        'CLAUDE_CODE_SESSION_ID' => session
      )
    end

    def path
      ruby = RbConfig::CONFIG['bindir']
      [__dir__, File.join(gems, 'bin'), ruby, '/usr/bin', '/bin'].join(':')
    end

    def guard
      out, status = run("ruby -rtmpdir -e '#{WHERE}'")
      inside = out.lines.all? { _1.start_with?('~', "#{@root}/") }
      raise "not in the sandbox:\n#{out}" unless status.zero? && inside
    end

    def ours(name)
      found, = run("command -v #{name}")
      raise "not the #{name} of play: #{found}" unless
        found == File.join(__dir__, name)
    end
  end
end
