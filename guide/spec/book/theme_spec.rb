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

  it 'puts the theme js in each version, and the tape js in the matrix' do
    js = Book::Version.all.map { |version| sut.js(version) }
    expect(js).to all(include('var theme = 1;'))
    expect(js.map { |text| text.include?('var tape') }).to eq(
      [false, false, true]
    )
  end

  context 'with the real css' do
    let(:dir) { File.expand_path('../../docs/theme', __dir__) }
    let(:css) { sut.css(Book::Version.new('matrix')) }

    it 'hides the bottom button on paper print only' do
      hidden = css.scan(/^.*#tale[^{}]*\{ display: none; \}.*$/)
      expect(hidden).to eq(['@media print { #tale { display: none; } }'])
    end

    it 'gives the shell of each version its rail, and no top space' do
      expect(css).to include('#shell { padding-left: var(--rail); }')
      expect(css).not_to match(/data-tip="|#shell \{ padding-top/)
    end

    it 'puts the phone button at the bottom, beside the shell keys' do
      safe = 'env(safe-area-inset-bottom)'
      expect(css).to include(
        "#tale { bottom: calc(6px + #{safe}); height: 44px;",
        %(:root[data-theme="matrix"] #tale { bottom: #{safe}; }),
        '#status { margin-left: var(--rail); }'
      )
    end

    it 'keeps room for the phone button under each page and the drawer' do
      rooms = css.scan(/100dvh - 2rem - var\(--top\)( - var\(--foot\))?/)
      expect(rooms).to eq([[' - var(--foot)']] * 3)
      expect(css).to include(
        '100% - var(--ph) - var(--foot) - 1rem',
        'padding-bottom: var(--foot);'
      )
    end

    it 'has dark fronts on paper and bright ones in the shell' do
      expect(css).to include(
        '.front.dude { color: var(--link);', '.front.you { color: var(--ink);',
        ':root[data-theme="matrix"] .front.dude { color: #00ff41; }'
      )
    end
  end
end
