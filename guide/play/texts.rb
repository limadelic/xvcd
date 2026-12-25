require_relative 'check'

module Play
  class Texts
    NAMES = %w[clear poignant matrix].freeze

    def initialize(root, check: Check)
      @root = root
      @check = check
    end

    def play
      found = faults('book')
      abort found.join("\n") if found.any?
    end

    def next_release
      puts faults('next')
    end

    def faults(release)
      NAMES.flat_map do |name|
        @check.faults(File.join(@root, 'text', "#{name}.md"), release)
      end
    end
  end
end
