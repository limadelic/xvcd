module Xvcd
  class Others
    COMMAND = ['ps', '-U', Process.uid.to_s, '-o', 'pid=,stat='].freeze

    def initialize(lines: method(:rows))
      @lines = lines
    end

    def any?
      @lines.call.any? { |pid, stat| other?(pid, stat) }
    rescue StandardError
      true
    end

    private

    def other?(pid, stat)
      pid != Process.pid && !stat.start_with?('Z')
    end

    def rows
      out = IO.popen(COMMAND, err: File::NULL) { |ps| [ps.pid, ps.read] }
      raise 'ps failed' unless $?.success?

      pid, text = out
      text.lines.map(&:split).map { |id, stat| [id.to_i, stat] }
        .reject { |id, _| id == pid }
    end
  end
end
