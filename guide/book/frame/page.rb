require_relative '../shell'
require_relative '../switch'
require_relative 'picture'

module Book
  class Frame
    class Page
      def initialize(name)
        @name = name
      end

      def html
        <<~HTML
          <!doctype html>
          <html lang="en" data-theme="matrix">
          <head>
          <meta charset="utf-8">
          <meta name="viewport" content="width=device-width, initial-scale=1">
          <meta name="dude-live" content="">
          <meta name="dude-line" content="">
          <title></title>
          <link rel="stylesheet" href="guide.css">
          <script src="guide.js"></script>
          </head>
          <body>
          <main id="book"></main>
          <section id="shell" aria-label="Shell">
          <div id="panes"><nav id="tree" aria-label="Files" hidden></nav>
          <div id="screen">
          <template id="motd"><div class="motd"><span class="dude"><img crossorigin="anonymous" src="#{Picture.url('cover_matrix')}" alt=""></span><div class="facts">
          <p class="user"></p>
          <pre class="banner" aria-hidden="true"></pre>
          <p class="name"></p>
          <p>#{@name.subtitle}</p>
          <dl><dt>edition</dt><dd data-fact="edition"></dd><dt>chapters</dt><dd data-fact="chapters"></dd><dt>terms</dt><dd data-fact="terms"></dd><dt>shell</dt><dd data-fact="shell"></dd></dl>
          <div class="author"><span class="avatar" aria-hidden="true"></span><p>#{@name.by}</p></div>
          </div></div></template>
          <div id="log" role="log"></div>
          <form id="prompt" autocomplete="off"><label for="command"></label><input id="command" type="text" autocapitalize="none" autocorrect="off" spellcheck="false" enterkeyhint="go" aria-label="Command"></form>
          </div><div id="ghost" aria-hidden="true" hidden></div></div>
          <nav id="status" aria-label="Shell keys"><b>[dude]</b><span id="at"></span>#{keys}</nav>
          </section>
          #{Switch.new.html}
          <aside id="drawer" hidden>
          <div class="scrim"></div>
          <button type="button" class="menu" aria-expanded="false"
            aria-controls="drawer_panel" aria-label="Contents">☰</button>
          <button type="button" class="find" aria-controls="drawer_panel"
            aria-label="Search" aria-keyshortcuts="/">🔍</button>
          <nav id="drawer_panel" tabindex="-1" data-end="glossary">
          <form role="search"><input id="search" type="search" placeholder="Search"
            aria-label="Search the book" autocomplete="off" autocapitalize="none"
            spellcheck="false" enterkeyhint="go"></form>
          <div class="list"><a class="front" href="#cover">Cover</a></div>
          <div class="list hits" hidden></div>
          </nav>
          </aside>
          <p id="found" class="quiet" role="status"></p>
          <script type="application/json" id="search_index">[]</script>
          </body>
          </html>
        HTML
      end

      private

      def keys
        Shell::KEYS.map do |run, label|
          %(<button type="button" data-run="#{run}">#{label}</button>)
        end.join
      end
    end
  end
end
