require_relative 'draft'
require_relative 'links'
require_relative 'pages'
require_relative 'part_list'
require_relative 'slug'
require_relative 'topic'
require_relative 'unit'

module Book
  class Source
    def initialize(plan, text, file)
      @plan = plan
      @file = file
      @topics = plan.topics.to_h do |name|
        [name, Topic.new(name, text, plan.chapter_at(name))]
      end
    end

    def units(numbers = {})
      @plan.parts.flat_map do |name, topics|
        patterns = topics.map { |topic| pattern(@topics[topic]) }
        [part(name, patterns, numbers), *patterns]
      end
    end

    def links
      @links ||= Links.new(
        @topics.transform_values { |topic| topic.id if topic.written? }
      )
    end

    def tall
      high = @topics.values.select { |topic| topic.tall.any? }
      high.map do |topic|
        "too tall in #{topic.name}: #{topic.tall.join(' / ')}"
      end
    end

    private

    def pattern(topic)
      Unit.new(
        kind: 'pattern', id: topic.id, name: topic.name, left: true,
        pages: topic.pages.map { |page| html(page) }, chapter: topic.chapter
      )
    end

    def part(name, patterns, numbers)
      open = patterns.any? { |pattern| pattern.pages.any? }
      list = PartList.new(patterns, numbers).pages
      Unit.new(
        kind: 'part', id: Slug.of(name[/\A[^:]+/]), name: name, left: true,
        pages: open ? [html(front(name, patterns)), *list] : []
      )
    end

    def front(name, patterns)
      draft = Draft.of(name) if patterns.any?(&:chapter)
      "# #{name}\n\n#{draft}"
    end

    def html(page)
      Pages.html(links.apply(page, @file))
    end
  end
end
