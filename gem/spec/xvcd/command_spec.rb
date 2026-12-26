require 'net/http'
require 'socket'
require 'timeout'
require 'tmpdir'
require 'uri'
require_relative '../support/made_up_pages'
require_relative '../support/stand_ins'

RSpec.describe 'the xvcd command' do
  include MadeUpPages

  Run = Struct.new(:pid, :out, :err)
  LINE = 'The guide is open at '
  NET = 'The book comes from the internet. Connect, then run xvcd again.'
  BAD = 'The book did not arrive complete. Run xvcd again later.'
  ARMED = "sh -c 'trap \"\" HUP; echo armed-$((1+1)); exec sleep 1000'\r"

  let(:home) { Dir.mktmpdir }
  let(:stand) { StandIns.open_in(Dir.mktmpdir) }
  let(:opened) { File.join(stand, 'opened') }
  let(:page) { serve_book(MadeUpPages::BOOK) }
  let(:pids) { [] }
  let(:kids) { [] }
  let(:taken) { Queue.new }

  after do
    pids.each { kill(_1) }
    kids.each { kill(_1) }
  end

  def start(args = [], url: page, path: nil)
    out, err = Array.new(2) { IO.pipe }
    pid = spawn_xvcd(args, url, path, out.last, err.last)
    [out, err].each { _1.last.close }
    pids << pid
    Run.new(pid, out.first, err.first)
  end

  def spawn_xvcd(args, url, path, out, err)
    env = StandIns.env(home, stand, url)
    env['PATH'] = path if path
    Process.spawn(
      env, RbConfig.ruby, StandIns::BIN, *args,
      out: out, err: err
    )
  end

  def finish(run)
    Timeout.timeout(15) { Process.wait2(run.pid).last.exitstatus }
  end

  def kill(pid)
    Process.kill('KILL', pid)
  rescue Errno::ESRCH
    nil
  end

  def alive?(pid)
    state = `ps -o stat= -p #{pid}`.strip
    !state.empty? && !state.start_with?('Z')
  end

  def serve_book(body, type = 'text/html')
    door = TCPServer.new('127.0.0.1', 0)
    Thread.new { answer(door, reply(body, type)) }
    "http://127.0.0.1:#{door.addr[1]}/matrix.html"
  end

  def silent_url
    door = TCPServer.new('127.0.0.1', 0)
    Thread.new { taken << door.accept }
    "http://127.0.0.1:#{door.addr[1]}/matrix.html"
  end

  def answer(door, text)
    speak(door.accept, text)
  ensure
    door.close
  end

  def speak(io, text)
    io.each_line.take_while { _1 != "\r\n" }
    io.write(text)
    io.close
  end

  def reply(body, type)
    "HTTP/1.1 200 OK\r\nContent-Type: #{type}\r\n" \
      "Content-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}"
  end

  def closed_url
    door = TCPServer.new('127.0.0.1', 0)
    port = door.addr[1]
    door.close
    "http://127.0.0.1:#{port}/matrix.html"
  end

  def get(url, path, headers = {})
    Net::HTTP.start(url.host, url.port) do |http|
      http.request(Net::HTTP::Get.new(path, headers))
    end
  end

  def enter(url)
    get(url, "/?#{url.query}")['set-cookie'].split(';').first
  end

  def headers(url, cookie)
    {
      'Cookie' => cookie, 'X-Guide-Key' => url.fragment.delete_prefix('key='),
      'Origin' => "http://127.0.0.1:#{url.port}"
    }
  end

  def post(url, cookie, path, body, &block)
    req = Net::HTTP::Post.new(path, headers(url, cookie))
    req.body = body
    Net::HTTP.start(url.host, url.port) do |http|
      http.request(req) { |res| res.read_body(&block) }
    end
  end

  def open_shell(url, cookie)
    out = Queue.new
    Thread.new { run_shell(url, cookie, out) }
    Timeout.timeout(10) { out.pop }
    type_keys(url, cookie)
    seen_in(out, 'ready-2')
  end

  def run_shell(url, cookie, out)
    post(url, cookie, '/run', 'rows=24&cols=80') { out << _1 }
  rescue EOFError, IOError, Errno::ECONNRESET
    nil
  end

  def type_keys(url, cookie)
    keys = URI.encode_www_form(keys: "echo ready-$((1+1))\rcat\r")
    post(url, cookie, '/keys', keys)
  end

  def arm_child(url, cookie)
    out = Queue.new
    Thread.new { run_shell(url, cookie, out) }
    Timeout.timeout(10) { out.pop }
    post(url, cookie, '/keys', URI.encode_www_form(keys: ARMED))
    seen_in(out, 'armed-2')
  end

  def refused?(url)
    TCPSocket.new(url.host, url.port).close
    false
  rescue Errno::ECONNREFUSED, Errno::ECONNRESET
    true
  end

  def seen_in(out, text)
    seen = +''
    Timeout.timeout(10) { seen << out.pop until seen.include?(text) }
  end

  def children
    `ps -axo pid=,ppid=`.split("\n").map { _1.split.map(&:to_i) }
      .group_by(&:last).transform_values { |rows| rows.map(&:first) }
  end

  def tree(pid, kids = children)
    kids.fetch(pid, []).flat_map { [_1, *tree(_1, kids)] }
  end

  it 'opens the page and serves it after the token' do
    run = start
    url = URI(run.out.gets.delete_prefix(LINE).strip)
    Timeout.timeout(10) { sleep 0.05 until File.exist?(opened) }
    expect(File.read(opened)).to eq url.to_s
    cookie = enter(url)
    expect(get(url, '/matrix.html', 'Cookie' => cookie).body)
      .to include 'Hello dude'
    expect(get(url, "/?#{url.query}").code).to eq '403'
    Process.kill('INT', run.pid)
    expect(finish(run)).to eq 0
  end

  %w[INT TERM HUP].each do |name|
    it "ends the server and the shell with its child on #{name}" do
      run = start
      url = URI(run.out.gets.delete_prefix(LINE).strip)
      cookie = enter(url)
      open_shell(url, cookie)
      kids = tree(run.pid)
      expect(kids.size).to be >= 2
      Process.kill(name, run.pid)
      expect(finish(run)).to eq 0
      expect(run.err.read).to eq ''
      Timeout.timeout(5) { sleep 0.05 while kids.any? { alive?(_1) } }
      expect(kids.select { alive?(_1) }).to eq []
    end
  end

  %w[INT TERM HUP].each do |name|
    it "ends the child that ignores HUP when a second #{name} comes" do
      run = start
      url = URI(run.out.gets.delete_prefix(LINE).strip)
      cookie = enter(url)
      arm_child(url, cookie)
      kids.concat(tree(run.pid))
      Process.kill('INT', run.pid)
      Timeout.timeout(10) { sleep 0.05 until refused?(url) }
      Process.kill(name, run.pid)
      expect(finish(run)).to eq 0
      expect(run.err.read).to eq ''
      Timeout.timeout(5) { sleep 0.05 while kids.any? { alive?(_1) } }
      expect(kids.select { alive?(_1) }).to eq []
    end
  end

  it 'exits 0 with no trace on Ctrl-C while the book is fetched' do
    run = start(url: silent_url)
    Timeout.timeout(10) { taken.pop }
    Process.kill('INT', run.pid)
    expect(finish(run)).to eq 0
    expect(run.err.read).to eq ''
  end

  it 'prints the address and goes on when open is missing' do
    run = start(path: '/nonexistent', url: serve_book(MadeUpPages::BOOK))
    url = URI(run.out.gets.delete_prefix(LINE).strip)
    expect(get(url, "/?#{url.query}")['set-cookie']).not_to be_nil
    Process.kill('INT', run.pid)
    expect(finish(run)).to eq 0
    expect(run.err.read).to eq ''
  end

  it 'says no internet, prints no address and exits 1' do
    run = start(url: closed_url)
    expect(run.out.read).to eq ''
    expect(finish(run)).to eq 1
    expect(run.err.read).to eq "#{NET}\n"
  end

  it 'says bad on a page that is not the book and exits 1' do
    run = start(url: serve_book('<p>no book</p>'))
    expect(run.out.read).to eq ''
    expect(finish(run)).to eq 1
    expect(run.err.read).to eq "#{BAD}\n"
  end

  it 'prints the version for --version and -v' do
    %w[--version -v].each do |flag|
      run = start([flag], url: closed_url)
      expect(run.out.read).to eq "xvcd 0.0.1\n"
      expect(finish(run)).to eq 0
    end
  end

  it 'refuses a wrong argument with one line of usage and exit 1' do
    run = start(['--nope'], url: closed_url)
    expect(run.out.read).to eq ''
    expect(finish(run)).to eq 1
    expect(run.err.read).to eq "usage: xvcd [--version]\n"
  end

  it 'refuses to start with no false open first in PATH' do
    expect { StandIns.guard!('/usr/bin:/bin') }
      .to raise_error(RuntimeError, /no false open/)
  end
end
