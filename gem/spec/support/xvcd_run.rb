require 'timeout'
require 'uri'
require_relative 'stand_ins'

class XvcdRun
  LINE = 'The guide is open at '
  COMMAND = [RbConfig.ruby, StandIns::BIN].freeze

  attr_reader :pid, :out, :err

  def initialize(home:, stand:, url:, args: [], path: nil)
    @out, out = IO.pipe
    @err, err = IO.pipe
    env = StandIns.env(home, stand, url, path)
    @pid = Process.spawn(env, *COMMAND, *args, out: out, err: err)
    [out, err].each(&:close)
  end

  def address = URI(out.gets.delete_prefix(LINE).strip)

  def finish
    Timeout.timeout(15) { Process.wait2(pid).last.exitstatus }
  end
end
