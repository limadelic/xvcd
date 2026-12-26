require_relative '../spec_helper'
require_relative '../../book/name'
require_relative '../../book/shell'

describe Book::Shell do
  let(:name) do
    Book::Name.new(
      "# The Dude’s Guide\n\nto Extreme Vibe Coding\n\nby: the human\n"
    )
  end
  let(:sut) do
    described_class.new(
      name, '2026-12-22', 'BIG', dude: 'DUDE', avatar: 'FACE'
    )
  end
  let(:html) { sut.html }

  it 'says the name of the book and its author' do
    expect(html).to include(
      '<pre class="banner" aria-hidden="true">BIG</pre>',
      '<p class="name">The Dude’s Guide to Extreme Vibe Coding</p>',
      '<p>to Extreme Vibe Coding</p>',
      '<p>by: the human</p>', '<dd data-fact="edition">2026-12-22</dd>'
    )
  end

  it 'shows the dude and the author picture' do
    expect(html).to include(
      '<img src="DUDE" alt="The Dude in the shell">',
      '<img src="FACE" alt="the human">'
    )
  end

  it 'shows no picture when there is none' do
    expect(described_class.new(name, '', '').html).not_to include('<img')
  end

  it 'counts the chapters and the terms' do
    expect(html).to include('data-fact="chapters"', 'data-fact="terms"')
  end

  it 'has a prompt to type a command' do
    expect(html).to include('<form id="prompt"', '<input id="command"')
  end

  it 'has the tapes only when it is given them' do
    tapes = double(html: '<script id="tapes"></script>')
    expect(described_class.new(name, '', '', tapes: tapes).html).to include(
      '<script id="tapes"></script>'
    )
    expect(html).not_to include('id="tapes"')
  end

  it 'has a key for each command that a phone needs' do
    keys = html.scan(/data-run="(\w+)"/).flatten
    expect(keys).to eq(%w[home split ls prev next grep])
  end

  it 'has no exit key, since the typed exit goes to the light look' do
    expect(html).not_to include('data-run="classic"', '>exit</button>')
  end
end
