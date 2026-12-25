require_relative '../spec_helper'
require_relative '../../book/plan'
require_relative '../../book/version'

describe Book::Version, 'as the matrix text' do
  let(:matrix) { described_class.new('matrix') }
  let(:clear) { described_class.new('clear') }

  it 'has its own text, page and face, and the glossary of clear' do
    expect([matrix.file, matrix.text, matrix.face, matrix.glossary]).to eq(
      %w[matrix.html matrix.md face_matrix.webp clear_glossary.md]
    )
  end

  it 'uses the icons and tabs of clear' do
    expect([matrix.icon(180), matrix.tab(32)]).to eq(
      %w[dude_clear_180.png head_clear_32.png]
    )
  end

  it 'has its own plan, and is fixed to the matrix theme' do
    expect([matrix.plan, matrix.fixed?]).to eq(['index_matrix.yml', true])
    expect([clear.plan, clear.fixed?]).to eq(['index.yml', false])
  end

  it 'has the tapes, and clear has none' do
    expect([matrix.taped?, clear.taped?]).to eq([true, false])
  end
end

describe Book::Plan, 'of the matrix text' do
  let(:sut) do
    described_class.new(File.expand_path('../../index_matrix.yml', __dir__))
  end

  it 'has only the intro and chapters 1 to 4' do
    expect(sut.parts.keys).to eq(['Intro', 'Part 1: Solo Dude'])
    expect(sut.chapters.keys).to eq(
      [
        'Chapter 1: Bootstrap',
        'Chapter 2: Bar',
        'Chapter 3: Rules',
        'Chapter 4: Abide'
      ]
    )
  end

  it 'has the same topic slugs as clear for its topics' do
    full = described_class.new(File.expand_path('../../index.yml', __dir__))
    expect(sut.topics - full.topics).to eq([])
  end
end
