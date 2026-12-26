require_relative 'hush'
require_relative 'opener'
require_relative 'pages'
require_relative 'server'
require_relative 'source'
require_relative 'version'

module Xvcd
  class Command
    PAGE = File.join(__dir__, 'page')
    NO_PAGE = 'The guide has no pages. Reinstall xvcd.'
    USAGE = 'usage: xvcd [--version]'

    def initialize(argv, source: Source.new, opener: Opener.new,
      pages: Pages.new(PAGE), hush: Hush.new)
      @argv, @source, @opener, @pages = argv, source, opener, pages
      @hush = hush
    end

    def call
      @hush.hold { quietly { run } }
    end

    private

    def quietly
      yield
    rescue SignalException
      0
    end

    def run
      case @argv
      in [] then read
      in ['--version' | '-v'] then version
      else fault(USAGE)
      end
    end

    def read
      return fault(NO_PAGE) unless @pages.packed?

      book = @source.call
      return fault(book[:line]) if book[:line]

      serve(book)
    end

    def serve(book)
      server = Server.new(@pages, -> { book })
      show(server)
      server.call
    ensure
      close(server)
    end

    def close(server)
      @hush.ignore
      server&.stop
    end

    def show(server)
      puts "The guide is open at #{server.url}", 'Press Ctrl-C to close it.'
      $stdout.flush
      @opener.call(server.url)
    end

    def version
      puts "xvcd #{VERSION}"
      0
    end

    def fault(line)
      warn line
      1
    end
  end
end
