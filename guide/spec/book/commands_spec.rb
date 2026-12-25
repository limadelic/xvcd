require_relative '../spec_helper'
require_relative '../helpers/commands'

describe Commands do
  def commands(version)
    file = File.join(__dir__, '..', '..', 'text', "#{version}.md")
    described_class.of(File.read(file, encoding: 'UTF-8'))
  end

  it 'takes what the reader types, with no prompt and no output' do
    text = "# Bar\n```\n$ dude ls\n  dude\n> /model\n> ! dude local\n```\n"
    expect(described_class.of(text)).to eq(
      '# Bar' => ['dude ls', '/model', '! dude local']
    )
  end

  ['Intro', 'Bootstrap', 'Bar', 'Rules', 'Abide'].each do |name|
    it "is the same in the two texts in #{name}" do
      clear, poignant = %w[clear poignant].map do |version|
        commands(version).find { |title, _| title.end_with?(name) }.last
      end
      expect(clear).to eq(poignant).and(be_any)
    end
  end
end
