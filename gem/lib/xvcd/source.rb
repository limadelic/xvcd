require_relative 'download'
require_relative 'parts'

module Xvcd
  class Source
    FRAME = File.join(__dir__, 'page', 'frame.html')
    TAKEN = File.read(FRAME, encoding: 'UTF-8').scan(/\bid="([^"]+)"/).flatten
    NET = 'The book comes from the internet. Connect, then run xvcd again.'
    BAD = 'The book did not arrive complete. Run xvcd again later.'

    def call
      text = Download.new.call
      return { line: text == :net ? NET : BAD } unless text.is_a?(String)

      parts(text) || { line: BAD }
    end

    private

    def parts(text)
      Parts.new(text, TAKEN).call&.merge(line: nil)
    rescue StandardError
      nil
    end
  end
end
