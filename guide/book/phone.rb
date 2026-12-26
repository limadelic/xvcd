module Book
  class Phone
    def initialize(definition)
      @condition = definition[/@custom-media --phone (.+);/, 1]
    end

    def expand(text)
      text.gsub('not (--phone)') { wide }.gsub('(--phone)', @condition)
    end

    private

    def wide
      max = @condition[/\A\(max-width: (\d+)px\)\z/, 1]
      raise 'not-phone needs one max-width' unless max

      "(min-width: #{max.to_i + 1}px)"
    end
  end
end
