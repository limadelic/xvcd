require 'timeout'
require 'tmpdir'
require 'xvcd/shell'
require_relative '../support/stand_ins'

RSpec.describe Xvcd::Shell, 'keys and size on a real pty' do
  let(:winch_body) do
    <<~SH
      #!/bin/sh
      trap 'echo "WINCH $(stty size)"; exit 0' WINCH
      echo READY
      read -r line
    SH
  end

  around do |example|
    Dir.mktmpdir do |home|
      saved = ENV.values_at('HOME', 'SHELL', 'HISTFILE')
      ENV['HOME'] = home
      ENV['SHELL'] = '/bin/bash'
      ENV['HISTFILE'] = File.join(home, 'history')
      example.run
    ensure
      ENV['HOME'], ENV['SHELL'], ENV['HISTFILE'] = saved
    end
  end

  let(:started) { [] }

  after { started.each(&:stop) }

  def start
    described_class.new(Dir.pwd, [24, 80], idle: 60).tap { started << _1 }
  end

  def read_match(box, pattern)
    Timeout.timeout(5) do
      text = +''
      text << box.pop.to_s until text.match?(pattern)
      text[pattern, 1]
    end
  end

  it 'brings the last line back on the up key' do
    shell = start
    box = shell.attach
    shell.type("echo one-$((1+1))\n")
    read_match(box, /(one-2\r\n.*\$ )/m)
    shell.type("\e[A\n")
    expect(read_match(box, /(one-2)/)).to eq 'one-2'
  end

  it 'gives a new size to the pty and to a program that runs before it' do
    shell = start
    box = shell.attach
    shell.type("echo START=$(stty size)\n")
    expect(read_match(box, /START=(\d+ \d+)\r\n/)).to eq '24 80'
    winch = StandIns.stand_in(ENV['HOME'], 'winch', winch_body)
    shell.type("#{winch}\n")
    read_match(box, /(READY)/)
    shell.resize([40, 100])
    expect(read_match(box, /WINCH (\d+ \d+)\r\n.*\$ /m)).to eq '40 100'
    shell.type("echo SIZE=$(stty size)\n")
    expect(read_match(box, /SIZE=(\d+ \d+)\r\n/)).to eq '40 100'
  end
end
