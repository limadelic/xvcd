require 'json'
require 'tmpdir'
require_relative '../../play/tapes'

RSpec.describe Play::Tapes do
  let(:sandbox) do
    Class.new do
      def self.open
        yield :box
      end
    end
  end

  let(:recorder) do
    Class.new do
      def initialize(box)
        @box = box
      end

      def call
        { 'box' => @box.to_s }
      end
    end
  end

  it 'writes the tapes of the recorder to the file given' do
    Dir.mktmpdir do |dir|
      file = File.join(dir, 'tapes.json')

      described_class.new(file, recorder: recorder, sandbox: sandbox).call

      expect(JSON.parse(File.read(file))).to eq('box' => 'box')
    end
  end

  it 'defaults to tapes.json in the guide folder' do
    guide = File.expand_path('../..', __dir__)

    expect(described_class::FILE).to eq File.join(guide, 'tapes.json')
  end
end
