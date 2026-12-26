module Xvcd
  module Foreground
    def busy? = foreground != @pid

    def program = fore_claude? ? 'claude' : 'program'

    private

    def foreground = `ps -o tpgid= -p #{@pid}`.to_i

    def fore_claude?
      args = `ps -o args= -p #{foreground}`.split.first(2)
      args.map { File.basename(_1) }.include?('claude')
    end
  end
end
