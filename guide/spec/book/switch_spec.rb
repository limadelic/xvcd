require_relative '../spec_helper'
require_relative '../../book/switch'

describe Book::Switch do
  let(:html) { described_class.new.html }

  it 'is a labelled nav with one button for each version' do
    expect(html).to start_with('<nav class="themes" aria-label="Theme">')
    expect(html.scan('<button').size).to eq(2)
  end

  it 'names each button with a label and a title' do
    expect(html).to include(
      'aria-label="Classic" title="Classic"',
      'aria-label="Matrix" title="Matrix"'
    )
  end

  it 'is not on the page when the open classic book is past the cover' do
    css = File.read(File.expand_path('../../docs/theme/book.css', __dir__))
    past = 'body:has(#book .page.open:not(.cover)) .themes'
    expect(css).to include(
      %(:root:not([data-theme="matrix"]) #{past} {\n  display: none;\n})
    )
  end

  it 'gives each button the version it goes to' do
    expect(html.scan(/data-pick="(\w+)"/).flatten).to eq(%w[classic matrix])
  end
end
