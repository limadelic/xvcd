module Book
  class Phone
    NAME = /(?:screen and )?(?<!var)\(--(\w+)\)((?: and \([^()]*\))*)/

    def initialize(definition)
      @names = definition.scan(/@custom-media --(\w+) (.+?);/).to_h
    end

    def expand(text)
      text.gsub(NAME) { spread(Regexp.last_match) }
    end

    private

    def spread(match)
      head = match[0][/\Ascreen and /].to_s
      parts = @names.fetch(match[1]).split(', ')
      parts.map { |part| "#{head}#{part}#{match[2]}" }.join(', ')
    end
  end
end
