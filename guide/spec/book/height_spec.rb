require_relative '../spec_helper'
require_relative '../../book/height'

describe Book::Height do
  {
    'a paragraph' => ['x' * 63, 78],
    'a heading' => ['## Why', 55],
    'a list' => ["- one\n- two", 78],
    'a quote' => ['> hey', 70],
    'a table' => ["| a | b |\n| :- | :- |\n| c | d |", 82],
    'a code block' => ["```\na\nb\n```", 98],
    'two blocks' => ["one\n\ntwo", 96],
    'a figure' => [
      '![An empty bathrobe.](pictures/robe.webp "Nobody told the robe.")', 372
    ]
  }.each do |kind, (page, pixels)|
    it "measures #{kind}" do
      expect(described_class.of(page)).to eq(pixels)
    end
  end
end
