require_relative '../../book/make'

RSpec.describe Book::Make do
  let(:site) do
    Class.new do
      class << self
        attr_accessor :args
      end

      def initialize(**args)
        self.class.args = args
      end

      def call
        %w[index.html poignant.html]
      end
    end
  end

  let(:edition) do
    Class.new do
      def initialize(_root)
        nil
      end

      def date
        '2026-01-02'
      end
    end
  end

  it 'builds the site with its edition and prints the paths' do
    expect { described_class.new('/root', site: site, edition: edition).call }
      .to output("index.html\npoignant.html\n").to_stdout
    expect(site.args).to eq(
      root: '/root', output: '/root/site', edition: '2026-01-02'
    )
  end
end
