require_relative 'reject'

module Xvcd
  module Steer
    STEER = { '/keys' => :keys, '/size' => :size, '/put' => :put }

    private

    def post(request, io, reply)
      sealed(request)
      return prompt.call(request.form, io, reply) if request.path == '/run'

      step = STEER.fetch(request.path) { raise Reject, 404 }
      prompt.public_send(step, request.form)
      reply.done
    end

    def sealed(request)
      inside(request)
      raise Reject, 403 unless @pass.keyed?(request['x-guide-key'])
    end
  end
end
