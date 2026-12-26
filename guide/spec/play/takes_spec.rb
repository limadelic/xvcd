require_relative '../../play/takes'

RSpec.describe Play::Takes do
  let(:two) { %w[dude web] }
  let(:three) { %w[api dude web] }

  let(:names) do
    [
      ['0', []],
      ['5', two], ['6', two], ['8', two], ['9', two],
      ['11', three],
      ['12', three], ['12', three], ['12', three], ['12', three],
      ['13', %w[backend dude web]],
      ['14', three], ['15', three], ['16', three], ['17', three],
      ['22', three], ['22', three], ['24', three],
      ['25', three], ['25', three], ['25', three],
      ['27', three], ['27', three],
      ['35', three], ['35', three]
    ]
  end

  it 'holds each take equal to its printed block, but the excused' do
    expect(described_class.new.faults).to eq []
  end

  it 'holds the exact names that each dude ls prints, per mark' do
    expect(described_class.new.listed).to eq names
  end
end
