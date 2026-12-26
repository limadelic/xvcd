require 'pty'
require 'io/console'

module Xvcd
  class Run
    TERMINAL = { 'TERM' => 'xterm-256color', 'COLORTERM' => 'truecolor' }
    STEP = 0.05

    def initialize(words, size, input = { in: File::NULL })
      @lock = Mutex.new
      argv = command(size, words)
      @screen, @keys, @pid = PTY.spawn(environment, *argv, **input)
    end

    def read
      @screen.readpartial(4096)
    rescue EOFError, IOError, Errno::EIO
      nil
    end

    def stop
      return if @gone

      [@screen, @keys].each(&:close)
      locked { ask_end }
      wait_end
      finish
    end

    private

    def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    def locked(&block) = @lock.synchronize(&block)

    def reap(flags = Process::WNOHANG)
      return @status if @status

      status = Process.waitpid2(@pid, flags)&.last
      @status = status unless status&.stopped?
      status
    end

    def finish
      locked { kill_now }
      wait_end
      @gone = true
    end

    def ask_end
      return if @started || reap

      @started = true
      signal('HUP')
      signal('CONT')
    end

    def wait_end
      limit = now + grace
      sleep STEP until locked { reap } || now > limit
    end

    def grace = 2

    def kill_now
      return if @killed || reap

      @killed = true
      signal('KILL')
    end

    def signal(name)
      Process.kill(name, -@pid)
    rescue Errno::ESRCH, Errno::EPERM
      nil
    end
  end
end
