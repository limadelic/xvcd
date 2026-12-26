require 'json'
require 'net/http'
require 'open3'
require 'tmpdir'
require 'uri'

module Badges
  class Github
    class Error < StandardError; end

    HOST = 'api.github.com'.freeze
    PER_PAGE = 100
    HEADERS = {
      'Accept' => 'application/vnd.github+json',
      'Content-Type' => 'application/json'
    }.freeze

    def initialize(repo, token)
      @repo = repo
      @token = token
    end

    def get(path)
      JSON.parse(request(Net::HTTP::Get, api(path)).body)
    end

    def list(path, key, query = {}, page = 1)
      params = URI.encode_www_form(query.merge(per_page: PER_PAGE, page: page))
      batch = get("#{path}?#{params}").fetch(key)
      return batch if batch.size < PER_PAGE

      batch + list(path, key, query, page + 1)
    end

    def patch(path, data)
      request(Net::HTTP::Patch, api(path), JSON.generate(data))
    end

    def result(id, file)
      location = request(Net::HTTP::Get, api("actions/artifacts/#{id}/zip"))
      zip = request(Net::HTTP::Get, URI(location['location'].to_s)).body
      extract(zip, id, file)
    end

    private

    def extract(zip, id, file)
      Dir.mktmpdir do |dir|
        path = File.join(dir, 'result.zip')
        File.binwrite(path, zip)
        parse(*Open3.capture2('unzip', '-p', path, file), id, file)
      end
    end

    def parse(out, status, id, file)
      return JSON.parse(out) if status.success?

      unreadable(id, file)
    rescue JSON::ParserError
      unreadable(id, file)
    end

    def unreadable(id, file)
      warn "artifact #{id}: #{file} is missing or not JSON"
      nil
    end

    def api(path)
      URI("https://#{HOST}/repos/#{@repo}/#{path}")
    end

    def request(klass, uri, body = nil)
      raise Error, 'only https is used' unless uri.scheme == 'https'

      response = send_http(klass, uri, body)
      return response if ok?(response)

      raise Error, "GitHub answered #{response.code} for #{uri.path}"
    end

    def send_http(klass, uri, body)
      Net::HTTP.start(uri.host, uri.port, use_ssl: true) do |http|
        http.request(build(klass, uri, body))
      end
    end

    def ok?(response)
      response.is_a?(Net::HTTPRedirection) || response.is_a?(Net::HTTPSuccess)
    end

    def build(klass, uri, body)
      req = klass.new(uri, HEADERS)
      req['Authorization'] = "Bearer #{@token}" if uri.host == HOST
      req.body = body
      req
    end
  end
end
