require_relative '../spec_helper'
require_relative '../../book/prompt'

describe Book::Prompt do
  let(:sut) { described_class }
  let(:dude) { '<span class="front dude">dude:~$ </span>' }
  let(:session) { '<span class="front session">&gt; </span>' }

  it 'puts the dude prompt before a dude, gem or ruby command' do
    html = "<pre><code>dude ls\ngem install duder\nruby -v\n</code></pre>"
    expect(sut.mark(html)).to eq(
      "<pre><code>#{dude}dude ls\n#{dude}gem install duder\n" \
      "#{dude}ruby -v\n</code></pre>"
    )
  end

  it 'puts the session prompt before a line that starts with / or !' do
    html = "<pre><code>/rename web\n! dude local riley\n</code></pre>"
    expect(sut.mark(html)).to eq(
      "<pre><code>#{session}/rename web\n#{session}! dude local riley\n" \
      '</code></pre>'
    )
  end

  it 'puts the session prompt before a tldr line' do
    html = "<pre><code>tldr\n</code></pre>"
    expect(sut.mark(html)).to eq("<pre><code>#{session}tldr\n</code></pre>")
  end

  it 'puts the dude prompt before mkdir, cd and git in a shell fence' do
    html = "<pre><code>mkdir rug\ncd rug\ngit init\n</code></pre>"
    expect(sut.mark(html)).to eq(
      "<pre><code>#{dude}mkdir rug\n#{dude}cd rug\n#{dude}git init\n" \
      '</code></pre>'
    )
  end

  it 'leaves mkdir, cd and git alone in a fence that starts with output' do
    html = "<pre><code>you$ git init\ncd rug\n</code></pre>"
    expect(sut.mark(html)).to eq(html)
  end

  it 'leaves output and words that are not a command alone' do
    html = "<pre><code>dude: the bar\n  dude\nruby\ngems ok\n</code></pre>"
    expect(sut.mark(html)).to eq(html)
  end

  it 'leaves a command that is not in a plain code block alone' do
    html = '<pre><code class="language-ruby">dude ls</code></pre>'
    expect(sut.mark(html)).to eq(html)
  end

  it 'leaves a says block alone' do
    html = '<pre class="says"><code>dude ls</code></pre>'
    expect(sut.mark(html)).to eq(html)
  end

  it 'leaves the text outside code alone' do
    html = '<p>dude ls</p>'
    expect(sut.mark(html)).to eq(html)
  end

  it 'strips the prompt spans and keeps the command' do
    html = "<pre><code>#{dude}dude ls\n#{session}/rename web\n</code></pre>"
    expect(sut.strip(html)).to eq(
      "<pre><code>dude ls\n/rename web\n</code></pre>"
    )
  end
end
