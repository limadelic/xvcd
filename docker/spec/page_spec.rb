require 'open3'
require 'timeout'
require_relative 'support/client'
require_relative 'support/image'

PORT = 1999
ORIGIN = "http://127.0.0.1:#{PORT}".freeze
LINK = %r{http://127\.0\.0\.1:#{PORT}/\S+}
NET_LINE = 'The book comes from the internet. Connect, then run xvcd again.'
AGAIN = 'Open it again at'

RSpec.describe 'xvcd --container' do
  before { @ids, @volumes = [], [] }

  after do |example|
    show(@ids) if example.exception
    @ids.each { clean(_1) }
    @volumes.each { Open3.capture2e('docker', 'volume', 'remove', _1) }
  end

  it 'opens the book at the link and refuses what is not the link' do
    with_folder(1234, 1234) do |dir|
      link = link_of(boot(dir, 'page'))
      client = PageClient.new(link, port: PORT)

      expect(link.start_with?(ORIGIN + '/')).to be true
      expect(client.ask('GET', '/matrix.html').code).to eq '403'
      expect(client.ask('GET', '/?token=nope').code).to eq '403'

      client.enter
      page = client.ask('GET', '/matrix.html', 'Cookie' => client.cookie)
      expect(page.code).to eq '200'
      expect(page.body).to include 'Vibe Coding'

      wrong_host = { 'Cookie' => client.cookie, 'Host' => "localhost:#{PORT}" }
      expect(client.ask('GET', '/matrix.html', wrong_host).code).to eq '403'

      evil = client.guard.merge('Origin' => 'http://evil.example')
      size = 'rows=24&cols=80'
      expect(client.ask('POST', '/run', evil, size).code).to eq '403'

      no_key = { 'Cookie' => client.cookie, 'Origin' => ORIGIN }
      expect(client.ask('POST', '/run', no_key, size).code).to eq '403'
    end
  end

  it 'runs a line in its shell and makes the file as the folder owner' do
    with_folder(1234, 1234) do |dir|
      client = PageClient.new(link_of(boot(dir, 'shell')), port: PORT)
      client.enter
      chunks = client.run_shell
      client.settle(chunks)

      keys = %(touch made.txt; ruby -v; dude ls; echo "end=$?"\r)
      expect(client.type(keys).code).to eq '204'
      expect(client.collect(chunks, 'end=0')).to include 'ruby 4.0'
      expect(File.stat(File.join(dir, 'made.txt')).uid).to eq 1234
    end
  end

  it 'ends by itself after one command and a closed page' do
    with_folder(1234, 1234) do |dir|
      id = boot(dir, 'quick')
      client = PageClient.new(link_of(id), port: PORT)
      client.enter
      expect(client.open_here.split[1]).to eq '200'
      chunks = client.run_shell
      client.settle(chunks)

      expect(client.type(%(echo "quick=$((20+1))"\r)).code).to eq '204'
      expect(client.collect(chunks, 'quick=21')).to include 'quick=21'
      client.close_run
      closed = now

      expect(Timeout.timeout(90) { wait_for(id) }).to eq 0
      expect(now - closed).to be_between(55, 90)
      expect(running?(id)).to be false
    end
  end

  it 'runs with no page until one is open, then ends 55 to 90 s after' do
    with_folder(1234, 1234) do |dir|
      with_folder(1234, 1234) do |bare_dir|
        began = now
        bare = boot(bare_dir, 'bare', publish: false)
        docker(dir, 'touch', 'kept.txt')

        guided = boot(dir, 'guided')
        client = PageClient.new(link_of(guided), port: PORT)
        client.enter
        expect(client.open_here.split[1]).to eq '200'
        closed = now

        expect(Timeout.timeout(90) { wait_for(guided) }).to eq 0
        expect(now - closed).to be_between(55, 90)
        expect(File.exist?(File.join(dir, 'kept.txt'))).to be true
        expect(volume?(volume_of('guided'))).to be true

        sleep [70 - (now - began), 0].max
        expect(running?(bare)).to be true
      end
    end
  end

  it 'ends with 0 in under 10 seconds on docker stop' do
    with_folder(1234, 1234) do |dir|
      id = boot(dir, 'stop')
      link_of(id)

      began = now
      _out, _err, status = Open3.capture3('docker', 'stop', id)
      expect(status).to be_success
      expect(now - began).to be < 10
      expect(exit_of(id)).to eq 0
    end
  end

  it 'ends with 0 in under 10 seconds on Ctrl-C' do
    with_folder(1234, 1234) do |dir|
      id = boot(dir, 'ctrlc')
      link_of(id)

      began = now
      sent = Open3.capture3('docker', 'kill', '--signal', 'INT', id)
      expect(sent.last).to be_success
      expect(Timeout.timeout(10) { wait_for(id) }).to eq 0
      expect(now - began).to be < 10
    end
  end

  it 'says one line and exits 1 with no network' do
    with_folder(1234, 1234) do |dir|
      id = boot(dir, 'offline', publish: false, flags: %w[--network none])

      expect(Timeout.timeout(60) { wait_for(id) }).to eq 1
      expect(logs(id)).to eq "#{NET_LINE} (name lookup)\n"
    end
  end

  it 'stays while something runs and opens again' do
    with_folder(1234, 1234) do |dir|
      id = boot(dir, 'stays')
      client = PageClient.new(link_of(id), port: PORT)
      client.enter
      chunks = client.run_shell
      client.settle(chunks)

      keys = %(setsid -f sleep 110; echo "end=$?"\r)
      expect(client.type(keys).code).to eq '204'
      expect(client.collect(chunks, 'end=0')).to include 'end=0'
      sleep_ends = now + 110
      expect(client.open_here.split[1]).to eq '200'
      client.close_run

      again = wait_again(id)
      expect(logs(id).scan(AGAIN).size).to eq 1
      expect(running?(id)).to be true

      expect(client.ask('GET', '/matrix.html', 'Cookie' => client.cookie).code)
        .to eq '200'
      back = client.run_shell
      client.settle(back)
      expect(client.type(%(echo "back=$((40+2))"\r)).code).to eq '204'
      expect(client.collect(back, 'back=42')).to include 'back=42'
      client.close_run
      last_close = now

      fresh = PageClient.new(again, port: PORT)
      fresh.enter
      expect(fresh.ask('GET', '/matrix.html', 'Cookie' => fresh.cookie).code)
        .to eq '200'
      expect(PageClient.new(again, port: PORT).visit.code).to eq '403'

      limit = [sleep_ends, last_close + 60].max + 20 - now
      expect(Timeout.timeout(limit) { wait_for(id) }).to eq 0
    end
  end

  def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)

  def volume_of(tag) = "xvcd-page-#{Process.pid}-#{tag}"

  def boot(folder, tag, publish: true, flags: [])
    @volumes << volume_of(tag)
    out, err, status = Open3.capture3(
      *run_args(folder, tag, publish, flags)
    )
    expect(status).to be_success, err
    out.strip.tap { @ids << _1 }
  end

  def run_args(folder, tag, publish, flags)
    [
      'docker', 'run', '-d', '--init', *publish_flags(publish), *flags,
      '-v', "#{folder}:/work",
      '-v', "#{volume_of(tag)}:/home/reader/.claude",
      IMAGE
    ]
  end

  def publish_flags(publish)
    publish ? ['-p', "127.0.0.1:#{PORT}:#{PORT}"] : []
  end

  def clean(id)
    Open3.capture2e('docker', 'stop', id)
    Open3.capture2e('docker', 'container', 'remove', id)
  end

  def show(ids)
    ids.each { puts visible(logs(_1)) }
  end

  def visible(text) = text.lines.reject { _1.include?('token=') }.join

  def logs(id) = Open3.capture2e('docker', 'logs', id).first

  def link_of(id)
    Timeout.timeout(120) { wait_log(id, 'link') { _1[LINK] } }
  end

  def wait_again(id)
    Timeout.timeout(100) do
      wait_log(id, 'again line') { _1[/#{AGAIN} (\S+)/, 1] }
    end
  end

  def wait_log(id, what, &find)
    loop do
      found = look(id, what, &find)
      return found if found

      sleep 0.2
    end
  end

  def look(id, what)
    alive, text = running?(id), logs(id)
    found = yield text
    return found if found

    raise "no #{what}, container stopped:\n#{visible(text)}" unless alive
  end

  def wait_for(id) = Open3.capture2('docker', 'wait', id).first.to_i

  def exit_of(id)
    Open3.capture2('docker', 'inspect', '-f', '{{.State.ExitCode}}', id)
      .first.to_i
  end

  def running?(id)
    Open3.capture2('docker', 'inspect', '-f', '{{.State.Running}}', id)
      .first.strip == 'true'
  end

  def volume?(name)
    Open3.capture2e('docker', 'volume', 'inspect', name).last.success?
  end
end
