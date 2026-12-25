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

  it 'is one button with the face of the text it is in' do
    expect(poignant.html.scan('<button').size).to eq(1)
    expect(poignant.html).to include('<img src="data:poignant" alt="">')
  end

  it 'names the text it is in and the next one, in the old form' do
    expect(poignant.html).to include(
      'aria-label="This is the poignant text. Switch to the matrix one."'
    )
  end

  it 'goes to the next text, and from matrix back to clear' do
    expect(clear.html).to include(
      'data-text="poignant" data-file="poignant.html"'
    )
    expect(poignant.html).to include(
      'data-text="matrix" data-file="matrix.html"'
    )
    expect(matrix.html).to include('data-text="clear" data-file="index.html"')
  end

  it 'gives the button the topics of the next text' do
    expect(clear.html).to include('data-topics="observer"')
  end

  it 'keeps the small name of the open text for hover and focus' do
    expect(clear.html).to include('data-tip="clear"')
    expect(matrix.html).to include('data-tip="matrix"')
  end

  it 'has no menu, no list and no frame' do
    expect(clear.html).not_to include(
      'faces', 'aria-expanded', 'aria-controls', 'aria-current',
      'class="tale"', 'data-topics="observer clear'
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

  it 'goes on Enter and Space, saves the pick, and never writes the theme' do
    expect(clear.html).to include(
      "[' ', 'Enter']", "setItem('book_text', text)", 'location.href = file'
    )
    expect(clear.html + clear.guard).not_to include('book_theme')
  end

  it 'exposes the pick to the shell, so exit sends matrix to clear' do
    expect(matrix.html).to include('window.bookPick = ')
  end
end
