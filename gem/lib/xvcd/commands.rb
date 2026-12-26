require_relative 'clean'

module Xvcd
  class Commands
    BLOCK = %r{<pre(?![^>]*\blook\b)[^>]*><code[^>]*>.*?</code></pre>}m
    SPAN = %r{<span class="front dude">dude:~\$}
    PROMPT = %r{#{SPAN}(?: </span>|</span> )}
    LINE = /(#{PROMPT})([^\n<]*)(?=\n|<\/code>)/
    ASCII = /\A[\x20-\x7e]+\z/
    PUT = '<span class="put" role="button" tabindex="0" ' \
      'data-put="%<text>s">%<text>s</span>'

    def initialize(html)
      @html = html
    end

    def html
      @html.gsub(BLOCK) { |block| lines(block) }
    end

    private

    def lines(block)
      block.gsub(LINE) { mark(Regexp.last_match) }
    end

    def mark(match)
      prompt, raw = match.captures
      span = put(raw)
      span ? prompt + span : match[0]
    end

    def put(raw)
      text = Clean::Text.value(raw)
      return unless ASCII.match?(text)

      format(PUT, text: Clean::Text.plain(raw))
    end
  end
end
