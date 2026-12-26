require_relative '../spec_helper'
require_relative '../helpers/book_js'
require 'json'
require 'open3'

describe 'the loop of the book' do
  let(:script) { BookJs.read('book.js') }

  def read(file)
    File.read(File.expand_path(file, __dir__))
  end

  def turn(from, move, phone: false)
    setup = "const START = '##{from}', PHONE = #{phone};\n"
    result = 'console.log(JSON.stringify([location.hash, ...spins]))'
    code = [setup, read('../helpers/reader.js'), script, move, result]
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  ['click(600)', "key('ArrowRight')", 'swipe(-200)'].each do |move|
    it "goes from the back cover to the front with #{move}" do
      expect(turn('back', move).first).to eq('#cover')
    end

    it "opens the book from the front cover with #{move}" do
      expect(turn('cover', move).first).to eq('#one')
    end
  end

  ['click(400)', "key('ArrowLeft')", 'swipe(200)'].each do |move|
    it "goes from the front cover to the back with #{move}" do
      expect(turn('cover', move).first).to eq('#back')
    end

    it "goes into the book from the back cover with #{move}" do
      expect(turn('back', move).first).to eq('#one')
    end
  end

  it 'lifts the back cover to the reader and lands on the front' do
    expect(turn('back', 'click(600)').drop(1)).to eq(
      ['back 0 90 90 180', 'cover -180 -90 -90 0']
    )
  end

  it 'lifts the front cover to the reader and lands on the back' do
    expect(turn('cover', 'click(400)').drop(1)).to eq(
      ['cover 0 -90 -90 -180', 'back 180 90 90 0']
    )
  end

  it 'loops on the phone too' do
    expect(turn('back', 'click(900)', phone: true)).to eq(
      ['#cover', 'back 0 -90']
    )
  end

  let(:flips) do
    <<~JS
      let phoneNow = PHONE;
      const flips = [];
      globalThis.matchMedia = query => (query.includes('width') ? {
        get matches() { return phoneNow; },
        addEventListener: (_, run) => flips.push(run)
      } : { matches: false, addEventListener() {} });
    JS
  end

  def tablet(from, phones)
    head = "const START = '##{from}', PHONE = true;"
    code = [head, read('../helpers/reader.js'), flips, script]
    code += phones.map { |on| "phoneNow = #{on}; flips.forEach(r => r());" }
    code << 'console.log(JSON.stringify(location.hash))'
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  it 'keeps the topic when the tablet is turned and back' do
    expect(tablet('two', [false, true])).to eq('#two')
    expect(tablet('back', [false, true])).to eq('#back')
  end
end
