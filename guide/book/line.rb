require 'erb'

module Book
  class Line
    def self.of(unit, numbers)
      new(
        kind: unit.kind, id: unit.id, name: unit.name,
        number: numbers[unit.id], open: unit.pages.any?
      )
    end

    def initialize(kind:, id:, name:, number:, open: true)
      @kind = kind
      @id = id
      @name = name
      @number = number unless kind == 'part'
      @open = open
    end

    def to_s
      return %(<li class="#{@kind}"><a href="##{@id}">#{text}</a></li>) if @open

      %(<li class="#{@kind} dim" data-id="#{@id}">#{text}</li>)
    end

    private

    def text
      name = %(<span class="name">#{ERB::Util.html_escape(@name)}</span>)
      @number ? %(#{name}<span class="number">#{@number}</span>) : name
    end
  end
end
