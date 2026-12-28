require_relative '../spec_helper'

describe 'the page number' do
  let(:css) do
    File.read(File.expand_path('../../docs/theme/book.css', __dir__))
  end

  def color
    value = css[/\.left > footer,\n\.right > footer \{[^}]*color: ([^;]+);/, 1]
    name = value[/var\((--[\w-]+)\)/, 1]
    name ? css[/#{name}: (#\h{6});/, 1] : value
  end

  def luminance(hex)
    channels = hex.scan(/\h\h/).map { |pair| pair.to_i(16) / 255.0 }
    r, g, b = channels.map do |c|
      c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055)**2.4
    end
    0.2126 * r + 0.7152 * g + 0.0722 * b
  end

  def contrast(text, paper)
    light, dark = [luminance(text), luminance(paper)].sort.reverse
    (light + 0.05) / (dark + 0.05)
  end

  it 'has a contrast of 4.5 on the darkest paper of the light look' do
    expect(contrast(color, '#e6d7b4')).to be >= 4.5
  end
end
