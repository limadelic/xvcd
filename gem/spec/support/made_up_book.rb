require 'socket'
require_relative 'made_up_pages'

module MadeUpBook
  module_function

  def serve(body = MadeUpPages::BOOK, type = 'text/html')
    door = TCPServer.new('127.0.0.1', 0)
    Thread.new { answer(door, reply(body, type)) }
    address(door)
  end

  def closed
    door = TCPServer.new('127.0.0.1', 0)
    address(door).tap { door.close }
  end

  def address(door) = "http://127.0.0.1:#{door.addr[1]}/matrix.html"

  def answer(door, text)
    speak(door.accept, text)
  ensure
    door.close
  end

  def speak(io, text)
    io.each_line.take_while { _1 != "\r\n" }
    io.write(text)
    io.close
  end

  def reply(body, type)
    "HTTP/1.1 200 OK\r\nContent-Type: #{type}\r\n" \
      "Content-Length: #{body.bytesize}\r\nConnection: close\r\n\r\n#{body}"
  end
end
