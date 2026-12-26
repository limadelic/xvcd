require_relative '../phone'
require_relative 'picture'

module Book
  class Frame
    class Css
      SHEETS = %w[book cover face back drawer matrix front edition].freeze
      GEM = %w[live coin hold].freeze
      NAMES = %w[switch cover cover_face back_face author_classic].freeze

      def initialize(root)
        @root = root
      end

      def text
        pictures(Phone.new(read('phone.css')).expand(sheets))
      end

      private

      def pictures(css)
        css.gsub(/(#{NAMES.join('|')})\.webp/) do
          Picture.url(Regexp.last_match(1))
        end
      end

      def sheets
        (SHEETS.map { |name| read("#{name}.css") } +
          GEM.map { |name| read("gem/#{name}.css") }).join
      end

      def read(name)
        File.read(File.join(@root, 'docs', 'theme', name), encoding: 'UTF-8')
      end
    end
  end
end
