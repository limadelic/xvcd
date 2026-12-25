module Book
  class Cover
    def initialize(name, portrait = nil)
      @name = name
      @portrait = portrait
    end

    def front
      <<~HTML
        <section class="page cover" id="cover">
        <span class="band b1" aria-hidden="true"></span>
        <span class="band b2" aria-hidden="true"></span>
        <span class="band b3" aria-hidden="true"></span>
        <span class="band b4" aria-hidden="true"></span>
        <div class="rule r1" aria-hidden="true"></div>
        <div class="rule r2" aria-hidden="true"></div>
        <div class="text">
        <h1>#{@name.title}</h1>
        <p>#{@name.subtitle}</p>
        <div class="emboss"><div class="art" role="img" aria-label="The Dude in gold"></div></div>
        </div>
        <div class="byline">#{coin}<p class="by">#{@name.by}</p></div></section>
      HTML
    end

    def back
      <<~HTML
        <section class="page back" id="back" aria-label="Back cover."><div class="rule r1" aria-hidden="true"></div><div class="rule r2" aria-hidden="true"></div><div class="text">
        <p>🎳</p>
        <p>The book is alive and grows.</p>
        </div></section>
      HTML
    end

    private

    def coin
      return '' unless @portrait

      %(<span class="coin"><img src="#{@portrait}" alt="the human"></span>)
    end
  end
end
