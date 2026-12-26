module Book
  class TextSwitch
    Face = Struct.new(:version, :image, :topics, :ids)

    SCRIPT = <<~'JS'
      (() => {
        const tale = document.getElementById('tale');
        const { text, file, topics, here } = tale.dataset;
        const ids = here.split(' ');
        const open = new Set(topics.split(' '));
        const keys = [' ', 'Enter'];
        const theme = () => document.documentElement.dataset.theme;
        const unit = id => (ids.includes(id) ? id : id.replace(/_\d+$/, ''));
        const at = hash => {
          const past = ids.slice(0, ids.indexOf(unit(hash.slice(1))) + 1);
          const place = past.filter(id => open.has(id)).pop();
          return place ? '#' + place : '';
        };
        const save = (key, value) => {
          try { localStorage.setItem(key, value) } catch (e) {}
        };
        const go = () => {
          save('book_text', text);
          save('book_theme', theme() || 'classic');
          location.href = file + location.search + at(location.hash);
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
      %(<button id="tale" type="button" aria-label="#{label}" #{data}>) +
        %(<img src="#{here.image}" alt=""></button>)
    end

    def data
      {
        tip: tip, text: nxt.version.name, file: nxt.version.file,
        topics: nxt.topics.join(' '), here: here.ids.join(' ')
      }.map { |key, value| %(data-#{key}="#{value}") }.join(' ')
    end

    def tip
      @version.base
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
