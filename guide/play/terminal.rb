require 'io/console'
require 'pty'

module Play
  class Terminal
    PAUSE = 0.3

    def self.tape(...) = new(...).tape

    def initialize(command, env:, dir:, size: [24, 80])
      @command = command
      @env = env
      @dir = dir
      @size = size
    end

    attr_reader :status

    def tape
      @pieces = []
      @last = now
      play
      @pieces
    end

    private

    def play
      reader, writer, pid = spawn
      reader.winsize = @size
      drain(reader)
      [reader, writer].each(&:close)
      @status = Process.wait2(pid)[1].exitstatus
    end

    def spawn
      PTY.spawn(
        @env, 'sh', '-c', @command, chdir: @dir, unsetenv_others: true
      )
    end

    def drain(reader)
      rest = String.new
      loop { rest = keep(rest + reader.readpartial(4096)) }
    rescue EOFError, Errno::EIO
      nil
    end

    def keep(bytes)
      text = bytes.dup.force_encoding('UTF-8')
      return bytes unless text.valid_encoding?

      @pieces << [delay, text]
      @last = now
      String.new
    end

    def delay = ([now - @last, PAUSE].min * 1000).round

    def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  end
end
