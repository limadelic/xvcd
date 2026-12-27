require_relative '../spec_helper'
require_relative '../../book/frame'
require_relative '../../book/name'
require_relative '../../book/shell'

describe Book::Frame do
  let(:root) { File.expand_path('../..', __dir__) }
  let(:page) { File.join(root, '..', 'gem', 'lib', 'xvcd', 'page') }
  let(:name) do
    file = File.join(root, 'docs', 'title.md')
    Book::Name.new(File.read(file, encoding: 'UTF-8'))
  end
  let(:html) { Book::Frame::Page.new(name).html }
  let(:author) { html[%r{<div class="author">.*?</div>}m].to_s }
  let(:foot) { html[%r{<nav id="status".*?</nav>}m].to_s }

  it 'builds the files that the gem holds' do
    described_class.new(root: root).files.each do |name, text|
      expect(File.read(File.join(page, name))).to eq(text)
    end
  end

  it 'says the subtitle and the by line as the site does' do
    shell = Book::Shell.new(name, '', '').html
    expect(shell).to include("<p>#{name.subtitle}</p>", "<p>#{name.by}</p>")
    expect(html).to include("<p>#{name.subtitle}</p>", "<p>#{name.by}</p>")
  end

  it 'keeps the place of the author photo empty, with no picture' do
    expect(author).to eq(
      %(<div class="author"><span class="avatar" aria-hidden="true"></span>) +
      %(<p>#{name.by}</p></div>)
    )
    expect(html).not_to include('author_matrix')
  end

  it 'changes no size of the empty photo place in the gem' do
    hold = File.join(root, 'docs', 'theme', 'gem', 'hold.css')
    css = File.read(hold, encoding: 'UTF-8')
    expect(css).not_to match(/border:\s*0|width|height|margin|display/)
  end

  it 'puts the padding of the live box on its terminal, not the box' do
    css = described_class.new(root: root).files['guide.css']
    expect(css).to include('.live_shell .xterm { padding: 0.5rem 0.75rem; }')
    expect(css).not_to match(/\.live_shell \{[^}]*padding/)
  end

  it 'makes the viewport of the live terminal show the colour of the box' do
    css = described_class.new(root: root).files['guide.css']
    rule = '.live_shell .xterm .xterm-viewport { ' \
           'background-color: transparent; }'
    expect(css).to include(rule)
  end

  it 'lets the touch of a finger reach the row under it, not the span' do
    css = described_class.new(root: root).files['guide.css']
    rule = '.live_shell .xterm-rows span { pointer-events: none; }'
    expect(css).to include(rule)
  end

  it 'has no exit in the foot bar' do
    expect(foot).to start_with('<nav id="status"')
    expect(foot).not_to include('>exit<')
  end

  it 'loads from the address only the five pictures, with no click' do
    files = %w[frame.html guide.css guide.js]
    urls = files.flat_map do |f|
      loads(f, File.read(File.join(page, f), encoding: 'UTF-8'))
    end
    expect((urls - files).uniq.sort).to eq(five.sort)
  end

  it 'holds no author_ picture in any file of the page' do
    files = Dir[File.join(page, '*')]
    expect(files.select { |f| File.binread(f).include?('author_') }).to be_empty
  end

  def five
    %w[switch cover cover_face back_face cover_matrix].map do |n|
      "https://xvcd.org/pictures/#{n}.webp"
    end
  end

  def loads(file, text)
    found = css(text) + markup(text) + srcsets(text)
    file.end_with?('.js') ? found + js(text) : found
  end

  def css(text)
    text.scan(%r{url\(\s*['"]?([^'")\s]+)}).flatten +
      text.scan(%r{@import\s+(?:url\()?\s*['"]?([^'";)\s]+)}).flatten
  end

  def markup(text)
    text.scan(%r{\b(?:src|poster)\s*=\s*["']([^"']*)}).flatten +
      text.scan(%r{<link\b[^>]*\bhref\s*=\s*["']([^"']*)}).flatten
  end

  def srcsets(text)
    text.scan(%r{\bsrcset\s*=\s*["']([^"']*)}).flatten
      .flat_map { |set| set.split(',').map { |c| c.split.first } }
  end

  def js(text)
    text.scan(%r{["'`](https?://[^"'`\s]*)}).flatten
  end
end
