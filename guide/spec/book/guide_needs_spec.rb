require_relative '../spec_helper'
require_relative '../../book/build'
require_relative '../../book/version'
require 'json'
require 'tmpdir'

describe 'the marks the guide needs in the matrix page' do
  let(:html) do
    output = File.join(Dir.mktmpdir('site'), 'matrix.html')
    Book::Build.new(
      root: File.expand_path('../..', __dir__),
      version: Book::Version.new('matrix'),
      output: output, edition: '2026-12-26'
    ).call
    File.read(output)
  end

  it 'the guide needs the prompt before dude ls and dude global' do
    prompt = %r{<span class="front dude">dude:~\$(?: </span>|</span> )}
    expect(html).to match(/#{prompt}dude ls\n/)
    expect(html).to match(/#{prompt}dude global/)
  end

  it 'the guide needs a title in the head' do
    expect(html).to match(%r{<title>[^<]+</title>})
  end

  it 'the guide needs the book in its main' do
    expect(html).to include('<main id="book">')
  end

  it 'the guide needs the banner of the shell outside the main' do
    marks = [
      '<template id="motd">', '<pre class="banner"', '<p class="user">',
      '<p class="name">', '<dd data-fact="edition">', '<dd data-fact="shell">'
    ]
    expect(marks.reject { |mark| html.include?(mark) }).to eq []
  end

  it 'the guide needs the contents rows with their ids' do
    expect(html).to include(
      '<li class="part"><a href="#intro">',
      '<li class="pattern"><a href="#the_human">'
    )
  end

  it 'the guide needs the glossary with its term ids' do
    expect(html).to match(%r{<section class="page \w+ glossary"})
    expect(html).to match(%r{<dl>.*?<dt id="term_\w+">}m)
  end

  it 'the guide needs the search index as a list of pages' do
    json = html[%r{id="search_index">(.*?)</script>}m, 1]
    expect(JSON.parse(json).first.keys.sort).to eq(
      %w[chapter id lines name number]
    )
  end
end
