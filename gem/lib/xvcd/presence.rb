module Xvcd
  class Presence
    STEP = 0.05

    def initialize(idle:, held: -> { false }, kept: -> {}, every: 5, &ended)
      @idle, @held, @kept, @every, @ended = idle, held, kept, every, ended
      @gate, @count, @quiet, @watch = Mutex.new, 0, nil, nil
      @looks = 0
    end

    def enter
      @gate.synchronize do
        @count += 1
        @quiet = nil
        @watch ||= Thread.new { watch }
      end
    end

    def leave
      @gate.synchronize do
        @count -= 1
        rest if @count.zero?
      end
    end

    private

    def watch
      loop { return @ended.call if look }
    end

    def look
      sleep STEP until ready?
      return ready? unless @held.call

      tell
      sleep @every
      false
    end

    def tell
      @kept.call if second?
    end

    def second?
      @gate.synchronize { due? && (@looks += 1) == 2 }
    end

    def rest
      @quiet, @looks = now, 0
    end

    def ready? = @gate.synchronize { due? }

    def due?
      @quiet && now - @quiet >= @idle
    end

    def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
  end
end
