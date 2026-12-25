require_relative '../spec_helper'
require_relative '../../play/script'

describe Play::Script do
  def steps(text)
    described_class.new(text, ['tldr']).steps.map(&:to_a)
  end

  it 'takes the output under the prompt' do
    text = "## New\n```\n$ dude off\noff: dude\n$ dude on\non: dude\n```\n"
    expect(steps(text)).to eq(
      [
        ['New', 3, 'dude off', 'off: dude', false],
        ['New', 5, 'dude on', 'on: dude', false]
      ]
    )
  end

  it 'knows the prompts of the Matrix' do
    text = "## New\n```\ndude:~$ dude off\noff: dude\nyou$ dude ls\n```\n"
    expect(steps(text)).to eq(
      [
        ['New', 3, 'dude off', 'off: dude', false],
        ['New', 5, 'dude ls', nil, false]
      ]
    )
  end

  it 'takes the next block when there is no prompt' do
    text = "## New\n```\ndude ls\n```\nhe says\n```\n  dude\n```\n"
    expect(steps(text)).to eq([['New', 3, 'dude ls', '  dude', false]])
  end

  it 'leaves what the reader says to the dude' do
    text = "## New\n```\ndude on\n```\n```\ntldr\n```\n"
    expect(steps(text)).to eq([['New', 3, 'dude on', nil, false]])
  end

  it 'leaves the block of the next topic' do
    text = "## New\n```\ndude on\n```\n## Bar\n```\nrug\n```\n"
    expect(steps(text)).to eq([['New', 3, 'dude on', nil, false]])
  end

  it 'knows a command typed in the session' do
    text = "## New\n```\n> ! dude local\n## Riley\n```\n"
    expect(steps(text)).to eq([['New', 3, 'dude local', '## Riley', true]])
  end
end
