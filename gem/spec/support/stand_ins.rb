require 'tmpdir'
require_relative 'login'

module StandIns
  ROOT = File.expand_path('../..', __dir__)
  BIN = File.join(ROOT, 'bin', 'xvcd')
  OPEN = <<~'SH'
    #!/bin/sh
    printf '%s' "$1" > "$(dirname "$0")/opened"
  SH
  CLAUDE = <<~'SH'
    #!/bin/sh
    echo claude-up
    sleep 30
  SH
  DUDE = <<~'SH'
    #!/bin/sh
    d="$(dirname "$0")"
    if [ -f "$d/named" ]; then
      case "$1" in
        ls) cat "$d/named" ;;
        version) echo 0.2.7 ;;
      esac
    else
      echo "$*"
    fi
  SH
  DUDE_ENDING = <<~'SH'
    #!/bin/sh
    trap 'sleep 0.5; exit 130' INT
    echo DUDE-UP
    while :; do sleep 1; done
  SH
  DUDE_STUBBORN = <<~'SH'
    #!/bin/sh
    trap '' INT
    echo DUDE-UP
    while :; do sleep 1; done
  SH
  DUDE_READER = <<~'SH'
    #!/bin/sh
    trap '' INT
    echo DUDE-UP
    while read line; do echo "got=$line"; done
  SH
  STANDS = {
    'open' => OPEN, 'xdg-open' => OPEN, 'claude' => CLAUDE, 'dude' => DUDE
  }.freeze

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

  def self.named(folder, name)
    File.write(File.join(folder, 'named'), "#{name}\n")
  end

  def self.program_in(home, name, body)
    stand_in(home, name, body)
    File.write(File.join(home, '.profile'), "PATH=#{home}:$PATH\n")
    Login.check(home, name)
  end

  def self.open_in(folder)
    STANDS.each { |name, text| write_stand(folder, name, text) }
    folder
  end

  def self.write_stand(folder, name, text)
    file = File.join(folder, name)
    File.write(file, text)
    File.chmod(0o755, file)
  end

  def self.guard!(path = ENV.fetch('PATH'))
    dirs = path.split(File::PATH_SEPARATOR)
    STANDS.each { |name, text| check_first(dirs, name, text) }
  end

  def self.check_first(dirs, name, text)
    first = dirs.map { File.join(_1, name) }.find { File.file?(_1) }
    return if first && File.read(first) == text

    raise 'no stand-in first in PATH'
  end

  def self.env(home, stand, url, path = nil)
    full = "#{stand}:#{ENV.fetch('PATH')}"
    guard!(full)
    {
      'HOME' => home, 'SHELL' => '/bin/sh', 'PATH' => path || full,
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
