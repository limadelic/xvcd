require_relative 'phone'

module Book
  class Theme
    JS = %w[book search drawer rain tape shell theme].freeze

    def initialize(dir)
      @dir = dir
      @phone = Phone.new(read('phone.css'))
    end

    def css
      @phone.expand(
        book_css + cover_css + face_css + back_css + read('drawer.css') +
        read('matrix.css') + read('front.css') + read('edition.css')
      )
    end

    def js
      @phone.expand(JS.map { |name| read("#{name}.js") }.join)
    end

    def template
      read('template.html.erb')
    end

    def letters
      path('letters.json')
    end

    def image(file, type = 'webp')
      return unless File.exist?(path(file))

      "data:image/#{type};base64,#{[File.binread(path(file))].pack('m0')}"
    end

    private

    def book_css
      read('book.css').gsub('switch.webp', image('switch.webp').to_s)
    end

    def cover_css
      read('cover.css').gsub('cover.webp', image('cover.webp'))
    end

    def face_css
      face = image('cover_face.webp')
      face ? read('face.css').gsub('cover_face.webp', face) : ''
    end

    def back_css
      read('back.css').gsub('back_face.webp', image('back_face.webp').to_s)
    end

    def path(name)
      File.join(@dir, name)
    end

    def read(name)
      File.read(path(name), encoding: 'UTF-8')
    end
  end
end
