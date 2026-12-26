require_relative '../spec_helper'
require_relative '../../book/version'

describe Book::Version, 'as the matrix page' do
  let(:matrix) { described_class.new('matrix') }
  let(:clear) { described_class.new('clear') }

  it 'has its own page, and the text and glossary of clear' do
    expect([matrix.file, matrix.text, matrix.glossary]).to eq(
      %w[matrix.html clear.md clear_glossary.md]
    )
  end

  it 'uses the icons and tabs of clear' do
    expect([matrix.icon(180), matrix.tab(32)]).to eq(
      %w[dude_clear_180.png head_clear_32.png]
    )
  end

  it 'has the plan of clear, and is the only matrix' do
    expect([matrix.plan, matrix.matrix?]).to eq(['index.yml', true])
    expect([clear.plan, clear.matrix?]).to eq(['index.yml', false])
  end
end
