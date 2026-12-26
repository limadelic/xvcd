require_relative '../spec_helper'
require_relative '../helpers/visit_run'
require_relative '../../book/text_switch'
require_relative '../../book/version'

describe 'a saved poignant choice in index.html' do
  include VisitRun

  let(:faces) do
    Book::Version.all.map do |version|
      Book::TextSwitch::Face.new(version, "data:#{version.name}", [], [])
    end
  end
  let(:guard) do
    Book::TextSwitch.new(Book::Version.new('clear'), faces).guard
  end
  let(:pages) do
    {
      'index.html' => "<html><head>#{guard}</head>" \
                      '<body><button id="tale"></button></body></html>'
    }
  end

  it 'opens clear at the place of its address' do
    shown = visit(
      pages, 'index.html#observer', saved: { book_text: 'poignant' }
    )
    expect(shown).to include(page: 'index.html#observer')
  end

  it 'saves clear as the text, and keeps the saved theme' do
    shown = visit(
      pages, 'index.html',
      saved: { book_text: 'poignant', book_theme: 'matrix' }
    )
    expect(shown[:saved]).to eq(book_text: 'clear', book_theme: 'matrix')
  end
end
