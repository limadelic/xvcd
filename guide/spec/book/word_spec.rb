require_relative '../spec_helper'
require_relative '../../book/pages'
require_relative '../../book/theme'

describe Book::Word do
  let(:text) { File.read(File.expand_path('../../text/clear.md', __dir__)) }
  let(:theme) { File.expand_path('../../docs/theme', __dir__) }
  let(:html) { Book::Pages.html(text, front: true) }
  let(:css) { Book::Theme.new(theme).css }
  let(:plain) { ->(out) { out.gsub(/<[^>]+>/, '') } }
  let(:span) { %r{<span class="word">(.*?)</span>} }

  it 'wraps a hyphen word inside an inline code' do
    html = '<p><code>ls -la a-b</code></p>'
    expect(Book::Word.mark(html)).to eq(
      '<p><code>ls <span class="word">-la</span> ' \
      '<span class="word">a-b</span></code></p>'
    )
  end

  it 'wraps a slash word inside an inline code' do
    html = '<p><code>cat ~/.claude/dude/roster.json</code></p>'
    expect(Book::Word.mark(html)).to eq(
      '<p><code>cat <span class="word">~/.claude/dude/roster.json</span>' \
      '</code></p>'
    )
  end

  it 'wraps a hyphen word inside a pre code' do
    html = "<pre><code>git log --oneline\n</code></pre>"
    expect(Book::Word.mark(html)).to eq(
      "<pre><code>git log <span class=\"word\">--oneline</span>\n" \
      '</code></pre>'
    )
  end

  it 'keeps tags and entities whole' do
    html = '<code><span class="front dude">dude:~$</span> a-b&amp;c</code>'
    expect(Book::Word.mark(html)).to eq(
      '<code><span class="front dude">dude:~$</span> ' \
      '<span class="word">a-b&amp;c</span></code>'
    )
  end

  it 'keeps the text the same' do
    code = '<pre><code>git log --oneline a-b</code></pre>'
    expect(plain.call(Book::Word.mark(code))).to eq(plain.call(code))
  end

  it 'leaves the score alone' do
    score = '<pre class="score"><code>🧠 ▓░ a-b</code></pre>'
    expect(Book::Word.mark(score)).to eq(score)
  end

  it 'leaves text outside code alone' do
    expect(Book::Word.mark('<p>a-b</p>')).to eq('<p>a-b</p>')
  end

  it 'holds only hyphen or slash words in the spans of the built book' do
    spans = html.scan(span).flatten
    expect(spans).not_to be_empty
    expect(spans.grep_v(%r{[-/]})).to be_empty
  end

  it 'leaves no hyphen or slash word bare in the built book' do
    codes = html.gsub(%r{<pre class="score">.*?</pre>}m, '')
    codes = codes.scan(%r{<code[^>]*>.*?</code>}m).join
    bare = plain.call(codes.gsub(%r{<span class="word">.*?</span>}, ''))
    expect(bare.split.grep(%r{[-/]})).to be_empty
  end

  it 'keeps the built text the same with the word spans taken out' do
    wrapped = html
    allow(Book::Word).to receive(:mark) { |out| out }
    bare = Book::Pages.html(text, front: true)
    expect(plain.call(wrapped)).to eq(plain.call(bare))
  end

  it 'has the nowrap rule for words in the sheet both looks load' do
    expect(css).to include('.word { white-space: nowrap; }')
  end

  it 'lets a wide matrix pre scroll inside itself' do
    rule = css[/#shell article pre \{[^}]*\}/]
    expect(rule).to include('overflow-x: auto;')
  end
end
