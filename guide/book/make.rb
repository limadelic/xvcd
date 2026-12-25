require_relative 'edition'
require_relative 'site'

module Book
  class Make
    def initialize(root, site: Site, edition: Edition)
      @root = root
      @site = site
      @edition = edition
    end

    def call
      puts @site.new(
        root: @root, output: File.join(@root, 'site'),
        edition: @edition.new(@root).date
      ).call
    end
  end
end
