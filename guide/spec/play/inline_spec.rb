require_relative '../spec_helper'
require_relative '../../play/check'
require_relative '../../play/inline'

RSpec.describe Play::Inline do
  let(:text) { "Run `dude api off` and say it.\n" }
  let(:entry) do
    {
      'command' => 'dude api off', 'given' => ['dude new api'],
      'proof' => 'claude agents', 'shows' => '[]', 'hides' => 'api'
    }
  end
  let(:answers) { {} }
  let(:install) do
    format(Play::Check::PLAN['install']['book'], Play::Check::VERSIONS)
  end
  let(:sandbox) do
    Struct.new(:answers, :inputs) do
      def open(_gems = nil) = yield(self)

      def run(command, session: nil, input: nil)
        inputs << [command, input]
        answers.fetch([command, session]) { answers.fetch(command, ['', 0]) }
      end

      def session(name) = "#{name}-id"

      def gems = 'gems'
    end.new(answers, [])
  end

  def faults(entries = [entry])
    described_class.new('clear.md', text, entries, sandbox: sandbox).faults
  end

  it 'is silent when the proof shows the words and hides the others' do
    answers['claude agents'] = ['[]', 0]

    expect(faults).to eq []
  end

  it 'names a command that is not in backticks in the text' do
    expect(faults([entry.merge('command' => 'dude api on')]))
      .to eq ['clear.md: `dude api on` is not in backticks in the text']
  end

  it 'says the line of the book and the given that exits with an error' do
    answers['dude new api'] = ['no dude', 1]

    expect(faults).to eq [
      "clear.md:1 `dude api off` given `dude new api` exits 1\n    no dude"
    ]
  end

  it 'says the command that exits with an error' do
    answers['dude api off'] = ['bad', 2]

    expect(faults).to eq ["clear.md:1 `dude api off` exits 2\n    bad"]
  end

  it 'says the proof that exits with an error' do
    answers['claude agents'] = ['bad', 3]

    expect(faults).to eq ["clear.md:1 `dude api off` proof exits 3\n    bad"]
  end

  it 'says the proof that does not show the words' do
    answers['claude agents'] = ['[{"name":"api"}]', 0]

    expect(faults).to eq [
      "clear.md:1 `dude api off` proof does not show `[]`\n    " \
      '[{"name":"api"}]'
    ]
  end

  it 'says the proof that shows a word it must hide' do
    answers['claude agents'] = ['[] api', 0]

    expect(faults)
      .to eq ["clear.md:1 `dude api off` proof shows `api`\n    [] api"]
  end

  it 'compares the output of the command when it has no proof' do
    entry.delete('proof')
    answers['dude api off'] = ['[]', 0]

    expect(faults).to eq []
  end

  it 'runs a bang command in the session of the dude, not negated' do
    entry.delete('proof')
    answers[['dude api off', 'dude-id']] = ['no dude', 1]
    text = "Run `! dude api off` and say it.\n"
    bang = entry.merge('command' => '! dude api off')

    inline = described_class.new('clear.md', text, [bang], sandbox: sandbox)

    expect(inline.faults)
      .to eq ["clear.md:1 `! dude api off` exits 1\n    no dude"]
  end

  it 'gives the stdin of the entry to the command with the dude session' do
    entry.delete('proof')
    entry['stdin'] = 'id SESSION'
    answers['dude api off'] = ['[]', 0]

    faults

    expect(sandbox.inputs).to include(['dude api off', 'id dude-id'])
  end

  it 'selects by next: next entries for next, the rest for book' do
    all = Play::Check::PLAN['inline']
    book = described_class.entries('book')
    nxt = described_class.entries('next')

    expect(nxt).to all(include('next' => true))
    expect(book.map { _1['next'] }).not_to include(true)
    expect(book + nxt).to match_array all
  end

  it 'stops when the gem does not install' do
    answers[install] = ['no gem', 1]

    expect { faults }.to raise_error("no gem to play on:\nno gem")
  end

  it 'installs the gem of the release it plays' do
    gem = format(Play::Check::PLAN['install']['next'], Play::Check::VERSIONS)
    answers[gem] = ['no gem', 1]
    inline = described_class.new(
      'clear.md', text, [entry], release: 'next', sandbox: sandbox
    )

    expect { inline.faults }.to raise_error("no gem to play on:\nno gem")
  end

  it 'passes the release of the file to the install' do
    gem = format(Play::Check::PLAN['install']['next'], Play::Check::VERSIONS)
    answers[gem] = ['no gem', 1]
    allow(File).to receive(:read).and_return(text)
    allow(Play::Sandbox).to receive(:open).and_yield(sandbox)

    expect { described_class.faults('clear.md', 'next') }
      .to raise_error("no gem to play on:\nno gem")
  end
end
