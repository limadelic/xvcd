require_relative 'pour'
require_relative 'reject'
require_relative 'shell'
require_relative 'typing'

module Xvcd
  class Prompt
    include Pour
    include Typing

    def initialize(idle: 60)
      @gate = Mutex.new
      @idle = idle
      @closed = false
    end

    def call(form, io, reply)
      box = attach(area(form), form.key?('living'), form.key?('fresh'))
      return reply.done unless box

      reply.stream { |out| pour(box, io, out) }
    ensure
      @shell&.detach(box)
    end

    def close
      @gate.synchronize { @closed = true }
      stop
    end

    private

    def attach(size, living = false, reset = false)
      @gate.synchronize do
        raise Reject, 410 if @closed

        choose(size, living, reset)
      end
    end

    def choose(size, living, reset)
      return renew(size).attach if reset && unused?
      return @shell&.attach if living

      @shell&.attach || fresh(size).attach
    end

    def unused? = !@shell || @shell.unused?

    def renew(size)
      @shell&.end_now
      fresh(size)
    end

    def fresh(size)
      @shell = Shell.new(Dir.pwd, size, idle: @idle)
    end

    def area(form) = form.values_at('rows', 'cols').map { lines(_1) }

    def lines(text)
      number = Integer(text, 10, exception: false)
      return number if number&.between?(1, 500)

      raise Reject, 400
    end
  end
end
