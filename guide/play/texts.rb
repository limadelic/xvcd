require_relative 'check'
require_relative 'inline'

module Play
  class Texts
    NAMES = %w[clear].freeze

    def initialize(root, check: Check, inline: Inline)
      @root = root
      @check = check
      @inline = inline
    end

    def play
      found = faults('book') + @inline.faults(book)
      abort found.join("\n") if found.any?
    end

    def next_release
      puts faults('next') + @inline.faults(book, 'next')
    end

    def book = File.join(@root, 'text', 'clear.md')

    def faults(release)
      NAMES.flat_map do |name|
        @check.faults(File.join(@root, 'text', "#{name}.md"), release)
      end
    end
  end
end
