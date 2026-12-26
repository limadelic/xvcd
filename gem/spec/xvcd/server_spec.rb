require 'net/http'
require 'xvcd/server'
require_relative '../support/made_up_pages'

RSpec.describe Xvcd::Server do
  include MadeUpPages

  let(:parts) do
    -> { { title: 'T', book: '<p>hi</p>', banner: {}, search: [] } }
  end
  let(:server) { described_class.new(Xvcd::Pages.new(made_up_pages), parts) }
  let(:url) { URI(server.url) }

  before do
    server
    @thread = Thread.new { server.call }
  end

  after do
    @thread.kill
    server.stop
  end

  def ask(verb, path, headers = {})
    req = Net::HTTPGenericRequest.new(verb, false, true, path, headers)
    Net::HTTP.start(url.host, url.port) { |http| http.request(req) }
  end

  def origin = { 'Origin' => "http://127.0.0.1:#{url.port}" }

  it 'listens on 127.0.0.1 with a port of its own' do
    expect(url.host).to eq '127.0.0.1'
    expect(url.port).to be_positive
  end

  it 'gives the url a token in the query and a key in the fragment' do
    form = %r{\Ahttp://127\.0\.0\.1:\d+/\?token=\S{43}#key=\S{43}\z}
    expect(server.url).to match(form)
  end

  it 'gives the page to the token once, with a cookie' do
    enter = ask('GET', "/?#{url.query}")
    expect(enter.code).to eq '302'
    expect(enter['set-cookie']).to match(/\Axvcd_guide_\d+=\S+; HttpOnly/)
    expect(ask('GET', "/?#{url.query}").code).to eq '403'
  end

  it 'serves the book to the cookie' do
    cookie = ask('GET', "/?#{url.query}")['set-cookie']
    page = ask('GET', '/matrix.html', 'Cookie' => cookie.split(';').first)
    expect(page.code).to eq '200'
    expect(page.body).to include '<p>hi</p>'
  end

  it 'refuses a page without the cookie' do
    expect(ask('GET', '/matrix.html').code).to eq '403'
  end

  it 'refuses a host that is not its own' do
    expect(ask('GET', '/', 'Host' => 'localhost:1').code).to eq '403'
  end

  it 'refuses a POST with an origin of another site' do
    evil = ask('POST', '/run', 'Origin' => 'http://evil.example')
    expect(evil.code).to eq '403'
  end

  it 'refuses a POST with no origin' do
    expect(ask('POST', '/run').code).to eq '403'
  end

  it 'refuses a POST that passes the checks but has no cookie' do
    expect(ask('POST', '/run', origin).code).to eq '403'
  end

  it 'refuses a PUT with not allowed' do
    expect(ask('PUT', '/run', origin).code).to eq '405'
  end

  it 'answers the icon with no content' do
    expect(ask('GET', '/favicon.ico').code).to eq '204'
  end
end
