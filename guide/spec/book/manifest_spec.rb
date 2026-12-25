require_relative '../spec_helper'
require_relative '../../book/manifest'
require_relative '../../book/name'
require_relative '../../book/version'

describe Book::Manifest do
  let(:name) { Book::Name.new("# Tom & Jerry\n\nfor Tests\n") }
  let(:json) do
    JSON.parse(described_class.new(name, Book::Version.new('poignant')).json)
  end

  it 'has the names, the start page and the display' do
    expect(json).to include(
      'name' => 'Tom & Jerry for Tests', 'short_name' => 'The Dude',
      'start_url' => 'poignant.html', 'scope' => './',
      'display' => 'standalone'
    )
  end

  it 'has the icons of its text' do
    expect(json['icons'].map { |icon| icon.values_at('src', 'sizes') }).to eq(
      [
        %w[icon_poignant_192.png 192x192], %w[icon_poignant_512.png 512x512]
      ]
    )
  end
end
