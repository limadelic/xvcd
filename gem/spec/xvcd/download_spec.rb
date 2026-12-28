require 'socket'
require 'zlib'
require 'tmpdir'
require 'xvcd/download'

RSpec.describe Xvcd::Download do
  let(:asked) { [] }
  let!(:server) { TCPServer.new('127.0.0.1', 0) }
  let(:base) { URI("http://127.0.0.1:#{server.addr[1]}/matrix.html") }
  let(:target) { TCPServer.new('127.0.0.1', 0) }
  let(:closed) do
    listen = TCPServer.new('127.0.0.1', 0)
    port = listen.addr[1]
    listen.close
    port
  end

  after do
    server.close unless server.closed?
    target.close unless target.closed?
  end

  def html = "Content-Type: text/html\r\n"

  def gzip = "#{html}Content-Encoding: gzip\r\n"

  def reply(status, head = '', body = '')
    "HTTP/1.1 #{status}\r\n#{head}Connection: close\r\n\r\n#{body}"
  end

  def serve(*replies)
    Thread.new do
      replies.each { |out| answer(out) }
    rescue IOError, SystemCallError
      nil
    end
  end

  def answer(out)
    socket = server.accept
    asked << read_head(socket)
    socket.write out if out
    socket.close
  end

  def read_head(socket)
    head = []
    while (line = socket.gets) && line != "\r\n"
      head << line
    end
    head
  end

  def fetch(out, limit = 5)
    thread = serve(out)
    result = described_class.new(base, limit).call
    thread.join
    result
  end

  it 'fetches the page' do
    out = reply('200 OK', html, '<p>hi</p>')
    expect(fetch(out)).to eq '<p>hi</p>'
  end

  it 'returns the page as UTF-8' do
    page = fetch(reply('200 OK', html, '<p>é</p>'))
    expect(page.encoding).to eq Encoding::UTF_8
  end

  it 'sends a plain User-Agent and no cookie' do
    fetch(reply('200 OK', html, 'x'))
    expect(asked.first).to include("User-Agent: xvcd\r\n")
    expect(asked.first.join).not_to match(/^Cookie:/i)
  end

  it 'says bad on redirect to another host' do
    out = reply('302 Found', "Location: http://127.0.0.1:#{target.addr[1]}/x\r\n")
    expect(fetch(out)).to eq :bad
    expect(IO.select([target], nil, nil, 0)).to be_nil
  end

  it 'says bad on redirect to the same host without a second request' do
    out = reply('302 Found', "Location: #{base}\r\n")
    expect(fetch(out)).to eq :bad
    expect(asked.size).to eq 1
  end

  it 'says bad on 404' do
    expect(fetch(reply('404 Not Found', html, 'no'))).to eq :bad
  end

  it 'says bad on 500' do
    expect(fetch(reply('500 Internal Server Error'))).to eq :bad
  end

  it 'says bad over 10 MB without Content-Length' do
    big = 'x' * (11 * 1024 * 1024)
    expect(fetch(reply('200 OK', html, big))).to eq :bad
  end

  it 'says bad over 10 MB unpacked from gzip' do
    big = Zlib.gzip('x' * (11 * 1024 * 1024))
    expect(fetch(reply('200 OK', gzip, big))).to eq :bad
  end

  it 'says bad on a broken gzip body' do
    expect(fetch(reply('200 OK', gzip, 'not gzip'))).to eq :bad
  end

  it 'says bad on a cut gzip body with its full Content-Length' do
    full = Zlib.gzip('x' * 5000)
    body = full.byteslice(0, full.bytesize / 2)
    out = reply('200 OK', "#{gzip}Content-Length: #{body.bytesize}\r\n", body)
    expect(fetch(out)).to eq :bad
  end

  it 'asks for identity bytes, so the body is not unpacked' do
    fetch(reply('200 OK', html, 'x'))
    expect(asked.first).to include("Accept-Encoding: identity\r\n")
  end

  it 'says net on a slow drip past the time limit' do
    thread = Thread.new do
      socket = server.accept
      read_head(socket)
      socket.write "HTTP/1.1 200 OK\r\n#{html}\r\n"
      100.times { socket.write '.'; sleep 0.05 }
    rescue IOError, SystemCallError
      nil
    end
    expect(described_class.new(base, 0.3).call).to eq :net
    thread.kill
  end

  it 'gives the page after a first byte that waits past the wait' do
    thread = Thread.new do
      socket = server.accept
      read_head(socket)
      sleep 3
      socket.write reply('200 OK', html, '<p>hi</p>')
      socket.close
    rescue IOError, SystemCallError
      nil
    end
    expect(described_class.new(base).call).to eq '<p>hi</p>'
    thread.join
  end

  it 'gives the page sent in parts for longer than the old limit' do
    thread = Thread.new do
      socket = server.accept
      read_head(socket)
      socket.write "HTTP/1.1 200 OK\r\n#{html}Connection: close\r\n\r\n"
      8.times { socket.write '<p>hi</p>'; sleep 1 }
      socket.close
    rescue IOError, SystemCallError
      nil
    end
    expect(described_class.new(base).call).to eq '<p>hi</p>' * 8
    thread.join
  end

  [
    [Net::ProtocolError, :bad], [Net::HTTPHeaderSyntaxError, :bad],
    [IOError, :net]
  ].each do |error, cause|
    it "says #{cause} on #{error}" do
      allow(Net::HTTP).to receive(:new).and_raise(error)
      expect(described_class.new(base).call).to eq cause
    end
  end

  it 'says net when the connection is cut twice' do
    thread = serve(nil, nil)
    expect(described_class.new(base).call).to eq :net
    expect(asked.size).to eq 2
    thread.kill
  end

  it 'tries once more when the first connection is dropped' do
    thread = serve(nil, reply('200 OK', html, '<p>hi</p>'))
    expect(described_class.new(base).call).to eq '<p>hi</p>'
    expect(asked.size).to eq 2
    thread.join
  end

  it 'does not try again on bad' do
    expect(fetch(reply('404 Not Found', html, 'no'))).to eq :bad
    expect(asked.size).to eq 1
  end

  it 'says net when the body is cut short of Content-Length' do
    out = reply('200 OK', "#{html}Content-Length: 100\r\n", 'hi')
    expect(fetch(out)).to eq :net
  end

  it 'says net when a chunked body has no last chunk' do
    head = "#{html}Transfer-Encoding: chunked\r\n"
    out = reply('200 OK', head, "2\r\nhi\r\n")
    expect(fetch(out)).to eq :net
  end

  it 'says bad on the wrong type' do
    out = reply('200 OK', "Content-Type: text/plain\r\n", 'hi')
    expect(fetch(out)).to eq :bad
  end

  it 'says bad on bad bytes' do
    expect(fetch(reply('200 OK', html, "\xff\xfe".b))).to eq :bad
  end

  it 'says net on a broken CA store' do
    allow(Net::HTTP).to receive(:new).and_raise(OpenSSL::X509::StoreError)
    expect(described_class.new(base).call).to eq :net
  end

  it 'says net with no connection' do
    url = URI("http://127.0.0.1:#{closed}/matrix.html")
    expect(described_class.new(url).call).to eq :net
  end

  def reason_of(out)
    thread = serve(out)
    client = described_class.new(base)
    client.call
    thread.join
    client.reason
  end

  it 'gives no reason on a good page' do
    expect(reason_of(reply('200 OK', html, 'x'))).to be_nil
  end

  it 'gives the status on 404' do
    expect(reason_of(reply('404 Not Found', html, 'no'))).to eq 'status 404'
  end

  it 'gives the status on 500' do
    expect(reason_of(reply('500 Internal Server Error'))).to eq 'status 500'
  end

  it 'gives no reason on the wrong type' do
    out = reply('200 OK', "Content-Type: text/plain\r\n", 'hi')
    expect(reason_of(out)).to be_nil
  end

  it 'gives no reason on bad bytes' do
    expect(reason_of(reply('200 OK', html, "\xff\xfe".b))).to be_nil
  end

  it 'gives the reason time limit on a slow drip' do
    thread = Thread.new do
      socket = server.accept
      read_head(socket)
      socket.write "HTTP/1.1 200 OK\r\n#{html}\r\n"
      100.times { socket.write '.'; sleep 0.05 }
    rescue IOError, SystemCallError
      nil
    end
    client = described_class.new(base, 0.3)
    client.call
    expect(client.reason).to eq 'time limit'
    thread.kill
  end

  it 'gives the reason name lookup when the lookup fails' do
    allow(Net::HTTP).to receive(:new).and_raise(Socket::ResolutionError)
    client = described_class.new(base)
    expect(client.call).to eq :net
    expect(client.reason).to eq 'name lookup'
  end

  it 'gives the reason connect when the connection is refused' do
    url = URI("http://127.0.0.1:#{closed}/matrix.html")
    client = described_class.new(url)
    client.call
    expect(client.reason).to eq 'connect'
  end

  it 'gives the reason of the last try, connect after a name lookup' do
    real = Net::HTTP.method(:new)
    calls = 0
    allow(Net::HTTP).to receive(:new) do |*args|
      calls += 1
      raise Socket::ResolutionError if calls == 1

      real.call(*args)
    end
    url = URI("http://127.0.0.1:#{closed}/matrix.html")
    client = described_class.new(url)
    expect(client.call).to eq :net
    expect(client.reason).to eq 'connect'
  end

  it 'clears the reason of a try that then gets the page' do
    real = Net::HTTP.method(:new)
    calls = 0
    allow(Net::HTTP).to receive(:new) do |*args|
      calls += 1
      raise Socket::ResolutionError if calls == 1

      real.call(*args)
    end
    thread = serve(reply('200 OK', html, '<p>hi</p>'))
    client = described_class.new(base)
    expect(client.call).to eq '<p>hi</p>'
    expect(client.reason).to be_nil
    thread.join
  end

  it 'is https to xvcd.org with the certificate checked' do
    url = described_class::URL
    expect([url.scheme, url.host]).to eq ['https', 'xvcd.org']
    http = described_class.new.send(:http)
    expect(http.verify_mode).to eq OpenSSL::SSL::VERIFY_PEER
  end
end
