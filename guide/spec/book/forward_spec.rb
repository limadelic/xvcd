require_relative '../spec_helper'
require_relative '../../book/forward'
require_relative '../../book/name'
require_relative '../../book/version'

describe Book::Forward do
  let(:name) { Book::Name.new("# The Guide\n") }

  def html(version)
    described_class.new(name, Book::Version.new(version)).html
  end

  it 'leads the first page to the root and keeps the place' do
    expect(html('clear')).to include(
      "location.replace('../' + location.search + location.hash)"
    )
  end

  it 'leads the other page to its own file' do
    expect(html('poignant')).to include("'../poignant.html'")
  end
end
