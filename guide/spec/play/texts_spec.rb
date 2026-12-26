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

  let(:inline) do
    Class.new do
      def self.faults(file)
        ["#{File.basename(file)}:inline"]
      end
    end
  end

  let(:none) do
    Class.new do
      def self.faults(_file, _release = 'book')
        []
      end
    end
  end

  describe '#faults' do
    it 'checks all the texts for the release' do
      texts = described_class.new('/root', check: check)

      expect(texts.faults('next'))
        .to eq ['clear.md:next']
    end
  end

  describe '#play' do
    it 'aborts with the faults on stderr and exit 1' do
      texts = described_class.new('/root', check: faulty, inline: none)
      status = nil

      expect do
        texts.play
      rescue SystemExit => error
        status = error.status
      end.to output("bad\n").to_stderr
      expect(status).to eq 1
    end

    it 'is silent and returns when there are no faults' do
      texts = described_class.new('/root', check: clean, inline: none)

      expect { texts.play }.not_to output.to_stderr
    end

    it 'aborts with the faults of the inline commands too' do
      texts = described_class.new('/root', check: clean, inline: inline)
      status = nil

      expect do
        texts.play
      rescue SystemExit => error
        status = error.status
      end.to output("clear.md:inline\n").to_stderr
      expect(status).to eq 1
    end
  end

  describe '#next_release' do
    it 'prints the faults on stdout' do
      texts = described_class.new('/root', check: check, inline: none)

      expect { texts.next_release }
        .to output("clear.md:next\n")
        .to_stdout
    end
  end
end
