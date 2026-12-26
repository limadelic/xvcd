require 'cgi'
require 'json'
require_relative 'prompt'

module Book
  class Search
    BREAK = "\u0001".freeze
    BLOCK = %r{</(?:p|li|h\d|tr|pre|dt|dd)>}

    def initialize(units, numbers)
      @units = units
      @numbers = numbers
    end

    def html
      <<~HTML
        <p id="found" class="quiet" role="status"></p>
        <script type="application/json" id="search_index">#{json}</script>
      HTML
    end

    def pages
      chapters.flat_map do |unit|
        unit.pages.each_with_index.map { |body, i| page(unit, i, body) }
      end
    end

    private

    def json
      JSON.generate(pages).gsub('<', '\u003c')
    end

    def chapters
      @units.select { |unit| unit.kind == 'pattern' }
    end

    def page(unit, index, body)
      id = index.zero? ? unit.id : "#{unit.id}_#{index + 1}"
      {
        id: id, chapter: unit.id, name: unit.name,
        number: @numbers[id], lines: lines(body)
      }
    end

    def lines(body)
      text = Prompt.strip(body).sub(%r{<h1>.*?</h1>}m, '')
      text = text.gsub(%r{<pre[^>]*>.*?</pre>}m) { |pre| pre.gsub("\n", BREAK) }
      text = text.gsub(BLOCK, BREAK).gsub(/<[^>]+>/, '')
      parts = CGI.unescapeHTML(text).split(BREAK)
      parts.map { |line| line.split.join(' ') }.grep(/[[:alnum:]]/)
    end
  end
end
