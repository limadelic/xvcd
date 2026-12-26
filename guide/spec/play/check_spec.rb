require_relative '../spec_helper'
require_relative '../../play/check'

describe Play::Check do
  let(:out) { '' }

  let(:sandbox) do
    Class.new do
      attr_reader :ran

      def initialize(out) = @out = out

      def run(command, **)
        (@ran ||= []) << command
        [@out, 0]
      end

      def write(*) = nil

      def read(*) = '- tldr'
    end.new(out)
  end

  def faults(name, text)
    allow(File).to receive(:read).and_call_original
    allow(File).to receive(:read).with(name, encoding: 'UTF-8')
      .and_return(text)
    described_class.new(name, sandbox, 'book').faults
  end

  def eli(count)
    "## Eli\n```\n#{"dude eli global\n" * count}```\n"
  end

  it 'wants every message in a whole text' do
    expect(faults('clear.md', "```\n$ dude on\n```\n"))
      .to include('clear.md: `failed: no session` is not in the text')
  end

  it 'takes a text that is not whole yet' do
    expect(faults('matrix.md', "```\nyou$ dude on\n```\n")).to eq [
      'matrix.md: `dude eli global` is in quiet, but no step has it',
      'matrix.md: `dude eli global #3` is in quiet, but no step has it'
    ]
  end

  it 'makes donny when the text makes him' do
    faults('matrix.md', "## New\n```\ndude new\ndude ls\ndude ls\n```\n")
    expect(sandbox.ran[1..4])
      .to eq ['dude new', 'dude ls', 'claude --name donny', 'dude ls']
  end

  it 'wants every quiet step of its text' do
    expect(faults('clear.md', eli(1))).to include(
      'clear.md: `dude eli global #2` is in quiet, but no step has it'
    )
  end

  it 'passes a quiet step that prints nothing' do
    expect(faults('clear.md', eli(2)))
      .not_to include(a_string_including('clear.md:4'))
  end

  context 'when a quiet step prints' do
    let(:out) { '~/.claude/CLAUDE.md:7 x' }

    it 'fails the step with book nothing and the real lines' do
      expect(faults('clear.md', eli(2))).to include(
        "clear.md:4 Eli: `dude eli global` differs\n" \
        "  book: (nothing)\n  gem:\n    ~/.claude/CLAUDE.md:7 x"
      )
    end
  end
end
