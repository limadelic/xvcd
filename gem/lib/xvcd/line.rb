require_relative 'reject'

module Xvcd
  class Line
    MAX = 500
    CONTROL = /[\x00-\x1f\x7f\u0080-\u009f]/

    def initialize(text)
      @text = text.to_s
    end

    def text
      raise Reject, 400 unless @text.valid_encoding? && fits?

      @text
    end

    private

    def fits? = @text.length.between?(1, MAX) && !CONTROL.match?(@text)
  end
end
