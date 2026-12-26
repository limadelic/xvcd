require_relative '../spec_helper'
require_relative '../helpers/book_js'
require 'json'
require 'open3'

describe 'the size of a page text that does not fit' do
  let(:script) { BookJs.read('book.js') }

  def read(file)
    File.read(File.expand_path(file, __dir__))
  end

  def size(css, fits, phone: true, turn: false)
    code = [
      "const START = '#one', PHONE = #{phone};",
      read('../helpers/reader.js'),
      'let phoneNow = PHONE; const flips = [];',
      "globalThis.matchMedia = query => (query.includes('width') ? {",
      '  get matches() { return phoneNow; },',
      '  addEventListener: (_, run) => flips.push(run)',
      '} : { matches: false, addEventListener() {} });',
      "globalThis.getComputedStyle = () => ({ fontSize: '#{css}px' });",
      'pages.forEach(p => {',
      "  const text = p.querySelector('.text');",
      "  p.querySelector = query => (query.endsWith('.text') ? text : null);",
      "  text.style = { fontSize: '' };",
      '  text.querySelectorAll = () => [];',
      '  text.clientHeight = 100;',
      "  const px = () => parseFloat(text.style.fontSize || '#{css}');",
      "  const high = () => (px() <= #{fits} ? 100 : 200);",
      "  Object.defineProperty(text, 'scrollHeight', { get: high });",
      '});',
      script,
      ('phoneNow = false; flips.forEach(r => r());' if turn),
      "const one = pages.find(p => p.id === 'one');",
      "console.log(JSON.stringify(one.querySelector('.text').style.fontSize));"
    ].compact.join("\n")
    JSON.parse(Open3.capture2('node', '-', stdin_data: code).first)
  end

  it 'steps a phone text from 16.5 px down to 13 px' do
    expect(size(17, 0)).to eq('13px')
  end

  it 'stops a phone text at the first size that fits' do
    expect(size(17, 15)).to eq('15px')
  end

  it 'starts a tablet text at 21.5 px' do
    expect(size(22, 21.5)).to eq('21.5px')
  end

  it 'ends a tablet text at no less than 22 * 13 / 17 px' do
    expect(size(22, 0)).to eq('17px')
  end

  it 'sets no size on the desktop' do
    expect(size(56, 0, phone: false)).to eq('')
  end

  it 'clears the size when the tablet is turned to the side' do
    expect(size(22, 0, turn: true)).to eq('')
  end
end
