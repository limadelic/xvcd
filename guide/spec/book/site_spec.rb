require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/site'

describe Book::Site do
  let(:root) { BookDocs.write(Dir.mktmpdir('guide')) }
  let(:output) { File.join(Dir.mktmpdir('site'), 'book') }
  let(:names) { Dir.children(output) }

  before do
    %w[.md _glossary.md].each do |tail|
      clear = File.join(root, 'text', "clear#{tail}")
      FileUtils.cp(clear, File.join(root, 'text', "poignant#{tail}"))
    end
    BookDocs.write_file(File.join(root, 'app', 'dude_clear_180.png'), 'png')
    BookDocs.write_file(File.join(root, 'app', 'favicon.ico'), 'ico')
    described_class.new(root: root, output: output, edition: 'today').call
  end

  it 'writes the three pages, the icons and the three manifests' do
    expect(names).to contain_exactly(
      'index.html', 'poignant.html', 'matrix.html', 'dude_clear_180.png',
      'favicon.ico', 'clear.webmanifest', 'poignant.webmanifest',
      'matrix.webmanifest', 'guide', 'apple-touch-icon.png',
      'apple-touch-icon-precomposed.png', 'pictures'
    )
  end

  it 'keeps the old address with three pages that lead to the root' do
    old = Dir.children(File.join(output, 'guide'))
    expect(old).to contain_exactly('index.html', 'poignant.html', 'matrix.html')
  end
end
