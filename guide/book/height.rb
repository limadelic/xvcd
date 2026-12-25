module Book
  class Height
    CODE = /^```.*?^```/m.freeze
    LINE = 30
    FIGURE = 372

    def self.of(page)
      new(page).pixels
    end

    def initialize(page)
      @page = page
    end

    def pixels
      codes = @page.scan(CODE).sum { |code| ((code.lines.size - 2) * 24) + 50 }
      codes + blocks.sum { |block| block_pixels(block) }
    end

    private

    def blocks
      @page.gsub(CODE, '').strip.split(/\n{2,}/)
    end

    def block_pixels(block)
      return FIGURE if block.start_with?('![')

      kind_pixels(block) || ((plain(block).size / 62.0).ceil * LINE) + 18
    end

    def kind_pixels(block)
      return 55 if block.start_with?('##')
      return table(block) if block.start_with?('|')
      return rows(block, 58) + 18 if block.match?(/\A[-\d]/)
      return rows(block, 56) + 40 if block.start_with?('>')
    end

    def rows(block, width)
      block.lines.sum { |line| (line.size / width.to_f).ceil * LINE }
    end

    def table(block)
      rows = block.lines.grep_v(/\A\| :-/)
      rows.sum { |line| row(line.split('|').drop(1)) }
    end

    def row(cells)
      width = 60 / cells.size
      lines = cells.map { |cell| (cell.strip.size / width.to_f).ceil }
      ([*lines, 1].max * 27) + 14
    end

    def plain(block)
      block.gsub(/\[\[|\]\]|[`*]/, '')
    end
  end
end
