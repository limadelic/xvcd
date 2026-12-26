require_relative '../spec_helper'
require_relative '../../book/build'
require_relative '../../book/version'
require 'tmpdir'

describe 'the two pages of the book, from one text' do
  let(:root) { File.expand_path('../..', __dir__) }
  let(:pages) do
    Book::Version.all.to_h do |version|
      output = File.join(Dir.mktmpdir('site'), version.file)
      Book::Build.new(
        root: root, version: version, output: output, edition: 'today'
      ).call
      [version.name, File.read(output)]
    end
  end
  let(:clear) { topics(pages['clear']) }
  let(:matrix) { topics(pages['matrix']) }

  def section
    open = '<section class="[^"]*pattern[^"]*" id="([^"]+)"[^>]*>'
    /#{open}(.*?)<\/section>/m
  end

  def topics(html)
    html.scan(section).to_h { |id, body| [id, body] }
  end

  def words(body)
    body.gsub(/<[^>]+>/, ' ').split
  end

  def commands(body)
    body.scan(%r{<pre[^>]*><code>(.*?)</code></pre>}m).flatten
      .map { |code| code.gsub(/<[^>]+>/, '') }
  end

  it 'has the same topics on both pages' do
    expect(matrix.keys).to eq(clear.keys)
  end

  it 'has the same words in each topic' do
    clear.each { |id, body| expect(words(matrix[id])).to eq(words(body)) }
  end

  it 'has the same commands in each topic' do
    clear.each { |id, body| expect(commands(matrix[id])).to eq(commands(body)) }
  end

  it 'has a look block at the end of the intro and of every chapter' do
    pages.each_value do |html|
      expect(html.scan('<pre class="look"><code>').size).to eq 5
    end
  end
end
