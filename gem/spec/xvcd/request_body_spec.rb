require 'stringio'
require 'xvcd/request'

RSpec.describe Xvcd::Request, 'body' do
  def status_of(path, header, body = '')
    io = StringIO.new("POST #{path} HTTP/1.1\r\n#{header}\r\n\r\n#{body}")
    described_class.new(io).form
    nil
  rescue Xvcd::Reject => e
    e.status
  end

  it 'reads the form of a body that has its length' do
    io = StringIO.new("POST /keys HTTP/1.1\r\nContent-Length: 6\r\n\r\nkeys=a")
    expect(described_class.new(io).form).to eq('keys' => 'a')
  end

  it 'refuses a body shorter than its length with bad request' do
    expect(status_of('/keys', "Content-Length: 9\r\n", 'keys=a')).to eq 400
  end

  it 'refuses a body with no length with length required' do
    expect(status_of('/keys', '', 'keys=a')).to eq 411
  end

  it 'refuses a body with a length that is not a number with 411' do
    expect(status_of('/keys', "Content-Length: x\r\n", 'keys=a')).to eq 411
  end

  it 'takes a body of 4096 bytes at /run' do
    header = "Content-Length: 4096\r\n"
    expect(status_of('/run', header, 'a' * 4096)).to be_nil
  end

  it 'refuses a body of 4097 bytes at /run with too large' do
    expect(status_of('/run', "Content-Length: 4097\r\n")).to eq 413
  end

  it 'takes a body of 65536 bytes at /keys' do
    header = "Content-Length: 65536\r\n"
    expect(status_of('/keys', header, 'a' * 65_536)).to be_nil
  end

  it 'refuses a body of 65537 bytes at /keys with too large' do
    expect(status_of('/keys', "Content-Length: 65537\r\n")).to eq 413
  end
end
