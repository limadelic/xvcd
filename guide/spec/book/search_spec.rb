require_relative '../spec_helper'
require_relative '../../book/search'
require_relative '../../book/unit'
require 'open3'

describe Book::Search do
  let(:units) do
    [
      unit('part', 'orders', 'Orders', ['<h1>Orders</h1>']),
      unit('pattern', 'observer', 'Observer', [first, second]),
      unit('pattern', 'visitor', 'Visitor', []),
      unit('pattern', 'teller', 'Teller', [third]),
      unit('glossary', 'glossary', 'Glossary', ['<dt>route</dt>'])
    ]
  end
  let(:first) { "<h1>Observer</h1>\n<p>One object\ntells <em>many</em>.</p>" }
  let(:second) do
    "<pre class=\"score\">A --&gt; B\n────\nC</pre><p>Don’t ask.</p>"
  end
  let(:third) { '<h1>Teller</h1><p>Hi, observer.</p>' }
  let(:numbers) { { 'observer' => 8, 'observer_2' => 9, 'teller' => 10 } }
  let(:sut) { described_class.new(units, numbers) }

  def unit(kind, id, name, pages)
    Book::Unit.new(kind: kind, id: id, name: name, left: true, pages: pages)
  end

  def hits(word)
    file = File.expand_path('../../docs/theme/search.js', __dir__)
    call = "finder.hits(#{JSON.generate(sut.pages)}, #{JSON.generate(word)})"
    code = "#{File.read(file)}\nconsole.log(JSON.stringify(#{call}))"
    JSON.parse(Open3.capture2('node', '-', stdin_data: code).first)
  end

  def ids(word)
    hits(word).map { |hit| hit['id'] }
  end

  it 'has each page of each chapter with text, and nothing else' do
    expect(sut.pages.map { |page| page[:id] }).to eq(
      %w[observer observer_2 teller]
    )
  end

  it 'gives a page its chapter, name, number and lines of plain text' do
    expect(sut.pages.first).to eq(
      id: 'observer', chapter: 'observer', name: 'Observer', number: 8,
      lines: ['One object tells many.']
    )
  end

  it 'leaves the prompts out of the lines of a page' do
    prompt = '<span class="front dude">dude:~$ </span>'
    third_page = "<pre><code>#{prompt}dude ls\n</code></pre>"
    units[3] = unit('pattern', 'teller', 'Teller', [third_page])
    expect(sut.pages.last[:lines]).to eq(['dude ls'])
  end

  it 'splits a drawing in lines and drops a line with no letters' do
    expect(sut.pages[1][:lines]).to eq(['A --> B', 'C', 'Don’t ask.'])
  end

  it 'keeps the text of the pages from closing the script' do
    units << unit('pattern', 'tag', 'Tag', ['<p>&lt;/script&gt;</p>'])
    expect(sut.html.scan('</script>').size).to eq(1)
  end

  it 'finds titles first, then text' do
    expect(ids('OBSERVER')).to eq(%w[observer teller])
    expect(ids('tell')).to eq(%w[teller observer])
  end

  it 'marks the hit in its line' do
    expect(hits('many').first['line']).to eq(
      'before' => 'One object tells ', 'hit' => 'many', 'after' => '.'
    )
  end

  it 'starts a long line near the hit' do
    text = "#{'word ' * 20}needle here"
    units << unit('pattern', 'long', 'Long', ["<p>#{text}</p>"])
    before = hits('needle').first['line']['before']
    expect(before).to match(/\A… (word ){2,4}\z/)
  end

  it 'takes a straight quote for a curly one, and any spaces' do
    expect(ids("  don't   ask ")).to eq(%w[observer_2])
  end

  it 'finds nothing for a blank or an unknown word' do
    expect([ids(' '), ids('visitor')]).to eq([[], []])
  end
end
