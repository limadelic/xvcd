require 'socket'
require_relative 'support/page_helpers'
require_relative 'support/terminal'

RSpec.describe 'Ctrl-C in the terminal of the book line' do
  include PageHelpers

  let(:name) { "xvcd-ctrlc-#{Process.pid}" }

  after do
    @term&.kill
    Open3.capture2e('docker', 'rm', '-f', name)
    Open3.capture2e('docker', 'volume', 'remove', volume_of('ctrlc'))
  end

  def line(dir)
    volume = "#{volume_of('ctrlc')}:/home/reader/.claude"
    [
      'docker', 'run', '--rm', '--init', '--name', name,
      '-p', "127.0.0.1:#{PORT}:#{PORT}",
      '-v', "#{dir}:/work", '-v', volume, IMAGE
    ]
  end

  def port_free?
    TCPServer.new('127.0.0.1', PORT).close
    true
  rescue Errno::EADDRINUSE
    false
  end

  it 'ends with 0, removes the container and frees the port' do
    with_folder(1234, 1234) do |dir|
      @term = Terminal.new(*line(dir))
      Timeout.timeout(120) { @term.read_until(LINK) }
      @term.write("\x03")

      expect(Timeout.timeout(10) { @term.finish }).to eq 0
      gone = Open3.capture2e('docker', 'container', 'inspect', name)
      expect(gone.last).not_to be_success
      expect(port_free?).to be true
    end
  end
end
