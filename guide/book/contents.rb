require_relative 'line'
require_relative 'sheets'
require_relative 'unit'

module Book
  class Contents
    KINDS = %w[part pattern].freeze
    ROWS = 20

    def initialize(units, numbers, empty_parts: true)
      @units = units
      @numbers = numbers
      @empty_parts = empty_parts
    end

    def unit
      Unit.new(
        kind: 'contents', id: 'contents', name: nil, left: false,
        pages: pages
      )
    end

    private

    def pages
      Sheets.new(budget: ROWS, blocks: blocks).pages do |items, index|
        page(items, index)
      end
    end

    def page(items, index)
      head = index.zero? ? '<h1>Contents</h1>' : ''
      "#{head}<ul>#{items}</ul>"
    end

    def blocks
      listed.map { |unit| [unit.rows, Line.of(unit, @numbers).to_s] }
    end

    def listed
      @units.select { |unit| shown?(unit) }
    end

    def shown?(unit)
      KINDS.include?(unit.kind) && !hidden_part?(unit)
    end

    def hidden_part?(unit)
      !@empty_parts && unit.kind == 'part' && unit.pages.empty?
    end
  end
end
