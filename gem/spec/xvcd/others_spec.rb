require 'xvcd/others'

RSpec.describe Xvcd::Others do
  def others(rows) = described_class.new(lines: -> { rows })

  it 'is false with only this process' do
    expect(others([[Process.pid, 'S']]).any?).to be false
  end

  it 'is true with one more process' do
    expect(others([[Process.pid, 'S'], [1, 'S']]).any?).to be true
  end

  it 'is false with a zombie alone' do
    expect(others([[Process.pid, 'S'], [2, 'Z']]).any?).to be false
  end

  it 'is true when ps fails' do
    expect(others(-> { raise Errno::ENOENT }).any?).to be true
  end

  it 'is true with a sleeping child of this process' do
    pid = Process.spawn('sleep', '30', pgroup: true)
    expect(described_class.new.any?).to be true
  ensure
    Process.kill('KILL', pid)
    Process.wait(pid)
  end
end
