require_relative '../spec_helper'
require_relative '../../book/text_switch'
require 'json'
require 'open3'

describe 'the wake of the matrix text' do
  let(:wake_js) { File.expand_path('../../docs/theme/shell.js', __dir__) }
  let(:helper) { File.expand_path('../helpers/wake.js', __dir__) }

  def play(action)
    code = [
      File.read(helper), Book::TextSwitch::SCRIPT, File.read(wake_js), action,
      'console.log(JSON.stringify(result()))'
    ]
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  def done(href)
    { 'href' => href, 'waking' => false }
  end

  it 'goes to the next text on a click on the switch, at once' do
    expect(play("fire('click', tale)")).to eq(done('index.html'))
  end

  it 'goes to the next text on Enter and on Space on the switch' do
    expect(play("press('Enter', tale)")).to eq(done('index.html'))
    expect(play("press(' ', tale)")).to eq(done('index.html'))
  end

  it 'ends the lines on a click elsewhere, and the click stops there' do
    expect(play("fire('click', other)")).to eq(done(''))
  end

  it 'lets a click on a theme button through' do
    expect(play("fire('click', theme)")).to eq(done('theme'))
  end

  it 'lets Enter and Space on a theme button through' do
    expect(play("press('Enter', theme)")).to eq(done('theme'))
    expect(play("press(' ', theme)")).to eq(done('theme'))
  end
end
