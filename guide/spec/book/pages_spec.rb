require_relative '../spec_helper'
require_relative '../helpers/webp_bytes'
require_relative '../../book/pages'
require_relative '../../book/pictures'

describe Book::Pages do
  let(:sut) { described_class }
  let(:text) { "# One\n\nFirst." }
  let(:root) { Dir.mktmpdir('guide') }
  let(:pictures) { Book::Pictures.new(root) }

  before do
    FileUtils.mkdir_p(File.join(root, 'pictures'))
    bytes = WebpBytes.lossy(1536, 1024)
    File.binwrite(File.join(root, 'pictures', 'robe.webp'), bytes)
  end

  it 'renders markdown as html' do
    expect(sut.html(text)).to include('<h1>One</h1>')
  end

  it 'adds no ids to headings, so section ids stay unique' do
    expect(sut.html(text)).not_to include('id=')
  end

  it 'renders a ~~~ sketch as a code block' do
    expect(sut.html("~~~\nA\n~~~")).to include('<pre><code>')
  end

  it 'keeps [[Links]] as text' do
    expect(sut.html('See [[Mediator]].')).to include('[[Mediator]]')
  end

  it 'renders a ``` block as one code block, lines and spaces kept' do
    html = sut.html("```\nA -> B\n  |  C\n```")
    expect(html).to eq(
      "<pre><code>A <span class=\"word\">-&gt;</span> B\n  |  C\n" \
      "</code></pre>\n"
    )
  end

  it 'renders a ``` block with a language word as a code block' do
    expect(sut.html("```ruby\nx = 1\n```")).to include(
      '<pre><code class="language-ruby">x = 1'
    )
  end

  it 'marks a score' do
    expect(sut.html("```\n🧠 ██░ X\n```")).to start_with('<pre class="score">')
  end

  it 'keeps `code` inline' do
    expect(sut.html('Use `code` here.')).to include('<code>code</code>')
  end

  it 'marks the fronts only when it is told to' do
    text = "```\ndude:~$ ls\n```"
    expect(sut.html(text)).not_to include('class="front')
    expect(sut.html(text, front: true)).to include(
      '<span class="front dude">dude:~$</span> ls'
    )
  end

  it 'puts a prompt before a command in a plain code block' do
    expect(sut.html("```\ndude ls\n```")).to include(
      '<span class="front dude">dude:~$ </span>dude ls'
    )
  end

  it 'writes a picture line as a figure with its size and caption' do
    line = '![An empty bathrobe.](pictures/robe.webp "Nobody told the robe.")'
    html = sut.html(line, pictures)
    expect(html).to include(
      '<figure><img src="pictures/robe.webp" alt="An empty bathrobe." ' \
      'width="1536" height="1024" loading="lazy" decoding="async">' \
      '<figcaption>Nobody told the robe.</figcaption></figure>'
    )
  end
end
