require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/theme'

describe Book::Theme do
  let(:dir) do
    File.join(BookDocs.write(Dir.mktmpdir('guide')), 'docs', 'theme')
  end
  let(:sut) { described_class.new(dir) }

  it 'puts the edition css last' do
    expect(sut.css).to end_with("p { color: blue }\n")
  end

  it 'puts the front css after the matrix css' do
    expect(sut.css).to include("p { color: green }\n.front { color: red }\n")
  end

  it 'gives an image as a data uri, and nothing when its file is absent' do
    expect(sut.image('cover.webp')).to start_with('data:image/webp;base64,')
    expect(sut.image('none.webp')).to be_nil
  end

  it 'has no svg in the css of the book' do
    real = File.expand_path('../../docs/theme/*.css', __dir__)
    expect(Dir[real].map { |file| File.read(file) }.join).not_to include('svg')
  end

  it 'puts the theme js and the tape js in the page' do
    expect(sut.js).to include('var theme = 1;', 'var tape = 1;')
  end

  context 'with the real css' do
    let(:dir) { File.expand_path('../../docs/theme', __dir__) }
    let(:css) { sut.css }

    it 'gives the shell of each version its rail, and no top space' do
      expect(css).to include('#shell { padding-left: var(--rail); }')
      expect(css).not_to match(/data-tip="|#shell \{ padding-top/)
    end

    it 'gives the status its rail' do
      expect(css).to include('#status { margin-left: var(--rail); }')
    end

    it 'has dark fronts on paper and bright ones in the shell' do
      expect(css).to include(
        '.front.dude { color: var(--link);',
        ':root[data-theme="matrix"] .front.dude { color: #00ff41; }'
      )
    end

    it 'hides the prompts on paper and shows them in matrix only' do
      expect(css).to include(
        'pre .front { user-select: none; display: none; }',
        ':root[data-theme="matrix"] pre .front { display: inline; }'
      )
    end

    it 'puts the phone condition in place of its name, css and js' do
      phone = '(max-width: 700px), (max-width: 1024px) and ' \
              '(orientation: portrait)'
      wide = '(min-width: 1025px), (min-width: 701px) and ' \
             '(orientation: landscape)'
      expect(css).to include("@media #{phone} {", "@media #{wide} {")
      expect(sut.js).to include("matchMedia('#{phone}')")
      expect(css + sut.js).not_to include('--phone')
    end
  end
end
