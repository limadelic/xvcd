require_relative 'line'
require_relative 'sheets'

module Book
  class PartList
    ROWS = 18

    def initialize(patterns, numbers)
      @patterns = patterns
      @numbers = numbers
    end

    def pages
      Sheets.new(budget: ROWS, blocks: blocks).pages do |items|
        "<ul>#{items}</ul>"
      end
    end

    private

    def blocks
      @patterns.map { |unit| [unit.rows, Line.of(unit, @numbers).to_s] }
    end
  end
end
