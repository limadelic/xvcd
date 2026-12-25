require 'erb'
require_relative 'line'
require_relative 'sheets'
require_relative 'unit'

module Book
  class Index
    NAME = 'Index'.freeze
    ROWS = 34

    def initialize(units, terms, numbers)
      @units = units
      @terms = terms
      @numbers = numbers
    end

    def unit
      Unit.new(
        kind: 'index', id: 'index', name: NAME, left: false, pages: pages
      )
    end

    private

    def pages
      Sheets.new(budget: ROWS, blocks: blocks).pages do |items, index|
        page(items, index)
      end
    end

    def page(items, index)
      head = index.zero? ? "<h1>#{NAME}</h1>" : ''
      "#{head}#{items}"
    end

    def blocks
      groups = entries.group_by { |entry| entry[:name][0].upcase }
      groups.map { |letter, list| [list.size + 1, section(letter, list)] }
    end

    def section(letter, list)
      lines = list.map { |entry| Line.new(**entry).to_s }.join
      "<h2>#{ERB::Util.html_escape(letter)}</h2><ul>#{lines}</ul>"
    end

    def entries
      found = chapters.map { |unit| pattern_entry(unit) }
      found += extra_terms.map { |term| term_entry(term) }
      found.sort_by { |entry| entry[:name].downcase }
    end

    def extra_terms
      names = chapters.map(&:name)
      @terms.reject { |term| names.include?(term.name) }
    end

    def chapters
      @units.select { |unit| unit.kind == 'pattern' && unit.pages.any? }
    end

    def pattern_entry(unit)
      {
        kind: 'pattern', id: unit.id, name: unit.name,
        number: @numbers[unit.id]
      }
    end

    def term_entry(term)
      {
        kind: 'term', id: term.id, name: term.name,
        number: @numbers[term.id]
      }
    end
  end
end
