module Xvcd
  module Pour
    private

    def pour(box, io, out)
      loop do
        text = box.pop(timeout: 0.1)
        out << text if text
        return if box.closed? && box.empty? || gone?(io)
      end
    end

    def gone?(io)
      io.read_nonblock(1024, exception: false).nil?
    rescue Errno::ECONNRESET
      true
    end
  end
end
