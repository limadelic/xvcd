require_relative '../spec_helper'
require_relative '../../book/draft'

describe Book::Draft do
  it 'marks a topic as a draft' do
    expect(described_class.of('Yolo')).to eq(
      '<p class="draft"><span>draft</span></p>'
    )
  end

  it 'says why for a topic with a note' do
    expect(described_class.of('Hooks')).to include('in the next release')
  end
end
