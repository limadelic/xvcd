require_relative '../spec_helper'
require_relative '../../book/tapes'

describe Book::Tapes do
  let(:file) { File.expand_path('../../tapes.json', __dir__) }

  def marks(topics)
    html = described_class.new(file, topics).html
    JSON.parse(html[%r{id="tapes">(.*)</script>}, 1]).keys
  end

  it 'keeps the marks of the topics that the text has' do
    expect(marks(['New dude'])).to eq(%w[5 6 8 9 11 12 13 14 15 16])
  end

  it 'keeps no mark when the text has none of the topics' do
    expect(marks(['Global'])).to eq([])
  end

  it 'is a json script for the page' do
    expect(described_class.new(file, ['New dude']).html).to start_with(
      '<script type="application/json" id="tapes">{"5":'
    )
  end
end
