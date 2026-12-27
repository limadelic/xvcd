require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'the paper of the book' do
  let(:script) { read('../../docs/theme/book.js') }
  let(:sizes) do
    [[1440, 900], [2560, 1080], [1180, 820], [820, 1180], [390, 844]]
  end

  def read(file)
    File.read(File.expand_path(file, __dir__))
  end

  def states(width, height)
    x = width / 2 + 20
    y = height / 2
    <<~JS
      [
        { name: 'load', hash: '#one', pre: () => {} },
        { name: 'front cover', hash: '#cover', pre: () => {} },
        { name: 'back cover', hash: '#back', pre: () => {} },
        { name: 'after a turn', hash: '#one', pre: () => key('ArrowRight') },
        { name: 'during a turn', hash: '#cover', pre: () => click(#{x}, book, #{y}) },
        { name: 'after the contents list closes', hash: '#one', pre: () => click(#{x}, away, #{y}) },
        { name: 'drawer open', hash: '#one', side: #{[320, 0.3 * width].min}, pre: () => {} }
      ]
    JS
  end

  def phone?(width, height)
    width <= 700 || (width <= 1024 && height > width)
  end

  def grid(width, height, theme)
    setup = "globalThis.VIEW = { W: #{width}, H: #{height}, side: 0 };\n" \
            "const PHONE = #{phone?(width, height)}, THEME = '#{theme}', " \
            "START = '#one';\n"
    code = [
      setup, read('../helpers/reader.js'), read('../helpers/paper.js'), script,
      "console.log(JSON.stringify(run(#{states(width, height)}, 20)));"
    ]
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  def turn(from, move)
    setup = "const START = '##{from}', PHONE = false;\n"
    result = 'console.log(JSON.stringify([location.hash, ...spins]))'
    code = [setup, read('../helpers/reader.js'), script, move, result]
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  %w[classic matrix].each do |theme|
    it "turns the page only on the paper, in every state, #{theme}" do
      sizes.each do |width, height|
        failed = grid(width, height, theme).reject { |s| s['count'].zero? }
        expect([width, height, failed]).to eq([width, height, []])
      end
    end
  end

  it 'turns nothing with a click on a button on the paper' do
    move = <<~JS
      const on = { closest: sel => (sel.includes('button') ? {} : null) };
      fire('click', { target: on, clientX: 600, clientY: 400 });
    JS
    expect(turn('cover', move)).to eq(['#cover'])
  end

  def gesture(from, move)
    setup = "const START = '##{from}', PHONE = false;\n"
    result = 'console.log(JSON.stringify({ hash: location.hash, ' \
             'prevented, spins }))'
    code = [setup, read('../helpers/reader.js'), script, move, result]
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  it 'turns the page with a swipe that starts on a link' do
    link = gesture('one', "prevented = swipe(-200, stands('a'));")
    ground = gesture('one', 'prevented = swipe(-200);')
    expect(link).to eq(ground)
    expect([ground['hash'], link['prevented']]).to eq(['#back', 1])
  end

  it 'turns the page with a swipe that cannot be cancelled, cancels nothing' do
    result = gesture('one', 'prevented = swipe(-200, target, false);')
    expect([result['hash'], result['prevented']]).to eq(['#back', 0])
  end

  it 'opens nothing and turns nothing with a tap on a link' do
    tap = gesture('one', "prevented = swipe(4, stands('a'));")
    expect(tap).to eq('hash' => '#one', 'prevented' => 0, 'spins' => [])
  end

  it 'turns nothing with a swipe that starts on a button' do
    button = gesture('one', "prevented = swipe(-200, stands('button'));")
    expect(button).to eq('hash' => '#one', 'prevented' => 0, 'spins' => [])
  end

  it 'turns nothing with a swipe that starts on a link in the drawer' do
    link = gesture('one', "prevented = swipe(-200, stands('a', '#drawer'));")
    expect(link).to eq('hash' => '#one', 'prevented' => 0, 'spins' => [])
  end

  it 'turns nothing with a swipe that starts on the ground' do
    move = <<~JS
      const at = x => ({ target, changedTouches: [{ clientX: x, clientY: 400 }] });
      fire('touchstart', at(5));
      fire('touchend', at(205));
    JS
    expect(turn('cover', move)).to eq(['#cover'])
  end
end
