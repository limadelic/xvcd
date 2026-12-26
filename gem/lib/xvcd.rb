require_relative 'xvcd/opener'
require_relative 'xvcd/pages'
require_relative 'xvcd/server'
require_relative 'xvcd/source'
require_relative 'xvcd/version'

module Xvcd
  def self.call
    puts "xvcd #{VERSION}"
  end
end
