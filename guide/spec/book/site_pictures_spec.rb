require_relative '../spec_helper'
require_relative '../../book/site'

describe Book::Site, 'the theme pictures' do
  let(:root) { File.expand_path('../..', __dir__) }
  let(:output) { File.join(Dir.mktmpdir('site'), 'book') }
  let(:html) do
    %w[index.html matrix.html poignant.html].map do |name|
      File.binread(File.join(output, name))
    end
  end
  let(:inside) do
    html.flat_map do |page|
      page.scan(%r{data:image/webp;base64,([A-Za-z0-9+/=]+)}).map do |(data)|
        data.unpack1('m0')
      end
    end
  end

  before do
    described_class.new(root: root, output: output, edition: 'today').call
  end

  %w[
    switch cover cover_face back_face face_clear
    author_classic cover_matrix
  ].each do |name|
    it "writes #{name}.webp with the bytes the pages hold" do
      bytes = File.binread(File.join(output, 'pictures', "#{name}.webp"))
      expect(inside).to include(bytes)
    end
  end

  it 'does not write pictures/author_matrix.webp, the page keeps it inside' do
    expect(File.exist?(File.join(output, 'pictures', 'author_matrix.webp')))
      .to be(false)
  end
end
