require_relative '../spec_helper'
require_relative '../../play/keys'
require_relative '../../play/script'

describe Play::Keys do
  def steps(*commands)
    commands.map { Play::Script::Step.new('Eli', 1, _1, nil, false) }
  end

  it 'keys the first of a command bare and the next ones by count' do
    commands = [
      'dude eli global', 'dude on', 'dude eli global', 'dude eli global'
    ]
    expect(described_class.of(steps(*commands))).to eq [
      'dude eli global', 'dude on', 'dude eli global #2', 'dude eli global #3'
    ]
  end
end
