require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'the colors of the terminal output' do
  box = lambda do |background, color = 'rgb(0, 0, 0)'|
    { 'color' => color, 'backgroundColor' => background }
  end

  let(:theme) { File.expand_path('../../docs/theme', __dir__) }
  let(:css) { File.read(File.join(theme, 'matrix.css')) }

  def js(name)
    File.read(File.join(theme, "#{name}.js"))
  end

  def helper(name)
    File.read(File.expand_path("../helpers/#{name}.js", __dir__))
  end

  def node(*code)
    out, status = Open3.capture2('node', '-', stdin_data: code.join("\n"))
    expect(status).to be_success
    JSON.parse(out)
  end

  def ask(code)
    node(js('tape'), "console.log(JSON.stringify(#{code}))")
  end

  def style(*params)
    ask("tapeStyle(#{params.to_json}.reduce(tapeSgr, {}))")
  end

  def paint(*texts)
    node(
      helper('shell'), helper('color'), "reelOf(...#{texts.to_json})",
      js('tape'), js('shell'), js('theme'), "type('dude ls')", 'tellShown()'
    )
  end

  before do
    found = system('node', '-v', out: File::NULL, err: File::NULL)
    skip 'node is not on this machine' unless found
  end

  {
    '30;48;2;255;215;0' => 'rgb(255, 215, 0)',
    '30;46' => 'rgb(44, 195, 195)',
    '30;42' => 'rgb(63, 196, 95)',
    '30;102' => 'rgb(125, 255, 160)',
    '30;48;5;3' => 'rgb(217, 165, 32)',
    '30;48;5;208' => 'rgb(255, 135, 0)',
    '30;48;5;244' => 'rgb(128, 128, 128)'
  }.each do |params, background|
    it "keeps the box of #{params} with its black text" do
      expect(style(params)).to eq(box.call(background))
    end
  end

  {
    '31' => 'rgb(242, 84, 75)',
    '94' => 'rgb(143, 188, 255)',
    '38;5;10' => 'rgb(125, 255, 160)',
    '38;5;231' => 'rgb(255, 255, 255)',
    '38;2;95;175;255' => 'rgb(95, 175, 255)'
  }.each do |params, color|
    it "keeps the text color of #{params}" do
      expect(style(params)).to eq('color' => color)
    end
  end

  {
    '30;48;2;0;0;95' => box.call('rgb(0, 0, 95)', 'rgb(255, 255, 255)'),
    '37;48;2;255;215;0' => box.call('rgb(255, 215, 0)'),
    '30' => { 'color' => 'rgb(255, 255, 255)' },
    '38;5;232' => { 'color' => 'rgb(255, 255, 255)' },
    '42' => box.call('rgb(63, 196, 95)'),
    '48;5;17' => box.call('rgb(0, 0, 95)', 'rgb(169, 216, 181)')
  }.each do |params, look|
    it "makes the text of #{params} easy to read" do
      expect(style(params)).to eq(look)
    end
  end

  {
    ['0'] => {},
    ['30;42', ''] => {},
    ['30;42', '39'] => box.call('rgb(63, 196, 95)'),
    ['31;42', '49'] => { 'color' => 'rgb(242, 84, 75)' },
    ['1;7;31', '22;27'] => { 'color' => 'rgb(242, 84, 75)' },
    ['1;7'] => {},
    ['38;2;1;2', '48;5'] => {},
    ['38;5;256;48;2;1;2;256'] => {},
    ['?25'] => {}
  }.each do |params, look|
    it "reads #{params.join(' then ').inspect}" do
      expect(style(*params)).to eq(look)
    end
  end

  it 'goes on after a long color' do
    expect(ask("tapeSgr({}, '38;5;1;9;48;2;1;2;3;31')")).to eq(
      'fg' => [242, 84, 75], 'gone' => true, 'bg' => [1, 2, 3]
    )
  end

  it 'keeps each of the 16 named colors readable in both uses' do
    ratios = ask(<<~JS)
      TAPE_NAMED.slice(1).flatMap(hex => [
        tapeContrast(tapeHex(hex), TAPE_PAGE),
        tapeContrast([0, 0, 0], tapeHex(hex))
      ])
    JS
    expect(ratios.min).to be >= 4.5
  end

  it 'keeps a contrast of 4.5 for all text on all boxes of the 256' do
    worst = ask(<<~JS)
      Math.min(...Array.from({ length: 65536 }, (_, i) => {
        const [fg, bg] = [i % 256, i >> 8].map(tapeIndexed);
        return tapeContrast(tapeRead(fg, bg), bg);
      }))
    JS
    expect(worst).to be >= 4.5
  end

  it 'measures against the page and the text of the css' do
    page, text = ask('[TAPE_PAGE, TAPE_TEXT]').map do |rgb|
      format('#%<r>02x%<g>02x%<b>02x', r: rgb[0], g: rgb[1], b: rgb[2])
    end
    expect(css).to include("background: #{page}", "--text: #{text}")
  end

  it 'leaves no one color for all the names in the css' do
    expect(css).not_to match(/\.tape \.[fb]g/)
  end

  it 'puts each name in its own color, and the rest in none' do
    raw = "  dude\r\n  \e[30;48;2;255;215;0mdonny\e[0m \e[30;46mwalter\e[0m"
    expect(paint(raw)).to eq(
      [
        ["  dude\n  ", '', {}], ['donny', '', box.call('rgb(255, 215, 0)')],
        [' ', '', {}], ['walter', '', box.call('rgb(44, 195, 195)')]
      ]
    )
  end

  it 'reads a color cut in two pieces' do
    expect(paint("\e[30;48;2;255", ";215;0mdonny\e[0m")).to eq(
      [['donny', '', box.call('rgb(255, 215, 0)')]]
    )
  end

  it 'keeps the line through a removed name' do
    expect(paint("\e[9mdude\e[29m walter")).to eq(
      [['dude', 'gone', {}], [' walter', '', {}]]
    )
  end

  it 'leaves html in a name as text' do
    expect(paint("\e[31m<b>\"x\"</b>")).to eq(
      [['<b>"x"</b>', '', { 'color' => 'rgb(242, 84, 75)' }]]
    )
  end
end
