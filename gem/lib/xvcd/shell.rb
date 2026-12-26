require_relative 'box'
require_relative 'feed'
require_relative 'foreground'
require_relative 'replay'
require_relative 'run'

module Xvcd
  class Shell < Run
    include Feed
    include Foreground
    include Replay

    SPAWN = 'cd "$1" && shift && exec "$@"'
    GUIDE = {
      'DUDE_GUIDE' => '1', 'DUDE_NO_KEYCHAIN' => '1',
      'CLAUDECODE' => nil, 'CLAUDE_CODE_SESSION_ID' => nil
    }
    LIMIT = 64

    def initialize(folder, size, idle: 60)
      @idle, @text, @born, @tickets, @served = idle, ''.b, now, 0, 0
      super([folder], size, {})
      set(size)
      @reader = Thread.new { relay }
      locked { lapse }
    end

    def attach = locked { swap(Box.new(LIMIT)) }

    def detach(box)
      return unless box

      box.close
      locked { drop(box) }
    end

    def command(_size, words)
      ['sh', '-c', SPAWN, 'sh', *words, ENV['SHELL'] || '/bin/sh', '-il']
    end

    def environment = TERMINAL.merge(GUIDE)

    def live? = locked { reap }.nil?

    def stop
      @ending = true
      pids = live? ? ttys : []
      pids.each { send_to('HUP', _1) }
      super
      kill_left(pids)
    end

    private

    def swap(box)
      return if @ending || reap

      replace(box)
    end

    def replace(box)
      @box&.close("\e]777;taken\a")
      @box = box
      @quiet = nil
      box << @text unless @text.empty?
      box
    end

    def drop(box)
      return unless @box.equal?(box)

      @box = nil
      lapse unless @ending
    end

    def relay
      while (text = read)
        emit(text)
      end
      wait_end
      locked { @box&.close(@ending ? nil : mark) }
    end

    def mark = "\e]777;exit=#{reap&.exitstatus || 0}\a"

    def emit(text)
      locked { hear(text) }&.push(text)
    rescue ClosedQueueError
      nil
    end

    def hear(text)
      keep(text)
      @box
    end

    def lapse
      @quiet = now
      Thread.new(@quiet) { expire(_1) }
    end

    def expire(since)
      sleep @idle
      stop if locked { close_if(since) }
    end

    def close_if(since)
      @ending = true if @quiet == since
    end

    def ttys
      tty = `ps -o tty= -p #{@pid}`.strip
      return [] if tty.empty? || tty == '?'

      `ps -t #{tty} -o pid=`.split.map(&:to_i)
    end

    def kill_left(pids)
      limit = now + grace
      sleep STEP while now < limit && pids.any? { alive?(_1) }
      pids.select { alive?(_1) }.each { send_to('KILL', _1) }
    end

    def alive?(pid)
      Process.kill(0, pid)
    rescue Errno::ESRCH, Errno::EPERM
      false
    end

    def send_to(name, pid)
      Process.kill(name, pid)
    rescue Errno::ESRCH, Errno::EPERM
      nil
    end

    def set(size) = @keys.winsize = size
  end
end
