require_relative 'line'
require_relative 'reject'

module Xvcd
  module Typing
    def keys(form)
      live.type(form['keys'] || raise(Reject, 400))
    end

    def put(form)
      text = Line.new(form['line']).text
      shell = live
      shell.ready
      raise Reject.new(409, shell.program) if shell.busy?

      shell.type("\x15#{text}")
    end

    def size(form) = live.resize(area(form))

    def stop = @shell&.stop

    private

    def live
      raise Reject, 410 unless @shell&.live?

      @shell
    end
  end
end
