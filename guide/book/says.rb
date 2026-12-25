module Book
  module Says
    LABEL = '<pre><code class="language-says">'.freeze

    def self.mark(html)
      html.gsub(LABEL, '<pre class="says"><code>')
    end
  end
end
