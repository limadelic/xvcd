module Xvcd
  class Hush
    SIGNALS = %w[INT TERM HUP]

    def initialize
      @old = {}
    end

    def hold
      SIGNALS.each { |name| @old[name] = Signal.trap(name) { first(name) } }
      yield
    ensure
      @old.each { |name, handler| Signal.trap(name, handler || 'DEFAULT') }
    end

    def ignore
      SIGNALS.each { Signal.trap(_1) { nil } }
    end

    private

    def first(name)
      ignore
      raise SignalException, name
    end
  end
end
