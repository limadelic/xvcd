require_relative '../spec_helper'
require_relative '../../book/name'
require_relative '../../book/text'

describe Book::Text do
  let(:plan) do
    double(
      parts: { 'Part 1' => [] }, chapters: { 'Chapter 1: Start' => [] },
      topics: %w[Yolo Local]
    )
  end
  let(:name) { Book::Name.new("# The Dude’s Guide\n\nto It\n\nby: me\n") }

  def text(raw)
    described_class.new(raw, plan, name)
  end

  it 'cuts the text into chapter openings and topics' do
    sut = text("# Part 1\n# Chapter 1: Start\nHey.\n## Yolo\nGo.\n")
    expect([sut.of('Chapter 1: Start'), sut.of('Yolo')]).to eq(%w[Hey. Go.])
  end

  it 'gives an empty text for a topic that is not written' do
    expect(text("## Yolo\nGo.\n").of('Local')).to eq('')
  end

  it 'keeps another heading, or a second one, in the topic' do
    sut = text("## Yolo\nGo.\n### Why\nSo.\n## Yolo\nEnd.\n")
    expect(sut.of('Yolo')).to eq("Go.\n## Why\nSo.\n## Yolo\nEnd.")
  end

  it 'takes out a --- line, but not in a code block' do
    sut = text("## Yolo\nA\n---\n```\n# Local\n---\n```\n")
    expect(sut.of('Yolo')).to eq("A\n\n```\n# Local\n---\n```")
  end

  it 'takes the title and the byline of the book as no topic' do
    expect { text("# The Dude's Guide to It\n\nby: me\n") }.not_to raise_error
  end

  it 'stops on words outside a topic' do
    expect { text("# Part 1\nLost words.\n") }.to raise_error(
      'text outside a topic: Lost words.'
    )
  end
end
