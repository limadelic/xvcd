require_relative '../spec_helper'
require_relative '../../play/check'

describe Play::Check do
  let(:out) { '' }
  let(:codes) { {} }

  let(:sandbox) do
    Class.new do
      attr_reader :ran

      def initialize(out, codes) = (@out, @codes = out, codes)

      def run(command, **)
        (@ran ||= []) << command
        [@out, @codes.fetch(command, 0)]
      end

      def write(*) = nil

      def read(*) = '- tldr'
    end.new(out, codes)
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

  def clear_quiet(names)
    quiet = { 'clear.md' => names }
    stub_const('Play::Check::PLAN', Play::Check::PLAN.merge('quiet' => quiet))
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

  it 'makes web when the text makes him' do
    faults('matrix.md', "## New\n```\ndude new\ndude ls\ndude ls\n```\n")
    expect(sandbox.ran[1..4])
      .to eq ['dude new', 'dude ls', 'claude --name web', 'dude ls']
  end

  it 'wants every quiet step of its text' do
    clear_quiet(['dude eli global #2'])
    expect(faults('clear.md', eli(1))).to include(
      'clear.md: `dude eli global #2` is in quiet, but no step has it'
    )
  end

  it 'runs and passes a quiet step that prints nothing' do
    expect(faults('clear.md', eli(2)))
      .not_to include(a_string_including('clear.md:4'))
    expect(sandbox.ran[1, 2]).to eq ['dude eli global'] * 2
  end

  context 'when a quiet step prints' do
    let(:out) { '~/.claude/CLAUDE.md:7 x' }

    it 'fails the step with book nothing and the real lines' do
      clear_quiet(['dude eli global #2'])
      expect(faults('clear.md', eli(2))).to include(
        "clear.md:4 Eli: `dude eli global` differs\n" \
        "  book: (nothing)\n  gem:\n    ~/.claude/CLAUDE.md:7 x"
      )
    end
  end

  context 'when a quiet step prints nothing and exits 1' do
    let(:codes) { { 'dude eli global' => 1 } }

    it 'fails the step with its exit code' do
      expect(faults('clear.md', eli(2))).to include(
        a_string_including("clear.md:4 Eli: `dude eli global` exits 1")
      )
    end
  end
end
