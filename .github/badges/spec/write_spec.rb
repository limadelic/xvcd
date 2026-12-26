require_relative '../write'

class WriteSpec
  RSpec.describe Badges::Write do
    let(:env) do
      {
        'REPO' => 'o/r', 'GH_TOKEN' => 'secret', 'PR_NUMBER' => '46',
        'HEAD_SHA' => 'abc'
      }
    end
    let(:http) { double('http') }

    before do
      allow(Net::HTTP).to receive(:start).and_yield(http)
      allow(http).to receive(:request).and_return(failure)
    end

    def failure
      res = Net::HTTPServerError.new('1.1', '500', 'msg')
      allow(res).to receive(:body).and_return('')
      res
    end

    it 'ends with exit 1 and one line with no token' do
      line = /\Abadges: Badges::Github::Error: GitHub answered 500/
      expect { described_class.new(env).call }.to raise_error(SystemExit)
        .and output(line).to_stderr
    end
  end
end
