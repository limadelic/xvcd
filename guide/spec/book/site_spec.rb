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
        "location.replace('#{target}' + location.search + location.hash)"
      )
    end
  end

  it 'has no other file with poignant in its name' do
    expect(Dir.glob('**/*poignant*', base: output)).to contain_exactly(
      'poignant.html', 'guide/poignant.html'
    )
  end

  it 'builds no button by id, no book_text and no face_clear' do
    pages = Dir.glob('**/*.html', base: output).map { |name| page(name) }
    expect(pages.join).not_to include('id="tale"', 'book_text', 'face_clear')
  end

  it 'names no version clear in a title, a label or a tip' do
    names = Dir.glob('**/*.html', base: output).flat_map do |name|
      page(name).scan(/(?:title|aria-label|data-tip)="([^"]*)"|<title>([^<]*)</)
    end
    expect(names.flatten.compact.grep(/\bclear\b/i)).to eq([])
  end

  it 'holds the tapes and the front css in index.html and matrix.html' do
    %w[index.html matrix.html].each do |name|
      expect(page(name)).to include('var tape = 1;', '.front { color: red }')
    end
  end

  def page(name)
    File.read(File.join(output, name))
  end
end
