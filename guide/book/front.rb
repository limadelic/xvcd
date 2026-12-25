module Book
  class Front
    BLOCK = %r{<pre[^>]*><code[^>]*>.*?</code></pre>|<code>[^<]*</code>}m
    LINE = /(?<=<code>|\n)(dude:~\$|you\$|&gt;)(?= |\n|<)/
    KINDS = { 'dude:~$' => 'dude', 'you$' => 'you', '&gt;' => 'session' }.freeze

    def self.mark(html)
      html.gsub(BLOCK) { |block| block.gsub(LINE) { |front| span(front) } }
    end

    def self.span(front)
      %(<span class="front #{KINDS.fetch(front)}">#{front}</span>)
    end
  end
end
