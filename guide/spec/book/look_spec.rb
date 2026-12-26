require_relative '../spec_helper'
require_relative '../../book/look'
require_relative '../../book/plan'

describe Book::Look do
  let(:plan) { Book::Plan.new(File.expand_path('../../index.yml', __dir__)) }

  it 'ends the intro and every chapter but the last' do
    expect(described_class.ends(plan)).to eq(
      ['The guide', 'New dude', 'Models', 'Eli']
    )
  end

  it 'holds the next line as a prompt in a look block' do
    expect(described_class::NEXT).to eq(
      '<pre class="look"><code><span class="front dude">dude:~$</span> ' \
      "next\n</code></pre>"
    )
  end

  it 'holds a bare prompt in a look block' do
    expect(described_class::BARE).to eq(
      '<pre class="look"><code><span class="front dude">dude:~$</span> ' \
      "\n</code></pre>"
    )
  end

  it 'gives the last topic of the last chapter the bare prompt' do
    expect(described_class.tail(plan, 'Hooks')).to eq(described_class::BARE)
  end

  it 'gives the ends of the other chapters the next line' do
    expect(described_class.tail(plan, 'Eli')).to eq(described_class::NEXT)
  end

  it 'gives the other topics no look block' do
    expect(described_class.tail(plan, 'Minion')).to eq('')
  end

  it 'hides a part with no topics in the matrix theme only' do
    css = File.read(File.expand_path('../../docs/theme/matrix.css', __dir__))
    expect(css).to include(
      ':root[data-theme="matrix"] .contents li.part.dim { display: none; }'
    )
  end

  it 'hides the look block outside the matrix theme' do
    css = File.read(File.expand_path('../../docs/theme/front.css', __dir__))
    expect(css).to include(
      "pre.look { display: none; }",
      ':root[data-theme="matrix"] pre.look { display: block; }'
    )
  end
end
