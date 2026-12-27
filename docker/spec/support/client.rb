require 'net/http'
require 'socket'
require 'timeout'
require 'uri'

class PageClient
  attr_reader :cookie

  def initialize(link, port: 1999)
    uri = URI(link)
    @port, @query = port, uri.query
    @key = uri.fragment.delete_prefix('key=')
  end

  def inspect = "#<PageClient port=#{@port}>"

  def enter
    @cookie = visit['set-cookie'].split(';').first
  end

  def visit = ask('GET', "/?#{@query}")

  def ask(verb, path, headers = {}, body = nil)
    req = Net::HTTPGenericRequest.new(verb, !body.nil?, true, path, headers)
    req.body = body
    Net::HTTP.start('127.0.0.1', @port) { |http| http.request(req) }
  end

  def guard
    { 'Cookie' => @cookie, 'X-Guide-Key' => @key, 'Origin' => origin }
  end

  def type(keys) = ask('POST', '/keys', guard, URI.encode_www_form(keys: keys))

  def run_shell
    chunks = Queue.new
    @run = Thread.new { quietly { pour_run(chunks) } }
    chunks
  end

  def close_run = @run&.kill

  def settle(chunks)
    Timeout.timeout(60) { loop { break unless chunks.pop(timeout: 0.5) } }
  end

  def collect(chunks, words)
    Timeout.timeout(60) do
      text = ''.b
      text << chunks.pop.to_s until text.include?(words)
      text
    end
  end

  def open_here
    sock = TCPSocket.new('127.0.0.1', @port)
    sock.write(
      "GET /here HTTP/1.1\r\nHost: 127.0.0.1:#{@port}\r\n" \
      "Cookie: #{@cookie}\r\n\r\n"
    )
    line = sock.gets
    sock.close
    line
  end

  private

  def origin = "http://127.0.0.1:#{@port}"

  def quietly
    yield
  rescue IOError, SystemCallError
    nil
  end

  def pour_run(chunks)
    req = Net::HTTP::Post.new('/run', guard)
    req.body = 'rows=24&cols=80'
    Net::HTTP.start('127.0.0.1', @port) do |http|
      http.request(req) { |res| res.read_body { chunks << _1 } }
    end
  end
end
