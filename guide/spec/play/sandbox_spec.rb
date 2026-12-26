require_relative '../spec_helper'
require_relative '../../play/sandbox'
require_relative '../../play/world'

describe Play::Sandbox do
  let(:play) { File.expand_path('../../play', __dir__) }

  def shadowed(dir)
    Class.new(described_class) do
      define_method(:path) { "#{dir}:#{super()}" }
    end
  end

  %w[open security].each do |name|
    it "has a #{name} that says nothing and fails" do
      described_class.open { expect(_1.run(name)).to eq ['', 1] }
    end
  end

  %w[claude open security].each do |name|
    it "finds the #{name} of the play folder" do
      described_class.open do |box|
        expect(box.run("command -v #{name}")).to eq ["#{play}/#{name}", 0]
      end
    end

    it "does not run with another #{name} first in its PATH" do
      Dir.mktmpdir do |dir|
        File.write(File.join(dir, name), "#!/bin/sh\n", perm: 0o755)
        expect { shadowed(dir).open { nil } }
          .to raise_error("not the #{name} of play: #{dir}/#{name}")
      end
    end
  end

  it 'writes here below the folder where the commands run' do
    described_class.open do |box|
      box.run('mkdir other')
      box.run('cd other')
      box.here('a/b.md', 'x')
      expect(box.run('cat a/b.md')).to eq ['x', 0]
      expect { box.read('a/b.md') }.to raise_error(Errno::ENOENT)
    end
  end

  it 'starts with the gems of the folder it is given' do
    described_class.open do |first|
      first.write('dude.rb', 'x', first.gems)
      described_class.open(first.gems) do |box|
        expect(box.run("cat #{box.gems}/dude.rb")).to eq ['x', 0]
      end
    end
  end

  it 'writes to the home when no base is given' do
    described_class.open do |box|
      box.run('mkdir other')
      box.run('cd other')
      box.write('a/b.md', 'x')
      expect(box.read('a/b.md')).to eq 'x'
    end
  end

  it 'refuses a cd to an absolute folder outside' do
    Dir.mktmpdir do |outside|
      described_class.open do |box|
        expect { box.run("cd #{outside}") }
          .to raise_error(/not in the sandbox/)
        box.here('a.md', 'x')
        expect(box.read('a.md')).to eq 'x'
      end
      expect(Dir.empty?(outside)).to be true
    end
  end

  it 'refuses a cd above the sandbox' do
    described_class.open do |box|
      expect { box.run('cd ../../..') }
        .to raise_error(/not in the sandbox/)
      box.here('a.md', 'x')
      expect(box.read('a.md')).to eq 'x'
    end
  end

  it 'refuses a neighbour with the same beginning of name' do
    described_class.open do |box|
      neighbour = "#{File.dirname(box.send(:home))}2"
      expect { box.run("cd #{neighbour}") }
        .to raise_error(/not in the sandbox/)
      box.here('a.md', 'x')
      expect(box.read('a.md')).to eq 'x'
    end
  end

  it 'moves within the sandbox' do
    described_class.open do |box|
      box.run('mkdir -p demo/deeper')
      expect(box.run('cd ~')).to eq ['', 0]
      expect(box.run('cd ~/demo')).to eq ['', 0]
      expect(box.run('cd deeper')).to eq ['', 0]
      expect(box.run('pwd')).to eq ['~/demo/deeper', 0]
      expect(box.run('cd ../..')).to eq ['', 0]
      expect(box.run('pwd')).to eq ['~', 0]
      expect(box.run('cd ..')).to eq ['', 0]
    end
  end
end

describe Play::World do
  it 'finds its local from a folder with another name' do
    Play::Sandbox.open do |box|
      box.run('mkdir demo')
      box.run('cd demo')
      before = { 'k' => { 'local' => 'text' } }
      Play::World.new(box, nil, before).prepare(nil, 'k')
      expect(box.run('cat .claude/dudes/dude/CLAUDE.local.md'))
        .to eq ['text', 0]
    end
  end

  it 'shows its local where the commands run' do
    Play::Sandbox.open do |box|
      box.run('mkdir demo')
      box.run('cd demo')
      step = Struct.new(:shown).new('shown')
      before = { 'k' => { 'shown' => true } }
      Play::World.new(box, nil, before).prepare(step, 'k')
      expect(box.run('cat .claude/dudes/dude/CLAUDE.local.md'))
        .to eq ['shown', 0]
    end
  end
end
