require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/name'
require_relative '../../book/plan'
require_relative '../../book/source'
require_relative '../../book/text'
require 'tmpdir'

describe Book::Source do
  let(:root) { BookDocs.write(Dir.mktmpdir('guide')) }
  let(:file) { File.join(root, 'text', 'clear.md') }
  let(:plan) { Book::Plan.new(File.join(root, 'index.yml')) }
  let(:text) { Book::Text.new(File.read(file), plan, Book::Name.new("# T\n")) }
  let(:sut) { described_class.new(plan, text, file) }
  let(:numbers) { { 'observer' => 8, 'mediator' => 12 } }
  let(:units) { sut.units(numbers) }

  it 'lists each part with its topics, also those with no text' do
    expect(units.map { |unit| [unit.kind, unit.id] }).to eq(
      [
        %w[part orders], %w[pattern observer], %w[pattern visitor],
        %w[part flow], %w[pattern mediator], %w[part end]
      ]
    )
  end

  it 'gives a part a page and a list, and a topic its opening and text' do
    expect(units.map { |unit| unit.pages.size }).to eq([2, 2, 0, 2, 1, 0])
  end

  it 'gives a part a second page that lists its topics' do
    expect(units[0].pages.last).to include(
      '<a href="#observer">', '<span class="number">8</span>'
    )
  end

  it 'gives a part one list page for each 18 rows of its topics' do
    BookDocs.add(root, 'Flow', Array.new(18) { |i| "Extra #{i}" })
    expect(units[3].pages.count { |page| page.include?('<ul>') }).to eq(2)
  end

  it 'starts every unit on a left page' do
    expect(units.map(&:left)).to all(be true)
  end

  it 'names each unit by the index, and the first topic by its chapter' do
    expect(units.map(&:name)).to eq(
      %w[Orders Observer Visitor Flow Mediator End]
    )
    expect(units.filter_map(&:chapter)).to eq(['Chapter 1: Look'])
  end

  it 'makes the id of a part from the words before the colon' do
    File.write(File.join(root, 'index.yml'), "- \"Part 1: Solo\"\n")
    File.write(file, '')
    expect(units.map(&:id)).to eq(['part_1'])
  end

  it 'makes [[Names]] links to their topics' do
    expect(units[1].pages[1]).to include('<a href="#mediator">Mediator</a>')
  end

  it 'finds no page too tall in a short text' do
    expect(sut.tall).to eq([])
  end
end
