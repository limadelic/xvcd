require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/theme'
require_relative '../../book/version'

describe Book::Theme do
  let(:dir) do
    File.join(BookDocs.write(Dir.mktmpdir('guide')), 'docs', 'theme')
  end
  let(:sut) { described_class.new(dir) }

  it 'puts the edition css last' do
    expect(sut.css(Book::Version.new('clear'))).to end_with(
      "p { color: blue }\n"
    )
  end

  it 'puts the front css after the matrix css in the matrix only' do
    matrix = sut.css(Book::Version.new('matrix'))
    expect(matrix).to include("p { color: green }\n.front { color: red }\n")
    expect(sut.css(Book::Version.new('clear'))).not_to include('.front')
  end

  it 'gives an image as a data uri, and nothing when its file is absent' do
    expect(sut.image('cover.webp')).to start_with('data:image/webp;base64,')
    expect(sut.image('none.webp')).to be_nil
  end

  it 'has no svg in the css of the book' do
    real = File.expand_path('../../docs/theme/*.css', __dir__)
    expect(Dir[real].map { |file| File.read(file) }.join).not_to include('svg')
  end

  it 'puts the phone wake under the face padding, after the matrix wake' do
    real = described_class.new(File.expand_path('../../docs/theme', __dir__))
    css = real.css(Book::Version.new('matrix'))
    pad = 'top: calc(var(--edge) + var(--mark) * 0.49 + 28px); }'
    rule = %(:root:has(#tale[data-tip="matrix"]) #shell .wake { #{pad})
    narrow = "#shell .wake {\n    top: 1.5rem;"
    expect(css).to include(rule)
    expect(css.index(rule)).to be > css.index(narrow)
  end
end
