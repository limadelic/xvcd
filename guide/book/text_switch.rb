module Book
  class TextSwitch
    Face = Struct.new(:version, :image, :topics)

    SCRIPT = File.read(File.join(__dir__, '..', 'docs', 'theme', 'faces.js'))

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
      wrap = %(<div class="tale" data-text="#{@version.name}">)
      [wrap, button, "#{menu}</div>", script].join("\n")
    end

    private

    def script
      "<script>\n#{SCRIPT}</script>"
    end

    def menu
      list = @faces.map { |face| choice(face) }.join("\n")
      %(<div id="tale-faces" class="faces">\n#{list}\n</div>)
    end

    def button
      name = @version.name
      %(<button id="tale" type="button" aria-expanded="false" ) +
        %(aria-controls="tale-faces" aria-label="Text: #{name}. ) +
        %(Choose a text."><img src="#{present.image}" alt=""></button>)
    end

    def present
      @faces.find { |face| current?(face) }
    end

    def choice(face)
      mark = current?(face) ? ' aria-current="true"' : ''
      %(<button type="button" data-text="#{face.version.name}" ) +
        %(data-file="#{face.version.file}" ) +
        %(data-topics="#{face.topics.join(' ')}"#{mark}>) +
        %(<img src="#{face.image}" alt="">) +
        %(<span>#{face.version.name}</span></button>)
    end

    def current?(face)
      face.version.name == @version.name
    end
  end
end
