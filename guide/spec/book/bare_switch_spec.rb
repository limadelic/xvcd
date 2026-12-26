require_relative '../spec_helper'
require_relative '../../book/build'

describe 'the two switches of the built page' do
  let(:root) { File.expand_path('../..', __dir__) }

  def build(version)
    Book::Build.new(
      root: root, version: version, edition: '2026-12-25',
      output: File.join(Dir.mktmpdir('site'), version.file)
    ).call
  end

  def heads(html)
    [%r{<button id="tale".*?</button>}m, %r{<nav class="themes".*?</nav>}m]
      .map { |head| html[head] }
  end

  Book::Version.all.each do |version|
    it "are heads alone in #{version.name}, named for screen readers" do
      html = File.read(build(version))
      expect(heads(html)).to all(include('aria-label="'))
      expect(heads(html).join.gsub(/<[^>]+>/, '').strip).to eq('')
      expect(heads(html).join).not_to match(/\stitle=|<title|data-tip/)
      expect(html).not_to match(/(#tale|\.themes)[^{}]*::(after|before)/)
      expect(html).not_to match(/\.title\s*=[^=]|\('title'/)
    end
  end
end
