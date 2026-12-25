module Book
  module Score
    LINE = /🧠 [█▓░]+(?: |\n)(?!🌞)/.freeze

    def self.in?(block)
      block.match?(/\A```\n#{LINE}/)
    end

    def self.mark(html)
      html.gsub(/<pre>(?=<code>#{LINE})/, '<pre class="score">')
    end
  end
end
