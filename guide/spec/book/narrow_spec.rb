require_relative '../spec_helper'
require 'json'
require 'open3'
require_relative '../../book/pages'

describe 'a fixed line in a small window' do
  let(:shell) { File.expand_path('../../docs/theme/shell.js', __dir__) }
  let(:helper) { File.expand_path('../helpers/narrow.js', __dir__) }

  def style(room, line, before = '', names = '')
    body = File.read(shell)[/^  function narrow\(pre\) \{.*?^  \}/m]
    code = [
      File.read(helper), body,
      "show(#{room}, #{line}, '#{before}', '#{names}')"
    ].join("\n")
    JSON.parse(Open3.capture2('node', '-', stdin_data: code).first)
  end

  it 'stays as it is when it fits, and can still wrap later' do
    expect(style(400, 300)).to eq('fontSize' => '', 'whiteSpace' => '')
  end

  it 'gets smaller letters when they stay readable' do
    expect(style(360, 400)).to eq('fontSize' => '14.4px', 'whiteSpace' => '')
  end

  it 'wraps in normal letters when small ones do not help' do
    expect(style(360, 900)).to eq('fontSize' => '', 'whiteSpace' => '')
  end

  it 'starts from the normal letters each time' do
    expect(style(400, 300, '12px')['fontSize']).to eq('')
  end

  %w[clear matrix].each do |version|
    context "in #{version}.md" do
      let(:html) do
        file = File.expand_path("../../text/#{version}.md", __dir__)
        Book::Pages.html(File.read(file).scan(/^```.*?^```/m).join("\n\n"))
      end

      def shown(start, width)
        line = /<pre(?: class="(\w+)")?><code>#{Regexp.escape(start)}/
        style(358, width, '', html.match(line)[1])
      end

      shown_at = {
        'clear' => ['Merge its New section', 547],
        'matrix' => ['🌞 ████░░░░░ 🌛', 900]
      }
      start, width = shown_at.fetch(version)

      it 'wraps the sentence in Recap in normal letters' do
        expect(shown(start, width)).to eq(
          'fontSize' => '', 'whiteSpace' => ''
        )
      end

      it 'keeps the command in Yolo on one row, in smaller letters' do
        expect(shown('claude agents --dangerously', 422)).to eq(
          'fontSize' => '13.5px', 'whiteSpace' => ''
        )
      end

      it 'keeps the bar in Brain on one row, in smaller letters' do
        expect(shown('🧠 ██▓▓▓░░░░ 🌞', 432)).to eq(
          'fontSize' => '13.2px', 'whiteSpace' => ''
        )
      end
    end
  end

  it 'fits the lines again when the window changes' do
    fits = "log.querySelectorAll(\x27article pre\x27).forEach(narrow)"
    expect(File.read(shell)).to include("(\x27resize\x27, () => #{fits})")
  end
end
