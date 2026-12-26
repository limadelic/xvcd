require_relative 'xvcd/version'

module Xvcd
  def self.call
    puts "xvcd #{VERSION}"
  end
end
