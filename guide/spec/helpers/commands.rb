module Commands
  FENCE = /^```/.freeze
  TYPED = %r{\A(?:! )?(?:(?:dude|gem|git|ruby|mkdir|cd) \S|/[a-z]+)}.freeze

  def self.of(text)
    parts(text).transform_values do |lines|
      lines.map { |line| line.strip.sub(/\A[$>] /, '') }.grep(TYPED)
    end
  end

  def self.parts(text)
    code = false
    text.lines.each_with_object({}) do |line, parts|
      next code = !code if line.match?(FENCE)

      code ? parts[parts.keys.last]&.push(line) : open(parts, line)
    end
  end

  def self.open(parts, line)
    parts[line.strip] = [] if line.start_with?('# ')
  end
end
