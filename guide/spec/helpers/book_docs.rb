require 'fileutils'
require 'yaml'

module BookDocs
  FILES = {
    'docs/title.md' => "# The Dude’s Guide\n\nto Extreme Vibe Coding\n",
    'docs/theme/template.html.erb' => <<~HTML,
      <title><%= title %></title>
      <%= guard %>
      <style><%= css %></style>
      <%= text_switch %>
      <%= main %>
      <script><%= js %></script>
    HTML
    'docs/theme/book.css' => "p { color: red }\n",
    'docs/theme/cover.css' =>
      ".cover { color: red; background: url(cover.webp) }\n",
    'docs/theme/cover.webp' => 'webp bytes',
    'docs/theme/face.css' => ".face { background: url(cover_face.webp) }\n",
    'docs/theme/back.css' => ".back { background: url(back_face.webp) }\n",
    'docs/theme/book.js' => "var book = 1;\n",
    'docs/theme/drawer.css' => "#drawer[hidden] { display: none }\n",
    'docs/theme/drawer.js' => "var drawer = 1;\n",
    'docs/theme/matrix.css' => "p { color: green }\n",
    'docs/theme/front.css' => ".front { color: red }\n",
    'docs/theme/edition.css' => "p { color: blue }\n",
    'docs/theme/letters.json' => %({"T": ["TT", "T "]}),
    'docs/theme/rain.js' => "var rain = 1;\n",
    'docs/theme/search.js' => "var search = 1;\n",
    'docs/theme/shell.js' => "var shell = 1;\n",
    'docs/theme/tape.js' => "var tape = 1;\n",
    'tapes.json' => "{}\n",
    'docs/theme/theme.js' => "var theme = 1;\n",
    'index.yml' => <<~YML,
      - Orders:
          - "Chapter 1: Look":
              - Observer
              - Visitor
      - Flow:
          - Mediator
      - End
    YML
    'index_matrix.yml' => <<~YML,
      - Orders:
          - "Chapter 1: Look":
              - Observer
    YML
    'text/matrix.md' => <<~MD,
      # Orders

      # Chapter 1: Look

      Open your eyes.

      ## Observer

      One object tells many.
    MD
    'text/clear_glossary.md' => <<~MD,
      ### route
      The way through.

      ### Agent
      A hired hand.
    MD
    'text/clear.md' => <<~MD
      # Orders

      # Chapter 1: Look

      Open your eyes.

      ## Observer

      One object tells many.

      ```
      A --> B
      ```

      ---

      ## How it works

      See [[Mediator]].

      # Flow

      ## Mediator

      One object routes the talk.
    MD
  }

  def self.write(root)
    FILES.each { |path, text| write_file(File.join(root, path), text) }
    poignant(File.join(root, 'text'))
    root
  end

  def self.poignant(text)
    %w[.md _glossary.md].each do |tail|
      clear = File.join(text, "clear#{tail}")
      FileUtils.cp(clear, File.join(text, "poignant#{tail}"))
    end
  end

  def self.add(root, part, topics)
    index = File.join(root, 'index.yml')
    tree = YAML.load_file(index)
    tree.find { |item| item.is_a?(Hash) && item[part] }[part].concat(topics)
    File.write(index, tree.to_yaml)
    add_text(root, topics)
  end

  def self.add_text(root, topics)
    text = topics.map { |name| "\n## #{name}\n\nOne more.\n" }.join
    File.write(File.join(root, 'text', 'clear.md'), text, mode: 'a')
  end

  def self.write_file(file, text)
    FileUtils.mkdir_p(File.dirname(file))
    File.write(file, text)
  end
end
