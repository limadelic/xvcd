module Book
  class TextSwitch
    Face = Struct.new(:version, :image, :topics)

    SCRIPT = <<~'JS'
      (() => {
        const tale = document.getElementById('tale');
        const { text, file, topics } = tale.dataset;
        const keys = [' ', 'Enter'];
        const theme = () => document.documentElement.dataset.theme;
        const topic = () => location.hash.slice(1).replace(/_\d+$/, '');
        const at = id => (topics.split(' ').includes(id) ? '#' + id : '');
        const save = (key, value) => {
          try { localStorage.setItem(key, value) } catch (e) {}
        };
        const go = () => {
          save('book_text', text);
          save('book_theme', theme() || 'classic');
          location.href = file + location.search + at(topic());
        };
        const stop = e => keys.includes(e.key) && e.stopPropagation();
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
