require 'rspec/expectations'
require 'tmpdir'
require_relative '../../spec/support/guide_client'
require_relative '../../spec/support/made_up_book'
require_relative '../../spec/support/process_tree'
require_relative '../../spec/support/stand_ins'
require_relative '../../spec/support/xvcd_run'

module XvcdWorld
  NET = 'The book comes from the internet. Connect, then run xvcd again. ' \
        '(connect)'

  def setup_stands
    @home = Dir.mktmpdir
    @stand = StandIns.open_in(Dir.mktmpdir)
    @pids = []
  end

  def book = @book ||= MadeUpBook.serve

  def start(url: book, args: [])
    @run = XvcdRun.new(home: @home, stand: @stand, url: url, args: args)
    @pids << @run.pid
    @run
  end

  def open_page
    @client = GuideClient.new(start.address)
    @client.enter
  end

  def opened = File.join(@stand, 'opened')

  def clear_pids
    @pids.flat_map { ProcessTree.tree(_1) + [_1] }.each { ProcessTree.kill(_1) }
  end
end

World(XvcdWorld, RSpec::Matchers)
