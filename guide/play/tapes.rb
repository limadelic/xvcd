require 'json'
require_relative 'recorder'
require_relative 'sandbox'

module Play
  class Tapes
    FILE = File.expand_path('../tapes.json', __dir__)

    def initialize(file = nil, recorder: Recorder, sandbox: Sandbox)
      @file = file || FILE
      @recorder = recorder
      @sandbox = sandbox
    end

    def call
      @sandbox.open do |box|
        tapes = @recorder.new(box).call
        File.write(@file, JSON.pretty_generate(tapes) + "\n")
      end
    end
  end
end
