require_relative '../spec_helper'
require_relative '../../book/phone'

describe Book::Phone do
  let(:sut) { described_class.new("@custom-media --phone (max-width: 700px);") }

  def expand(text, phone = sut)
    phone.expand(text)
  end

  it 'expands the phone name in a media rule' do
    expect(expand('@media (--phone) { a }'))
      .to eq('@media (max-width: 700px) { a }')
  end

  it 'expands the not-phone name to the wide side' do
    expect(expand('@media not (--phone) { a }'))
      .to eq('@media (min-width: 701px) { a }')
  end

  it 'expands a name joined with another condition' do
    expect(expand('@media not (--phone) and (hover: none) {'))
      .to eq('@media (min-width: 701px) and (hover: none) {')
  end

  it 'expands a name joined in a screen query' do
    expect(expand('@media screen and (--phone) {'))
      .to eq('@media screen and (max-width: 700px) {')
  end

  it 'expands the name in a js string' do
    expect(expand("matchMedia('(--phone)')"))
      .to eq("matchMedia('(max-width: 700px)')")
  end

  it 'expands a list as the phone condition' do
    list = described_class.new(
      "@custom-media --phone (max-width: 700px), " \
      "(max-width: 1024px) and (orientation: portrait);\n"
    )
    wide = '(max-width: 700px), (max-width: 1024px) and (orientation: portrait)'
    expect(expand('@media (--phone) {', list)).to eq("@media #{wide} {")
  end

  it 'refuses the not-phone name when the phone is a list' do
    list = described_class.new(
      "@custom-media --phone (max-width: 700px), (max-width: 1024px);\n"
    )
    expect { expand('@media not (--phone) {', list) }
      .to raise_error(RuntimeError, /one max-width/)
  end

  it 'leaves text without the name as it is' do
    expect(expand('@media (min-width: 1200px) { a }'))
      .to eq('@media (min-width: 1200px) { a }')
  end
end
