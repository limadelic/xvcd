require 'json'

module Book
  class Manifest
    SHORT = 'The Dude'.freeze

    def initialize(name, version)
      @name = name
      @version = version
    end

    def json
      JSON.pretty_generate(
        name: @name.plain, short_name: SHORT, start_url: @version.start,
        scope: './', display: 'standalone',
        icons: [192, 512].map { |size| icon(size) }
      )
    end

    private

    def icon(size)
      {
        src: @version.icon(size), sizes: "#{size}x#{size}", type: 'image/png'
      }
    end
  end
end
