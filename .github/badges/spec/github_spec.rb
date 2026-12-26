require_relative '../github'

class GithubSpec
  RSpec.describe Badges::Github do
    let(:http) { double('http') }
    let(:calls) { [] }
    let(:replies) { {} }
    let(:github) { described_class.new('o/r', 'secret') }
    let(:unzip) { ['{"summary":{}}', double(success?: true)] }

    before do
      allow(Net::HTTP).to receive(:start) do |host, *, &block|
        @host = host
        block.call(http)
      end
      allow(http).to receive(:request) do |req|
        calls << [@host, req]
        replies.fetch(req.path)
      end
      allow(Open3).to receive(:capture2).and_return(unzip)
    end

    def reply(klass, code, body = '', headers = {})
      res = klass.new('1.1', code, 'msg')
      headers.each { |key, value| res[key] = value }
      allow(res).to receive(:body).and_return(body)
      res
    end

    def zip(id)
      "/repos/o/r/actions/artifacts/#{id}/zip"
    end

    it 'sends the token to the api' do
      replies['/repos/o/r/pulls/1'] = reply(Net::HTTPOK, '200', '{}')
      github.get('pulls/1')
      expect(calls.first.last['Authorization']).to eq('Bearer secret')
    end

    it 'follows an artifact redirect without the token' do
      location = { 'location' => 'https://blob.example/z' }
      replies[zip(9)] = reply(Net::HTTPFound, '302', '', location)
      replies['/z'] = reply(Net::HTTPOK, '200', 'zip')
      github.result(9)
      host, req = calls.last
      expect(host).to eq('blob.example')
      expect(req['Authorization']).to be_nil
    end

    it 'refuses an artifact link that is not https' do
      location = { 'location' => 'http://blob.example/z' }
      replies[zip(9)] = reply(Net::HTTPFound, '302', '', location)
      expect { github.result(9) }.to raise_error(Badges::Github::Error)
    end

    it 'pages a list of 100 and asks for the next page' do
      full = { 'jobs' => Array.new(100) { {} } }.to_json
      one = '{"jobs":[{}]}'
      path = '/repos/o/r/actions/runs/1/jobs?per_page=100&page='
      replies["#{path}1"] = reply(Net::HTTPOK, '200', full)
      replies["#{path}2"] = reply(Net::HTTPOK, '200', one)
      expect(github.list('actions/runs/1/jobs', 'jobs').size).to eq(101)
    end

    it 'ends with a clear error and no token on an API error' do
      replies['/repos/o/r/pulls/1'] = reply(Net::HTTPServerError, '500')
      expect { github.get('pulls/1') }.to raise_error(
        Badges::Github::Error, /GitHub answered 500 for .*pulls\/1/
      )
    end
  end
end
