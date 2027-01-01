require 'open3'
require 'timeout'
require_relative 'client'
require_relative 'image'

PORT = 1999
ORIGIN = "http://127.0.0.1:#{PORT}".freeze
LINK = %r{http://127\.0\.0\.1:#{PORT}/\S+}
NET_LINE = 'The book comes from the internet. Connect, then run xvcd again.'
AGAIN = 'Open it again at'

module PageHelpers
  def now = Process.clock_gettime(Process::CLOCK_MONOTONIC)

  def volume_of(tag) = "xvcd-page-#{Process.pid}-#{tag}"

  def boot(folder, tag, publish: true, flags: [], mounts: [])
    @volumes << volume_of(tag)
    out, err, status = Open3.capture3(
      *run_args(folder, tag, publish, flags, mounts)
    )
    expect(status).to be_success, err
    out.strip.tap { @ids << _1 }
  end

  def run_args(folder, tag, publish, flags, mounts)
    [
      'docker', 'run', '-d', '--init', *publish_flags(publish), *flags,
      '-v', "#{folder}:/work",
      '-v', "#{volume_of(tag)}:/home/reader/.claude",
      *mounts,
      IMAGE
    ]
  end

  def publish_flags(publish)
    publish ? ['-p', "127.0.0.1:#{PORT}:#{PORT}"] : []
  end

  def clean(id)
    Open3.capture2e('docker', 'stop', id)
    Open3.capture2e('docker', 'container', 'remove', id)
  end

  def show(ids)
    ids.each { puts visible(logs(_1)) }
  end

  def visible(text) = text.lines.reject { _1.include?('token=') }.join

  def logs(id) = Open3.capture2e('docker', 'logs', id).first

  def link_of(id)
    Timeout.timeout(120) { wait_log(id, 'link') { _1[LINK] } }
  end

  def wait_again(id)
    Timeout.timeout(100) do
      wait_log(id, 'again line') { _1[/#{AGAIN} (\S+)/, 1] }
    end
  end

  def wait_log(id, what, &find)
    loop do
      found = look(id, what, &find)
      return found if found

      sleep 0.2
    end
  end

  def look(id, what)
    alive, text = running?(id), logs(id)
    found = yield text
    return found if found

    raise "no #{what}, container stopped:\n#{visible(text)}" unless alive
  end

  def wait_for(id) = Open3.capture2('docker', 'wait', id).first.to_i

  def exit_of(id)
    Open3.capture2('docker', 'inspect', '-f', '{{.State.ExitCode}}', id)
      .first.to_i
  end

  def running?(id)
    Open3.capture2('docker', 'inspect', '-f', '{{.State.Running}}', id)
      .first.strip == 'true'
  end

  def volume?(name)
    Open3.capture2e('docker', 'volume', 'inspect', name).last.success?
  end
end
