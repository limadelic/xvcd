module Book
  class Prompt
    SPAN = %r{<span class="front [^"]*">[^<]*</span>}
    CODE = %r{<pre><code>.*?</code></pre>}m
    DUDE = '<span class="front dude">dude:~$ </span>'.freeze
    SESSION = '<span class="front session">&gt; </span>'.freeze
    COMMAND = /(?<=<code>|\n)(?=(?:dude|gem|ruby) \S)/
    SHELL = /(?<=<code>|\n)(?=(?:dude|gem|ruby|mkdir|cd|git) \S)/
    FIRST = /<code>(?:dude|gem|ruby|mkdir|cd|git) \S/
    TYPED = %r{(?<=<code>|\n)(?=/\S|! \S|tldr(?=\n|<))}

    def self.mark(html)
      html.gsub(CODE) do |code|
        code.gsub(pattern(code), DUDE).gsub(TYPED, SESSION)
      end
    end

    def self.pattern(code)
      code.match?(FIRST) ? SHELL : COMMAND
    end

    def self.strip(html)
      html.gsub(SPAN, '')
    end
  end
end
