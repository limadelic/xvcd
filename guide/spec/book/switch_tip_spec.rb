require_relative '../spec_helper'
require_relative '../../book/build'

describe 'the tips of the two switches' do
  let(:root) { File.expand_path('../..', __dir__) }
  let(:shown) do
    { 'clear' => 'clear', 'poignant' => 'poignant', 'matrix' => 'clear' }
  end
  let(:pages) do
    Book::Version.all.to_h do |version|
      html = Book::Build.new(
        root: root, version: version, edition: '2026-12-25',
        output: File.join(Dir.mktmpdir('site'), version.file)
      ).call
      [version.name, File.read(html)]
    end
  end

  def tale_tip(html)
    html[/<button id="tale"[^>]*data-tip="([^"]*)"/, 1]
  end

  def theme_tip(html, pick)
    html[/data-pick="#{pick}"[^>]*title="([^"]*)"/, 1]
  end

  def theme_on(html)
    html.include?('<html lang="en" data-theme="matrix">') ? 'matrix' : 'classic'
  end

  it 'names the head the version shows, on each page' do
    shown.each do |name, word|
      expect(tale_tip(pages[name])).to eq(word)
    end
  end

  it 'names the same head as the picture of the switch' do
    shown.each do |name, word|
      expect(Book::Version.new(name).face).to eq("face_#{word}.webp")
    end
  end

  it 'names clear on matrix.html and not matrix' do
    expect(tale_tip(pages['matrix'])).to eq('clear')
    expect(tale_tip(pages['matrix'])).not_to eq('matrix')
  end

  it 'names the other theme before and after a click' do
    expect(theme_tip(pages['clear'], 'matrix')).to eq('Matrix')
    expect(theme_tip(pages['matrix'], 'classic')).to eq('Classic')
  end

  it 'names the other theme on every page' do
    pages.each_value do |html|
      other = theme_on(html) == 'matrix' ? 'classic' : 'matrix'
      expect(theme_tip(html, other)).to eq(other.capitalize)
    end
  end

  it 'draws the tip of the version switch' do
    expect(pages['clear']).to include('#tale::after')
    expect(pages['clear']).to include('content: attr(data-tip)')
  end
end
