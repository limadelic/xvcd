require 'cgi'
require 'kramdown'

module Book
  class Figure
    PATTERN = %r{<p><img src="([^"]+)" alt="([^"]*)" title="([^"]*)" /></p>}

    def self.mark(html, pictures)
      html.gsub(PATTERN) do
        src, alt, caption = Regexp.last_match.captures
        new(src, alt, caption, pictures.size(src)).html
      end
    end

    def initialize(src, alt, caption, size)
      @src, @alt, @caption, @size = src, alt, caption, size
    end

    def html
      "<figure>#{image}<figcaption>#{typeset}</figcaption></figure>"
    end

    private

    def image
      %(<img src="#{@src}" alt="#{@alt}" #{sized} ) +
        'loading="lazy" decoding="async">'
    end

    def sized
      %(width="#{@size[0]}" height="#{@size[1]}")
    end

    def typeset
      Kramdown::Document.new(CGI.unescapeHTML(@caption)).to_html
        .delete_prefix('<p>').delete_suffix("</p>\n")
    end
  end
end
