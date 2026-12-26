require_relative '../block'

class BlockSpec
  RSpec.describe Badges::Block do
    let(:start) { '<!-- badges-start -->' }
    let(:stop) { '<!-- badges-end -->' }
    let(:block) { described_class.new([double(line: 'BADGE')]) }
    let(:text) { "#{start}\n\nBADGE\n\n#{stop}" }

    it 'writes the block alone on an empty body' do
      expect(block.put('')).to eq(text)
    end

    it 'keeps a body with Windows line ends byte for byte' do
      expect(block.put("a\r\nb")).to eq("#{text}\n\na\r\nb")
    end

    it 'replaces an old block and keeps the rest' do
      body = "top\r\n#{start}\nold\n#{stop}\r\nend"
      expect(block.put(body)).to eq("top\r\n#{text}\r\nend")
    end

    it 'does not read backslash codes in a badge as a pattern' do
      badge = double(line: 'x\\1 \\\\0 y')
      put = described_class.new([badge]).put("#{start}#{stop}")
      expect(put).to include('x\\1 \\\\0 y')
    end
  end
end
