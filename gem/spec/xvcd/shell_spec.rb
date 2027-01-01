require 'timeout'
require 'tmpdir'
require 'xvcd/prompt'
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

  def until_mark(box, mark)
    Timeout.timeout(5) do
      text = +''
      text << box.pop.to_s until text.end_with?(mark)
      text
    end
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
    stand = StandIns.stand_in(ENV['HOME'], 'flushing', StandIns::FLUSHING)
    ENV['SHELL'] = stand
    shell = start
    box = shell.attach
    shell.type("echo AT-ONCE-$((1+2))\n")
    expect(read_match(box, /(AT-ONCE-3)/)).to eq 'AT-ONCE-3'
  end

  it 'ends a key that waits for a silent shell when the shell stops' do
    stand = StandIns.stand_in(ENV['HOME'], 'flushing', StandIns::FLUSHING)
    ENV['SHELL'] = stand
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

  it 'ends the box with the exit mark when the shell exits by itself' do
    shell = start
    box = shell.attach
    shell.type("exit 3\n")
    expect(read_match(box, /(\e\]777;exit=3\a)/)).to eq "\e]777;exit=3\a"
  end

  it 'ends the box with no exit mark when the server stops it' do
    shell = start
    box = shell.attach
    shell.stop
    Timeout.timeout(5) { sleep 0.05 until box.closed? }
    expect(drain(box)).not_to include '777;exit'
  end

  it 'ends the box it leaves with the taken mark when a new box takes over' do
    shell = start
    first = shell.attach
    shell.attach
    expect(drain(first)).to include "\e]777;taken\a"
  end

  it 'keeps the shell alive and its text in the new box when it is taken' do
    shell = start
    first = shell.attach
    shell.type("echo TAKEN-$((1+2))\n")
    read_match(first, /(TAKEN-3)/)
    second = shell.attach
    expect(read_match(second, /(TAKEN-3)/)).to eq 'TAKEN-3'
    expect(shell.live?).to be true
  end

  it 'ends a full box with the mark after its text when the shell exits' do
    shell = start
    box = shell.attach
    64.times { shell.send(:emit, "chunk\n") }
    shell.type("exit 3\n")
    text = until_mark(box, "\e]777;exit=3\a")
    expect(text.scan('chunk').size).to eq 64
  end

  it 'ends a full box with the mark after its text when a new box takes over' do
    shell = start
    first = shell.attach
    64.times { shell.send(:emit, "chunk\n") }
    shell.attach
    text = until_mark(first, "\e]777;taken\a")
    expect(text.scan('chunk').size).to eq 64
  end

  it 'ends a box with no mark when it is closed with no last word' do
    shell = start
    box = shell.attach
    shell.detach(box)
    expect(drain(box)).not_to include '777'
  end

  def run(prompt, form = {})
    reply = double('reply', done: nil, stream: nil)
    prompt.call({ 'rows' => '24', 'cols' => '80' }.merge(form), nil, reply)
  end

  def shell_of(prompt) = prompt.instance_variable_get(:@shell)

  def pid_of(prompt) = shell_of(prompt).instance_variable_get(:@pid)

  def mute_shell(body = "#!/bin/sh\nexec sleep 600\n")
    ENV['SHELL'] = StandIns.stand_in(ENV['HOME'], 'mute', body)
  end

  it 'starts a new process on a run with fresh and ends the old one' do
    mute_shell
    prompt = Xvcd::Prompt.new
    run(prompt)
    first = shell_of(prompt)
    started << first
    old = pid_of(prompt)
    run(prompt, 'fresh' => '')
    started << shell_of(prompt)
    expect(pid_of(prompt)).not_to eq old
    expect(first.live?).to be false
  end

  it 'keeps the same process on a run with no fresh' do
    prompt = Xvcd::Prompt.new
    run(prompt)
    started << shell_of(prompt)
    old = pid_of(prompt)
    run(prompt)
    expect(pid_of(prompt)).to eq old
  end

  it 'kills a mute shell that ignores HUP and TERM at once on fresh' do
    mute_shell("#!/bin/sh\ntrap '' HUP TERM\nwhile :; do sleep 1; done\n")
    prompt = Xvcd::Prompt.new
    run(prompt)
    first = shell_of(prompt)
    started << first
    Timeout.timeout(5) { sleep 0.05 until first.send(:ttys).size > 1 }
    old = pid_of(prompt)
    began = clock
    run(prompt, 'fresh' => '')
    started << shell_of(prompt)
    expect(clock - began).to be < 1
    expect(pid_of(prompt)).not_to eq old
    expect(first.live?).to be false
  end

  it 'keeps a shell with a quiet program in it on a run with fresh' do
    prompt = Xvcd::Prompt.new
    run(prompt)
    shell = shell_of(prompt)
    started << shell
    old = pid_of(prompt)
    shell.type("sleep 600\n")
    Timeout.timeout(5) { sleep 0.05 until shell.busy? }
    kids = shell.send(:ttys)
    run(prompt, 'fresh' => '')
    expect(pid_of(prompt)).to eq old
    expect(kids.map { gone?(_1) }).to all(be false)
  end

  it 'keeps a shell at its prompt on a run with fresh' do
    prompt = Xvcd::Prompt.new
    run(prompt)
    shell = shell_of(prompt)
    started << shell
    old = pid_of(prompt)
    Timeout.timeout(5) do
      sleep 0.05 until shell.instance_variable_get(:@text).size.positive?
    end
    run(prompt, 'fresh' => '')
    expect(pid_of(prompt)).to eq old
  end

  it 'starts a new process on a run with fresh when the shell is dead' do
    prompt = Xvcd::Prompt.new
    run(prompt)
    shell = shell_of(prompt)
    started << shell
    old = pid_of(prompt)
    shell.stop
    run(prompt, 'fresh' => '')
    started << shell_of(prompt)
    expect(pid_of(prompt)).not_to eq old
  end

  it 'holds a put to a mute shell until a fresh run ends it with 410' do
    stub_const('Xvcd::Foreground::START', 0.2)
    mute_shell
    prompt = Xvcd::Prompt.new
    run(prompt)
    started << shell_of(prompt)
    put = Thread.new { prompt.put('line' => 'mkdir demo') }
    put.report_on_exception = false
    expect(put.join(1)).to be_nil
    expect(shell_of(prompt).instance_variable_get(:@text)).to be_empty
    old = pid_of(prompt)
    run(prompt, 'fresh' => '')
    started << shell_of(prompt)
    expect(pid_of(prompt)).not_to eq old
    expect { put.value }
      .to raise_error(Xvcd::Reject) { |error| expect(error.status).to eq 410 }
  end

  it 'types a put once a silent shell starts its prompt' do
    stub_const('Xvcd::Foreground::START', 0.2)
    mute_shell("#!/bin/sh\nsleep 1\nexec /bin/sh -i\n")
    prompt = Xvcd::Prompt.new
    run(prompt)
    shell = shell_of(prompt)
    started << shell
    Thread.new { prompt.put('line' => 'mkdir demo') }.join(5)
    box = shell.attach
    text = +''
    heard(box, text, '$ ')
    heard(box, text, 'mkdir demo')
    text << drain(box)
    expect(text.scan('mkdir demo').size).to eq 1
    expect(text.index('mkdir demo')).to be > text.index('$ ')
  end

  it 'refuses a put with 409 when a silent shell holds the terminal' do
    stub_const('Xvcd::Foreground::START', 0.2)
    mute_shell("#!/bin/sh\nset -m\nsleep 600\n")
    prompt = Xvcd::Prompt.new
    run(prompt)
    shell = shell_of(prompt)
    started << shell
    Timeout.timeout(5) { sleep 0.05 until shell.busy? }
    began = clock
    expect { prompt.put('line' => 'echo C') }
      .to raise_error(Xvcd::Reject) { |error| expect(error.status).to eq 409 }
    expect(clock - began).to be < 1
  end

  it 'refuses a put with 410 when a silent shell ends during the wait' do
    stub_const('Xvcd::Foreground::START', 0.2)
    mute_shell("#!/bin/sh\nsleep 0.5\nexit 0\n")
    prompt = Xvcd::Prompt.new
    run(prompt)
    started << shell_of(prompt)
    put = Thread.new { prompt.put('line' => 'echo D') }
    put.report_on_exception = false
    expect { Timeout.timeout(5) { put.value } }
      .to raise_error(Xvcd::Reject) { |error| expect(error.status).to eq 410 }
  end

  def page(program)
    StandIns.program_in(ENV['HOME'], 'dude', program)
    prompt = Xvcd::Prompt.new
    shell = prompt.send(:fresh, [24, 80])
    started << shell
    [prompt, shell.attach]
  end

  def typed(prompt, line)
    prompt.put('line' => line)
    prompt.keys('keys' => "\r")
  end

  def clock = Process.clock_gettime(Process::CLOCK_MONOTONIC)

  def marks(box, text, count)
    Timeout.timeout(5) do
      text << box.pop.to_s until text.scan('DUDE-UP').size >= count
    end
  end

  def heard(box, text, word)
    Timeout.timeout(5) { text << box.pop.to_s until text.include?(word) }
  end

  it 'puts again at once after a Ctrl-C when the program ends in 0.5 s' do
    prompt, box = page(StandIns::DUDE_ENDING)
    text = +''
    typed(prompt, 'dude')
    marks(box, text, 1)
    prompt.keys('keys' => "\x03")
    typed(prompt, 'dude')
    marks(box, text, 2)
    expect(text.scan('DUDE-UP').size).to eq 2
  end

  it 'refuses a put after a Ctrl-C while the program lives on' do
    prompt, box = page(StandIns::DUDE_STUBBORN)
    text = +''
    typed(prompt, 'dude')
    marks(box, text, 1)
    prompt.keys('keys' => "\x03")
    began = clock
    expect { typed(prompt, 'echo PUT-LINE') }
      .to raise_error(Xvcd::Reject) { |error| expect(error.status).to eq 409 }
    expect(clock - began).to be < Xvcd::Foreground::START
    expect(drain(box)).not_to include 'PUT-LINE'
  end

  it 'keeps keys at once after a Ctrl-C that a program ignores' do
    prompt, box = page(StandIns::DUDE_READER)
    text = +''
    typed(prompt, 'dude')
    marks(box, text, 1)
    began = clock
    prompt.keys('keys' => "\x03")
    prompt.keys('keys' => "a\r")
    heard(box, text, 'got=a')
    prompt.keys('keys' => "\x03")
    prompt.keys('keys' => "b\r")
    heard(box, text, 'got=b')
    expect(clock - began).to be < Xvcd::Foreground::SETTLE
    expect(text.index('got=a')).to be < text.index('got=b')
  end
end
