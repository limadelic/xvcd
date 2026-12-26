require_relative '../spec_helper'
require_relative '../../book/switch'

describe Book::Switch do
  let(:html) { described_class.new.html }

  it 'is a labelled nav with one button for each version' do
    expect(html).to start_with('<nav class="themes" aria-label="Theme">')
    expect(html.scan('<button').size).to eq(2)
  end

  it 'names each button with a label' do
    expect(html).to include('aria-label="Classic"', 'aria-label="Matrix"')
  end

  it 'is on every page, on the cover and past it' do
    css = File.read(File.expand_path('../../docs/theme/book.css', __dir__))
    expect(css).to include('.themes {')
    expect(css).not_to match(/\.page\.open[^{]*\.themes/)
  end

  it 'has a gold focus ring with a dark edge for the keyboard' do
    docs = File.expand_path('../../docs/theme', __dir__)
    book = File.read(File.join(docs, 'book.css'))
    edition = File.read(File.join(docs, 'edition.css'))
    expect(edition).to include(
      '#tale:focus-visible { outline: 2px solid var(--gold); ' \
      'outline-offset: 2px; box-shadow: 0 0 0 6px var(--table); }'
    )
    expect(book).to include(
      ".themes button:focus-visible {\n  outline: 2px solid var(--gold);\n" \
      "  outline-offset: 2px;\n  box-shadow: 0 0 0 6px var(--table);\n}"
    )
  end

  it 'gives each button the version it goes to' do
    expect(html.scan(/data-pick="(\w+)"/).flatten).to eq(%w[classic matrix])
  end
end
