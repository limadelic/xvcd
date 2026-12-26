require 'timeout'
require 'tmpdir'
require 'xvcd/shell'
require_relative '../support/stand_ins'

RSpec.describe Xvcd::Shell do
  around do |example|
    Dir.mktmpdir do |home|
      saved = ENV.values_at('HOME', 'SHELL')
      ENV['HOME'] = home
      ENV['SHELL'] = '/bin/sh'
      example.run
    ensure
      ENV['HOME'], ENV['SHELL'] = saved
    end
  end

  let(:started) { [] }

  after { started.each(&:stop) }

  def start(folder = Dir.pwd, idle: 60)
    described_class.new(folder, [24, 80], idle: idle).tap { started << _1 }
  end

  def read_match(box, pattern)
    Timeout.timeout(5) do
      text = +''
      text << box.pop.to_s until text.match?(pattern)
      text[pattern, 1]
    end
  end

  def drain(box)
    text = +''
    text << box.pop(timeout: 0.3).to_s until box.empty?
    text
  end

  def gone?(pid)
    Process.kill(0, pid)
    false
  rescue Errno::ESRCH
    true
  end

  it 'starts in its folder with the guide variables and no claude mark' do
    shell = start(Dir.pwd)
    box = shell.attach
    line = 'echo "at=$(pwd)|$DUDE_GUIDE$DUDE_NO_KEYCHAIN|' \
           '[$CLAUDECODE$CLAUDE_CODE_SESSION_ID]"'
    shell.type("#{line}\n")
    expect(read_match(box, /at=(.*\|\d\d\|\[\])/)).to eq "#{Dir.pwd}|11|[]"
  end

  it 'gives a page that comes again the text of the shell' do
    shell = start
    first = shell.attach
    shell.type("echo said-$((1+2))\n")
    read_match(first, /(said-3)/)
    shell.detach(first)
    expect(read_match(shell.attach, /(said-3)/)).to eq 'said-3'
  end

  it 'ends with no page for its idle time, and its children too' do
    shell = start(idle: 0.3)
    box = shell.attach
    shell.type("cat\n")
    Timeout.timeout(5) { sleep 0.05 until shell.busy? }
    pids = shell.send(:ttys)
    shell.detach(box)
    Timeout.timeout(5) { sleep 0.05 while shell.live? }
    expect(pids.map { gone?(_1) }).to all(be true)
  end

  it 'keeps the shell when a page comes back in time' do
    shell = start(idle: 0.5)
    shell.detach(shell.attach)
    box = shell.attach
    shell.type("echo KEPT\n")
    read_match(box, /(KEPT)/)
    expect(shell.live?).to be true
  end

  it 'refuses a page once its end has begun' do
    shell = start
    shell.send(:close_if, shell.instance_variable_get(:@quiet))
    expect(shell.attach).to be_nil
  end

  it 'keeps the replay from a line start when it cuts the text' do
    shell = start
    shell.send(:keep, "x" * Xvcd::Shell::BACK + "\nkeep-me\n")
    expect(drain(shell.attach)).to eq "keep-me\n"
  end

  it 'ends when stopped' do
    shell = start
    shell.attach
    shell.stop
    expect(shell.live?).to be false
  end

  it 'types keys at once into a silent shell that flushes its input' do
    ENV['SHELL'] = StandIns.stand_in(ENV['HOME'], 'flushing', StandIns::FLUSHING)
    shell = start
    box = shell.attach
    shell.type("echo AT-ONCE-$((1+2))\n")
    expect(read_match(box, /(AT-ONCE-3)/)).to eq 'AT-ONCE-3'
  end

  it 'ends a key that waits for a silent shell when the shell stops' do
    ENV['SHELL'] = StandIns.stand_in(ENV['HOME'], 'flushing', StandIns::FLUSHING)
    shell = start
    waiting = Thread.new { shell.type("x\n") rescue :ended }
    Timeout.timeout(5) do
      sleep 0.02 until shell.instance_variable_get(:@tickets) == 1
    end
    shell.stop
    expect(waiting.join(1)).not_to be_nil
    expect(waiting.value).to eq :ended
  end

  it 'gives keys to a start file that holds the terminal, at the limit' do
    stub_const('Xvcd::Foreground::START', 0.5)
    ENV['SHELL'] = StandIns.stand_in(ENV['HOME'], 'program', StandIns::PROGRAM)
    shell = start
    box = shell.attach
    began = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    shell.type("PROGRAM-KEY\n")
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - began).to be < 2
    expect(read_match(box, /(PROGRAM-KEY)/)).to eq 'PROGRAM-KEY'
  end
end
