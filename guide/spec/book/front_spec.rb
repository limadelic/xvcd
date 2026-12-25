require_relative '../spec_helper'
require_relative '../../book/front'

describe Book::Front do
  let(:sut) { described_class }

  it 'wraps each front at the start of a line in a code block' do
    html = "<pre><code>dude:~$ ls\nyou$ ruby -v\n&gt; hi\n</code></pre>"
    expect(sut.mark(html)).to eq(
      '<pre><code><span class="front dude">dude:~$</span> ls' + "\n" +
      '<span class="front you">you$</span> ruby -v' + "\n" +
      '<span class="front session">&gt;</span> hi' + "\n</code></pre>"
    )
  end

  it 'leaves a front that is not at the start of a line' do
    html = "<pre><code>out &gt; file you$ dude:~$\n</code></pre>"
    expect(sut.mark(html)).to eq(html)
  end

  it 'wraps the front of an inline code span' do
    html = '<li><code>dude:~$</code> is this prompt</li>'
    expect(sut.mark(html)).to eq(
      '<li><code><span class="front dude">dude:~$</span></code> ' \
      'is this prompt</li>'
    )
  end

  it 'leaves the text outside code alone' do
    html = '<p>you$ and &gt; here</p>'
    expect(sut.mark(html)).to eq(html)
  end
end
