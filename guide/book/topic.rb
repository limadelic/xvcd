require_relative 'draft'
require_relative 'fit'
require_relative 'slug'

module Book
  class Topic
    attr_reader :name, :chapter

    def initialize(name, text, chapter = nil)
      @name = name
      @chapter = chapter
      @body = Fit.new(text.of(name))
      @opening = Fit.new(chapter ? text.of(chapter) : '')
    end

    def id
      Slug.of(@name)
    end

    def written?
      !@body.empty?
    end

    def pages
      return [] unless written?

      (opening + led(heading, @body)).map { |page| hard_breaks(page) }
    end

    def tall
      [@opening, @body].flat_map(&:tall)
    end

    private

    def opening
      opens? ? led(mark('chapter opening'), @opening) : []
    end

    def opens?
      !@opening.empty?
    end

    def heading
      title = "# #{@name}\n\n#{Draft.of(@name)}"
      @chapter && !opens? ? "#{mark('chapter')}\n\n#{title}" : title
    end

    def mark(kind)
      %(<p class="#{kind}">#{@chapter}</p>)
    end

    def led(lead, fit)
      first, *rest = fit.pages
      ["#{lead}\n\n#{first}", *rest]
    end

    def hard_breaks(page)
      page.gsub(/(?<!\\)\\$/) { '\\\\' }
    end
  end
end
