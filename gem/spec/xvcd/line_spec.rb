require 'xvcd/line'

RSpec.describe Xvcd::Line do
  def refused(text)
    described_class.new(text).text
    nil
  rescue Xvcd::Reject => e
    e.status
  end

  it 'gives back a line of text' do
    expect(described_class.new('dude ls').text).to eq 'dude ls'
  end

  it 'refuses an empty line' do
    expect(refused('')).to eq 400
  end

  it 'refuses a line over 500 characters' do
    expect(refused('a' * 501)).to eq 400
  end

  it 'refuses a control character' do
    expect(refused("dude\nls")).to eq 400
  end

  it 'refuses a text that is not valid UTF-8' do
    expect(refused("\xff".dup.force_encoding('UTF-8'))).to eq 400
  end
end
