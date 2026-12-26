require_relative '../spec_helper'
require_relative '../../book/contents'
require_relative '../../book/unit'

describe Book::Contents do
  let(:numbers) do
    {
      'orders' => 6, 'observer' => 8, 'flow' => 10, 'mediator' => 12
    }
  end
  let(:units) do
    [
      unit('title', 'title', nil),
      unit('part', 'orders', 'Orders'), unit('pattern', 'observer', 'Observer'),
      unit('part', 'flow', 'Flow'), unit('pattern', 'mediator', 'Mediator')
    ]
  end
  let(:sut) { described_class.new(units, numbers) }
  let(:page) { sut.unit }
  let(:html) { page.pages.first }

  def unit(kind, id, name)
    Book::Unit.new(kind: kind, id: id, name: name, left: true, pages: ['x'])
  end

  it 'is the contents page, on no fixed side' do
    expect(page.id).to eq('contents')
    expect(page.left).to be false
  end

  it 'lists each part and pattern in book order' do
    expect(html.scan(/href="#(\w+)"/).flatten).to eq(
      %w[orders observer flow mediator]
    )
  end

  it 'gives each line its page number' do
    expect(html).to include(
      '<li class="pattern"><a href="#observer">' \
      '<span class="name">Observer</span>' \
      '<span class="number">8</span></a></li>'
    )
  end

  it 'gives two rows to a topic that starts a chapter' do
    units = Array.new(20) { |i| unit('pattern', "p#{i}", "Topic #{i}") }
    units.first.chapter = 'Chapter 1: Start'
    pages = described_class.new(units, numbers).unit.pages
    expect(pages.map { |page| page.scan('<li ').size }).to eq([19, 1])
  end

  def empty_part
    Book::Unit.new(
      kind: 'part', id: 'two', name: 'Part 2', left: true, pages: []
    )
  end

  it 'lists a part with no topics as a dim row, hidden by the matrix css' do
    html = described_class.new([empty_part], numbers).unit.pages.first
    expect(html).to include('<li class="part dim" data-id="two">')
  end

  it 'leaves a part with no topics out when empty parts are off' do
    units = [empty_part, unit('part', 'orders', 'Orders')]
    html = described_class.new(units, numbers, empty_parts: false)
      .unit.pages.first
    expect(html).not_to include('data-id="two"', 'Part 2')
    expect(html).to include('href="#orders"')
  end

  it 'keeps a pattern with no topics when empty parts are off' do
    empty = Book::Unit.new(
      kind: 'pattern', id: 'visitor', name: 'Visitor', left: true, pages: []
    )
    html = described_class.new([empty], numbers, empty_parts: false)
      .unit.pages.first
    expect(html).to include('<li class="pattern dim" data-id="visitor">')
  end

  it 'does not list the title' do
    expect(html).not_to include('href="#title"')
  end

  it 'lists no glossary and no index' do
    back = [
      unit('glossary', 'glossary', 'Glossary'), unit('index', 'index', 'Index')
    ]
    html = described_class.new(units + back, numbers).unit.pages.first
    expect(html).not_to match(/Glossary|Index/)
  end

  context 'with more lines than one page holds' do
    let(:units) do
      Array.new(25) { |i| unit('pattern', "p#{i}", "Pattern #{i}") }
    end
    let(:pages) { sut.unit.pages }

    it 'gives 20 lines to a page, each page with its own list' do
      expect(pages.map { |page| page.scan('<li ').size }).to eq([20, 5])
      expect(pages.map { |page| page.scan('<ul>').size }).to eq([1, 1])
    end

    it 'puts the heading on the first page only' do
      expect(pages.map { |page| page.include?('<h1>Contents</h1>') }).to eq(
        [true, false]
      )
    end
  end
end
