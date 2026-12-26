require_relative '../spec_helper'
require_relative '../../book/build'
require_relative '../../book/version'
require 'tmpdir'

describe 'the upright tablet rules in the built pages' do
  let(:root) { File.expand_path('../..', __dir__) }
  let(:edition) { '2026-12-26' }
  let(:tablet) do
    '(min-width: 701px) and (max-width: 1024px) and (orientation: portrait)'
  end
  let(:sizes) do
    [
      /font-size: 22px/, /font-size: 15px/, /font-size: 18px/,
      /max-width: 64ch/
    ]
  end

  def build(version)
    out = File.join(Dir.mktmpdir('site'), 'page.html')
    Book::Build.new(
      root: root, version: Book::Version.new(version), output: out,
      edition: edition
    ).call
    File.read(out)
  end

  def blocks(html)
    matches = []
    html.scan(/@media ([^{]+)\{/) { matches << Regexp.last_match }
    matches.map { |m| [m[1].strip, body_after(html, m.end(0))] }
  end

  def body_after(html, from)
    depth = 1
    html[from..].each_char.with_index do |c, i|
      depth += { '{' => 1, '}' => -1 }.fetch(c, 0)
      return html[from, i] if depth.zero?
    end
  end

  def tablet_css(html)
    blocks(html).select { |header, _| header == tablet }.map(&:last).join
  end

  let(:clear) { build('clear') }
  let(:matrix) { build('matrix') }

  it 'reaches the built clear page with the light sizes' do
    css = tablet_css(clear)
    expect(css).to include('#book.bound .page.left > .text')
    expect(css).to include('font-size: 22px', 'font-size: 15px')
  end

  it 'reaches the built matrix page with the shell sizes' do
    css = tablet_css(matrix)
    expect(css).to include(':root[data-theme="matrix"] #shell')
    expect(css).to include('font-size: 18px', 'max-width: 64ch')
    expect(css).to include('#shell article pre:not(.says)')
  end

  it 'holds none of these sizes in the phone, wide and side-on blocks' do
    [clear, matrix].each do |html|
      blocks(html).reject { |header, _| header == tablet }.each do |_, body|
        sizes.each { |size| expect(body).not_to match(size) }
      end
    end
  end

  def in_force(html, width, height)
    blocks(html).select { |header, _| holds?(header, width, height) }
  end

  def holds?(header, width, height)
    return false if header.include?('print')

    header.split(', ').any? { |part| part_holds?(part, width, height) }
  end

  def part_holds?(part, width, height)
    part.scan(/\((\S+?): ([^)]+)\)/).all? do |name, value|
      feature(name, value, width, height)
    end
  end

  def feature(name, value, width, height)
    return orientation(width, height) == value if name == 'orientation'
    return true unless name.end_with?('width')

    name.start_with?('max') ? width <= value.to_i : width >= value.to_i
  end

  def orientation(width, height)
    height >= width ? 'portrait' : 'landscape'
  end

  def rules_at(html, width, height)
    blocks = in_force(html, width, height)
    blocks.flat_map { |_, body| body.scan(/([^{}]+)\{([^{}]*)\}/) }
      .map { |sel, decl| [sel.strip, decl] }
  end

  def rule?(rules, selector, text)
    rules.any? { |sel, decl| sel == selector && decl.include?(text) }
  end

  it 'hides no facts, byline or tap line on the upright tablet' do
    [701, 820, 1024].each do |width|
      hidden = rules_at(matrix, width, 1180).select do |sel, decl|
        decl.match?(/display: none/) && sel.match?(/\.facts dl|\.author/)
      end
      expect(hidden).to be_empty, "#{width} wide"
    end
  end

  it 'lays the matrix first screen as a row of 15 px on the tablet' do
    [701, 820, 1024].each do |width|
      rules = rules_at(matrix, width, 1180)
      expect(rule?(rules, '#shell .motd', 'font-size: 15px')).to be true
      expect(rule?(rules, '#shell .motd', 'flex-direction: column')).to be false
    end
  end

  def decls(rules, selector)
    rules.select { |sel, _| sel == selector }.map(&:last).join(';')
  end

  def px(text, rules)
    rail = rules.map(&:last).join.scan(/--rail: (\d+)px/).flatten.last.to_i
    text.gsub('var(--rail)', "#{rail}px").scan(/([\d.]+)(px|rem)/)
      .sum { |n, unit| unit == 'rem' ? n.to_f * 16 : n.to_f }
  end

  def shorthand(css)
    parts = css[/padding: ([^;]+)/, 1].to_s.split
    parts.empty? ? '' : parts[[0, 1, 1, 3][parts.size - 1]]
  end

  def left(rules, selector)
    css = decls(rules, selector)
    px(css[/padding-left: ([^;]+)/, 1] || shorthand(css), rules)
  end

  def margin(rules, selector)
    px(decls(rules, selector)[/margin-left: ([^;]+)/, 1].to_s, rules)
  end

  def edges(html, width)
    rules = rules_at(html, width, 1180)
    shell = left(rules, '#shell')
    screen = shell + left(rules, '#screen')
    text(screen).merge(bars(rules, shell))
  end

  def text(screen)
    {
      'first screen' => screen, 'prompt' => screen,
      'topic' => screen, 'output' => screen
    }
  end

  def bars(rules, shell)
    {
      'bar' => shell + margin(rules, '#status'), 'tree' => shell,
      'tree text' => shell + left(rules, '#tree:not([hidden])')
    }
  end

  it 'lines matrix up with the live site on the upright tablet' do
    live = {
      'first screen' => 76, 'prompt' => 76, 'topic' => 76, 'output' => 76,
      'bar' => 56, 'tree' => 56, 'tree text' => 76
    }
    [701, 820, 1024].each do |width|
      expect(edges(matrix, width)).to eq(live)
    end
  end

  it 'sets the shell at 15 px and a topic at 18 px on the tablet' do
    shell = ':root[data-theme="matrix"] #shell'
    rules = rules_at(matrix, 768, 1180)
    expect(rule?(rules, shell, 'font-size: 15px')).to be true
    expect(rule?(rules, '#shell article.topic', 'font-size: 18px')).to be true
  end

  it 'shows the matrix figure from 1180 wide, not from 1179' do
    ghost = '#ghost:not([hidden])'
    wide = rules_at(matrix, 1180, 820)
    narrow = rules_at(matrix, 1179, 820)
    expect(rule?(wide, ghost, 'position: absolute')).to be true
    expect(rule?(narrow, ghost, 'position: absolute')).to be false
  end

  it 'marks a cat topic as a topic article' do
    js = File.read(File.join(root, 'docs/theme/shell.js'))
    expect(js).to include("node('article', { className: 'topic' }")
  end

  it 'keeps the phone rules at 390 wide' do
    expect(in_force(matrix, 390, 844).map(&:first)).not_to include(tablet)
    rules = rules_at(matrix, 390, 844)
    expect(rule?(rules, '#shell .facts dl', 'display: none')).to be true
    expect(rule?(rules, '#shell .motd', 'flex-direction: column')).to be true
  end
end
