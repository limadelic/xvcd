RSpec.describe 'the pictures the page asks for' do
  let(:css) { /url\(\s*["']?([^"')]+)/ }
  let(:tag) { /<img\b[^>]*?\bsrc=["']?([^"'\s>]+)/ }

  it 'asks for exactly these addresses' do
    files = Dir.glob(File.expand_path('../../lib/xvcd/page/*', __dir__))
    asked = files.flat_map do |file|
      text = File.read(file)
      [css, tag].flat_map { |pattern| text.scan(pattern).flatten }
    end
    expect(asked.uniq.sort).to eq(
      %w[
        https://xvcd.org/pictures/back_face.webp
        https://xvcd.org/pictures/cover.webp
        https://xvcd.org/pictures/cover_face.webp
        https://xvcd.org/pictures/cover_matrix.webp
        https://xvcd.org/pictures/switch.webp
      ]
    )
  end
end
