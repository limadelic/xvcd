module Book
  class Edition
    def initialize(root)
      @root = root
    end

    def date
      `git -C #{@root} log -1 --format=%cs -- .`.strip
    end
  end
end
