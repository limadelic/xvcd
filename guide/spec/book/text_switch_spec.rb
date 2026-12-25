require_relative '../spec_helper'
require_relative '../../book/text_switch'
require_relative '../../book/version'

describe Book::TextSwitch do
  let(:faces) do
    Book::Version.all.map do |version|
      described_class::Face.new(version, "data:#{version.name}", %w[observer])
    end
  end
  let(:clear) { described_class.new(Book::Version.new('clear'), faces) }
  let(:poignant) { described_class.new(Book::Version.new('poignant'), faces) }
  let(:matrix) { described_class.new(Book::Version.new('matrix'), faces) }

  it 'shows the face of the text it is in and names the switch' do
    expect(poignant.html).to include(
      '<img src="data:poignant" alt="">',
      'aria-label="Text: poignant. Choose a text."'
    )
  end

  it 'has the three faces in order, each with its file' do
    expect(clear.html.scan(/data-text="(\w+)" data-file="([^"]+)"/)).to eq(
      [%w[clear index.html], %w[poignant poignant.html], %w[matrix matrix.html]]
    )
  end

  it 'gives each face the topics of its text' do
    expect(clear.html).to include('data-topics="observer"')
  end

  it 'marks only the face of the text it is in as current' do
    expect(poignant.html.scan('aria-current="true"').size).to eq(1)
    expect(poignant.html).to include(
      'data-text="poignant" data-file="poignant.html"',
      'data-topics="observer" aria-current="true"'
    )
  end

  it 'says the button opens the faces it controls' do
    expect(clear.html).to include(
      'aria-expanded="false" aria-controls="tale-faces"', 'id="tale-faces"'
    )
  end

  it 'sends the reader of clear to the text they saved, with no loop' do
    expect(clear.guard).to include(
      "getItem('book_text')", "location.replace('poignant.html'",
      "location.replace('matrix.html'"
    )
    expect(clear.guard).not_to include('setItem')
  end

  it 'has no guard in poignant or matrix' do
    expect([poignant.guard, matrix.guard]).to eq(['', ''])
  end

  it 'saves the pick, goes to its file, and never writes the theme' do
    expect(clear.html).to include(
      "setItem('book_text', text)", 'location.href = file'
    )
    expect(clear.html + clear.guard).not_to include('book_theme')
  end

  it 'marks the wrapper with the text it is in' do
    expect(matrix.html).to include('<div class="tale" data-text="matrix">')
  end

  it 'exposes the pick to the shell, so exit sends matrix to clear' do
    expect(matrix.html).to include('window.bookPick = ')
  end

  it 'gives the prompt the focus again when the faces close in matrix' do
    expect(clear.html).to include("getElementById('command')")
  end
end
