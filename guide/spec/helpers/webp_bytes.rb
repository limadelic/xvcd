module WebpBytes
  def self.lossy(width, height)
    body = "\x00\x00\x00\x9d\x01\x2a".b + [width, height].pack('vv')
    riff('VP8 ', body)
  end

  def self.riff(chunk, body)
    size = [body.bytesize].pack('V')
    ['RIFF', [12 + body.bytesize].pack('V'), 'WEBP', chunk, size, body]
      .join.b
  end
end
