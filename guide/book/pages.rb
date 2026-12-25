require 'kramdown'
require_relative 'figure'
require_relative 'score'

module Book
  class Pages
    def self.html(page, pictures = nil)
      text = page.strip.gsub(/^```/, '~~~')
      html = Kramdown::Document.new(text, auto_ids: false).to_html
      Score.mark(Figure.mark(html, pictures))
    end
  end
end
