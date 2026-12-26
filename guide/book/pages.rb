require 'kramdown'
require_relative 'figure'
require_relative 'front'
require_relative 'prompt'
require_relative 'says'
require_relative 'score'

module Book
  class Pages
    def self.html(page, pictures = nil, front: false)
      text = page.strip.gsub(/^```/, '~~~')
      html = Kramdown::Document.new(text, auto_ids: false).to_html
      html = Says.mark(Prompt.mark(Score.mark(Figure.mark(html, pictures))))
      front ? Front.mark(html) : html
    end
  end
end
