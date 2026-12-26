require_relative '../spec_helper'
require_relative '../helpers/commands'

describe Commands do
  it 'takes what the reader types, with no prompt and no output' do
    text = "# Bar\n```\n$ dude ls\n  dude\n> /model\n> ! dude local\n```\n"
    expect(described_class.of(text)).to eq(
      '# Bar' => ['dude ls', '/model', '! dude local']
    )
  end
end
