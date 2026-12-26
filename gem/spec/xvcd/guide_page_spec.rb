require 'json'
require 'open3'

RSpec.describe 'the page script of the guide' do
  def play(*steps)
    page = File.read(File.expand_path('../../lib/xvcd/page/guide.js', __dir__))
    inside = page.sub(/\}\);\s*\z/) { "{\n#{steps.join("\n")}\n}\n});" }
    dom = File.read(File.expand_path('../support/guide_dom.js', __dir__))
    stdin = [dom, inside].join("\n")
    JSON.parse(Open3.capture2('node', '-', stdin_data: stdin).first)
  end

  def live_box
    <<~JS
      const box = Object.assign(new Element('div'), { className: 'live_shell' });
      box.append('dude ls');
      document.getElementById('log').append(box);
    JS
  end

  def light
    <<~JS
      delete document.documentElement.dataset.theme;
      document.dispatchEvent(new Event('themed'));
    JS
  end

  def matrix
    <<~JS
      document.documentElement.dataset.theme = 'matrix';
      document.dispatchEvent(new Event('themed'));
    JS
  end

  def report(body)
    <<~JS
      (async () => {
        await new Promise(done => setTimeout(done, 0));
        #{body}
      })().then(out => console.log(JSON.stringify(out)));
    JS
  end

  def count(word)
    "document.getElementById('log').children" \
      ".filter(kid => kid.textContent.includes('#{word}')).length"
  end

  it 'keeps the live box, its text and the lines above on the way back' do
    body = <<~JS
      const log = document.getElementById('log');
      return { box: log.children.includes(box), says: #{count('Hi dude')},
        kids: log.children.length, text: box.textContent };
    JS
    expect(play(live_box, light, matrix, report(body))).to eq(
      'box' => true, 'says' => 1, 'kids' => 3, 'text' => 'dude ls'
    )
  end

  it 'adds the topic the reader turned to in light once' do
    turn = "location.hash = '#two';"
    body = <<~JS
      const log = document.getElementById('log');
      return { box: log.children.includes(box), second: #{count('Second')} };
    JS
    steps = [live_box, light, turn, matrix, light, matrix]
    expect(play(*steps, report(body))).to eq('box' => true, 'second' => 1)
  end

  it 'shows the topic turned to in light, not the old place' do
    scroll = <<~JS
      const screen = document.getElementById('screen');
      screen.scrollTop = 120;
      screen.fire('scroll');
    JS
    turn = "location.hash = '#two';"
    body = <<~JS
      const screen = document.getElementById('screen');
      return { second: #{count('Second')}, scroll: screen.scrollTop };
    JS
    steps = [live_box, scroll, light, 'screen.scrollTop = 0;', turn, matrix]
    expect(play(*steps, report(body))).to eq('second' => 1, 'scroll' => -12)
  end

  it 'puts the log back where the reader left it' do
    scroll = <<~JS
      const screen = document.getElementById('screen');
      screen.scrollTop = 120;
      screen.fire('scroll');
    JS
    steps = [live_box, scroll, light, 'screen.scrollTop = 0;', matrix]
    expect(play(*steps, report('return { scroll: screen.scrollTop };')))
      .to eq('scroll' => 120)
  end

  it 'starts over as before when no live box is in the log' do
    body = <<~JS
      return { kids: document.getElementById('log').children.length,
        says: #{count('Hi dude')} };
    JS
    expect(play(light, matrix, report(body))).to eq('kids' => 1, 'says' => 0)
  end

  it 'sends no size while the page is hidden' do
    setup = <<~JS
      const posted = [];
      const term = { element: { offsetParent: null }, rows: 24, cols: 80 };
      const fit = { fit() {
        term.rows = term.element.offsetParent ? 24 : 0;
        term.cols = term.element.offsetParent ? 80 : 0;
      } };
      const size = termSize((path, body) => posted.push(body), term, fit);
      size();
    JS
    steps = [setup, 'term.element.offsetParent = {};', 'size();']
    expect(play(*steps, report('return posted;')))
      .to eq([{ 'rows' => 24, 'cols' => 80 }])
  end

  it 'sends the size again on the theme switch, and not after close' do
    setup = <<~JS
      const posted = [];
      const term = { element: { offsetParent: {} }, rows: 24, cols: 80,
        onData() {}, dispose() {} };
      const wire = termWire((path, body) => posted.push(body),
        { term, size: { fit() {} } }, 'lost');
    JS
    switch = "document.dispatchEvent(new Event('themed'));"
    steps = [
      setup, 'term.cols = 100;', switch, 'wire.close();',
      'term.cols = 90;', switch
    ]
    expect(play(*steps, report('return posted;'))).to eq(
      [{ 'rows' => 24, 'cols' => 80 }, { 'rows' => 24, 'cols' => 100 }]
    )
  end
end
