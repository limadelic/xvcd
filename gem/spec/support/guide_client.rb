require 'net/http'
require 'timeout'
require 'uri'

class GuideClient
  attr_reader :url

  def initialize(url)
    @url = URI(url)
  end

  def enter
    @cookie = get("/?#{url.query}")['set-cookie'].split(';').first
  end

  def get(path, headers = {})
    Net::HTTP.start(url.host, url.port) do |http|
      http.request(Net::HTTP::Get.new(path, headers))
    end
  end

  def fetch(path) = get(path, 'Cookie' => @cookie)

  def post(path, body, origin: own, &block)
    req = form(path, body, origin)
    Net::HTTP.start(url.host, url.port) { stream(_1, req, &block) }
  end

  def keys(text) = post('/keys', URI.encode_www_form(keys: text))

  def put(line) = post('/put', URI.encode_www_form(line: line))

  def open_shell
    out = first_output
    keys("echo ready-$((1+1))\r")
    seen_in(out, 'ready-2')
    out
  end

  def seen_in(out, text)
    seen = +''
    Timeout.timeout(10) { seen << out.pop until seen.include?(text) }
    seen
  end

  private

  def first_output
    out = Queue.new
    Thread.new { start_shell(out) }
    Timeout.timeout(10) { out.pop }
    out
  end

  def start_shell(out)
    post('/run', 'rows=24&cols=80') { out << _1 }
  rescue EOFError, IOError, Errno::ECONNRESET
    nil
  end

  def form(path, body, origin)
    Net::HTTP::Post.new(path, headers(origin)).tap { _1.body = body }
  end

  def stream(http, req, &block)
    return http.request(req) unless block

    http.request(req) { |res| res.read_body(&block) }
  end

  def headers(origin)
    { 'Cookie' => @cookie, 'X-Guide-Key' => key, 'Origin' => origin }
  end

  def key = url.fragment.delete_prefix('key=')

  def own = "http://127.0.0.1:#{url.port}"
end
