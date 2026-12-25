require_relative '../spec_helper'
require_relative '../../book/text_switch'
require_relative '../../book/version'

describe Book::TextSwitch do
  let(:clear) { described_class.new(Book::Version.new('clear'), 'data:face') }
  let(:poignant) { described_class.new(Book::Version.new('poignant'), 'data:') }

  it 'sends the reader of the clear page to the text they read last' do
    expect(clear.guard).to include("location.replace('poignant.html'")
    expect(poignant.guard).to eq('')
  end

  it 'shows its face and names the two texts' do
    expect(clear.html).to include(
      '<img src="data:face" alt="">',
      'aria-label="This is the clear text. Switch to the poignant one."'
    )
  end

  it 'goes to the other page with a relative link and saves the pick' do
    expect(clear.html).to include("location.href = 'poignant.html'")
    expect(poignant.html).to include(
      "location.href = 'index.html'", "setItem('book_text', 'clear')"
    )
  end
end
