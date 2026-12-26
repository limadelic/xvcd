require_relative '../spec_helper'
require_relative '../../book/build'

describe 'the tips of the theme switch' do
  let(:root) { File.expand_path('../..', __dir__) }
  let(:pages) do
    Book::Version.all.to_h do |version|
      html = Book::Build.new(
        root: root, version: version, edition: '2026-12-25',
        output: File.join(Dir.mktmpdir('site'), version.file)
      ).call
      [version.name, File.read(html)]
    end
  end

  def theme_tip(html, pick)
    html[/data-pick="#{pick}"[^>]*title="([^"]*)"/, 1]
  end

  def theme_on(html)
    html.include?('<html lang="en" data-theme="matrix">') ? 'matrix' : 'classic'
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
end
