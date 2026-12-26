require 'socket'
require 'timeout'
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
    expect(run.err.read).to eq "#{NET}\n"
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
