require_relative '../spec_helper'
require_relative '../../book/pages'

describe Book::Pages do
  let(:sut) { described_class }
  let(:text) { "# One\n\nFirst." }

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
    expect(html).to eq("<pre><code>A -&gt; B\n  |  C\n</code></pre>\n")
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
end
