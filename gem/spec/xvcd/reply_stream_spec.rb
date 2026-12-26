require 'stringio'
require 'xvcd/reply'

RSpec.describe Xvcd::Reply, '#stream' do
  it 'sends the text in chunks and ends them with a zero chunk' do
    io = StringIO.new
    Xvcd::Reply.new(io).stream { |out| out << 'hi' << 'there' }
    expect(io.string).to include "Transfer-Encoding: chunked\r\n"
    expect(io.string).to end_with "2\r\nhi\r\n5\r\nthere\r\n0\r\n\r\n"
  end
end
