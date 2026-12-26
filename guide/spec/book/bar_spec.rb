require_relative '../spec_helper'
require_relative '../helpers/book_js'
require 'json'
require 'open3'

describe 'the bars and the ground of the book' do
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

  [5, 30, 55, 56].each do |x|
    it "turns nothing with a click at x #{x} on the ground beside the cover" do
      expect(turn('cover', "click(#{x})")).to eq(['#cover'])
    end
  end

  it 'turns nothing with a click beside the cover on the right' do
    expect(turn('cover', 'click(900)')).to eq(['#cover'])
  end

  it 'turns nothing with a click at x 10 in the phone margin' do
    expect(turn('cover', 'click(10)', phone: true)).to eq(['#cover'])
  end

  it 'turns back with a click at x 20 on the phone paper' do
    expect(turn('cover', 'click(20)', phone: true).first).to eq('#back')
  end

  it 'turns back with a click on the left page' do
    expect(turn('cover', 'click(400)').first).to eq('#back')
  end

  it 'turns forward with a click on the right page' do
    expect(turn('back', 'click(600)').first).to eq('#cover')
  end

  it 'turns back with a click on the left page on the phone' do
    expect(turn('cover', 'click(100)', phone: true).first).to eq('#back')
  end

  it 'turns nothing with a click on a target outside the book' do
    expect(turn('back', 'click(600, away)')).to eq(['#back'])
  end
end
