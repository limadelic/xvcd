module Book
  class Forward
    def initialize(name, target)
      @name = name
      @target = target
    end

    def html
      <<~HTML
        <!doctype html>
        <html lang="en">
        <head>
        <meta charset="utf-8">
        <title>#{@name.plain}</title>
        <script>#{script}</script>
        <noscript><meta http-equiv="refresh" content="0; url=#{@target}"></noscript>
        </head>
        <body><a href="#{@target}">#{@name.plain}</a></body>
        </html>
      HTML
    end

    private

    def script
      "location.replace('#{@target}' + location.search + location.hash)"
    end
  end
end
