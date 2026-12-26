module Xvcd
  module Foreground
    QUIET = 0.1
    WAIT = 5

    def busy? = foreground != @pid

    def program = fore_claude? ? 'claude' : 'program'

    def ready
      return true if @ready

      limit = now + WAIT
      sleep Run::STEP until (@ready = quiet?) || now > limit
      @ready
    end

    private

    def quiet? = @heard && now - @heard >= QUIET && foreground == @pid

    def foreground = `ps -o tpgid= -p #{@pid}`.to_i

    def fore_claude?
      args = `ps -o args= -p #{foreground}`.split.first(2)
      args.map { File.basename(_1) }.include?('claude')
    end
  end
end
