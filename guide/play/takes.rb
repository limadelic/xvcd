require 'json'
require 'yaml'
require_relative 'check'
require_relative 'script'

module Play
  class Takes
    ROOT = File.expand_path('..', __dir__)
    EXCUSED = YAML.load_file(File.join(__dir__, 'takes.yml')).freeze

    def initialize(root = ROOT)
      @root = root
      @script = Script.read(
        File.join(root, 'text', 'clear.md'), Check::PLAN['said']
      )
    end

    def faults = unexcused + stale

    def differs
      takes.filter_map { |num, take| mismatch(num, take) }
    end

    def listed
      takes.select { _2['command'] == 'dude ls' }
        .map { |num, take| [num, text(take).lines.map(&:strip)] }
    end

    private

    def unexcused = differs.reject { EXCUSED.key?(key(_1)) }

    def stale
      EXCUSED.keys.reject { |excused| differs.any? { key(_1) == excused } }
        .map { "takes: `#{_1}` no longer differs, drop it from takes.yml" }
    end

    def key(take) = "#{take[:mark]} #{take[:command]}"

    def takes
      tapes.flat_map { |num, list| list.map { [num, _1] } }
    end

    def tapes
      JSON.parse(File.read(File.join(@root, 'tapes.json')))
    end

    def mismatch(num, take)
      blocks = printed(take['command'])
      return if blocks.empty? || blocks.include?(text(take))

      { mark: num, command: take['command'], take: text(take) }
    end

    def printed(command)
      @script.steps.select { _1.command == command && _1.shown }
        .map { _1.shown.rstrip }
    end

    def text(take)
      take['pieces'].map(&:last).join.gsub(/\e\[[\d;]*m/, '')
        .delete("\r").rstrip
    end
  end
end
