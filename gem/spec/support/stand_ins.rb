require 'tmpdir'

module StandIns
  ROOT = File.expand_path('../..', __dir__)
  BIN = File.join(ROOT, 'bin', 'xvcd')
  OPEN = <<~'SH'
    #!/bin/sh
    printf '%s' "$1" > "$(dirname "$0")/opened"
  SH

  OPENERS = %w[open xdg-open]

  FLUSHING = <<~RUBY
    #!#{RbConfig.ruby}
    require 'io/console'
    sleep 1
    STDIN.iflush
    exec '/bin/sh', *ARGV
  RUBY

  PROGRAM = "#!/bin/sh\nexec cat\n"

  def self.stand_in(folder, name, body)
    file = File.join(folder, name)
    File.write(file, body)
    File.chmod(0o755, file)
    file
  end

  def self.open_in(folder)
    OPENERS.each { write_opener(folder, _1) }
    folder
  end

  def self.write_opener(folder, name)
    file = File.join(folder, name)
    File.write(file, OPEN)
    File.chmod(0o755, file)
  end

  def self.guard!(path = ENV.fetch('PATH'))
    dirs = path.split(File::PATH_SEPARATOR)
    OPENERS.each { check_first(dirs, _1) }
  end

  def self.check_first(dirs, name)
    first = dirs.map { File.join(_1, name) }.find { File.file?(_1) }
    return if first && File.read(first) == OPEN

    raise 'no false open first in PATH'
  end

  def self.env(home, stand, url)
    path = "#{stand}:#{ENV.fetch('PATH')}"
    guard!(path)
    {
      'HOME' => home, 'SHELL' => '/bin/sh', 'PATH' => path,
      'RUBYOPT' => "-r#{stub(url)}"
    }
  end

  def self.stub(url)
    file = File.join(Dir.mktmpdir, 'stub.rb')
    File.write(file, <<~RUBY)
      require '#{ROOT}/lib/xvcd/download'
      Xvcd::Download.send(:remove_const, :URL)
      Xvcd::Download::URL = URI('#{url}')
    RUBY
    file
  end
end
