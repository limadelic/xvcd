require 'erb'
require_relative 'line'

module Book
  class Drawer
    MENU = '<path d="M4 7h16M4 12h16M4 17h16"/>'.freeze

    def initialize(units, numbers)
      @units = units
      @numbers = numbers
    end

    def html
      <<~HTML
        <aside id="drawer" hidden>
        <div class="scrim"></div>
        <button type="button" aria-expanded="false"
          aria-controls="drawer_panel" aria-label="Contents">#{icon(MENU)}</button>
        <nav id="drawer_panel" tabindex="-1" data-end="#{end_id}">
        <div class="list"><a class="front" href="#cover">Cover</a>#{groups}</div>
        </nav>
        </aside>
      HTML
    end

    private

    def icon(paths)
      %(<svg width="22" height="22" viewBox="0 0 24 24" fill="none") +
        %( stroke="currentColor" stroke-width="1.5" stroke-linecap="round") +
        %( stroke-linejoin="round" aria-hidden="true">#{paths}</svg>)
    end

    def end_id
      @units.find { |unit| unit.kind == 'glossary' }.id
    end

    def groups
      @units.slice_before { |unit| unit.kind == 'part' }
        .select { |run| run.first.kind == 'part' }
        .map { |(part, *rest)| group(part, rest) }.join
    end

    def group(part, rest)
      entries = rest.take_while { |unit| unit.kind == 'pattern' }
      list = entries.empty? ? '' : "<ul>#{lines(entries)}</ul>"
      %(<section class="group"><h2>#{heading(part)}</h2>#{list}</section>)
    end

    def heading(part)
      name = ERB::Util.html_escape(part.name)
      part.pages.any? ? %(<a href="##{part.id}">#{name}</a>) : name
    end

    def lines(units)
      units.map { |unit| Line.of(unit, @numbers).to_s }.join
    end
  end
end
