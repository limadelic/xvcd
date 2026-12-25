module Book
  class Webp
    def self.size(bytes)
      case bytes.byteslice(12, 4)
      when 'VP8 ' then lossy(bytes)
      when 'VP8L' then lossless(bytes)
      when 'VP8X' then extended(bytes)
      end
    end

    def self.lossy(bytes)
      bytes.byteslice(26, 4).unpack('vv').map { |side| side & 0x3fff }
    end

    def self.lossless(bytes)
      bits = bytes.byteslice(21, 4).unpack1('V')
      [(bits & 0x3fff) + 1, ((bits >> 14) & 0x3fff) + 1]
    end

    def self.extended(bytes)
      [bytes.byteslice(24, 3), bytes.byteslice(27, 3)].map do |side|
        (side + "\0".b).unpack1('V') + 1
      end
    end
  end
end
