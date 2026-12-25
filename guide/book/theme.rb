module Book
  class Theme
    JS = %w[book search drawer rain shell theme].freeze

    def initialize(dir)
      @dir = dir
    end

    def css
      book_css + cover_css + face_css + back_css + read('drawer.css') +
        read('matrix.css') + read('edition.css')
    end

    def js
      JS.map { |name| read("#{name}.js") }.join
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
      back = image('back_face.webp')
      back ? read('back.css').gsub('back_face.webp', back) : ''
    end

    def path(name)
      File.join(@dir, name)
    end

    def read(name)
      File.read(path(name), encoding: 'UTF-8')
    end
  end
end
