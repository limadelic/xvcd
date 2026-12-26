require 'stringio'
require 'xvcd/request'

RSpec.describe Xvcd::Request do
  def request(text) = described_class.new(StringIO.new(text))

  def status_of(text)
    request(text)
    nil
  rescue Xvcd::Reject => e
    e.status
  end

  it 'reads the verb, the path, the query and the headers' do
    asked = request("GET /a?x=1 HTTP/1.1\r\nHost: 127.0.0.1:9\r\n\r\n")
    expect([asked.verb, asked.path]).to eq %w[GET /a]
    expect(asked.query).to eq 'x' => '1'
    expect(asked['host']).to eq '127.0.0.1:9'
  end

  it 'refuses a transfer encoding' do
    text = "POST /run HTTP/1.1\r\nTransfer-Encoding: chunked\r\n\r\n"
    expect(status_of(text)).to eq 400
  end

  it 'refuses a head with too many lines' do
    lines = (1..101).map { |n| "X-#{n}: 1\r\n" }.join
    expect { request("GET / HTTP/1.1\r\n#{lines}\r\n") }
      .to raise_error(Xvcd::Reject) { |e| expect(e.status).to eq 431 }
  end

  it 'refuses a head that is too long' do
    long = "GET / HTTP/1.1\r\nX-Long: #{'a' * 20_000}\r\n\r\n"
    expect { request(long) }
      .to raise_error(Xvcd::Reject) { |e| expect(e.status).to eq 431 }
  end

  it 'refuses a head that is not UTF-8 with bad request and no stderr' do
    text = "GET /\xff HTTP/1.1\r\nX-A: \xfe\xfd\r\n\r\n".b
    expect { expect(status_of(text)).to eq 400 }.not_to output.to_stderr
  end

  it 'refuses a head that never ends' do
    expect { request('GET / HTTP/1.1') }
      .to raise_error(Xvcd::Reject) { |e| expect(e.status).to eq 400 }
  end
end
