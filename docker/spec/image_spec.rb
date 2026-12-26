require 'open3'
require 'tmpdir'

IMAGE = ENV.fetch('IMAGE')
TOOLS = %w[ruby git tmux ps nano claude dude xvcd].freeze
ROOT_MESSAGE = 'This folder belongs to root. ' \
               "Start in a folder of your own.\n"
WHO = 'echo "$(id -u) $HOME $SHELL"'
COMMIT = 'git init -q && git commit -q --allow-empty -m first ' \
         '&& git log -1 --format=%an'
CLAUDE_A = '/home/reader/.claude/a'
CLAUDE_B = '/home/reader/.claude/b'

def sudo(*cmd) = system('sudo', *cmd, exception: true)

def owned(dir, uid, gid)
  sudo('chown', "#{uid}:#{gid}", dir)
  sudo('chmod', '755', dir)
  yield dir
ensure
  sudo('chown', '-R', "#{Process.uid}:#{Process.gid}", dir)
end

def with_folder(uid, gid, &block)
  Dir.mktmpdir { |dir| owned(dir, uid, gid, &block) }
end

def docker(folder, *cmd, mounts: [])
  Open3.capture3(
    'docker', 'run', '--rm', '--init',
    '-v', "#{folder}:/work", *mounts, IMAGE, *cmd
  )
end

RSpec.describe 'xvcd image' do
  [[1234, 1234], [501, 20], [1000, 1000]].each do |uid, gid|
    it "makes files as #{uid}:#{gid} in a folder of #{uid}:#{gid}" do
      with_folder(uid, gid) do |dir|
        _out, err, status = docker(dir, 'touch', 'made.txt')
        stat = File.stat(File.join(dir, 'made.txt'))

        expect(err).to eq('')
        expect(status).to be_success
        expect([stat.uid, stat.gid]).to eq([uid, gid])
      end
    end
  end

  it 'runs as the folder owner with HOME and SHELL set' do
    with_folder(1234, 1234) do |dir|
      out, _err, status = docker(dir, 'sh', '-c', WHO)

      expect(status).to be_success
      expect(out).to eq("1234 /home/reader /bin/bash\n")
    end
  end

  it 'refuses a folder of root and makes nothing in it' do
    with_folder(0, 0) do |dir|
      _out, err, status = docker(dir, 'touch', 'made.txt')

      expect(status.exitstatus).to eq(1)
      expect(err).to eq(ROOT_MESSAGE)
      expect(Dir.children(dir)).to be_empty
    end
  end

  it 'keeps the claude folder writable under the next owner' do
    volume = "xvcd-spec-#{Process.pid}"
    mounts = ['-v', "#{volume}:/home/reader/.claude"]

    with_folder(1234, 1234) do |dir|
      _out, _err, status = docker(dir, 'touch', CLAUDE_A, mounts: mounts)
      expect(status).to be_success

      with_folder(501, 20) do |other|
        _out, _err, status = docker(other, 'touch', CLAUDE_B, mounts: mounts)
        expect(status).to be_success
      end
    end
  ensure
    system('docker', 'volume', 'remove', volume)
  end

  it 'has the tools on the login path, and ruby answers' do
    with_folder(1234, 1234) do |dir|
      script = "for t in #{TOOLS.join(' ')}; do " \
               'command -v "$t" || exit 1; done && ruby -v'
      out, _err, status = docker(dir, 'bash', '-lc', script)
      names = out.lines.map { File.basename(_1.strip) }

      expect(status).to be_success
      expect(names).to include(*TOOLS)
      expect(out).to include('ruby 4.0')
    end
  end

  it 'makes a first commit as reader' do
    with_folder(1234, 1234) do |dir|
      out, _err, status = docker(dir, 'sh', '-c', COMMIT)

      expect(status).to be_success
      expect(out).to eq("reader\n")
    end
  end
end
