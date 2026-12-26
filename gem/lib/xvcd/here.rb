require_relative 'pour'

module Xvcd
  module Here
    include Pour

    PATH = '/here'

    private

    def get(request, io, reply)
      return here(request, io, reply) if request.path == PATH

      super(request, reply)
    end

    def here(request, io, reply)
      inside(request)
      return reply.done unless @here

      visit(io, reply)
    end

    def visit(io, reply)
      @here.enter
      reply.stream { sleep 0.5 until gone?(io) }
    ensure
      @here.leave
    end
  end
end
