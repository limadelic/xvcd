require 'socket'
require 'timeout'
require 'xvcd/command'
require 'tmpdir'
require_relative '../support/guide_client'
require_relative '../support/made_up_book'
require_relative '../support/made_up_pages'
require_relative '../support/process_tree'
require_relative '../support/stand_ins'
require_relative '../support/xvcd_run'

RSpec.describe 'the xvcd command' do
  include MadeUpPages

  NET = 'The book comes from the internet. Connect, then run xvcd again.'
  BAD = 'The book did not arrive complete. Run xvcd again later.'
  ARMED = "sh -c 'trap \"\" HUP; echo armed-$((1+1)); exec sleep 1000'\r"

  let(:home) { Dir.mktmpdir }
  let(:stand) { StandIns.open_in(Dir.mktmpdir) }
  let(:opened) { File.join(stand, 'opened') }
  let(:page) { MadeUpBook.serve(MadeUpPages::BOOK) }
  let(:pids) { [] }
  let(:kids) { [] }
  let(:taken) { Queue.new }

  after { (pids + kids).each { ProcessTree.kill(_1) } }

  def start(args = [], url: page, path: nil)
    XvcdRun.new(home: home, stand: stand, url: url, args: args, path: path)
      .tap { pids << _1.pid }
  end

  def silent_url
    door = TCPServer.new('127.0.0.1', 0)
    Thread.new { taken << door.accept }
    MadeUpBook.address(door)
  end

  def refused?(url)
    TCPSocket.new(url.host, url.port).close
    false
  rescue Errno::ECONNREFUSED, Errno::ECONNRESET
    true
  end

  def arm(client)
    out = client.open_shell
    client.keys(ARMED)
    client.seen_in(out, 'armed-2')
  end

  it 'opens the page and serves it after the token' do
    run = start
    url = run.address
    Timeout.timeout(10) { sleep 0.05 until File.exist?(opened) }
    expect(File.read(opened)).to eq url.to_s
    client = GuideClient.new(url)
    client.enter
    expect(client.fetch('/matrix.html').body).to include 'Hello dude'
    expect(client.get("/?#{url.query}").code).to eq '403'
    Process.kill('INT', run.pid)
    expect(run.finish).to eq 0
  end

  %w[INT TERM HUP].each do |name|
    it "ends the server and the shell with its child on #{name}" do
      run = start
      client = GuideClient.new(run.address)
      client.enter
      client.open_shell
      client.keys("cat\r")
      kids.concat(ProcessTree.tree(run.pid))
      expect(kids.size).to be >= 2
      Process.kill(name, run.pid)
      expect(run.finish).to eq 0
      expect(run.err.read).to eq ''
      Timeout.timeout(10) do
        sleep 0.05 while kids.any? { ProcessTree.alive?(_1) }
      end
      expect(kids.select { ProcessTree.alive?(_1) }).to eq []
    end
  end

  %w[INT TERM HUP].each do |name|
    it "ends the child that ignores HUP when a second #{name} comes" do
      run = start
      client = GuideClient.new(run.address)
      client.enter
      arm(client)
      kids.concat(ProcessTree.tree(run.pid))
      Process.kill('INT', run.pid)
      Timeout.timeout(10) { sleep 0.05 until refused?(client.url) }
      Process.kill(name, run.pid)
      expect(run.finish).to eq 0
      expect(run.err.read).to eq ''
      Timeout.timeout(10) do
        sleep 0.05 while kids.any? { ProcessTree.alive?(_1) }
      end
      expect(kids.select { ProcessTree.alive?(_1) }).to eq []
    end
  end

  it 'exits 0 with no trace on Ctrl-C while the book is fetched' do
    run = start(url: silent_url)
    Timeout.timeout(10) { taken.pop }
    Process.kill('INT', run.pid)
    expect(run.finish).to eq 0
    expect(run.err.read).to eq ''
  end

  it 'prints the address and goes on when open is missing' do
    run = start(path: '/nonexistent')
    url = run.address
    expect(GuideClient.new(url).enter).not_to be_nil
    Process.kill('INT', run.pid)
    expect(run.finish).to eq 0
    expect(run.err.read).to eq ''
  end

  it 'says no internet, prints no address and exits 1' do
    run = start(url: MadeUpBook.closed)
    expect(run.out.read).to eq ''
    expect(run.finish).to eq 1
    expect(run.err.read).to eq "#{NET} (connect)\n"
  end

  it 'says bad on a page that is not the book and exits 1' do
    run = start(url: MadeUpBook.serve('<p>no book</p>'))
    expect(run.out.read).to eq ''
    expect(run.finish).to eq 1
    expect(run.err.read).to eq "#{BAD}\n"
  end

  it 'prints the version for --version and -v' do
    %w[--version -v].each do |flag|
      run = start([flag], url: MadeUpBook.closed)
      expect(run.out.read).to eq "xvcd 0.0.1\n"
      expect(run.finish).to eq 0
    end
  end

  it 'refuses a wrong argument with one line of usage and exit 1' do
    run = start(['--nope'], url: MadeUpBook.closed)
    expect(run.out.read).to eq ''
    expect(run.finish).to eq 1
    expect(run.err.read).to eq "usage: xvcd [--version]\n"
  end

  it 'refuses to start with no stand-in first in PATH' do
    expect { StandIns.guard!('/usr/bin:/bin') }
      .to raise_error(RuntimeError, /no stand-in/)
  end
end

RSpec.describe 'the container switch of xvcd' do
  include MadeUpPages

  let(:source) { double(call: { line: nil }) }
  let(:pages) { Xvcd::Pages.new(made_up_pages) }
  let(:opener) { double(call: nil) }
  let(:box) do
    double(url: 'http://127.0.0.1:9/?token=t#key=k', call: nil, stop: nil)
  end

  before { allow(Xvcd::Server).to receive(:new).and_return(box) }

  def run(argv)
    Xvcd::Command.new(argv, source: source, opener: opener, pages: pages)
  end

  it 'listens on all addresses at port 1999 and opens no browser' do
    expect { run(['--container']).call }
      .to output(/The guide is open at http:\/\/127.0.0.1:9\//).to_stdout
    expect(Xvcd::Server).to have_received(:new)
      .with(anything, anything, address: '0.0.0.0', port: 1999, here: anything)
    expect(opener).not_to have_received(:call)
  end

  it 'listens on its own port and opens the browser once without the switch' do
    expect { run([]).call }.to output(/The guide is open/).to_stdout
    expect(Xvcd::Server).to have_received(:new).with(anything, anything)
    expect(opener).to have_received(:call)
      .with('http://127.0.0.1:9/?token=t#key=k').once
  end

  it 'says the port is in use in one line and exits 1' do
    allow(Xvcd::Server).to receive(:new).and_raise(Errno::EADDRINUSE)
    expect { expect(run(['--container']).call).to eq 1 }
      .to output("#{Xvcd::Command::BUSY}\n").to_stderr
  end

  it 'refuses the switch with a word after it with the usage and exit 1' do
    expect { expect(run(['--container', 'x']).call).to eq 1 }
      .to output("usage: xvcd [--version]\n").to_stderr
    expect(Xvcd::Server).not_to have_received(:new)
  end
end

RSpec.describe 'the socket of xvcd without the switch' do
  include MadeUpPages

  let(:source) { double(call: { line: nil }) }
  let(:pages) { Xvcd::Pages.new(made_up_pages) }
  let(:opener) { double(call: nil) }
  let(:bound) { Queue.new }

  before do
    allow($stdout).to receive(:puts)
    allow(TCPServer).to receive(:new).and_wrap_original do |make, *args|
      make.call(*args).tap { bound << _1 }
    end
  end

  it 'binds the socket to 127.0.0.1 only' do
    run = Thread.new do
      Xvcd::Command.new([], source: source, opener: opener, pages: pages).call
    end
    door = Timeout.timeout(10) { bound.pop }
    expect(door.local_address.ip_address).to eq '127.0.0.1'
  ensure
    run&.kill&.join
  end
end
