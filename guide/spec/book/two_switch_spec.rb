require_relative '../spec_helper'
require_relative '../../book/text_switch'
require_relative '../../book/version'

describe 'the switch of the two texts' do
  let(:faces) do
    Book::Version.all.map do |version|
      Book::TextSwitch::Face.new(
        version, "data:#{version.name}", %w[observer], %w[observer flow]
      )
    end
  end
  let(:clear) { Book::TextSwitch.new(Book::Version.new('clear'), faces) }
  let(:matrix) { Book::TextSwitch.new(Book::Version.new('matrix'), faces) }

  it 'has clear and matrix only' do
    expect(Book::Version.all.map(&:name)).to eq(%w[clear matrix])
  end

  it 'goes from clear to matrix, and from matrix back to clear' do
    expect(clear.html).to include('data-text="matrix" data-file="matrix.html"')
    expect(matrix.html).to include('data-text="clear" data-file="index.html"')
  end

  it 'keeps the places of the next text and of its own' do
    expect(clear.html).to include('data-topics="observer"')
    expect(clear.html).to include('data-here="observer flow"')
  end
end
