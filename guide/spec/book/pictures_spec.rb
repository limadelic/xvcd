require_relative '../spec_helper'
require_relative '../helpers/webp_bytes'
require_relative '../../book/pictures'

describe Book::Pictures do
  let(:root) { Dir.mktmpdir('guide') }
  let(:output) { Dir.mktmpdir('site') }
  let(:text) { File.join(root, 'text', 'poignant.md') }
  let(:sut) { described_class.new(root) }

  before do
    FileUtils.mkdir_p([File.join(root, 'pictures'), File.join(root, 'text')])
    File.binwrite(File.join(root, 'pictures', 'robe.webp'), 'webp')
  end

  def write_text(body)
    File.write(text, body)
  end

  it 'copies a picture that a text names' do
    write_text("Intro\n\n![A robe.](pictures/robe.webp \"Robe.\")\n")
    sut.copy(output, [text])
    copied = File.join(output, 'pictures', 'robe.webp')
    expect(File.read(copied)).to eq('webp')
  end

  it 'copies nothing that no text names' do
    write_text("Intro\n\nNo picture here.\n")
    sut.copy(output, [text])
    expect(Dir.exist?(File.join(output, 'pictures'))).to be(false)
  end

  it 'stops at a named picture with no file, with its file and line' do
    write_text("Intro\n\n![A.](pictures/gone.webp)\n")
    expect { sut.copy(output, [text]) }.to raise_error(
      'no picture pictures/gone.webp in text/poignant.md:3'
    )
  end

  it 'reads the size of a picture from its file' do
    bytes = WebpBytes.lossy(1536, 1024)
    File.binwrite(File.join(root, 'pictures', 'robe.webp'), bytes)
    expect(sut.size('pictures/robe.webp')).to eq([1536, 1024])
  end
end
