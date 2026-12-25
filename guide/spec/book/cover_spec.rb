require_relative '../spec_helper'
require_relative '../../book/cover'
require_relative '../../book/name'

describe Book::Cover do
  let(:name) do
    Book::Name.new(
      "# The Dude’s Guide\n\nto Extreme Vibe Coding\n\nby: the human\n"
    )
  end
  let(:sut) { described_class.new(name) }
  let(:front) { sut.front }
  let(:back) { sut.back }

  it 'is the cover page' do
    expect(front).to include('<section class="page cover" id="cover">')
  end

  it 'shows the title and the subtitle on the front' do
    expect(front).to include(
      '<h1>The Dude’s Guide</h1>', '<p>to Extreme Vibe Coding</p>'
    )
  end

  it 'shows the byline on the front only' do
    expect(front).to include('<p class="by">by: the human</p>')
    expect(back).not_to include('by: the human')
  end

  it 'puts the author picture beside the byline text' do
    portrait = 'data:image/webp;base64,AAAA'
    html = described_class.new(name, portrait).front
    expect(html).to include(
      '<div class="byline"><span class="coin">' \
      '<img src="data:image/webp;base64,AAAA" alt="the human"></span>' \
      '<p class="by">by: the human</p></div>'
    )
  end

  it 'shows only the byline text when there is no author picture' do
    expect(front).to include(
      '<div class="byline"><p class="by">by: the human</p></div>'
    )
    expect(front).not_to include('<img')
  end

  it 'labels the picture on the front' do
    expect(front).to include('role="img"', 'aria-label="The Dude in gold"')
  end

  it 'draws the frame as two rules on the front only' do
    rules = [
      '<div class="rule r1" aria-hidden="true"></div>',
      '<div class="rule r2" aria-hidden="true"></div>'
    ]
    expect(front).to include(*rules)
    expect(back).not_to include('class="rule')
  end

  it 'draws no svg' do
    expect(front + back).not_to include('<svg')
  end

  it 'is the back cover page' do
    expect(back).to include(
      '<section class="page back" id="back" ' \
      'aria-label="Back cover: keep on rolling...">'
    )
  end

  it 'has no text and no emoji on the back' do
    expect(back).not_to include('🎳', 'The book is alive and grows.')
    expect(back.gsub(/<[^>]*>/, '').strip).to be_empty
  end

  it 'draws the back as a still picture, with no animation' do
    css = File.read(File.expand_path('../../docs/theme/back.css', __dir__))
    expect(css).to include('back_face.webp')
    expect(css).not_to include('animation', '@keyframes')
  end
end
