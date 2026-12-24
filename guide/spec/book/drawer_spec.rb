require_relative '../spec_helper'
require_relative '../../book/drawer'
require_relative '../../book/line'
require_relative '../../book/unit'

describe Book::Drawer do
  let(:units) do
    [
      unit('title', 'title', nil),
      unit('part', 'orders', 'Orders'), unit('pattern', 'observer', 'Observer'),
      unit('part', 'flow', 'Flow'), unit('pattern', 'mediator', 'Mediator'),
      unit('glossary', 'glossary', 'Glossary'),
      unit('index', 'index', 'Index')
    ]
  end
  let(:numbers) do
    {
      'orders' => 6, 'observer' => 8, 'flow' => 10, 'mediator' => 12,
      'glossary' => 15, 'index' => 16
    }
  end
  let(:html) { described_class.new(units, numbers).html }

  def unit(kind, id, name)
    Book::Unit.new(kind: kind, id: id, name: name, left: true, pages: ['x'])
  end

  def at(text)
    html.index(text)
  end

  def line(id)
    Book::Line.of(units.find { |u| u.id == id }, numbers).to_s
  end

  it 'is a hidden aside with a scrim, a labelled button and the panel' do
    expect(html).to include(
      '<aside id="drawer" hidden>', '<div class="scrim"></div>',
      'aria-expanded="false"', 'aria-controls="drawer_panel"',
      'aria-label="Contents"',
      '<nav id="drawer_panel" tabindex="-1" data-end="glossary">'
    )
  end

  it 'starts the list with a line to the cover' do
    expect(html).to include(
      '<div class="list"><a class="front" href="#cover">Cover</a><section'
    )
  end

  it 'has two icons: the menu and the search' do
    expect(html.scan(%(<svg)).size).to eq(2)
  end

  it 'draws the icon at 22px in currentColor, thin line' do
    expect(html).to include(
      '<svg width="22" height="22"', 'stroke="currentColor"'
    )
  end

  it 'draws the button as a line icon' do
    button = html[%r{<button.*?</button>}m]
    expect(button).to include('<svg width="22"', 'M4 7h16')
    expect(button).not_to include('<span>')
  end

  it 'has a heading link to each part, with no contents heading' do
    expect(html).to include(
      '<h2><a href="#orders">Orders</a></h2>',
      '<h2><a href="#flow">Flow</a></h2>'
    )
    expect(html).not_to include('Contents</h2>')
  end

  it 'lists the patterns under the heading of their part' do
    expect(at('<h2><a href="#orders">')).to be < at(line('observer'))
    expect(at(line('observer'))).to be < at('<h2><a href="#flow">')
    expect(at('<h2><a href="#flow">')).to be < at(line('mediator'))
  end

  it 'does not list a part as an entry' do
    expect(html).not_to include('<li class="part"')
  end

  it 'lists no glossary and no index' do
    expect(html).not_to include(line('glossary'), line('index'))
    expect(html.scan('<section class="group">').size).to eq(2)
  end

  it 'shows a part with no pages as a plain heading' do
    part = unit('part', 'end', 'End').tap { |u| u.pages = [] }
    html = described_class.new([part, units.last(2).first], {}).html
    expect(html).to include('<section class="group"><h2>End</h2></section>')
  end

  it 'has a named search button and a named field' do
    expect(html).to include(
      'aria-label="Search" aria-keyshortcuts="/"', '<form role="search">',
      'aria-label="Search the book"', '<div class="list hits" hidden>'
    )
  end

  it 'has no index terms' do
    expect(html).not_to include('<h2>Index</h2>', '<dt')
  end
end
