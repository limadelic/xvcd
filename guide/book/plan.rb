require 'yaml'

module Book
  class Plan
    def initialize(file)
      @tree = YAML.load_file(file).map { |item| pair(item) }
    end

    def parts
      @tree.to_h { |name, items| [name, topics_in(items)] }
    end

    def topics
      parts.values.flatten
    end

    def chapters
      @tree.flat_map(&:last).grep(Hash).reduce({}, :merge)
    end

    def chapter_at(topic)
      chapters.find { |_, topics| topics.first == topic }&.first
    end

    private

    def pair(item)
      item.is_a?(Hash) ? item.first : [item, []]
    end

    def topics_in(items)
      items.flat_map { |item| item.is_a?(Hash) ? item.values : item }.flatten
    end
  end
end
