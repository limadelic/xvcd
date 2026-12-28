require 'net/http'
require 'openssl'
require 'timeout'
require 'uri'
require 'zlib'

module Xvcd
  class Download
    URL = URI('https://xvcd.org/matrix.html')
    BYTES = 10 * 1024 * 1024
    WAIT = 10
    LIMIT = 60
    Over = Class.new(StandardError)
    NET = [
      Timeout::Error, SocketError, SystemCallError, IOError, EOFError,
      OpenSSL::OpenSSLError
    ]
    BAD = [
      Over, ArgumentError, Zlib::Error, Net::ProtocolError,
      Net::HTTPBadResponse, Net::HTTPHeaderSyntaxError
    ]

    def initialize(url = URL, limit = LIMIT)
      @url = url
      @limit = limit
    end

    attr_reader :reason

    def call
      first = attempt
      first == :net ? again : first
    end

    private

    def again
      @reason = nil
      attempt
    end

    def attempt
      Timeout.timeout(@limit) { fetch }
    rescue *NET => error
      lost(error)
    rescue *BAD
      :bad
    end

    def lost(error)
      @reason = why(error)
      :net
    end

    def why(error)
      case error
      when Socket::ResolutionError then 'name lookup'
      when Timeout::Error then 'time limit'
      else 'connect'
      end
    end

    def fetch
      http.start do |net|
        found = nil
        net.request(get) { |res| found = reply(res) }
        found
      end
    end

    def http
      net = Net::HTTP.new(@url.host, @url.port)
      net.use_ssl = @url.scheme == 'https'
      net.verify_mode = OpenSSL::SSL::VERIFY_PEER
      limits(net)
    end

    def limits(net)
      net.open_timeout = net.read_timeout = WAIT
      net.max_retries = 0
      net
    end

    def get
      Net::HTTP::Get.new(@url).tap do |req|
        req['User-Agent'] = 'xvcd'
        req['Accept-Encoding'] = 'identity'
      end
    end

    def reply(res)
      res.code == '200' ? page(res) : status(res)
    end

    def status(res)
      @reason = "status #{res.code}"
      :bad
    end

    def page(res)
      return :bad unless res.content_type == 'text/html'
      return :bad if res['Content-Encoding']

      text = body(res)
      cut(res, text)
      text.valid_encoding? ? text : :bad
    end

    def body(res)
      text = String.new
      res.read_body do |chunk|
        raise Over, 'over 10 MB' if (text << chunk).bytesize > BYTES
      end
      text.force_encoding(Encoding::UTF_8)
    end

    def cut(res, text)
      return unless res.content_length
      raise EOFError, 'cut short' if text.bytesize != res.content_length
    end
  end
end
