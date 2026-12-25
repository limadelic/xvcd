require_relative '../spec_helper'
require_relative '../../book/score'

describe Book::Score do
  it 'knows the block of a score, and not the bar with the sun' do
    expect(described_class.in?("```\n🧠 ██░ X\n```")).to be true
    expect(described_class.in?("```\n🧠 ██░ 🌞 █\n```")).to be false
  end

  it 'marks the html of a score only' do
    html = '<pre><code>🧠 ██░ X</code></pre><pre><code>ls</code></pre>'
    expect(described_class.mark(html)).to eq(
      '<pre class="score"><code>🧠 ██░ X</code></pre><pre><code>ls</code></pre>'
    )
  end
end
