module Play
  class Keys
    def self.of(steps)
      seen = Hash.new(0)
      steps.map { |step| name(step.command, seen[step.command] += 1) }
    end

    def self.name(command, count)
      [command, ("##{count}" if count > 1)].compact.join(' ')
    end

    private_class_method :name
  end
end
