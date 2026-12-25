module Book
  class TextSwitch
    Face = Struct.new(:version, :image, :topics)

    SCRIPT = <<~'JS'
      (() => {
        const tale = document.getElementById('tale');
        const keys = [' ', 'Enter'];
        const hashTopic = () =>
          location.hash.replace('#', '').replace(/_\d+$/, '');
        const pick = (text, file, topics, topic) => {
          const at = topics.includes(topic) ? '#' + topic : '';
          try { localStorage.setItem('book_text', text) } catch (e) {}
          location.href = file + location.search + at;
        };
        window.bookPick = (text, file, topic = hashTopic()) => {
          const same = text === tale.dataset.text;
          const topics = same ? tale.dataset.topics.split(' ') : [];
          pick(text, file, topics, topic);
        };
        const stop = e => keys.includes(e.key) && e.stopPropagation();
        const go = () => window.bookPick(tale.dataset.text, tale.dataset.file);
        tale.addEventListener('keydown', stop);
        tale.addEventListener('click', go);
      })();
    JS

    def initialize(version, faces)
      @version = version
      @faces = faces
    end

    def guard
      return '' unless @version.default?

      <<~HTML
        <script>
        try { if (localStorage.getItem('book_text') === 'poignant') location.replace('poignant.html' + location.search + location.hash); else if (localStorage.getItem('book_text') === 'matrix') location.replace('matrix.html' + location.search + location.hash) } catch (e) {}
        </script>
      HTML
    end

    def html
      [button, "<script>\n#{SCRIPT}</script>"].join("\n")
    end

    private

    def button
      %(<button id="tale" type="button" aria-label="#{label}" ) +
        %(data-tip="#{@version.name}" data-text="#{nxt.version.name}" ) +
        %(data-file="#{nxt.version.file}" ) +
        %(data-topics="#{nxt.topics.join(' ')}">) +
        %(<img src="#{here.image}" alt=""></button>)
    end

    def label
      "This is the #{@version.name} text. " \
        "Switch to the #{nxt.version.name} one."
    end

    def here
      @faces.find { |face| face.version.name == @version.name }
    end

    def nxt
      @faces.rotate(@faces.index(here) + 1).first
    end
  end
end
