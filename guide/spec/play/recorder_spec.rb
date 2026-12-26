require_relative '../spec_helper'
require_relative '../../play/recorder'

describe Play::Recorder do
  Fake = Struct.new(:text, :status) do
    def run(_command) = ['', 0]
    def write(_path, _text) = nil
    def read(_path) = '- tldr: x'
    def session(_name) = 'sid'
    def tape(_command, session: nil) = [[10, text]]
  end

  Local = Class.new(Fake) do
    attr_reader :wrote

    def here(path, text) = @wrote = [path, text]
  end

  def marks(command: 'dude new')
    [{ 'number' => 5, 'topic' => 'New dude', 'command' => command }]
  end

  it 'gives a list of takes for each mark, with dude ls after a change' do
    tapes = described_class.new(Fake.new("made: dude\n", 0), marks).call
    take = { 'topic' => 'New dude', 'pieces' => [[10, "made: dude\n"]] }
    expect(tapes).to eq(
      '5' => [
        take.merge('command' => 'dude new'),
        take.merge('command' => 'dude ls')
      ]
    )
  end

  it 'gives no second dude ls after a dude ls' do
    fake = Fake.new("x\n", 0)
    tapes = described_class.new(fake, marks(command: 'dude ls')).call
    expect(tapes['5'].map { _1['command'] }).to eq(['dude ls'])
  end

  it 'adds no dude ls between a change and the dude ls that follows' do
    text = "dude rm\ndude ls"
    tapes = described_class.new(Fake.new("x\n", 0), marks(command: text)).call
    expect(tapes['5'].map { _1['command'] }).to eq(['dude rm', 'dude ls'])
  end

  it 'fails with the number and the text of a private tape' do
    fake = Fake.new("home is /Users/x\n", 0)
    expect { described_class.new(fake, marks).call }
      .to raise_error(/5: `dude new` has private text/)
  end

  it 'fails when a command exits with an error the mark does not expect' do
    fake = Fake.new("no\n", 1)
    expect { described_class.new(fake, marks).call }
      .to raise_error(/5: `dude new` exits 1/)
  end

  it 'flags a Ruby error and a token as private' do
    expect(described_class.leaks?("x.rb:12:in `go'")).to be(true)
    expect(described_class.leaks?("token sk-abcdefghijkl")).to be(true)
    expect(described_class.leaks?("made: dude")).to be(false)
  end

  it 'prepares a mark with the local that the check prepares' do
    fake = Local.new("x\n", 0)
    described_class.new(fake, riley).call
    local = Play::Check::PLAN['before']['dude local riley']['local']
    expect(fake.wrote).to eq([Play::World::LOCAL, local])
  end

  it 'takes the riley in the session of the dude' do
    fake = Local.new("- riley: ship the demo\n", 0)
    tapes = described_class.new(fake, riley).call
    expect(tapes['31'].first['pieces'])
      .to eq([[10, "- riley: ship the demo\n"]])
  end

  def riley
    [
      {
        'number' => 31, 'topic' => 'Local', 'command' => 'dude local riley',
        'session' => 'dude', 'prepare' => 'dude local riley'
      }
    ]
  end
end
