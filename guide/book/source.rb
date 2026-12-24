require_relative 'links'
require_relative 'pages'
require_relative 'part_list'
require_relative 'slug'
require_relative 'unit'

module Book
  class Source
    def initialize(docs, numbers = {})
      @docs = docs
      @numbers = numbers
    end

    def units
      check_links
      parts.flat_map { |dir| part_units(dir) }
    end

    def names
      @names ||= Dir[File.join(@docs, 'parts', '*', '[0-9]*.md')].to_h do |file|
        [name_of(raw(file)), (id_of(file) if written?(raw(file)))]
      end
    end

    private

    def check_links
      markdown.each { |file| read(file) }
    end

    def markdown
      Dir[File.join(@docs, '**', '*.md')]
    end

    def parts
      Dir[File.join(@docs, 'parts', '*')].sort
    end

    def part_units(dir)
      patterns = patterns(dir)
      [part(dir, patterns)] + patterns
    end

    def part(dir, patterns)
      file = File.join(dir, 'part.md')
      open = patterns.any? { |pattern| pattern.pages.any? }
      unit('part', id_of(dir), file, open ? part_pages(file, patterns) : [])
    end

    def part_pages(file, patterns)
      Pages.from(read(file)) + PartList.new(patterns, @numbers).pages
    end

    def patterns(dir)
      Dir[File.join(dir, '[0-9]*.md')].sort.map do |file|
        unit('pattern', id_of(file), file, chapter(file))
      end
    end

    def chapter(file)
      written?(raw(file)) ? Pages.from(read(file)) : []
    end

    def written?(text)
      text.sub(/^# .+$/, '').match?(/\S/)
    end

    def unit(kind, id, file, pages)
      Unit.new(
        kind: kind, id: id, name: name_of(raw(file)), left: true,
        pages: pages
      )
    end

    def read(file)
      Links.new(names).apply(raw(file), file)
    end

    def raw(file)
      File.read(file, encoding: 'UTF-8')
    end

    def name_of(text)
      text[/^# (.+)$/, 1]
    end

    def id_of(path)
      Slug.of(File.basename(path, '.md').sub(/\A\d+_/, ''))
    end
  end
end
