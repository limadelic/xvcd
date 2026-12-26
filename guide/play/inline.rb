require_relative 'check'
require_relative 'inline_entry'
require_relative 'sandbox'

module Play
  class Inline
    def self.faults(file, release = 'book')
      text = File.read(file, encoding: 'UTF-8')
      new(File.basename(file), text, entries(release), release: release).faults
    end

    def self.entries(release)
      Check::PLAN['inline'].select do |entry|
        entry.fetch('next', false) == (release == 'next')
      end
    end

    def initialize(name, text, entries, release: 'book', sandbox: Sandbox)
      @name = name
      @text = text
      @entries = entries
      @release = release
      @sandbox = sandbox
    end

    def faults
      @sandbox.open do |base|
        install(base)
        @entries.filter_map { fault(base, _1) }
      end
    end

    private

    def install(base)
      out, code = base.run(
        format(Check::PLAN['install'][@release], Check::VERSIONS)
      )
      raise "no gem to play on:\n#{out}" unless code.zero?
    end

    def fault(base, entry)
      @sandbox.open(base.gems) do |box|
        InlineEntry.new(@name, @text, entry).fault(box)
      end
    end
  end
end
