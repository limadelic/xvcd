require_relative '../spec_helper'
require_relative '../../book/topic'

describe Book::Topic do
  let(:bodies) { { 'Sun and moon' => 'Look up.', 'Chapter 1' => 'Hey.' } }
  let(:text) { double.tap { |t| allow(t).to receive(:of) { |n| bodies[n] } } }
  let(:draft) { '<p class="draft"><span>draft</span></p>' }

  def topic(chapter = nil)
    described_class.new('Sun and moon', text, chapter)
  end

  it 'has an id from its name' do
    expect(topic.id).to eq('sun_and_moon')
  end

  it 'starts with its name and the draft mark' do
    expect(topic.pages).to eq(["# Sun and moon\n\n#{draft}\n\nLook up."])
  end

  it 'puts the opening of the chapter on the pages before it' do
    expect(topic('Chapter 1').pages.first).to eq(
      %(<p class="chapter opening">Chapter 1</p>\n\nHey.)
    )
  end

  it 'shows the chapter over its name when there is no opening' do
    bodies['Chapter 1'] = ''
    expect(topic('Chapter 1').pages.first).to start_with(
      %(<p class="chapter">Chapter 1</p>\n\n# Sun and moon)
    )
  end

  it 'has no pages when it is not written' do
    bodies['Sun and moon'] = ''
    expect(topic('Chapter 1').pages).to eq([])
  end

  it 'makes a line break of a backslash at the end of a line' do
    bodies['Sun and moon'] = "One\\\ntwo"
    expect(topic.pages.first).to end_with("One\\\\\ntwo")
  end
end
