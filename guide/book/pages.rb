require 'kramdown'
require_relative 'score'

module Book
  class Pages
    def self.html(page)
      text = page.strip.gsub(/^```/, '~~~')
      Score.mark(Kramdown::Document.new(text, auto_ids: false).to_html)
    end
  end
end
