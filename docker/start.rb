require 'etc'
require 'find'

class Start
  HOME = '/home/reader'
  VARS = {
    'HOME' => HOME,
    'USER' => 'reader',
    'LOGNAME' => 'reader',
    'SHELL' => '/bin/bash'
  }.freeze
  DENIED = 'This folder belongs to root. Start in a folder of your own.'

  def self.call(argv) = new(argv).call

  def initialize(argv)
    @argv = argv
  end

  def call
    owner = File.stat('.')
    fit(owner.uid, owner.gid) unless owner.uid.zero?
    hand_over(Etc.getpwnam('reader'))
    fail_with(DENIED) unless File.writable?('.')
    exec(VARS, [@argv.first, @argv.first], *@argv.drop(1))
  end

  private

  def fit(uid, gid)
    user = Etc.getpwnam('reader')
    run('groupmod', '-o', '-g', gid.to_s, 'reader') if move?(gid, user.gid)
    run('usermod', '-o', '-u', uid.to_s, 'reader') if move?(uid, user.uid)
  end

  def move?(want, now) = !want.zero? && want != now

  def run(*cmd)
    fail_with("#{cmd.join(' ')} failed") unless system(*cmd)
  end

  def hand_over(user)
    Find.find(HOME) { |path| File.lchown(user.uid, user.gid, path) }
    Process.initgroups('reader', user.gid)
    Process::GID.change_privilege(user.gid)
    Process::UID.change_privilege(user.uid)
    fail_with('still root') if Process.uid.zero? || Process.euid.zero?
  end

  def fail_with(message)
    warn message
    exit 1
  end
end

Start.call(ARGV)
