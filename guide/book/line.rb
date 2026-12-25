require 'erb'

module Book
  class Line
    def self.of(unit, numbers)
      new(
        kind: unit.kind, id: unit.id, name: unit.name,
        number: numbers[unit.id], open: unit.pages.any?,
        chapter: unit.chapter
      )
    end

    def initialize(kind:, id:, name:, number:, open: true, chapter: nil)
      @kind, @id, @name = kind, id, name
      @number = number unless kind == 'part'
      @open = open
      @chapter = chapter
    end

    def to_s
      return dim unless @open

      %(<li class="#{@kind}">#{head}<a href="##{@id}">#{text}</a></li>)
    end

    private

    def dim
      %(<li class="#{@kind} dim" data-id="#{@id}">#{head}#{text}</li>)
    end

    def head
      return unless @chapter

      %(<span class="chapter">#{ERB::Util.html_escape(@chapter)}</span>)
    end

    def text
      name = %(<span class="name">#{ERB::Util.html_escape(@name)}</span>)
      @number ? %(#{name}<span class="number">#{@number}</span>) : name
    end
  end
end
