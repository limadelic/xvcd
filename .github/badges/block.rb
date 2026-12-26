module Badges
  class Block
    START = '<!-- badges-start -->'.freeze
    STOP = '<!-- badges-end -->'.freeze
    PATTERN = /#{START}.*?#{STOP}/m

    def initialize(badges)
      @badges = badges
    end

    def text
      "#{START}\n\n#{@badges.map(&:line).join(' ')}\n\n#{STOP}"
    end

    def put(body)
      return body.sub(PATTERN) { text } if body.match?(PATTERN)

      [text, body].reject(&:empty?).join("\n\n")
    end
  end
end
