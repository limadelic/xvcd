module Book
  class Word
    CODE = %r{(<pre class="score">.*?</pre>)|<code[^>]*>.*?</code>}m
    PIECE = /<[^>]+>|[^\s<>]+/

    def self.mark(html)
      html.gsub(CODE) { |code| Regexp.last_match(1) || wrap(code) }
    end

    def self.wrap(code)
      code.gsub(PIECE) do |piece|
        next piece if piece.start_with?('<') || !piece.match?(%r{[-/]})

        %(<span class="word">#{piece}</span>)
      end
    end
  end
end
