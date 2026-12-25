require_relative '../spec_helper'
require_relative '../helpers/webp_bytes'
require_relative '../../book/webp'

describe Book::Webp do
  def lossless(width, height)
    bits = ((height - 1) << 14) | (width - 1)
    WebpBytes.riff('VP8L', "\x2f".b + [bits].pack('V'))
  end

  def extended(width, height)
    side = ->(value) { [value - 1].pack("V")[0, 3] }
    body = "\x00\x00\x00\x00".b + side.(width) + side.(height)
    WebpBytes.riff('VP8X', body)
  end

  it 'reads the size of a lossy picture' do
    expect(described_class.size(WebpBytes.lossy(1536, 1024))).to eq(
      [1536, 1024]
    )
  end

  it 'reads the size of a lossless picture' do
    expect(described_class.size(lossless(1536, 1024))).to eq([1536, 1024])
  end

  it 'reads the size of an extended picture' do
    expect(described_class.size(extended(1536, 1024))).to eq([1536, 1024])
  end
end
