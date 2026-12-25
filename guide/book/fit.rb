require_relative 'height'
require_relative 'score'

module Book
  class Fit
    FIRST = 560
    NEXT = 620
    BREAK = "\u0001".freeze

    def initialize(body)
      @body = body
      @blocks = join(blocks)
    end

    def empty?
      @body.empty?
    end

    def pages
      pages = fill(share).map { |page| page.join("\n\n") }
      raise "words lost in #{@body[0, 50]}" unless same?(pages)

      pages
    end

    def tall
      high = @blocks.select { |block| Height.of(block) > NEXT }
      high.map { |block| block[0, 50] }
    end

    private

    def blocks
      text = @body.gsub(Height::CODE) { |code| code.tr("\n", BREAK) }
      text.split(/\n{2,}/).map { |block| block.tr(BREAK, "\n") }
    end

    def join(blocks)
      blocks.each_with_object([]) do |block, list|
        next list << block unless list.any? && tied?(list.last, block)

        list[-1] = "#{list.last}\n\n#{block}"
      end
    end

    def tied?(last, block)
      Score.in?(block) || last.lines.last.start_with?('## ') ||
        (last.end_with?(':') && Height.of("#{last}\n\n#{block}") <= NEXT)
    end

    def share
      count = fill(1.0).size
      shares = (40..100).map { |percent| percent / 100.0 }
      shares.find { |share| fill(share).size == count }
    end

    def fill(share)
      @blocks.each_with_object([[]]) do |block, pages|
        limit = (pages.one? ? FIRST : NEXT) * share
        pages << [] if full?(pages.last, block, limit)
        pages.last << block
      end
    end

    def full?(page, block, limit)
      page.any? && Height.of([*page, block].join("\n\n")) > limit
    end

    def same?(pages)
      pages.join("\n\n").split == @body.split
    end
  end
end
