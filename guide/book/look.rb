require_relative 'front'

module Book
  class Look
    NEXT = "<pre class=\"look\"><code>#{Front.span('dude:~$')} next\n" \
      "</code></pre>".freeze
    BARE = "<pre class=\"look\"><code>#{Front.span('dude:~$')} \n" \
      "</code></pre>".freeze

    def self.ends(plan)
      [plan.parts.values.first.last, *plan.chapters.values.map(&:last)[0...-1]]
    end

    def self.tail(plan, name)
      return BARE if name == plan.chapters.values.last.last

      ends(plan).include?(name) ? NEXT : ''
    end
  end
end
