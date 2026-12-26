require_relative '../spec_helper'
require_relative '../helpers/book_js'
require 'json'
require 'open3'

describe 'the keys of the book on the switches' do
  let(:script) { BookJs.read('book.js') }
  let(:helper) { read('../helpers/reader.js') }
  let(:keys) do
    [
      ' ', 'ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'PageUp',
      'PageDown', 'Home', 'End'
    ]
  end

  def read(file)
    File.read(File.expand_path(file, __dir__))
  end

  def press(key, on: 'target', terminal: false)
    code = [
      "const START = '#one', PHONE = false;",
      helper,
      ("document.documentElement.dataset.theme = 'matrix';" if terminal),
      script,
      "const prevented = key(#{key.to_json}, #{on});",
      'console.log(JSON.stringify([location.hash, prevented]));'
    ]
    out = Open3.capture2('node', '-', stdin_data: code.compact.join("\n"))
    JSON.parse(out.first)
  end

  %w[theme].each do |on|
    it "leaves the paper book alone on #{on} with any of the keys" do
      keys.each do |key|
        expect(press(key, on: on)).to eq(['#one', false])
      end
    end

    it "leaves the terminal book alone on #{on} with any of the keys" do
      keys.each do |key|
        expect(press(key, on: on, terminal: true)).to eq(['#one', false])
      end
    end

    it "lets Enter and Space work #{on} as a click" do
      ['Enter', ' '].each do |key|
        expect(press(key, on: on)).to eq(['#one', false])
      end
    end
  end

  it 'turns the paper book on the page with these keys' do
    expect(press('ArrowRight')).to eq(['#back', true])
    expect(press(' ')).to eq(['#back', true])
    expect(press('End')).to eq(['#back', true])
    expect(press('Home')).to eq(['#cover', true])
  end
end
