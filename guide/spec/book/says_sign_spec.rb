require_relative '../spec_helper'
require_relative '../../book/build'
require_relative '../../book/version'

describe 'the green sign of the says blocks' do
  let(:guide) { File.expand_path('../..', __dir__) }
  let(:css) { File.read("#{guide}/docs/theme/front.css").gsub(/\s+/, ' ') }
  let(:texts) { Dir.glob("#{guide}/text/*.md") }

  def build(version)
    Dir.mktmpdir do |dir|
      output = File.join(dir, version.file)
      Book::Build.new(
        root: guide, version: version, output: output, edition: 'today'
      ).call
      File.read(output)
    end
  end

  def says_blocks(page)
    page.scan(%r{<pre class="says"><code>(.*?)</code></pre>}m).flatten
  end

  it 'gives the sign to matrix only, in the color of the session sign' do
    expect(css.scan('pre.says').size).to eq 1
    expect(css).to include(
      ':root[data-theme="matrix"] pre.says code::before { content: "> "; ' \
      'color: var(--session); font-weight: 700; }'
    )
    expect(css).to include(':root[data-theme="matrix"] { --session: #3ba55d; }')
    expect(css).to include(
      ':root[data-theme="matrix"] .front.session { color: var(--session); }'
    )
  end

  Book::Version.all.each do |version|
    it "has a says block in #{version.file} for each one in the text" do
      says = texts.sum { |file| File.read(file).scan(/^```says$/).size }
      expect(build(version).scan('<pre class="says">').size).to eq says
    end

    it "puts no sign in a says block of #{version.file}" do
      expect(says_blocks(build(version)).join).not_to match(/&gt;|class="front/)
    end
  end
end
