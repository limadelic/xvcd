require 'open3'
require 'tmpdir'

IMAGE = ENV.fetch('IMAGE')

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
