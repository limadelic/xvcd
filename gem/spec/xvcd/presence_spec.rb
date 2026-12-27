require 'timeout'
require 'xvcd/presence'

RSpec.describe Xvcd::Presence do
  let(:ended) { Queue.new }
  let(:here) { described_class.new(idle: 0.1) { ended << true } }

  def quiet = sleep(0.3) && ended.empty?

  def ends = Timeout.timeout(5) { ended.pop }

  it 'does not end before the first page came' do
    expect(quiet).to be true
  end

  it 'ends after the last page left' do
    here.enter
    here.leave
    expect(ends).to be true
  end

  it 'waits for idle before it ends' do
    here.enter
    here.leave
    expect(ended).to be_empty
    expect(ends).to be true
  end

  it 'lets a page come back in time and cancels the end' do
    here.enter
    here.leave
    here.enter
    expect(quiet).to be true
    here.leave
    expect(ends).to be true
  end

  it 'does not end while one of two pages stays' do
    here.enter
    here.enter
    here.leave
    expect(quiet).to be true
    here.leave
    expect(ends).to be true
  end

  it 'does not end by an old timer after two quick leaves and returns' do
    here.enter
    here.leave
    here.enter
    here.leave
    here.enter
    expect(quiet).to be true
  end

  it 'calls the block one time only' do
    here.enter
    here.leave
    expect(ends).to be true
    expect(quiet).to be true
  end

  describe 'held by others' do
    let(:held) { [true] }
    let(:kept) { Queue.new }
    let(:here) do
      described_class.new(
        idle: 0.1, every: 0.1, held: -> { held.first },
        kept: -> { kept << true }
      ) { ended << true }
    end

    it 'does not end while others hold it' do
      here.enter
      here.leave
      expect(quiet).to be true
    end

    it 'ends once the others are gone' do
      here.enter
      here.leave
      held[0] = false
      expect(ends).to be true
      expect(quiet).to be true
    end

    it 'calls kept once for each close while held' do
      here.enter
      here.leave
      sleep 0.3
      expect(kept.size).to eq 1
      here.enter
      here.leave
      sleep 0.3
      expect(kept.size).to eq 2
    end

    it 'does not end when a page opens during the question' do
      asked = false
      here = nil
      here = described_class.new(
        idle: 0.1,
        held: lambda do
          here.enter unless asked
          asked = true
          false
        end
      ) { ended << true }
      here.enter
      here.leave
      expect(quiet).to be true
      here.leave
      expect(ends).to be true
    end

    it 'does not call kept at the first look' do
      steps = [-> { true }, -> { false }]
      here = described_class.new(
        idle: 0.1, every: 0.1,
        held: -> { steps.shift.call }, kept: -> { kept << true }
      ) do
        ended << true
      end
      here.enter
      here.leave
      expect(ends).to be true
      expect(kept).to be_empty
    end

    it 'does not call kept when a page opened in the question' do
      here = nil
      steps = [-> { true }, lambda { here.enter; true }, -> { false }]
      here = described_class.new(
        idle: 0.1, every: 0.1,
        held: -> { steps.shift.call }, kept: -> { kept << true }
      ) do
        ended << true
      end
      here.enter
      here.leave
      expect(quiet).to be true
      expect(kept).to be_empty
      here.leave
      expect(ends).to be true
    end
  end
end
