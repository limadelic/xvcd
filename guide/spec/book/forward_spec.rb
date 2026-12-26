require_relative '../spec_helper'
require_relative '../../book/forward'
require_relative '../../book/name'

describe Book::Forward do
  let(:name) { Book::Name.new("# The Guide\n") }

  def html(target)
    described_class.new(name, target).html
  end

  it 'leads the first page to the root and keeps the place' do
    expect(html('../')).to include(
      "location.replace('../' + location.search + location.hash)"
    )
  end

  it 'leads the other page to its own file' do
    expect(html('../matrix.html')).to include("'../matrix.html'")
  end
end
