require_relative '../phone'

module Book
  class Frame
    class Js
      HEAD = 'gem/head.js'.freeze
      READY = %w[
        gem/here.js gem/list.js book.js search.js drawer.js rain.js tape.js
        gem/term.js gem/row.js gem/finger.js gem/live.js shell.js theme.js
      ].freeze
      GUARDED = %w[gem/list.js book.js drawer.js shell.js theme.js].freeze

      def initialize(root)
        @root = root
      end

      def text
        Phone.new(read('phone.css')).expand(read(HEAD) + ready)
      end

      private

      def ready
        body = READY.map { |name| part(name) }.join
        "document.addEventListener('DOMContentLoaded', () => {\n#{body}});\n"
      end

      def part(name)
        text = read(name)
        return text unless GUARDED.include?(name)

        "try {\n#{text}} catch (e) {\n  console.error(e);\n}\n"
      end

      def read(name)
        File.read(File.join(@root, 'docs', 'theme', name), encoding: 'UTF-8')
      end
    end
  end
end
