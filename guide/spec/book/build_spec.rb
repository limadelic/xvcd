require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/build'
require_relative '../../book/version'
require 'tmpdir'

describe Book::Build do
  let(:root) { BookDocs.write(Dir.mktmpdir('guide')) }
  let(:docs) { File.join(root, 'docs') }
  let(:output) { File.join(Dir.mktmpdir('site'), 'site', 'index.html') }
  let(:edition) { '2026-12-22' }
  let(:html) { File.read(output) }
  let(:matrix_css) do
    File.read(File.expand_path('../../docs/theme/matrix.css', __dir__))
  end
  let(:sections) do
    html.scan(%r{<section class="([^"]+)" id="([^"]+)"[^>]*>(.*?)</section>}m)
  end
  let(:ids) { sections.map { |_, id| id } }
  let(:classes) { sections.to_h { |klass, id, _| [id, klass] } }
  let(:numbers) { sections.to_h { |_, id, body| [id, number_of(body)] } }
  let(:book_order) do
    %w[
      cover title contents contents_blank orders orders_2
      observer observer_2 flow flow_2 mediator glossary index back
    ]
  end
  let(:expected_numbers) do
    {
      'title' => 1, 'contents' => 2,
      'orders' => 4, 'orders_2' => 5, 'observer' => 6, 'observer_2' => 7,
      'flow' => 8, 'flow_2' => 9, 'mediator' => 10,
      'glossary' => 11, 'index' => 12
    }
  end

  before { build }

  def build
    described_class.new(
      root: root, version: Book::Version.new('clear'), output: output,
      edition: edition
    ).call
  end

  def number_of(body)
    body[%r{<footer>(\d+)</footer>}, 1]&.to_i
  end

  it 'writes the page to the output path' do
    expect(File.exist?(output)).to be true
  end

  it 'lists the pages in book order' do
    expect(ids).to eq(book_order)
  end

  it 'numbers the pages from the title page' do
    expect(numbers.compact).to eq(expected_numbers)
  end

  it 'starts each part and pattern on a left page' do
    expect(classes.values_at('orders', 'observer', 'flow', 'mediator')).to(
      all(include('left'))
    )
  end

  it 'adds a blank right page where the contents leave a part on the right' do
    expect(classes.values_at('contents_blank')).to eq(['page right blank'])
  end

  it 'puts the edition on the title page' do
    expect(html).to include('Edition 2026-12-22')
  end

  it 'inlines the cover css with the picture as a data uri' do
    expect(html).to include(
      '.cover { color: red; background: url(data:image/webp;base64,' \
      "#{['webp bytes'].pack('m0')}) }"
    )
    expect(html).not_to include('cover.webp')
  end

  context 'when title.md has another title' do
    before do
      BookDocs.write_file(
        File.join(docs, 'title.md'), "# Tom & <Jerry>\n\nfor Tests\n"
      )
      build
    end

    it 'shows the escaped title on the html title, cover and title page' do
      name = 'Tom &amp; &lt;Jerry&gt;'
      expect(html).to include(
        "<title>#{name} for Tests</title>", "<h1>#{name}</h1>",
        "<h1>#{name} for Tests</h1>"
      )
    end
  end

  it 'turns [[Links]] into links to their patterns' do
    expect(html).to include('<a href="#mediator">Mediator</a>')
    expect(html).not_to include('[[Mediator]]')
  end

  it 'lists each pattern on the contents page with its number' do
    expect(html).to include(
      '<a href="#mediator"><span class="name">Mediator</span>' \
      '<span class="number">10</span></a>'
    )
  end

  it 'lists a chapter with no text dim, with no page' do
    expect(html).to include('<li class="pattern dim" data-id="visitor">')
    expect(ids).not_to include('visitor')
  end

  it 'inlines the book css and js in the template' do
    expect(html).to include('p { color: red }', 'var book = 1;')
  end

  it 'puts the drawer css and js after the book css and js' do
    expect(html).to include(
      '#drawer[hidden] { display: none }', 'var drawer = 1;'
    )
    expect(html.index('p { color: red }')).to be < html.index('#drawer[hidden]')
    expect(html.index('var book = 1;')).to be < html.index('var drawer = 1;')
  end

  it 'puts every pattern line of the contents page in the drawer' do
    drawer = html[%r{<aside.*</aside>}m]
    contents = html[%r{<section class="[^"]*" id="contents">.*?</section>}m]
    expect(drawer).to include(*contents.scan(/<li class="pattern.*?<\/li>/))
  end

  it 'puts the theme switch between the book and the drawer' do
    nav = html.index('<nav class="themes"')
    expect(html.index('</main>')).to be < nav
    expect(nav).to be < html.index('<aside id="drawer"')
  end

  it 'inlines the matrix css after the drawer css, and the theme js' do
    expect(html).to include('p { color: green }', 'var theme = 1;')
    matrix = html.index('p { color: green }')
    expect(html.index('#drawer[hidden]')).to be < matrix
  end

  it 'reads the saved theme before the first paint' do
    file = File.expand_path('../../docs/theme/template.html.erb', __dir__)
    template = File.read(file)
    read = template.index("getItem('book_theme')")
    expect(read).to be < template.index('<style>')
  end

  it 'has the tab icons of its text' do
    file = File.expand_path('../../docs/theme/template.html.erb', __dir__)
    FileUtils.cp(file, File.join(docs, 'theme', 'template.html.erb'))
    build
    expect(html).to include(
      'sizes="32x32" href="head_clear_32.png"',
      'sizes="48x48" href="head_clear_48.png"'
    )
  end

  it 'keeps matrix on the screen, so print stays classic' do
    expect(matrix_css).to start_with(
      "#shell {\n  display: none;\n}\n\n@media screen {"
    )
  end

  it 'puts the matrix pictures in the shell and not on the cover' do
    BookDocs.write_file(File.join(docs, 'theme', 'cover_matrix.webp'), 'dude')
    BookDocs.write_file(File.join(docs, 'theme', 'author_matrix.webp'), 'face')
    build
    page = File.read(output)
    pictures = %w[dude face].map { |bytes| [bytes].pack('m0') }
    expect(page[%r{<section id="shell".*?</section>}m]).to include(*pictures)
    expect(page[%r{<main.*</main>}m]).not_to include(*pictures)
  end

  it 'puts the moving dude in the switch one time' do
    BookDocs.write_file(File.join(docs, 'theme', 'switch.webp'), 'moves')
    BookDocs.write_file(
      File.join(docs, 'theme', 'book.css'), 'a { background: url(switch.webp) }'
    )
    build
    expect(File.read(output).scan(['moves'].pack('m0')).size).to eq(1)
  end

  it 'puts the shell between the book and the theme switch' do
    shell = html.index('<section id="shell"')
    expect(html.index('</main>')).to be < shell
    expect(shell).to be < html.index('<nav class="themes"')
  end

  it 'inlines the shell js before the theme js' do
    expect(html.index('var shell = 1;')).to be < html.index('var theme = 1;')
  end

  it 'makes one full picture the cover when its file is there' do
    BookDocs.write_file(File.join(docs, 'theme', 'cover_face.webp'), 'face')
    build
    expect(File.read(output)).to include(
      ".face { background: url(data:image/webp;base64,#{['face'].pack('m0')}) }"
    )
  end

  it 'leaves the full picture rules out when its file is absent' do
    expect(html).not_to include('.face {')
  end

  it 'inlines the author picture on the cover when its file is there' do
    BookDocs.write_file(File.join(docs, 'theme', 'author_classic.webp'), 'webp')
    build
    expect(File.read(output)).to include(
      '<img src="data:image/webp;base64,', 'alt="the human"'
    )
  end

  it 'gives no id two times and no link to a missing id' do
    ids = html.scan(/ id="([^"]+)"/).flatten
    expect(ids).to eq(ids.uniq)
    expect(html.scan(/href="#([^"]+)"/).flatten - ids).to eq([])
  end

  context 'when the contents have more than one page' do
    before do
      BookDocs.add(root, 'Flow', Array.new(20) { |i| "Extra#{i}" })
      build
    end

    it 'has a second contents page' do
      expect(ids).to include('contents_2')
    end

    it 'gives each contents line the page number of its page' do
      contents = html.scan(/<section class="[^"]*" id="contents.*?<\/section>/m)
      number = %r{<span class="number">(\d+)<}
      line = %r{href="#([^"]+)"><span class="name">[^<]+</span>#{number}}
      lines = contents.join.scan(line)
      expect(lines.size).to be > 20
      expect(lines).to all(satisfy { |id, number| numbers[id] == number.to_i })
    end

    it 'starts each part and pattern on a left page' do
      firsts = classes.select do |id, klass|
        %w[part pattern].include?(klass.split.last) && !id.match?(/_\d+\z/)
      end
      expect(firsts.size).to be > 20
      expect(firsts.values).to all(include('left'))
    end
  end

  context 'when the glossary has more than one page' do
    let(:term_pages) do
      sections.flat_map do |_, _, body|
        body.scan(/<dt id="([^"]+)"/).flatten.map do |id|
          [id, number_of(body)]
        end
      end.to_h
    end

    before do
      terms = Array.new(12) { |i| "### term#{i}\n#{'x' * 300}\n" }.join
      BookDocs.write_file(File.join(root, 'text', 'clear_glossary.md'), terms)
      build
    end

    it 'has a second glossary page' do
      expect(ids).to include('glossary_2')
    end

    it 'gives each term in the index the number of its page' do
      index = html.scan(%r{<section class="[^"]*" id="index.*?</section>}m)
      lines = index.join.scan(/href="#(term_[^"]+)".*?class="number">(\d+)</)
      expect(lines.size).to eq(12)
      expect(lines).to all(
        satisfy { |id, number| term_pages[id] == number.to_i }
      )
    end

    it 'gives no id two times' do
      expect(ids).to eq(ids.uniq)
    end
  end

  context 'when a topic is added' do
    before do
      BookDocs.add(root, 'Flow', ['Relay'])
      build
    end

    it 'adds its page' do
      expect(ids).to include('relay')
    end

    it 'adds its line to the contents with its page number' do
      expect(html).to include(
        '<a href="#relay"><span class="name">Relay</span>' \
        '<span class="number">12</span></a>'
      )
    end
  end

  it 'has no bare dude rule that would also set the prompt of the examples' do
    expect(matrix_css).not_to match(/#shell \.dude \{/)
  end

  it 'keeps the prompt in view after a tape, as long as it is the last' do
    shell = File.expand_path('../../docs/theme/shell.js', __dir__)
    expect(File.read(shell)).to include(
      'log.lastElementChild?.contains(out) && form.scrollIntoView('
    )
    expect(File.read(shell)).not_to include('out.scrollIntoView(')
  end

  it 'scrolls a wide tape in its own pane' do
    expect(matrix_css[/^#shell \.tape \{.*\}$/]).to include('overflow-x: auto')
  end

  it 'puts the edition css after the matrix css' do
    matrix = html.index('p { color: green }')
    expect(matrix).to be < html.index('p { color: blue }')
  end

  it 'puts the guard and the switch of the texts in the page' do
    expect(html).to include(
      "location.replace('poignant.html'", "location.replace('matrix.html'",
      'id="tale"'
    )
  end

  it 'gives the button the file and the topics of the next text' do
    expect(html).to include(
      'data-text="poignant" data-file="poignant.html" ' \
      'data-topics="observer visitor mediator"'
    )
  end

  it 'puts the tape js in the matrix text only' do
    expect(html).not_to include('var tape = 1;')
  end

  context 'with the real template' do
    before do
      file = File.expand_path('../../docs/theme/template.html.erb', __dir__)
      FileUtils.cp(file, File.join(docs, 'theme', 'template.html.erb'))
      build
    end

    it 'has the icon, the name and the manifest for the home screen' do
      expect(html).to include(
        '<link rel="apple-touch-icon" sizes="180x180" ' \
        'href="dude_clear_180.png">',
        '<meta name="apple-mobile-web-app-capable" content="yes">',
        '<meta name="apple-mobile-web-app-title" content="The Dude">',
        '<link rel="manifest" href="clear.webmanifest">'
      )
    end
  end
end

describe Book::Build, 'when it builds' do
  let(:root) { BookDocs.write(Dir.mktmpdir('guide')) }
  let(:output) { File.join(Dir.mktmpdir('site'), 'index.html') }
  let(:sut) do
    described_class.new(
      root: root, version: Book::Version.new('clear'), output: output,
      edition: '2026-12-22'
    )
  end

  it 'reads the glossary once' do
    expect(Book::Glossary).to receive(:new).once.and_call_original
    sut.call
  end

  it 'makes the units twice: for the numbers, then for the page' do
    expect(Book::Title).to receive(:new).twice.and_call_original
    sut.call
  end
end

describe Book::Build, 'with the fronts of a code block' do
  let(:root) { BookDocs.write(Dir.mktmpdir('guide')) }
  let(:text) do
    "# Orders\n\n# Chapter 1: Look\n\nOpen your eyes.\n\n## Observer\n\n" \
      "One object tells many.\n\n```\ndude:~$ ls\n```\n"
  end
  let(:front) { '<span class="front dude">dude:~$</span>' }

  def build(version)
    output = File.join(Dir.mktmpdir('site'), 'page.html')
    described_class.new(
      root: root, version: Book::Version.new(version), output: output,
      edition: '2026-12-22'
    ).call
    File.read(output)
  end

  before do
    File.write(File.join(root, 'text', 'matrix.md'), text)
    File.write(File.join(root, 'text', 'clear.md'), text)
  end

  it 'marks the fronts in the matrix text only' do
    expect(build('matrix')).to include(front, '.front { color: red }')
    expect(build('clear')).not_to include(
      '<span class="front', '.front { color'
    )
  end
end

describe Book::Build, 'with a wrong text' do
  let(:root) { BookDocs.write(Dir.mktmpdir('guide')) }
  let(:sut) do
    described_class.new(
      root: root, version: Book::Version.new('clear'),
      output: File.join(Dir.mktmpdir('site'), 'index.html'),
      edition: '2026-12-22'
    )
  end

  def add(file, text)
    File.write(File.join(root, 'text', file), text, mode: 'a')
  end

  it 'stops on a link to no topic, with the name and the file' do
    add('clear.md', "\nSee [[Nope]].\n")
    expect { sut.call }.to raise_error(
      "unknown pattern [[Nope]] in #{File.join(root, 'text', 'clear.md')}"
    )
  end

  it 'stops on a link to no topic in the glossary' do
    add('clear_glossary.md', "\n### Nope\nSee [[Nope]].\n")
    expect { sut.call }.to raise_error(/unknown pattern.*clear_glossary.md/)
  end

  it 'names a page that is too tall' do
    add('clear.md', "\n#{'x ' * 1000}\n")
    expect { sut.call }.to output(/too tall in Mediator: x x/).to_stderr
  end
end

describe Book::Build, 'as the matrix text' do
  let(:root) { BookDocs.write(Dir.mktmpdir('guide')) }
  let(:output) { File.join(Dir.mktmpdir('site'), 'matrix.html') }
  let(:html) { File.read(output) }

  before do
    file = File.expand_path('../../docs/theme/template.html.erb', __dir__)
    FileUtils.cp(file, File.join(root, 'docs', 'theme', 'template.html.erb'))
    described_class.new(
      root: root, version: Book::Version.new('matrix'), output: output,
      edition: '2026-12-25'
    ).call
  end

  it 'has the matrix theme, with no theme switch and no theme js' do
    expect(html).to include('<html lang="en" data-theme="matrix">')
    expect(html).not_to include('<nav class="themes"', 'var theme = 1;')
  end

  it 'has only its own topics' do
    expect(html).to include('<a href="#observer">')
    expect(html).not_to include('Mediator')
  end

  it 'has the tape js and the text switch' do
    expect(html).to include('var tape = 1;', 'id="tale"')
  end

  it 'has the glossary of clear' do
    expect(html).to include('A hired hand.')
  end

  context 'with the real shell' do
    before do
      file = File.expand_path('../../docs/theme/shell.js', __dir__)
      FileUtils.cp(file, File.join(root, 'docs', 'theme', 'shell.js'))
      described_class.new(
        root: root, version: Book::Version.new('matrix'), output: output,
        edition: '2026-12-25'
      ).call
    end

    it 'sends exit to clear through the text switch' do
      expect(html).to include("bookPick('clear', 'index.html'")
    end
  end

  it 'shows a link to a topic it has not got as plain text' do
    BookDocs.write_file(
      File.join(root, 'text', 'clear_glossary.md'),
      "### route\nSee [[Mediator]].\n"
    )
    described_class.new(
      root: root, version: Book::Version.new('matrix'), output: output,
      edition: '2026-12-25'
    ).call
    expect(html).to include('See Mediator.')
    expect(html).not_to include('[[Mediator]]')
  end
end
