require_relative '../spec_helper'
require_relative '../../book/phone'

describe Book::Phone do
  let(:sut) { described_class.new("@custom-media --phone (max-width: 700px);") }
  let(:css) { File.read(File.join(__dir__, '../../docs/theme/phone.css')) }
  let(:both) { described_class.new(css) }
  let(:wide) do
    '(min-width: 1025px), (min-width: 701px) and (orientation: landscape)'
  end

  def expand(text, phone = sut)
    phone.expand(text)
  end

  it 'expands the phone name in a media rule' do
    expect(expand('@media (--phone) { a }'))
      .to eq('@media (max-width: 700px) { a }')
  end

  it 'expands the wide name to its list' do
    expect(expand('@media (--wide) { a }', both))
      .to eq("@media #{wide} { a }")
  end

  it 'spreads a name joined with another condition over each part' do
    spread = '@media (min-width: 1025px) and (hover: none), ' \
             '(min-width: 701px) and (orientation: landscape) ' \
             'and (hover: none) {'
    expect(expand('@media (--wide) and (hover: none) {', both)).to eq(spread)
  end

  it 'expands a name joined in a screen query' do
    expect(expand('@media screen and (--phone) {'))
      .to eq('@media screen and (max-width: 700px) {')
  end

  it 'repeats the screen type over each part of a list' do
    spread = '@media screen and (max-width: 700px), ' \
             'screen and (max-width: 1024px) and (orientation: portrait) {'
    expect(expand('@media screen and (--phone) {', both)).to eq(spread)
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
    phone = '(max-width: 700px), (max-width: 1024px) and ' \
            '(orientation: portrait)'
    expect(expand('@media (--phone) {', list)).to eq("@media #{phone} {")
  end

  it 'leaves text without the name as it is' do
    expect(expand('@media (min-width: 1200px) { a }'))
      .to eq('@media (min-width: 1200px) { a }')
  end

  it 'expands the tablet name to the upright tablet' do
    tablet = '@media (min-width: 701px) and (max-width: 1024px) ' \
             'and (orientation: portrait) { a }'
    expect(expand('@media (--tablet) { a }', both)).to eq(tablet)
  end

  describe 'the sides at each size' do
    let(:sides) do
      {
        [390, 844] => :phone, [700, 900] => :phone, [701, 900] => :phone,
        [768, 1024] => :phone, [820, 1180] => :phone,
        [1024, 1366] => :phone, [1025, 1400] => :wide,
        [1180, 820] => :wide, [1440, 900] => :wide, [844, 390] => :wide
      }
    end

    def feature(name, value, width, height)
      case name
      when 'max-width' then width <= value.to_i
      when 'min-width' then width >= value.to_i
      when 'orientation' then value == orientation(width, height)
      end
    end

    def orientation(width, height)
      height >= width ? 'portrait' : 'landscape'
    end

    def holds?(name, width, height)
      list = css[/@custom-media --#{name} (.+?);/, 1]
      list.split(', ').any? do |part|
        features = part.scan(/\((\w[\w-]*): ([^)]+)\)/)
        features.all? { |f, v| feature(f, v, width, height) }
      end
    end

    it 'holds exactly one of phone and wide, and which one' do
      sides.each do |(width, height), side|
        other = side == :phone ? :wide : :phone
        expect([holds?(side, width, height), holds?(other, width, height)])
          .to eq([true, false]), "#{width}x#{height}"
      end
    end
  end
end
