require_relative 'support/page_helpers'

STAND = File.expand_path('support/claude_stand_in.sh', __dir__)

RSpec.describe 'the claude of the image' do
  include PageHelpers

  before { @ids, @volumes = [], [] }

  after do |example|
    show(@ids) if example.exception
    @ids.each { clean(_1) }
    @volumes.each { Open3.capture2e('docker', 'volume', 'remove', _1) }
  end

  def real_claude(dir)
    out, _err, status = docker(
      dir, 'sh', '-c', 'readlink -f "$(command -v claude)"'
    )
    expect(status).to be_success
    out.strip
  end

  it 'runs the stand-in mounted over it and the prompt comes back' do
    with_folder(1234, 1234) do |dir|
      mount = "#{STAND}:#{real_claude(dir)}:ro"
      id = boot(dir, 'claude', mounts: ['-v', mount])
      client = PageClient.new(link_of(id), port: PORT)
      client.enter
      chunks = client.run_shell
      client.settle(chunks)

      expect(client.type("claude\r").code).to eq '204'
      ready = client.collect(chunks, 'stand-in ready')
      expect(ready).to include 'stand-in ready'
      expect(client.type('k').code).to eq '204'
      expect(client.collect(chunks, 'got k')).to include 'got k'
      expect(client.type('q').code).to eq '204'
      expect(client.type(%(echo "back=$((40+2))"\r)).code).to eq '204'
      expect(client.collect(chunks, 'back=42')).to include 'back=42'
      client.close_run
    end
  end
end
