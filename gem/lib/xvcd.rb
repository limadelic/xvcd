module Xvcd
  def self.call(argv) = Command.new(argv).call
end

require_relative 'xvcd/command'
