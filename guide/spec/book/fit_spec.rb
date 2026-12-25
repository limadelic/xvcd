require_relative '../spec_helper'
require_relative '../../book/fit'

describe Book::Fit do
  let(:block) { ('x' * 61).then { |line| ([line] * 5).join(' ') } }

  def pages(*blocks)
    described_class.new(blocks.join("\n\n")).pages
  end

  it 'keeps a short text on one page' do
    expect(pages('One.', 'Two.')).to eq(["One.\n\nTwo."])
  end

  it 'shares a long text evenly between the pages' do
    sizes = pages(*[block] * 4).map { |page| page.split("\n\n").size }
    expect(sizes).to eq([2, 2])
  end

  it 'loses no words' do
    body = ([block] * 9).join("\n\n")
    expect(described_class.new(body).pages.join(' ').split).to eq(body.split)
  end

  it 'keeps a heading, and a line that ends with a colon, with the next' do
    ['## Why', 'Type this:'].each do |lead|
      last = pages(block, block, lead, "#{block} #{block}").last
      expect(last).to start_with(lead)
    end
  end

  it 'does not cut a code block at an empty line' do
    code = "```\na\n\nb\n```"
    expect(pages(block, block, block, code).last).to end_with(code)
  end

  it 'names a block that is taller than a page' do
    sut = described_class.new("Short.\n\n#{'y' * 1500}")
    expect(sut.tall).to eq(['y' * 50])
  end
end
