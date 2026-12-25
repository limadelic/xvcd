require_relative '../spec_helper'
require_relative '../../book/figure'

describe Book::Figure do
  let(:figure) do
    described_class.new(
      'pictures/robe.webp', 'An empty bathrobe.', 'Nobody told the robe.',
      [1536, 1024]
    )
  end

  it 'writes the picture with its size, lazy and async, and its caption' do
    expect(figure.html).to eq(
      '<figure><img src="pictures/robe.webp" alt="An empty bathrobe." ' \
      'width="1536" height="1024" loading="lazy" decoding="async">' \
      '<figcaption>Nobody told the robe.</figcaption></figure>'
    )
  end

  it 'gives no title tooltip' do
    expect(figure.html).not_to include('title=')
  end

  it 'gives the caption the curly apostrophe of the text' do
    caption = described_class.new('p.webp', 'A.', "You'll be fine.", [1, 1])
    expect(caption.html).to include('<figcaption>You’ll be fine.</figcaption>')
  end

  it 'gives the caption the curly double quotes of the text' do
    caption = described_class.new('p.webp', 'A.', 'He said "no".', [1, 1])
    expect(caption.html).to include('<figcaption>He said “no”.</figcaption>')
  end

  it 'typesets a caption that comes out of the markdown as html' do
    pictures = double(size: [1, 1])
    html = '<p><img src="p.webp" alt="A." ' \
      'title="You&#39;ll say &quot;no&quot;." /></p>'
    expect(described_class.mark(html, pictures)).to include(
      '<figcaption>You’ll say “no”.</figcaption>'
    )
  end
end
