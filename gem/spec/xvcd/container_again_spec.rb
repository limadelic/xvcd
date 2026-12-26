require 'tmpdir'
require 'timeout'
require 'uri'
require 'xvcd/command'
require_relative '../support/guide_client'
require_relative '../support/process_tree'

RSpec.describe 'xvcd --container prints a new link after a close' do
  let(:lib) { File.expand_path('../../lib', __dir__) }
  let(:home) { Dir.mktmpdir }
  let(:busy) { File.join(home, 'busy') }
  let(:pids) { [] }
  let(:script) do
    <<~RUBY
      require 'xvcd/command'
      book = { title: 'T', book: '<p>hi</p>', banner: {}, search: [] }
      flag = '#{busy}'
      lines = -> { File.read(flag).empty? ? [] : [[1, 'S']] }
      others = Xvcd::Others.new(lines: lines)
      exit Xvcd::Command.new(['--container'], source: -> { book },
        at: { address: '127.0.0.1', port: 0 }, wait: 0.2, others: others).call
    RUBY
  end

  let(:cmd) { [RbConfig.ruby, '-I', lib, '-e', script] }

  after do
    pids.each { |pid| ProcessTree.tree(pid).each { ProcessTree.kill(_1) } }
    pids.each { ProcessTree.kill(_1) }
  end

  def start
    out, w = IO.pipe
    er, ew = IO.pipe
    pids << Process.spawn({ 'HOME' => home }, *cmd, out: w, err: ew)
    [w, ew].each(&:close)
    [out, er]
  end

  def page(url, cookie)
    sock = TCPSocket.new(url.host, url.port)
    head = "GET /here HTTP/1.1\r\nHost: #{url.host}:#{url.port}\r\n"
    sock.write("#{head}Cookie: #{cookie}\r\n\r\n")
    expect(sock.gets).to eq "HTTP/1.1 200 OK\r\n"
    sock
  end

  def exit_of(pid)
    Timeout.timeout(15) { Process.wait2(pid).last.exitstatus }
  end

  it 'opens the first link again, prints a new one once, then ends' do
    File.write(busy, 'busy')
    out, er = start
    opened = Timeout.timeout(10) { 2.times.map { out.gets } }
    first = URI(opened.first.delete_prefix('The guide is open at ').strip)
    client = GuideClient.new(first)
    cookie = client.enter
    page(first, cookie).close
    closed = Timeout.timeout(15) { 3.times.map { out.gets } }
    expect(closed.first).to start_with 'The guide is closed, but'
    again = URI(closed[1].delete_prefix('Open it again at ').strip)
    expect(client.get("/?#{first.query}", 'Cookie' => cookie).code).to eq '302'
    expect(client.fetch('/matrix.html').code).to eq '200'
    client.open_shell
    expect(GuideClient.new(again).get("/?#{again.query}").code).to eq '302'
    expect(GuideClient.new(again).get("/?#{again.query}").code).to eq '403'
    File.write(busy, '')
    expect(exit_of(pids.last)).to eq 0
    all = closed + out.read.lines
    expect(all.grep(/The guide is closed/).size).to eq 1
    expect(closed.join).not_to match(/claude|dude/)
    expect(er.read).to eq ''
  end
end
