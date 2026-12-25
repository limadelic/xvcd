module Book
  Unit = Struct.new(
    :kind, :id, :name, :left, :pages, :chapter, keyword_init: true
  ) do
    def rows
      chapter ? 2 : 1
    end
  end
end
