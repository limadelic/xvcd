require_relative 'links'
require_relative 'look'
require_relative 'pages'
require_relative 'part_list'
require_relative 'slug'
require_relative 'topic'
require_relative 'unit'

module Book
  class Source
    def initialize(
      plan, text, file, known = plan.topics, pictures = nil, front: false
    )
      @plan, @file, @known = plan, file, known
      @pictures, @front = pictures, front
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
      @links ||= Links.new(@known.to_h { |name| [name, id_of(name)] })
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
        pages: pages_of(topic), chapter: topic.chapter
      )
    end

    def pages_of(topic)
      pages = topic.pages.map { |page| html(page) }
      return pages unless pages.any?

      [*pages[0...-1], pages.last + Look.tail(@plan, topic.name)]
    end

    def part(name, patterns, numbers)
      open = patterns.any? { |pattern| pattern.pages.any? }
      list = PartList.new(patterns, numbers).pages
      Unit.new(
        kind: 'part', id: Slug.of(name[/\A[^:]+/]), name: name, left: true,
        pages: open ? [html("# #{name}"), *list] : []
      )
    end

    def html(page)
      Pages.html(links.apply(page, @file), @pictures, front: @front)
    end

    def id_of(name)
      topic = @topics[name]
      topic.id if topic&.written?
    end
  end
end
