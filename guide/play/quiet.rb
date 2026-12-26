module Play
  class Quiet
    def initialize(name, names)
      @name = name
      @names = names
    end

    def include?(key) = @names.include?(key)

    def faults(keys)
      (@names - keys).map do |key|
        "#{@name}: `#{key}` is in quiet, but no step has it"
      end
    end
  end
end
