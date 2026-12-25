require_relative '../spec_helper'
require_relative '../../book/plan'

describe Book::Plan do
  let(:sut) do
    described_class.new(File.expand_path('../../index.yml', __dir__))
  end

  it 'has the parts in order, also those with no topics' do
    expect(sut.parts.keys).to eq(
      ['Intro', 'Part 1: Solo Dude', 'Part 2', 'Part 3']
    )
    expect(sut.parts['Part 2']).to eq([])
  end

  it 'has the topics of a part, with or with no chapters' do
    expect(sut.parts['Intro'].last).to eq('The guide')
    expect(sut.parts['Part 1: Solo Dude'].size).to eq(12)
  end

  it 'has the chapters with their topics' do
    expect(sut.chapters['Chapter 2: Bar']).to eq(
      ['Brain', 'Sun and moon', 'Models']
    )
  end

  it 'gives the chapter that starts at a topic' do
    expect(sut.chapter_at('Brain')).to eq('Chapter 2: Bar')
    expect(sut.chapter_at('Models')).to be_nil
  end
end
