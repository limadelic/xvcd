require_relative '../../play/texts'

RSpec.describe Play::Texts do
  let(:check) do
    Class.new do
      def self.faults(file, release)
        ["#{File.basename(file)}:#{release}"]
      end
    end
  end

  let(:faulty) do
    Class.new do
      def self.faults(_file, _release)
        ['bad']
      end
    end
  end

  let(:clean) do
    Class.new do
      def self.faults(_file, _release)
        []
      end
    end
  end

  describe '#faults' do
    it 'checks all the texts for the release' do
      texts = described_class.new('/root', check: check)

      expect(texts.faults('next'))
        .to eq ['clear.md:next', 'poignant.md:next', 'matrix.md:next']
    end
  end

  describe '#play' do
    it 'aborts with the faults on stderr and exit 1' do
      texts = described_class.new('/root', check: faulty)
      status = nil

      expect do
        texts.play
      rescue SystemExit => error
        status = error.status
      end.to output("bad\nbad\nbad\n").to_stderr
      expect(status).to eq 1
    end

    it 'is silent and returns when there are no faults' do
      texts = described_class.new('/root', check: clean)

      expect { texts.play }.not_to output.to_stderr
    end
  end

  describe '#next_release' do
    it 'prints the faults on stdout' do
      texts = described_class.new('/root', check: check)

      expect { texts.next_release }
        .to output("clear.md:next\npoignant.md:next\nmatrix.md:next\n")
        .to_stdout
    end
  end
end
