require_relative '../spec_helper'
require_relative '../../book/version'

describe Book::Version do
  let(:clear) { described_class.new('clear') }

  it 'has two versions, in the order of the faces' do
    expect(described_class.all.map(&:name)).to eq(%w[clear matrix])
  end

  it 'has the clear one as the default, at index.html' do
    expect(described_class.all.map(&:default?)).to eq([true, false])
    expect(described_class.all.map(&:file)).to eq(%w[index.html matrix.html])
  end

  it 'names its files' do
    expect([clear.text, clear.glossary, clear.face]).to eq(
      %w[clear.md clear_glossary.md face_clear.webp]
    )
    expect([clear.icon(180), clear.manifest]).to eq(
      %w[dude_clear_180.png clear.webmanifest]
    )
  end
end
