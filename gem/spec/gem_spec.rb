RSpec.describe 'xvcd gem' do
  let(:root) { File.expand_path('..', __dir__) }
  let(:spec) { Gem::Specification.load(File.join(root, 'xvcd.gemspec')) }
  let(:shipped) { spec.files }

  it 'is valid' do
    expect(spec.validate).to be true
  end

  it 'ships bin/xvcd and every file under lib' do
    lib = Dir.glob('lib/**/*', base: root)
    lib = lib.select { File.file?(File.join(root, _1)) }
    expect(shipped).to include('bin/xvcd', *lib)
  end

  it 'holds no private path in what it ships' do
    shipped.each do |file|
      text = File.read(File.join(root, file))
      expect(text).not_to match(%r{/Users/|/home/(?!dude\b)})
    end
  end
end
