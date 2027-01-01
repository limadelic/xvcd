module Xvcd
  module Foreground
    QUIET = 0.1
    START = 5
    SETTLE = 2
    PULSE = 0.25

    def busy? = foreground != @pid

    def interrupt = @interrupted = now

    def settle
      ready
      until_first
      ready
      settle_interrupt
    end

    def program = fore_claude? ? 'claude' : 'program'

    def ready
      return true if @ready

      limit = (@first || @born) + START
      sleep Run::STEP until (@ready = quiet?) || now > limit || @ending
      @ready
    end

    private

    def until_first
      sleep PULSE until @first || @ending || busy? || !live?
    end

    def settle_interrupt
      return unless @interrupted

      limit = @interrupted + SETTLE
      sleep Run::STEP until quiet? || now > limit || @ending
    end

    def quiet? = @heard && now - @heard >= QUIET && foreground == @pid

    def foreground = `ps -o tpgid= -p #{@pid}`.to_i

    def fore_claude?
      args = `ps -o args= -p #{foreground}`.split.first(2)
      args.map { File.basename(_1) }.include?('claude')
    end
  end
end
