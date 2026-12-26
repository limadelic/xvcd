require_relative '../spec_helper'
require_relative '../helpers/book_docs'
require_relative '../../book/build'
require 'json'
require 'open3'

describe 'a visit with the two buttons' do
  let(:pages) { @pages }

  before(:all) do
    root = BookDocs.write(Dir.mktmpdir('guide'))
    %w[template.html.erb theme.js].each { |file| real(root, file) }
    @pages = Book::Version.all.to_h do |version|
      [version.file, page(root, version)]
    end
  end

  def real(root, file)
    theme = File.expand_path('../../docs/theme', __dir__)
    FileUtils.cp(File.join(theme, file), File.join(root, 'docs', 'theme'))
  end

  def page(root, version)
    output = File.join(Dir.mktmpdir('site'), version.file)
    Book::Build.new(
      root: root, version: version, output: output, edition: 'today'
    ).call
    File.read(output)
  end

  def visit(url, moves = '', saved: {}, blocked: false)
    code = <<~JS
      #{File.read(File.expand_path('../helpers/visit.js', __dir__))}
      const it = reader(#{pages.to_json}, #{saved.to_json}, #{blocked});
      it.open('#{url}');
      #{moves}
      const { first, saved } = it;
      console.log(JSON.stringify({ ...it.look(), first, saved }));
    JS
    out, status = Open3.capture2('node', '-', stdin_data: code)
    raise 'the visit failed' unless status.success?

    JSON.parse(out, symbolize_names: true)
  end

  files = %w[index.html matrix.html]

  files.each do |file|
    it "changes only the theme on a theme click in #{file}" do
      %w[classic matrix].permutation do |from, to|
        shown = visit(
          "#{file}#observer", 'it.theme()', saved: { book_theme: from }
        )
        expect(shown).to eq(
          page: "#{file}#observer", theme: to, first: from,
          saved: { book_theme: to }
        )
      end
    end

    it "shows the saved theme of #{file} from the first paint" do
      %w[classic matrix].each do |theme|
        shown = visit(file, saved: { book_theme: theme })
        expect(shown.values_at(:first, :theme)).to eq([theme, theme])
      end
    end

    it "obeys ?matrix and ?classic in #{file}, and saves it" do
      %w[classic matrix].permutation do |asked, saved|
        shown = visit("#{file}?#{asked}", saved: { book_theme: saved })
        expect(shown).to eq(
          page: file, theme: asked, first: asked, saved: { book_theme: asked }
        )
      end
    end
  end

  {
    'index.html' => 'classic', 'matrix.html' => 'matrix'
  }.each do |file, theme|
    it "shows #{file} in #{theme} when nothing is saved" do
      expect(visit(file)).to eq(
        page: file, theme: theme, first: theme, saved: {}
      )
    end
  end

  it 'opens index.html in matrix when the saved theme is matrix' do
    expect(visit('index.html', saved: { book_theme: 'matrix' })).to include(
      page: 'index.html', first: 'matrix'
    )
  end

  %w[classic clear poignant light dark].each do |saved|
    it "opens index.html in classic when the saved theme is #{saved}" do
      expect(visit('index.html', saved: { book_theme: saved })).to include(
        first: 'classic'
      )
    end
  end

  it 'goes to matrix on a click on the theme switch, and saves it' do
    expect(visit('index.html', 'it.theme()')).to include(
      theme: 'matrix', saved: { book_theme: 'matrix' }
    )
  end

  it 'changes nothing for an old book_text' do
    shown = visit('index.html#observer', saved: { book_text: 'matrix' })
    expect(shown).to include(page: 'index.html#observer', first: 'classic')
    expect(shown[:saved]).to eq(book_text: 'matrix')
  end

  it 'still opens each page and turns when nothing can be saved' do
    expect(visit('matrix.html', blocked: true)).to include(first: 'matrix')
  end
end
