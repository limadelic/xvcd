module Xvcd
  module Ending
    def unused? = !live? || (!busy? && locked { @text.empty? })

    def end_now
      @ending = true
      ttys.each { send_to('KILL', _1) } if live?
      finish
    end

    private

    def ttys
      tty = `ps -o tty= -p #{@pid}`.strip
      return [] if tty.empty? || tty == '?'

      `ps -t #{tty} -o pid=`.split.map(&:to_i)
    end
  end
end
