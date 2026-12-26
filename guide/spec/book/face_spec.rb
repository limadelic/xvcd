require_relative '../spec_helper'

module BottomButton
  THEME = File.expand_path('../../docs/theme', __dir__)
  FILES = %w[book edition matrix].map { |name| "#{THEME}/#{name}.css" }
  CSS = FILES.map { |file| File.read(file) }.join("\n")

  def self.parse(css)
    open = []
    css.scan(/([^{}]*)([{}])/).each_with_object([]) do |(text, brace), out|
      next open.push(text.strip) if brace == '{'

      out << [open.pop, open.grep(/\A@media/), text]
    end
  end

  RULES = parse(CSS)

  def self.live?(media, width)
    queries = media.scan(/\((min|max)-width: (\d+)px\)/)
    queries.any? && queries.all? do |kind, px|
      kind == 'min' ? width >= px.to_i : width <= px.to_i
    end
  end

  def self.style(selector, width)
    RULES.each_with_object({}) do |(name, media, body), out|
      next unless name == selector && media.all? { |m| live?(m, width) }

      body.scan(/([\w-]+):\s*([^;]+);/) { |key, value| out[key] = value.strip }
    end
  end

  def self.length(text, base, vars)
    expr = text.gsub(/var\((--\w+)\)/) { vars.fetch(Regexp.last_match(1)).to_s }
    expr = expr.gsub(/env\([^)]*\)/, '0').gsub('calc(', '(').gsub('px', '')
    expr = expr.gsub(/(\d+)%/) { (Regexp.last_match(1).to_f * base / 100).to_s }
    raise ArgumentError, text unless expr.match?(%r{\A[\d.+*/() -]+\z})

    Kernel.eval(expr)
  end

  def self.vars(width)
    root = style(':root', width)
    %w[--rail --edge].to_h do |key|
      [key, length(root.fetch(key), width, {})]
    end
  end

  def self.px(width, selector, prop, base = width)
    length(style(selector, width).fetch(prop, '0'), base, vars(width))
  end

  def self.box(width, height)
    h = [px(width, '#tale', 'height'), px(width, '#tale', 'min-height')].max
    x = px(width, '#tale', 'left')
    [
      x,
      height - px(width, '#tale', 'bottom') - h,
      px(width, '#tale', 'width'),
      h
    ]
  end

  def self.face(width, height)
    x, y, w, = box(width, height)
    top = style('#tale', width).fetch('padding', '0').split.first
    fw, fh = %w[width height].map { |p| px(width, '#tale img', p) }
    [x + (w - fw) / 2, y + length(top, width, vars(width)), fw, fh]
  end

  def self.padding(width)
    style('#tale', width).fetch('padding', '0').split.sum do |top|
      length(top, width, vars(width))
    end
  end

  def self.tip(width, height)
    x, y, w, = box(width, height)
    [
      x + px(width, '#tale::after', 'left', w),
      y + px(width, '#tale::after', 'top')
    ]
  end

  def self.ring(width, height)
    x, y, = box(width, height)
    left, top, w, h = %w[left top width height].map do |p|
      px(width, '#tale::before', p)
    end
    [x + left, y + top, w, h]
  end

  def self.grid(rail, height)
    (0..rail).step(4).to_a.product(((height - 100)...height).step(4).to_a)
  end

  def self.inside?(rect, point)
    x, y = point
    rx, ry, w, h = rect
    x >= rx && x < rx + w && y >= ry && y < ry + h
  end
end

describe BottomButton do
  [[1440, 900], [1180, 820], [820, 1180]].each do |width, height|
    context "on the desktop at #{width}x#{height}" do
      let(:rail) { BottomButton.px(width, ':root', '--rail') }
      let(:edge) { BottomButton.px(width, ':root', '--edge') }
      let(:old_y) { height - (edge - 8) - 56 }
      let(:box) { BottomButton.box(width, height) }
      let(:face) { BottomButton.face(width, height) }

      it 'makes the face the whole box, at its old pixels' do
        expect(box).to eq([(rail - 38) / 2, old_y + 4, 38, 38])
        expect(face).to eq(box)
      end

      it 'has no padding' do
        expect(BottomButton.padding(width)).to eq(0)
      end

      it 'lets only the face take a click on the bottom bar' do
        clicks = BottomButton.grid(rail, height).select do |point|
          BottomButton.inside?(box, point) &&
            !BottomButton.inside?(face, point)
        end
        expect(clicks).to eq([])
      end

      it 'keeps the tip on its old pixel' do
        expect(BottomButton.tip(width, height)).to eq([rail + 4, old_y + 19])
      end

      it 'draws the focus ring on the old box, and takes no click' do
        expect(BottomButton.ring(width, height)).to eq([0, old_y, rail, 56])
        %w[::before ::after].each do |part|
          rules = BottomButton.style("#tale#{part}", width)
          expect(rules['pointer-events']).to eq('none')
        end
      end
    end
  end

  context 'on the phone at 390x844' do
    let(:box) { BottomButton.box(390, 844) }

    it 'keeps the box at most 44 by 44' do
      expect(box[2..]).to all(be <= 44)
    end

    it 'keeps the tip beside the box' do
      expect(BottomButton.tip(390, 844)[0]).to eq(44 + 4)
    end
  end
end
