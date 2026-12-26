require_relative 'reject'

module Xvcd
  module Feed
    WAIT = 5

    def type(text)
      turn = locked { @tickets += 1 }
      await(turn)
      push(text.b, now + WAIT)
    ensure
      locked { @served += 1 } if turn
    end

    def resize(size) = locked { running { set(size) } }

    private

    def await(turn)
      sleep Run::STEP until locked { @served == turn - 1 } || @ending
      ready
      raise Reject, 410 if @ending
    end

    def running
      raise Reject, 410 if reap

      yield
    rescue IOError, SystemCallError
      raise Reject, 410
    end

    def push(bytes, limit)
      bytes = put(bytes, limit) until bytes.empty?
    end

    def put(bytes, limit)
      count = locked { write(bytes) }
      return bytes.byteslice(count..) if count.is_a?(Integer)

      room(limit)
      bytes
    end

    def write(bytes)
      running { @keys.write_nonblock(bytes, exception: false) }
    end

    def room(limit)
      left = limit - now
      return if left.positive? && @keys.wait_writable(left)

      raise Reject, 503
    rescue IOError, SystemCallError
      raise Reject, 410
    end
  end
end
