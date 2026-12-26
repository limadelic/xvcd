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

  it 'has no exit in the foot bar' do
    expect(foot).to start_with('<nav id="status"')
    expect(foot).not_to include('>exit<')
  end
end
