require 'pty'

class Terminal
  def initialize(*cmd)
    @io, @in, @pid = PTY.spawn(*cmd)
    @buf = ''.b
  end

  def read_until(word)
    @buf << @io.readpartial(1024) until @buf.match?(word)
    @buf
  rescue EOFError, Errno::EIO
    raise "no #{word}"
  end

  def write(keys) = @in.write(keys)

  def finish
    drain
    Process.wait2(@pid).last.exitstatus
  end

  def drain
    loop { @io.readpartial(1024) }
  rescue EOFError, Errno::EIO
    nil
  end

  def kill
    Process.kill('KILL', @pid)
    Process.wait2(@pid)
  rescue Errno::ESRCH, Errno::ECHILD
    nil
  end
end
