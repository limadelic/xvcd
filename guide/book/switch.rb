module Book
  class Switch
    def html
      <<~HTML
        <nav class="themes" aria-label="Theme">
        #{button('classic')}#{button('matrix')}
        </nav>
      HTML
    end

    private

    def button(name)
      %(<button type="button" data-pick="#{name}") +
        %( aria-label="#{name.capitalize}"></button>)
    end
  end
end
