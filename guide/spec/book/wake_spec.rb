require_relative '../spec_helper'
require_relative '../../book/text_switch'
require 'json'
require 'open3'

describe 'the wake of the matrix text' do
  let(:wake_js) { File.expand_path('../../docs/theme/shell.js', __dir__) }
  let(:theme_js) { File.expand_path('../../docs/theme/theme.js', __dir__) }
  let(:helper) { File.expand_path('../helpers/wake.js', __dir__) }

  def play(action, from: 'matrix', hash: '')
    code = [
      "globalThis.startTheme = #{from.inspect};",
      "globalThis.startHash = #{hash.inspect};",
      File.read(helper), Book::TextSwitch::SCRIPT, File.read(theme_js),
      File.read(wake_js), action,
      'console.log(JSON.stringify(result()))'
    ]
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  def done(href)
    { 'href' => href, 'hash' => '', 'waking' => false }
  end

  it 'goes to the next text on a click on the switch, at once' do
    expect(play("fire('click', tale)")).to include(done('index.html'))
  end

  it 'goes to the next text on Enter and on Space on the switch' do
    expect(play("press('Enter', tale)")).to include(done('index.html'))
    expect(play("press(' ', tale)")).to include(done('index.html'))
  end

  it 'ends the lines on a click elsewhere, and the click stops there' do
    expect(play("fire('click', other)")).to include(done(''))
  end

  it 'lets a click on a theme button through' do
    expect(play("fire('click', theme)")).to include(done('theme'))
  end

  it 'lets Enter and Space on a theme button through' do
    expect(play("press('Enter', theme)")).to include(done('theme'))
    expect(play("press(' ', theme)")).to include(done('theme'))
  end

  it 'shows the wake on a keyboard switch from paper to matrix' do
    expect(play("press('Enter', buttons[1])", from: 'classic'))
      .to include('waking' => true)
  end

  it 'keeps the keyboard focus on the visible theme button after the wake' do
    expect(play("press('Enter', buttons[1]); settle()", from: 'classic'))
      .to include('waking' => false, 'focus' => 'classic')
  end

  it 'keeps the keyboard focus on the theme button without the wake' do
    action = "press('Enter', buttons[1]); settle(); " \
             "press('Enter', buttons[0]); settle(); press('Enter', buttons[1])"
    expect(play(action, from: 'classic'))
      .to include('waking' => false, 'focus' => 'classic')
  end

  it 'keeps the keyboard focus on the visible theme button, matrix to paper' do
    expect(play("settle(); press('Enter', buttons[0]); settle()"))
      .to include('waking' => false, 'focus' => 'matrix')
  end

  it 'gives the prompt the focus on a mouse click to matrix' do
    expect(play('mouse(buttons[1]); settle()', from: 'classic'))
      .to include('focus' => 'command')
  end

  it 'gives the prompt the focus at a page load into matrix' do
    expect(play('settle()')).to include('waking' => false, 'focus' => 'command')
  end

  it 'sends a letter typed on the theme button to the prompt' do
    action = "press('Enter', buttons[1]); settle(); " \
             "fire('keydown', buttons[0], { key: 'a' })"
    expect(play(action, from: 'classic')).to include('focus' => 'command')
  end

  it 'stays on the same page after a theme change there and back' do
    action = "press('Enter', buttons[1]); settle(); " \
             "press('Enter', buttons[0]); settle()"
    expect(play(action, from: 'classic', hash: '#two'))
      .to include('hash' => '#two', 'focus' => 'matrix')
  end
end
