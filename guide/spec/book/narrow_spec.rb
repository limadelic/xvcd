require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'a fixed line in a small window' do
  let(:shell) { File.expand_path('../../docs/theme/shell.js', __dir__) }
  let(:helper) { File.expand_path('../helpers/narrow.js', __dir__) }

  def style(room, line, before = '')
    body = File.read(shell)[/^  function narrow\(pre\) \{.*?^  \}/m]
    code = [
      File.read(helper), body,
      "show(#{room}, #{line}, '#{before}')"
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

  it 'fits the lines again when the window changes' do
    fits = "log.querySelectorAll(\x27article pre\x27).forEach(narrow)"
    expect(File.read(shell)).to include("(\x27resize\x27, () => #{fits})")
  end
end
