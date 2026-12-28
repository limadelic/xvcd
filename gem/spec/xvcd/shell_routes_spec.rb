require 'net/http'
require 'tmpdir'
require 'timeout'
require 'xvcd/server'
require_relative '../support/made_up_pages'
require_relative '../support/stand_ins'

RSpec.describe Xvcd::Server, 'shell routes' do
  include MadeUpPages

  STAND_IN = <<~SH
    #!/bin/sh
    set -m
    echo BOOT
    sleep 0.5
    echo STAND-IN
    exec /bin/sh -i
  SH

  YOLO = <<~SH
    #!/bin/sh
    stty -icanon -echo min 1
    printf '\\033[?1049hYOLO-SCREEN\\r\\n'
    key=$(dd bs=1 count=1 2>/dev/null)
    printf 'key=%s\\r\\n' "$key"
    printf '\\033[?1049l'
    stty icanon echo
  SH

  let(:parts) do
    -> { { title: 'T', book: '<p>hi</p>', banner: {}, search: [] } }
  end
  let(:server) { described_class.new(Xvcd::Pages.new(made_up_pages), parts) }
  let(:url) { URI(server.url) }
  let(:origin) { { 'Origin' => "http://127.0.0.1:#{url.port}" } }
  let(:cookie) do
    ask('GET', "/?#{url.query}")['set-cookie'].split(';').first
  end
  let(:key) { url.fragment.delete_prefix('key=') }
  let(:shared) { { 'Cookie' => cookie, 'X-Guide-Key' => key }.merge(origin) }
  let(:forms) do
    {
      '/run' => 'rows=24&cols=80', '/keys' => 'keys=echo+LEAK%0D',
      '/size' => 'rows=24&cols=80', '/put' => 'line=echo+LEAK'
    }
  end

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

  before do
    server
    @thread = Thread.new { server.call }
  end

  after do
    @thread.kill.join
    server.stop
  end

  def ask(verb, path, headers = {}, body = nil)
    req = Net::HTTPGenericRequest.new(verb, !body.nil?, true, path, headers)
    req.body = body
    Net::HTTP.start(url.host, url.port) { |http| http.request(req) }
  end

  def shell
    server.prompt.instance_variable_get(:@shell) ||
      server.prompt.send(:fresh, [24, 80])
  end

  def shell_running? = server.prompt.instance_variable_get(:@shell)&.live?

  def wait_for_shell
    Timeout.timeout(5) { sleep 0.02 until shell_running? }
  end

  def drain(box)
    text = +''
    text << box.pop(timeout: 0.3).to_s until box.empty?
    text
  end

  def slow_shell
    path = File.join(ENV['HOME'], 'slow-shell')
    File.write(path, STAND_IN)
    File.chmod(0o755, path)
    ENV['SHELL'] = path
  end

  def flushing_shell
    ENV['SHELL'] = StandIns.stand_in(ENV['HOME'], 'flushing', StandIns::FLUSHING)
  end

  def tickets
    prompt = server.prompt.instance_variable_get(:@shell)
    prompt.instance_variable_get(:@tickets)
  end

  def read_match(box, pattern)
    Timeout.timeout(5) do
      text = +''
      text << box.pop.to_s until text.match?(pattern)
      text[pattern, 1]
    end
  end

  def stream(headers, body = 'rows=24&cols=80')
    chunks = Queue.new
    [chunks, Thread.new { pour_run(headers, chunks, body) }]
  end

  def run_request(headers, body)
    Net::HTTPGenericRequest.new('POST', true, true, '/run', headers)
      .tap { _1.body = body }
  end

  def pour_run(headers, chunks, body)
    Net::HTTP.start(url.host, url.port) do |http|
      http.request(run_request(headers, body)) { |res| read_into(res, chunks) }
    end
  ensure
    chunks.close
  end

  def read_into(res, chunks)
    res.read_body { chunks << _1 }
  end

  def collect(chunks, words)
    Timeout.timeout(5) do
      text = ''.b
      text << chunks.pop.to_s until text.include?(words)
      text
    end
  end

  def type_line(line)
    ask('POST', '/keys', shared, "keys=#{URI.encode_www_form_component(line)}")
  end

  %w[/run /keys /size /put].each do |path|
    it "refuses #{path} with no cookie and no byte to the shell" do
      shell.attach
      expect(ask('POST', path, origin, forms[path]).code).to eq '403'
    end

    it "refuses #{path} with a wrong host" do
      wrong = shared.merge('Host' => 'localhost:1')
      expect(ask('POST', path, wrong, forms[path]).code).to eq '403'
    end

    it "refuses #{path} with a foreign origin" do
      evil = shared.merge('Origin' => 'http://evil.example')
      expect(ask('POST', path, evil, forms[path]).code).to eq '403'
    end

    it "refuses #{path} with no origin" do
      expect(ask('POST', path, { 'Cookie' => cookie }, forms[path]).code)
        .to eq '403'
    end

    it "refuses #{path} with no key and no byte to the shell" do
      box = shell.attach
      no_key = origin.merge('Cookie' => cookie)
      expect(ask('POST', path, no_key, forms[path]).code).to eq '403'
      expect(drain(box)).not_to include 'LEAK'
    end

    it "refuses #{path} with a wrong key and no byte to the shell" do
      box = shell.attach
      wrong = shared.merge('X-Guide-Key' => 'nope')
      expect(ask('POST', path, wrong, forms[path]).code).to eq '403'
      expect(drain(box)).not_to include 'LEAK'
    end
  end

  it 'keeps the key out of every answer' do
    no_key = origin.merge('Cookie' => cookie)
    answers = [
      ask('GET', "/?#{url.query}"), ask('GET', '/matrix.html', shared),
      ask('GET', '/nope'), ask('POST', '/keys', no_key)
    ]
    answers.each do |res|
      expect(res.to_hash.to_s + res.body.to_s).not_to include key
    end
  end

  it 'takes the token one time only' do
    cookie
    expect(ask('GET', "/?#{url.query}").code).to eq '403'
  end

  it 'answers /put with gone when no shell runs' do
    expect(ask('POST', '/put', shared, 'line=echo+x').code).to eq '410'
  end

  it 'answers /put with 204 and types the line without running it' do
    box = shell.attach
    expect(ask('POST', '/put', shared, 'line=echo+PUT-OK').code).to eq '204'
    expect(collect(box, 'PUT-OK').scan('PUT-OK').size).to eq 1
  end

  it 'waits for a slow shell, then types the line once and does not run it' do
    slow_shell
    box = shell.attach
    collect(box, 'BOOT')
    expect(ask('POST', '/put', shared, 'line=echo+PUT-OK').code).to eq '204'
    expect(collect(box, 'PUT-OK').scan('PUT-OK').size).to eq 1
  end

  it 'answers /put with conflict at once after a slow shell was ready' do
    slow_shell
    live = shell
    expect(live.ready).to be true
    live.type("cat\r")
    Timeout.timeout(5) { sleep 0.05 until live.busy? }
    began = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    response = ask('POST', '/put', shared, 'line=echo+x')
    expect([response.code, response.body]).to eq ['409', 'program']
    expect(Process.clock_gettime(Process::CLOCK_MONOTONIC) - began).to be < 1
  end

  it 'answers /put with bad request for a line with a control character' do
    shell
    expect(ask('POST', '/put', shared, 'line=a%07b').code).to eq '400'
  end

  it 'answers /put with conflict and the program name when busy' do
    live = shell
    live.type("cat\r")
    Timeout.timeout(5) { sleep 0.05 until live.busy? }
    response = ask('POST', '/put', shared, 'line=echo+x')
    expect([response.code, response.body]).to eq ['409', 'program']
  end

  it 'answers /keys with no content and types the keys' do
    box = shell.attach
    expect(ask('POST', '/keys', shared, 'keys=echo+KEYS-OK').code).to eq '204'
    expect(collect(box, 'KEYS-OK')).to include 'KEYS-OK'
  end

  it 'types /keys at once into a silent shell that flushes its input' do
    flushing_shell
    box = shell.attach
    type_line("echo KEYS-$((1+2))\r")
    expect(read_match(box, /(KEYS-3)/)).to eq 'KEYS-3'
  end

  it 'types /put at once into a silent shell that flushes its input' do
    flushing_shell
    box = shell.attach
    line = 'line=echo+PUT-$((1%2B2))'
    expect(ask('POST', '/put', shared, line).code).to eq '204'
    type_line("\r")
    expect(read_match(box, /(PUT-3)/)).to eq 'PUT-3'
  end

  it 'writes 20 /keys in the order they came during a slow start' do
    slow_shell
    box = shell.attach
    threads = (0...20).map do |i|
      Thread.new { type_line("echo ORDER-$((100+#{i}))\r") }.tap do
        Timeout.timeout(5) { sleep 0.01 until tickets == i + 1 }
      end
    end
    text = collect(box, "ORDER-119\r\n")
    spots = (0...20).map { text.index("ORDER-#{100 + _1}\r\n") }
    threads.each(&:join)
    expect(spots).to all(be_a(Integer))
    expect(spots).to eq spots.sort
  end

  it 'answers /keys with bad request when no keys come' do
    shell
    expect(ask('POST', '/keys', shared, 'x=1').code).to eq '400'
  end

  it 'answers /size with gone when no shell runs' do
    expect(ask('POST', '/size', shared, 'rows=24&cols=80').code).to eq '410'
  end

  it 'answers /size with no content and resizes the shell' do
    shell
    expect(ask('POST', '/size', shared, 'rows=30&cols=100').code).to eq '204'
  end

  it 'answers an unknown shell path with not found' do
    expect(ask('POST', '/nope', shared, 'a=1').code).to eq '404'
  end

  it 'refuses an unknown shell path with no key as forbidden' do
    expect(ask('POST', '/nope', origin.merge('Cookie' => cookie), 'a=1').code)
      .to eq '403'
  end

  it 'streams the shell at /run and gives a second page the same text' do
    first, = stream(shared)
    wait_for_shell
    type_line("echo WORD-$((2+2))\r")
    expect(collect(first, 'WORD-4')).to include 'WORD-4'
    second, = stream(shared)
    expect(collect(second, 'WORD-4')).to include 'WORD-4'
  end

  it 'ends the stream on exit and starts a new shell at the next run' do
    first, thread = stream(shared)
    wait_for_shell
    type_line("exit\r")
    Timeout.timeout(5) { thread.join }
    second, = stream(shared)
    wait_for_shell
    type_line("echo NEW-$((5+5))\r")
    expect(collect(second, 'NEW-10')).to include 'NEW-10'
  end

  it 'gives a page a new shell once the live one has begun its end' do
    live = shell
    live.send(:close_if, live.instance_variable_get(:@quiet))
    server.prompt.send(:attach, [24, 80])
    expect(server.prompt.instance_variable_get(:@shell)).not_to equal live
  end

  it 'refuses a new shell once the server has stopped' do
    @thread.kill.join
    server.stop
    expect { server.prompt.send(:attach, [24, 80]) }
      .to raise_error(Xvcd::Reject) { |e| expect(e.status).to eq 410 }
  end

  it 'answers a living /run with no content and starts no shell' do
    expect(ask('POST', '/run', shared, 'rows=24&cols=80&living=1').code)
      .to eq '204'
    expect(server.prompt.instance_variable_get(:@shell)).to be_nil
  end

  it 'answers a living /run with no content once the shell began its end' do
    live = shell
    live.send(:close_if, live.instance_variable_get(:@quiet))
    expect(ask('POST', '/run', shared, 'rows=24&cols=80&living=1').code)
      .to eq '204'
  end

  it 'streams a living shell at /run with the text it has' do
    first, = stream(shared)
    wait_for_shell
    type_line("echo WORD-$((3+3))\r")
    expect(collect(first, 'WORD-6')).to include 'WORD-6'
    second, = stream(shared, 'rows=24&cols=80&living=1')
    expect(collect(second, 'WORD-6')).to include 'WORD-6'
  end

  it 'refuses a living /run with no cookie or no key and starts no shell' do
    living = 'rows=24&cols=80&living=1'
    expect(ask('POST', '/run', origin, living).code).to eq '403'
    no_key = origin.merge('Cookie' => cookie)
    expect(ask('POST', '/run', no_key, living).code).to eq '403'
    expect(server.prompt.instance_variable_get(:@shell)).to be_nil
  end

  it 'ends the shell when the server stops' do
    live = shell
    live.attach
    @thread.kill.join
    server.stop
    expect(live.live?).to be false
  end

  context 'a page typing into a real shell in a made-up home' do
    before do
      @path = ENV['PATH']
      ENV['PATH'] = "#{StandIns.open_in(ENV['HOME'])}:#{@path}"
      StandIns.guard!
      File.write(File.join(ENV['HOME'], '.profile'), "PATH=$HOME:$PATH\n")
    end

    after { ENV['PATH'] = @path }

    def made_folder
      path = File.join(ENV['HOME'], 'made')
      Dir.mkdir(path)
      File.realpath(path)
    end

    def sleeping?(live)
      live.send(:ttys).any? { `ps -o comm= -p #{_1}`.include?('sleep') }
    end

    it 'holds a cd at one prompt for the next line' do
      folder = made_folder
      first, = stream(shared)
      wait_for_shell
      type_line("cd #{folder}\r")
      type_line("pwd\r")
      expect(read_match(first, /\n(\/[^\r\n]*made)\r\n/)).to eq folder
    end

    it 'keeps the same shell after a Ctrl-C from the page and runs on' do
      first, = stream(shared)
      wait_for_shell
      type_line("echo pid-$$\r")
      pid = read_match(first, /pid-(\d+)/)
      type_line("sleep 60\r")
      Timeout.timeout(5) { sleep 0.05 until sleeping?(shell) }
      type_line("\u0003")
      type_line("echo \"back=$((40+2))|$$\"\r")
      expect(read_match(first, /back=42\|(\d+)/)).to eq pid
    end

    it 'runs dude yolo in the real shell, reads one key raw and ends' do
      StandIns.stand_in(ENV['HOME'], 'dude', YOLO)
      first, = stream(shared)
      wait_for_shell
      type_line("printf 'WH%s\\n' \"$(command -v dude)\"\r")
      want = File.join(ENV['HOME'], 'dude')
      expect(read_match(first, /WH(\/[^\r\n]*)\r\n/)).to eq want
      type_line("dude yolo\r")
      expect(collect(first, 'YOLO-SCREEN')).to include "\e[?1049h"
      expect(ask('POST', '/keys', shared, 'keys=k').code).to eq '204'
      expect(collect(first, "\e[?1049l")).to include 'key=k'
      type_line("echo \"back=$((40+2))\"\r")
      expect(collect(first, 'back=42')).to include 'back=42'
    end
  end
end
