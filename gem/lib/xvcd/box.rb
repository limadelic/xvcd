module Xvcd
  class Box < SizedQueue
    def close(last = nil)
      @last = last unless closed?
      super()
    end

    def pop(*args, **opts) = super || take_last

    def empty? = super && @last.nil?

    private

    def take_last
      last, @last = @last, nil
      last
    end
  end
end
