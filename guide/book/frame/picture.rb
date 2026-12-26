module Book
  class Frame
    class Picture
      URL = 'https://xvcd.org/pictures/%s.webp'.freeze

      def self.url(name)
        format(URL, name)
      end
    end
  end
end
