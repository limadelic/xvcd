require 'timeout'
require 'uri'
require 'xvcd/command'
require_relative '../support/guide_client'
require_relative '../support/process_tree'

RSpec.describe 'xvcd --container ends after the last page' do
  let(:lib) { File.expand_path('../../lib', __dir__) }
  let(:pids) { [] }
  let(:script) do
    <<~RUBY
      require 'xvcd/command'
      book = { title: 'T', book: '<p>hi</p>', banner: {}, search: [] }
      container = { address: '127.0.0.1', port: 0 }
      exit Xvcd::Command.new(['--container'], source: -> { book },
        at: container, wait: 0.2,
        others: Xvcd::Others.new(lines: -> { [] })).call
    RUBY
  end

  after { pids.each { ProcessTree.kill(_1) } }

  def start
    out, w = IO.pipe
    er, ew = IO.pipe
    pids << spawn_child(w, ew)
    [out, er]
  end

  def spawn_child(out, err)
    cmd = [RbConfig.ruby, '-I', lib, '-e', script]
    pid = Process.spawn(*cmd, out: out, err: err)
    [out, err].each(&:close)
    pid
  end

  def url_of(out) = URI(out.gets.delete_prefix('The guide is open at ').strip)

  def request(url, cookie)
    host = "Host: #{url.host}:#{url.port}"
    "GET /here HTTP/1.1\r\n#{host}\r\nCookie: #{cookie}\r\n\r\n"
  end

  def open_page(url)
    sock = TCPSocket.new(url.host, url.port)
    sock.write(request(url, GuideClient.new(url).enter))
    expect(sock.gets).to eq "HTTP/1.1 200 OK\r\n"
    sock
  end

  def exit_of(pid)
    Timeout.timeout(15) { Process.wait2(pid).last.exitstatus }
  end

  it 'exits 0 once the last page closed, on 127.0.0.1 only' do
    out, er = start
    url = url_of(out)
    expect(url.host).to eq '127.0.0.1'
    open_page(url).close
    expect(exit_of(pids.last)).to eq 0
    expect(er.read).to eq ''
  end

  it 'exits 0 with no error output on INT while a page is open' do
    out, er = start
    sock = open_page(url_of(out))
    Process.kill('INT', pids.last)
    expect(exit_of(pids.last)).to eq 0
    expect(er.read).to eq ''
    sock.close
  end
end
