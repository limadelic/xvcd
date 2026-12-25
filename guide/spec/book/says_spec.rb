require_relative '../spec_helper'
require_relative '../../book/build'
require_relative '../../book/pages'

describe Book::Says do
  let(:guide) { File.expand_path('../..', __dir__) }

  def html(text)
    Book::Pages.html(text, front: true)
  end

  it 'puts the mark on the block, and keeps the front of its line' do
    expect(html("```says\n> hi\n```")).to eq(
      '<pre class="says"><code><span class="front session">&gt;</span> hi' +
        "\n</code></pre>\n"
    )
  end

  it 'leaves the other blocks as they are' do
    expect(html("```\nls\n```")).to eq("<pre><code>ls\n</code></pre>\n")
  end

  def build(root, version)
    Dir.mktmpdir do |dir|
      output = File.join(dir, version.file)
      Book::Build.new(
        root: root, version: version, output: output, edition: 'today'
      ).call
      File.read(output)
    end
  end

  def bare(dir)
    (Dir.children(guide) - ['text'])
      .each { |name| File.symlink("#{guide}/#{name}", "#{dir}/#{name}") }
    plain("#{dir}/text")
  end

  def plain(texts)
    Dir.mkdir(texts)
    Dir.children("#{guide}/text").each do |name|
      text = File.read("#{guide}/text/#{name}")
      File.write("#{texts}/#{name}", text.gsub(/^```says$/, '```'))
    end
  end

  Book::Version.all.each do |version|
    it "shows the label nowhere in #{version.file}, search included" do
      Dir.mktmpdir do |dir|
        bare(dir)
        page = build(guide, version)
        expect(page.scan('<pre class="says">').size).to eq 5
        expect(page.gsub('<pre class="says">', '<pre>') == build(dir, version))
          .to be true
      end
    end
  end
end
