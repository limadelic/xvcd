module Book
  class Text
    HEAD = /\A\#{1,4} (.+)/.freeze

    def initialize(raw, plan, name)
      @plan = plan
      @name = name
      @bodies = Hash.new { |all, key| all[key] = [] }
      raw.each_line { |line| take(line) }
      check
    end

    def of(heading)
      @bodies.fetch(heading, []).join.strip
    end

    private

    def take(line)
      @fenced = !@fenced if line.start_with?('```')
      return put(line) if @fenced

      head = line[HEAD, 1]&.strip
      head ? start(head) : put(line.sub(/\A---$/, ''))
    end

    def put(line)
      @bodies[@heading] << line
    end

    def start(head)
      return @heading = nil if outer?(head)
      return @heading = head if @plan.chapters.key?(head) || topic?(head)

      put("## #{head}\n")
    end

    def outer?(head)
      head.tr("'", '’') == @name.plain || @plan.parts.key?(head)
    end

    def topic?(head)
      @plan.topics.include?(head) && !@bodies.key?(head)
    end

    def check
      loose = of(nil).delete_prefix(@name.by).strip
      raise "text outside a topic: #{loose[0, 80]}" unless loose.empty?
    end
  end
end
