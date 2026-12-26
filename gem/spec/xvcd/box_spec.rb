require 'xvcd/box'

RSpec.describe Xvcd::Box do
  it 'keeps the last word of the first close when it closes again' do
    box = Xvcd::Box.new(4)
    box.close('bye')
    box.close
    expect(box.pop).to eq 'bye'
  end
end
