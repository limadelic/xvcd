module Book
  class Forward
    def initialize(name, target, saved = nil)
      @name = name
      @target = target
      @saved = saved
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
      "#{save}location.replace('#{@target}' + location.search + location.hash)"
    end

    def save
      return '' unless @saved

      "try { localStorage.setItem('book_text', '#{@saved}') } catch (e) {}\n"
    end
  end
end
