module Book
  class Forward
    def initialize(name, version)
      @name = name
      @version = version
    end

    def html
      <<~HTML
        <!doctype html>
        <html lang="en">
        <head>
        <meta charset="utf-8">
        <title>#{@name.plain}</title>
        <script>location.replace('#{target}' + location.search + location.hash)</script>
        <noscript><meta http-equiv="refresh" content="0; url=#{target}"></noscript>
        </head>
        <body><a href="#{target}">#{@name.plain}</a></body>
        </html>
      HTML
    end

    private

    def target
      @version.default? ? '../' : "../#{@version.file}"
    end
  end
end
