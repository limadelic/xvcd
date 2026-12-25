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
    poignant(root)
    @pages = Book::Version.all.to_h do |version|
      [version.file, page(root, version)]
    end
  end

  def real(root, file)
    theme = File.expand_path('../../docs/theme', __dir__)
    FileUtils.cp(File.join(theme, file), File.join(root, 'docs', 'theme'))
  end

  def poignant(root)
    %w[.md _glossary.md].each do |tail|
      FileUtils.cp(
        File.join(root, 'text', "clear#{tail}"),
        File.join(root, 'text', "poignant#{tail}")
      )
    end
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

  files = %w[index.html poignant.html matrix.html]
  after = files.zip(files.rotate, %w[poignant matrix clear])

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

  after.each do |file, following, text|
    it "goes from #{file} to #{following} in the same theme" do
      %w[classic matrix].each do |theme|
        shown = visit(
          "#{file}#observer", 'it.tale()', saved: { book_theme: theme }
        )
        expect(shown).to eq(
          page: "#{following}#observer", theme: theme, first: theme,
          saved: { book_theme: theme, book_text: text }
        )
      end
    end
  end

  {
    'index.html' => 'classic', 'poignant.html' => 'classic',
    'matrix.html' => 'matrix'
  }.each do |file, theme|
    it "shows #{file} in #{theme} when nothing is saved" do
      expect(visit(file)).to eq(
        page: file, theme: theme, first: theme, saved: {}
      )
    end

    it "keeps the #{theme} of #{file} through all the versions" do
      moves = 'it.tale(); it.tale(); it.tale();'
      expect(visit(file, moves)).to include(page: file, first: theme)
      expect(visit(file, 'it.tale()')).to include(first: theme)
    end
  end

  it 'leaves out a topic that the next version has not got' do
    shown = visit('poignant.html#mediator', 'it.tale()')
    expect(shown[:page]).to eq('matrix.html')
  end

  it 'keeps the topic from its second page' do
    shown = visit('index.html#observer_2', 'it.tale()')
    expect(shown[:page]).to eq('poignant.html#observer')
  end

  it 'sends index.html to the saved version, with its place and no loop' do
    { 'poignant' => 'poignant.html', 'matrix' => 'matrix.html' }
      .each do |text, file|
        shown = visit('index.html#observer', saved: { book_text: text })
        expect(shown[:page]).to eq("#{file}#observer")
      end
    expect(visit('index.html?classic', saved: { book_text: 'matrix' })).to(
      include(page: 'matrix.html', first: 'classic')
    )
  end

  it 'still opens each page and turns when nothing can be saved' do
    expect(visit('matrix.html', blocked: true)).to include(first: 'matrix')
    expect(visit('index.html', 'it.tale()', blocked: true)).to include(
      page: 'poignant.html'
    )
  end
end
