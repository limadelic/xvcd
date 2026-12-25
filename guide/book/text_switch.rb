module Book
  class TextSwitch
    def initialize(version, face)
      @version = version
      @other = version.other
      @face = face
    end

    def guard
      return '' unless @version.default?

      <<~HTML
        <script>
        try { if (localStorage.getItem('book_text') === '#{@other.name}') location.replace('#{@other.file}' + location.search + location.hash) } catch (e) {}
        </script>
      HTML
    end

    def html
      <<~HTML
        <button id="tale" type="button" aria-label="#{label}" data-tip="#{@version.name}"><img src="#{@face}" alt=""></button>
        <script>
        (() => {
          const tale = document.getElementById('tale');
          const topic = () => {
            const id = location.hash.slice(1), first = id.replace(/_\\d+$/, '');
            return '#' + (document.getElementById(first) ? first : id);
          };
          tale.addEventListener('keydown', e => [' ', 'Enter'].includes(e.key) && e.stopPropagation());
          tale.addEventListener('click', () => {
            try { localStorage.setItem('book_text', '#{@other.name}') } catch (e) {}
            location.href = '#{@other.file}' + location.search + topic();
          });
        })();
        </script>
      HTML
    end

    private

    def label
      "This is the #{@version.name} text. Switch to the #{@other.name} one."
    end
  end
end
