require_relative '../../book/build'
require 'json'
require 'open3'
require 'tmpdir'

class BuiltBook
  PAGE = %r{
    <section\ class="page\ ([^"]*)"(?:\ id="([^"]*)")?[^>]*>(.*?)</section>
  }mx
  ROOT = File.expand_path('../..', __dir__)
  Leaf = Struct.new(:id, :kinds, :terms)

  attr_reader :file

  def self.all
    @all ||= Book::Version.all.map { |version| new(version) }
  end

  def initialize(version)
    @file = version.file
    @html = build(version)
  end

  def ids
    leaves.map(&:id).compact.grep_v(/_blank$/) + leaves.flat_map(&:terms)
  end

  def places
    ids.map { |id| place(id) }.uniq
  end

  def place(id)
    unit = id.sub(/_\d+$/, '')
    ids.include?(unit) ? unit : id
  end

  def clicks
    env = { script: Book::TextSwitch::SCRIPT, dataset: dataset }
    hashes = ids.map { |id| "##{id}" }
    code = [helper('place')]
    ids.zip(node(code, env.merge(hashes: hashes))).to_h
  end

  def paper(phone)
    pages = leaves.map { |leaf| [leaf.id, leaf.kinds, leaf.terms] }
    env = { pages: pages, hashes: places.map { |id| "##{id}" } }
    code = [setup(phone), helper('reader'), each_hash(theme('book'), 'spot()')]
    places.zip(node(code, env)).to_h
  end

  def shell(hashes)
    env = { rows: rows, hashes: hashes, terms: leaves.flat_map(&:terms) }
    code = [helper('shell'), theme('tape'), helper('shell_book')]
    node(code + [each_hash(theme('shell'), 'opened()')], env)
  end

  private

  def setup(phone)
    "const START = '', PHONE = #{phone};" \
      'globalThis.PAGES = JSON.parse(process.env.PLACE).pages;'
  end

  def build(version)
    output = File.join(Dir.mktmpdir('site'), version.file)
    Book::Build.new(
      root: ROOT, version: version, output: output, edition: 'today'
    ).call
    File.read(output)
  end

  def leaves
    @leaves ||= @html.scan(PAGE).map do |kinds, id, body|
      Leaf.new(id, kinds.split, body.scan(/<dt id="([^"]+)"/).flatten)
    end
  end

  def rows
    list = @html.scan(/<section class="page \w+ contents".*?<\/section>/m).join
    list.scan(/<li class="([^"]*)"(.*?)<\/li>/m).map do |kinds, body|
      [body[/(?:data-id="|href="#)([^"]+)"/, 1], kinds.split]
    end
  end

  def dataset
    button = @html[/<button id="tale"[^>]*>/]
    button.scan(/ data-(\w+)="([^"]*)"/).to_h
  end

  def each_hash(script, result)
    <<~JS
      console.log(JSON.stringify(JSON.parse(process.env.PLACE).hashes.map(hash => {
        location.hash = hash;
        new Function(#{script.to_json})();
        return #{result};
      })));
    JS
  end

  def helper(name)
    File.read(File.join(ROOT, 'spec', 'helpers', "#{name}.js"))
  end

  def theme(name)
    File.read(File.join(ROOT, 'docs', 'theme', "#{name}.js"))
  end

  def node(code, env)
    out, status = Open3.capture2(
      { 'PLACE' => env.to_json }, 'node', '-', stdin_data: code.join("\n")
    )
    raise 'node failed' unless status.success?

    JSON.parse(out)
  end
end
