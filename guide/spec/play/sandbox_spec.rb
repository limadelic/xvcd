require_relative '../spec_helper'
require_relative '../../play/sandbox'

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
end
