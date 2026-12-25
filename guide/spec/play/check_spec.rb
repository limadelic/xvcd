require_relative '../spec_helper'
require_relative '../../play/check'

describe Play::Check do
  let(:sandbox) do
    Class.new do
      attr_reader :ran

      def run(command, **)
        (@ran ||= []) << command
        ['', 0]
      end

      def write(*) = nil
    end.new
  end

  def faults(name, text)
    allow(File).to receive(:read).and_call_original
    allow(File).to receive(:read).with(name, encoding: 'UTF-8')
      .and_return(text)
    described_class.new(name, sandbox, 'book').faults
  end

  it 'wants every message in a whole text' do
    expect(faults('clear.md', "```\n$ dude on\n```\n"))
      .to include('clear.md: `failed: no session` is not in the text')
  end

  it 'takes a text that is not whole yet' do
    expect(faults('matrix.md', "```\nyou$ dude on\n```\n")).to eq []
  end

  it 'makes donny when the text makes him' do
    faults('matrix.md', "## New\n```\ndude new\ndude ls\ndude ls\n```\n")
    expect(sandbox.ran[1..4])
      .to eq ['dude new', 'dude ls', 'claude --name donny', 'dude ls']
  end
end
