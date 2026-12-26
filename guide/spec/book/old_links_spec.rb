require_relative '../spec_helper'
require_relative '../helpers/visit_run'
require_relative '../../book/forward'
require_relative '../../book/name'

describe 'the old poignant links' do
  include VisitRun

  let(:name) { Book::Name.new("# The Guide\n") }
  let(:index) { '<html><head></head><body></body></html>' }
  let(:pages) do
    {
      'index.html' => index, '../index.html' => index,
      'poignant.html' => forward('index.html'),
      'guide/poignant.html' => forward('../index.html')
    }
  end

  def forward(target)
    Book::Forward.new(name, target).html
  end

  it 'leads poignant.html to index.html with its query and place' do
    expect(visit(pages, 'poignant.html')[:page]).to eq('index.html')
    expect(visit(pages, 'poignant.html#observer')[:page]).to eq(
      'index.html#observer'
    )
    expect(visit(pages, 'poignant.html?matrix#observer')[:page]).to eq(
      'index.html?matrix#observer'
    )
  end

  it 'leads guide/poignant.html to the same text and place' do
    expect(visit(pages, 'guide/poignant.html#observer')[:page]).to eq(
      '../index.html#observer'
    )
  end

  it 'keeps an anchor that clear has not got, so the book opens at its start' do
    expect(visit(pages, 'poignant.html#mediator')[:page]).to eq(
      'index.html#mediator'
    )
  end

  it 'leaves an old poignant or matrix book_text alone' do
    %w[poignant matrix].each do |text|
      shown = visit(pages, 'poignant.html', saved: { book_text: text })
      expect(shown).to include(page: 'index.html', saved: { book_text: text })
    end
  end

  it 'still leads when nothing can be saved' do
    expect(visit(pages, 'poignant.html', blocked: true)[:page]).to eq(
      'index.html'
    )
  end

  it 'refreshes with no script, and replaces the page in the history' do
    html = Book::Forward.new(name, 'index.html').html
    expect(html).to include(
      'content="0; url=index.html"',
      "location.replace('index.html' + location.search + location.hash)"
    )
  end
end
