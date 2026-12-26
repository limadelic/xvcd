require_relative '../spec_helper'
require 'json'
require 'open3'

describe 'the rail of the book' do
  let(:script) { read('../../docs/theme/book.js') }

  def read(file)
    File.read(File.expand_path(file, __dir__))
  end

  def turn(from, move, phone: false)
    setup = "const START = '##{from}', PHONE = #{phone};\n"
    result = 'console.log(JSON.stringify([location.hash, ...spins]))'
    code = [setup, read('../helpers/reader.js'), script, move, result]
    JSON.parse(Open3.capture2('node', '-', stdin_data: code.join("\n")).first)
  end

  [5, 30, 55].each do |x|
    it "turns nothing with a click at x #{x} in the rail" do
      expect(turn('cover', "click(#{x})")).to eq(['#cover'])
    end
  end

  it 'turns back with a click just after the rail' do
    expect(turn('cover', 'click(56)').first).to eq('#back')
  end

  it 'turns nothing with a click at x 43 in the phone rail' do
    expect(turn('cover', 'click(43)', phone: true)).to eq(['#cover'])
  end

  it 'turns back with a click just after the phone rail' do
    expect(turn('cover', 'click(44)', phone: true).first).to eq('#back')
  end

  it 'turns back with a click on the left page' do
    expect(turn('cover', 'click(100)').first).to eq('#back')
  end

  it 'turns forward with a click on the right page' do
    expect(turn('back', 'click(900)').first).to eq('#cover')
  end

  it 'turns back with a click on the left page on the phone' do
    expect(turn('cover', 'click(100)', phone: true).first).to eq('#back')
  end

  it 'turns nothing with a click on a target outside the book' do
    expect(turn('back', 'click(900, away)')).to eq(['#back'])
  end
end
