require_relative '../spec_helper'

describe 'the tap areas of the contents rows and the next link' do
  let(:theme) { File.expand_path('../../docs/theme', __dir__) }
  let(:book) { File.read(File.join(theme, 'book.css')) }
  let(:matrix) { File.read(File.join(theme, 'matrix.css')) }

  def rule(css, selector)
    css[/^\s*#{Regexp.escape(selector)} \{([^}]*)\}/, 1].to_s
  end

  def reach(body)
    body[/inset: -(\d+)px/, 1].to_f
  end

  let(:row_reach) { reach(rule(book, '#book .contents .text li > a::after')) }
  let(:link_reach) { reach(rule(matrix, '#shell .more a::after')) }

  it 'gives each contents row a tap height of 24 px or more' do
    expect(20.25 + 2 * row_reach).to be >= 24
  end

  it 'keeps the reach of two rows inside the gap between them' do
    expect(2 * row_reach).to be <= 7.2
  end

  it 'gives the matrix next link a tap height of 24 px or more' do
    expect(16 + 2 * link_reach).to be >= 24
  end

  it 'gives the links no padding and no margin of their own' do
    bodies = [
      rule(book, '#book .contents .text li > a'),
      rule(matrix, '#shell .more a')
    ]
    bodies.each { |body| expect(body).not_to match(/padding|margin/) }
  end

  it 'keeps the contents row gap at 7.2 px' do
    expect(rule(book, '.text li')).to include('margin: 0 0 0.45rem')
  end
end
