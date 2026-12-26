require 'net/http'
require 'socket'
require 'timeout'
require 'xvcd/presence'
require 'xvcd/server'
require_relative '../support/made_up_pages'

RSpec.describe Xvcd::Server, 'the here route' do
  include MadeUpPages

  let(:parts) do
    -> { { title: 'T', book: '<p>hi</p>', banner: {}, search: [] } }
  end
  let(:ended) { Queue.new }
  let(:here) { Xvcd::Presence.new(idle: 0.1) { ended << true } }
  let(:threads) { [] }
  let(:servers) { [] }

  after do
    threads.each(&:kill)
    servers.each(&:stop)
  end

  def boot(here = nil)
    pages = Xvcd::Pages.new(made_up_pages)
    server = described_class.new(pages, parts, here: here)
    servers << server
    threads << Thread.new { server.call }
    server
  end

  def cookie_for(server)
    url = URI(server.url)
    res = Net::HTTP.start(url.host, url.port) do |http|
      http.request(Net::HTTP::Get.new("/?#{url.query}"))
    end
    res['set-cookie'].split(';').first
  end

  def ask(server, cookie = nil)
    url = URI(server.url)
    headers = cookie ? { 'Cookie' => cookie } : {}
    Net::HTTP.start(url.host, url.port) do |http|
      http.request(Net::HTTP::Get.new('/here', headers))
    end
  end

  def stay(server, cookie)
    url = URI(server.url)
    head = "GET /here HTTP/1.1\r\nHost: #{url.host}:#{url.port}\r\n"
    sock = TCPSocket.new(url.host, url.port)
    sock.write("#{head}Cookie: #{cookie}\r\n\r\n")
    sock
  end

  it 'answers 204 with no switch' do
    server = boot
    expect(ask(server, cookie_for(server)).code).to eq '204'
  end

  it 'refuses the here route without the cookie' do
    server = boot(here)
    expect(ask(server).code).to eq '403'
  end

  it 'holds the stream open with the switch' do
    server = boot(here)
    sock = stay(server, cookie_for(server))
    expect(sock.gets).to eq "HTTP/1.1 200 OK\r\n"
    sock.close
  end

  it 'counts the page out when its connection drops' do
    server = boot(here)
    sock = stay(server, cookie_for(server))
    sock.gets
    sock.close
    expect(Timeout.timeout(5) { ended.pop }).to be true
  end
end
