module Xvcd
  module Replay
    BACK = 65_536

    private

    def keep(text)
      @heard = now
      @first ||= now
      @text = from_line(@text + text.b)
    end

    def from_line(text)
      return text if text.bytesize <= BACK

      rest = text.byteslice(-BACK..)
      cut = rest.index("\n".b)
      cut ? rest.byteslice(cut + 1..) : rest
    end
  end
end
