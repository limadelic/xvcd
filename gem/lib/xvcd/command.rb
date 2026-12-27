require_relative 'hush'
require_relative 'opener'
require_relative 'others'
require_relative 'pages'
require_relative 'presence'
require_relative 'server'
require_relative 'source'
require_relative 'version'

module Xvcd
  class Command
    PAGE = File.join(__dir__, 'page')
    NO_PAGE = 'The guide has no pages. Reinstall xvcd.'
    USAGE = 'usage: xvcd [--version]'
    CONTAINER = { address: '0.0.0.0', port: 1999 }.freeze
    BUSY = "Port #{CONTAINER[:port]} is in use. " \
           'Close what holds it, then run xvcd --container again.'
    CLOSE = 'Press Ctrl-C to close it.'
    CLOSED = 'The guide is closed, but something still runs in the container.'

    def initialize(argv, source: Source.new, opener: Opener.new,
      pages: Pages.new(PAGE), hush: Hush.new, at: CONTAINER, wait: 60,
      others: Others.new)
      @argv, @source, @opener, @pages = argv, source, opener, pages
      @hush, @at, @wait, @others = hush, at, wait, others
    end

    def call
      @hush.hold { quietly { run } }
    rescue Errno::EADDRINUSE
      fault(BUSY)
    end

    private

    def quietly
      yield
    rescue SignalException
      0
    end

    def run
      case @argv
      in [] | ['--container'] then read(container: @argv.any?)
      in ['--version' | '-v'] then version
      else fault(USAGE)
      end
    end

    def read(container: false)
      return fault(NO_PAGE) unless @pages.packed?

      book = @source.call
      return fault(book[:line]) if book[:line]

      serve(book, container)
    end

    def serve(book, container)
      server = listen(book, container)
      show(server, container)
      server.call
    ensure
      close(server)
    end

    def listen(book, container)
      return Server.new(@pages, -> { book }) unless container

      @server = Server.new(@pages, -> { book }, **@at, here: watch)
    end

    def watch
      Presence.new(
        idle: @wait, held: @others.method(:any?), kept: method(:closed)
      ) { Process.kill('INT', Process.pid) }
    end

    def closed
      puts CLOSED, "Open it again at #{@server.again}", CLOSE
      $stdout.flush
    end

    def close(server)
      @hush.ignore
      server&.stop
    end

    def show(server, container)
      puts "The guide is open at #{server.url}", CLOSE
      $stdout.flush
      @opener.call(server.url) unless container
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
