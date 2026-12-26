require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/site'

describe Book::Site do
  let(:root) { BookDocs.write(Dir.mktmpdir('guide')) }
  let(:output) { File.join(Dir.mktmpdir('site'), 'book') }
  let(:names) { Dir.children(output) }

  before do
    BookDocs.write_file(File.join(root, 'app', 'dude_clear_180.png'), 'png')
    BookDocs.write_file(File.join(root, 'app', 'favicon.ico'), 'ico')
    described_class.new(root: root, output: output, edition: 'today').call
  end

  it 'writes the pages, the poignant forward, the icons and the manifests' do
    expect(names).to contain_exactly(
      'index.html', 'poignant.html', 'matrix.html', 'dude_clear_180.png',
      'favicon.ico', 'clear.webmanifest', 'matrix.webmanifest', 'guide',
      'apple-touch-icon.png', 'apple-touch-icon-precomposed.png', 'pictures'
    )
  end

  it 'keeps the old address with three pages that lead to the root' do
    old = Dir.children(File.join(output, 'guide'))
    expect(old).to contain_exactly('index.html', 'poignant.html', 'matrix.html')
  end

  it 'leads poignant, at both addresses, to clear' do
    leads = {
      'poignant.html' => 'index.html', 'guide/poignant.html' => '../index.html'
    }
    leads.each do |file, target|
      expect(File.read(File.join(output, file))).to include(
        "location.replace('#{target}' + location.search + location.hash)",
        "localStorage.setItem('book_text', 'clear')"
      )
    end
  end

  it 'has no other file with poignant in its name' do
    expect(Dir.glob('**/*poignant*', base: output)).to contain_exactly(
      'poignant.html', 'guide/poignant.html'
    )
  end
end
