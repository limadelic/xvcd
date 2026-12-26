require 'json'
require 'open3'

module VisitRun
  def visit(pages, url, saved: {}, blocked: false)
    JSON.parse(node(script(pages, url, saved, blocked)), symbolize_names: true)
  end

  def script(pages, url, saved, blocked)
    [
      File.read(File.expand_path('visit.js', __dir__)),
      "const it = reader(#{pages.to_json}, #{saved.to_json}, #{blocked});",
      "it.open('#{url}');",
      'console.log(JSON.stringify({ ...it.look(), first: it.first, ' \
      'saved: it.saved }));'
    ].join("\n")
  end

  def node(code)
    out, status = Open3.capture2('node', '-', stdin_data: code)
    raise 'the visit failed' unless status.success?

    out
  end
end
