require 'json'
require 'open3'

RSpec.describe 'the page script of the guide' do
  def play(*steps, live: true)
    page = File.read(File.expand_path('../../lib/xvcd/page/guide.js', __dir__))
    inside = page.sub(/\}\);\s*\z/) { "{\n#{steps.join("\n")}\n}\n});" }
    dom = File.read(File.expand_path('../support/guide_dom.js', __dir__))
    stdin = [dom, (live ? '' : no_live), inside].join("\n")
    JSON.parse(Open3.capture2('node', '-', stdin_data: stdin).first)
  end

  def no_live
    <<~JS
      const realQuery = document.querySelector.bind(document);
      document.querySelector = sel => (sel.includes('dude-live') ? null : realQuery(sel));
    JS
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
      })().then(out => process.stdout.write(JSON.stringify(out) + '\\n',
        () => process.exit(0)));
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
        onData() {}, onRender() {}, dispose() {} };
      const wire = termWire((path, body) => posted.push(body),
        { term, size: { fit() {} }, box: new Element() }, 'lost');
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

  it 'puts a line by click and runs nothing' do
    setup = <<~JS
      const before = document.getElementById('log').children.length;
      const put = { dataset: { put: 'dude ls' }, closest: () => null };
      const target = { closest: sel => (sel === '[data-put]' ? put : null) };
      document.getElementById('shell').fire('click',
        { target, stopPropagation() {} });
    JS
    body = <<~JS
      return { same: document.getElementById('log').children.length === before,
        value: document.getElementById('command').value };
    JS
    expect(play(setup, report(body), live: false))
      .to eq('same' => true, 'value' => 'dude ls')
  end

  it 'sends a live line on Enter to the guest, not to the page' do
    steps = [
      "document.getElementById('command').value = 'dude ls';",
      "document.getElementById('prompt').fire('submit');"
    ]
    body = <<~JS
      return { value: document.getElementById('command').value,
        echo: #{count('dude ls')}, answered: #{count('command not found')} };
    JS
    expect(play(*steps, report(body))).to eq(
      'value' => '', 'echo' => 1, 'answered' => 0
    )
  end

  it 'runs a line that is not live the page way on Enter' do
    steps = [
      "document.getElementById('command').value = 'nope';",
      "document.getElementById('prompt').fire('submit');"
    ]
    body = "return { answered: #{count('command not found: nope')} };"
    expect(play(*steps, report(body))).to eq('answered' => 1)
  end

  describe 'the live box when its stream ends' do
    let(:mark) { '\x1b]777;exit=0\x07' }
    let(:lost) { count('I lost the line to your machine') }
    let(:taken) { count('Another tab has the shell now') }
    let(:taken_mark) { '\x1b]777;taken\x07' }
    let(:stub) do
      <<~'JS'
        const made = [];
        class FakeTerm {
          constructor() {
            this.cols = 80; this.rows = 24;
            this.buffer = { normal: { length: 1, getLine: () => ({ isWrapped: false, translateToString: () => 'SHELL-TEXT' }) } };
            made.push(this);
          }
          loadAddon() {}
          attachCustomKeyEventHandler() {}
          open(box) { this.area = new Element('textarea'); box.append(this.area); }
          write(bytes) { this.text = (this.text ?? '') + new TextDecoder().decode(bytes); }
          focus() { document.activeElement = this.area; }
          clear() {}
          dispose() {}
          onData(run) { this.data = run; }
          onRender() {}
        }
        class FakeFit { fit() {} }
        termKit = Promise.resolve({ Terminal: FakeTerm, Fit: FakeFit });
        Element.prototype.before = function (node) { document.getElementById('log').append(node); };
        const parts = [];
        const reader = {
          read: () => {
            const part = parts.shift();
            part.move?.();
            return part.error ? Promise.reject(part.error) : Promise.resolve(part);
          },
          cancel: async () => {}
        };
        const sent = [];
        const runs = [];
        globalThis.fetch = async (path, init) => {
          if (path === '/run') runs.push(path);
          if (path === '/keys') sent.push(init.body.toString());
          return {
            status: path === '/run' ? 200 : 204,
            body: { getReader: () => reader },
            text: async () => ''
          };
        };
        const bytesOf = words => new TextEncoder().encode(words);
        const theLog = document.getElementById('log');
        const back = () => document.getElementById('command').focus();
        const theTty = liveShell((path, body) => fetch(path, { method: 'POST', body }), theLog, LOST, back);
        const theSpot = { after: node => theLog.append(node) };
      JS
    end

    def ends(*parts, after: '')
      feeds = parts.map { "parts.push(#{_1});" }
      body = <<~JS
        await new Promise(done => setTimeout(done, 20));
        #{after}
        await new Promise(done => setTimeout(done, 20));
        return { lost: #{lost}, taken: #{taken}, keys: sent };
      JS
      play(stub, *feeds, "theTty.at(theSpot, 'dude ls');", report(body))
    end

    def text(words) = "{ value: bytesOf('#{words}') }"

    def taken_run
      "parts.push(#{text("hello#{taken_mark}")}, { done: true });"
    end

    it 'says the line once when the stream breaks, and takes no more keys' do
      typed = "made.at(-1).data('x');"
      parts = [text('hello'), "{ error: new Error('broken') }"]
      expect(ends(*parts, after: typed)).to eq(
        'lost' => 1, 'taken' => 0, 'keys' => []
      )
    end

    it 'says the line once when the stream ends with no end mark' do
      expect(ends(text('hello'), '{ done: true }')).to eq(
        'lost' => 1, 'taken' => 0, 'keys' => []
      )
    end

    it 'says no line when the shell exits and ends with the end mark' do
      expect(ends(text("hello#{mark}"), '{ done: true }')).to eq(
        'lost' => 0, 'taken' => 0, 'keys' => []
      )
    end

    it 'says the taken line once when another tab takes the box' do
      expect(ends(text("hello#{taken_mark}"), '{ done: true }')).to eq(
        'lost' => 0, 'taken' => 1, 'keys' => []
      )
    end

    it 'says the taken line when the taken mark comes in two pieces' do
      body = <<~JS
        await new Promise(done => setTimeout(done, 20));
        return { written: made.at(-1).text, lost: #{lost}, taken: #{taken} };
      JS
      feeds = [
        "parts.push(#{text('hello\x1b]777;ta')}, #{text('ken\x07')});",
        'parts.push({ done: true });'
      ]
      steps = [stub, *feeds, "theTty.at(theSpot, 'dude ls');", report(body)]
      expect(play(*steps)).to eq(
        'written' => 'hello', 'lost' => 0, 'taken' => 1
      )
    end

    it 'takes no tape of the shell when another tab takes the box' do
      body = <<~JS
        await new Promise(done => setTimeout(done, 20));
        return {
          tapes: theLog.querySelectorAll('.tape').length, taken: #{taken}
        };
      JS
      steps = [stub, taken_run, "theTty.at(theSpot, 'dude ls');", report(body)]
      expect(play(*steps)).to eq('tapes' => 0, 'taken' => 1)
    end

    it 'takes the line away and opens a box on the next click' do
      body = <<~JS
        await new Promise(done => setTimeout(done, 20));
        const before = #{taken};
        parts.push(#{text("again#{mark}")}, { done: true });
        theTty.at(theSpot, 'dude ls');
        for (let n = 0; n < 100 && runs.length < 2; n++) {
          await new Promise(done => setTimeout(done, 10));
        }
        return {
          before, after: #{taken}, runs: runs.length, made: made.length
        };
      JS
      steps = [stub, taken_run, "theTty.at(theSpot, 'dude ls');", report(body)]
      expect(play(*steps)).to eq(
        'before' => 1, 'after' => 0, 'runs' => 2, 'made' => 2
      )
    end

    it 'gives the focus to the prompt when the box ends with the focus in it' do
      body = <<~JS
        await new Promise(done => setTimeout(done, 20));
        return { prompt: document.activeElement === document.getElementById('command') };
      JS
      feeds = ["parts.push(#{text('hello')});", 'parts.push({ done: true });']
      steps = [stub, *feeds, "theTty.at(theSpot, 'dude ls');"]
      expect(play(*steps, report(body))).to eq('prompt' => true)
    end

    it 'leaves the focus alone when the box ends with the focus outside it' do
      body = <<~JS
        await new Promise(done => setTimeout(done, 20));
        return { prompt: document.activeElement === theLog };
      JS
      done = 'parts.push({ done: true, move: () => ' \
             '{ document.activeElement = theLog; } });'
      feeds = ["parts.push(#{text('hello')});", done]
      steps = [stub, *feeds, "theTty.at(theSpot, 'dude ls');"]
      expect(play(*steps, report(body))).to eq('prompt' => true)
    end
  end

  describe 'the live box after a reload' do
    def dom
      File.read(File.expand_path('../support/guide_dom.js', __dir__))
    end

    def page_with(steps)
      page = File.read(
        File.expand_path(
          '../../lib/xvcd/page/guide.js',
          __dir__
        )
      )
      page.sub(/\}\);\s*\z/) { "{\n#{steps}\n}\n});" }
    end

    def prelude(seed, nav, answer, hash)
      <<~JS
        const kept = #{seed.to_json};
        location.hash = '#{hash}';
        globalThis.sessionStorage = {
          getItem: key => kept[key] ?? null,
          setItem: (key, value) => (kept[key] = value),
          removeItem: key => delete kept[key]
        };
        globalThis.performance = { now: () => 0, getEntriesByType: () => [{ type: '#{nav}' }] };
        const feed = [];
        const sent = [];
        let answer = #{answer};
        let breakRead = null;
        const reader = { read: () => (feed.length ? Promise.resolve(feed.shift()) : new Promise((_, no) => (breakRead = no))), cancel: async () => {} };
        class FakeTerm {
          constructor() { this.cols = 80; this.rows = 24; this.buffer = { normal: { length: 0, getLine: () => null } }; }
          loadAddon() {}
          attachCustomKeyEventHandler() {}
          open(box) { this.area = new Element('textarea'); box.append(this.area); }
          write() {}
          focus() { document.activeElement = this.area; }
          clear() {}
          dispose() {}
          onData(run) { this.data = run; }
          onRender() {}
        }
        class FakeFit { fit() {} }
        globalThis.Terminal = FakeTerm;
        globalThis.FitAddon = { FitAddon: FakeFit };
        document.head = { append: el => setTimeout(() => el.onload?.(), 0) };
        globalThis.fetch = async (path, init) => {
          sent.push(path === '/run' ? `${path} ${init.body}` : path);
          return { status: path === '/run' ? answer : 204, body: { getReader: () => reader }, text: async () => '' };
        };
        const bytesOf = words => new TextEncoder().encode(words);
        const wait = ms => new Promise(done => setTimeout(done, ms));
        const lineOf = put => Object.assign(new Element('p'), { dataset: { put } });
        const topics = document.querySelectorAll('#book > .page[id] > .text');
        topics[0].append(lineOf('dude ls'), lineOf('dude cat'));
        topics[1].append(lineOf('dude cat'));
      JS
    end

    def tape_dom(json)
      <<~JS
        const tapes = new Element('pre');
        tapes.textContent = #{json.to_json};
        const getTape = document.getElementById.bind(document);
        document.getElementById = id => (id === 'tapes' ? tapes : getTape(id));
      JS
    end

    def visit(seed, body, nav: 'navigate', answer: 200, hash: '#one', tape: nil)
      parts = [dom, prelude(seed, nav, answer, hash), page_with(report(body))]
      parts.insert(1, tape_dom(tape)) if tape
      script = parts.join("\n")
      JSON.parse(Open3.capture2('node', '-', stdin_data: script).first)
    end

    def pause = "await wait(300);\n"

    def typed(line)
      <<~JS
        document.getElementById('command').value = '#{line}';
        document.getElementById('prompt').fire('submit');
      JS
    end

    def opened(line)
      "feed.push({ value: bytesOf('hi') });\n#{typed(line)}"
    end

    def clicked(line)
      <<~JS
        const put = lineOf('#{line}');
        document.getElementById('log').append(put);
        document.getElementById('shell').fire('click', { target: { closest: sel => (sel === '[data-put]' ? put : null) }, stopPropagation() {} });
      JS
    end

    def on(name)
      <<~JS
        document.getElementById('shell').fire('click', { target: { closest: sel => (sel === '[data-put]' ? #{name} : null) }, stopPropagation() {} });
      JS
    end

    def broken
      <<~JS
        #{pause}breakRead?.(new TypeError('stream broke'));
        await wait(100);
        return { kept };
      JS
    end

    def reloaded(before, check, at: '#one', nav: 'reload', answer: 200)
      first = visit({}, before + broken)
      page = visit(first['kept'], check, nav: nav, answer: answer, hash: at)
      page['sent'] -= ['/here'] if page.key?('sent')
      page
    end

    def boxes
      "document.getElementById('log').querySelectorAll('.live_shell').length"
    end

    def notes = 'Object.keys(kept).length'

    def note = 'JSON.parse(kept.dude_box)'

    let(:living) { ['/run rows=24&cols=80&living=1'] }

    it 'sends a typed dude yolo to the live shell with no screen note' do
      body = <<~JS
        const puts = [];
        const sendNow = globalThis.fetch;
        globalThis.fetch = (path, init) => {
          if (path === '/put') puts.push(init.body.toString());
          return sendNow(path, init);
        };
        #{opened('dude yolo')}
        #{pause}return { puts, screen: #{count('opens a full screen')} };
      JS
      expect(visit({}, body, tape: '{}')).to eq(
        'puts' => ['line=dude+yolo'], 'screen' => 0
      )
    end

    it 'comes back after a reload with the box open, unfocused' do
      check = <<~JS
        #{pause}return { boxes: #{boxes}, sent,
          typed: document.activeElement?.tagName === 'TEXTAREA' };
      JS
      expect(reloaded(opened('dude ls'), check)).to eq(
        'boxes' => 1, 'sent' => living, 'typed' => false
      )
    end

    it 'does not come back after a plain visit' do
      check = "#{pause}return { boxes: #{boxes}, sent };"
      expect(reloaded(opened('dude ls'), check, nav: 'navigate')).to eq(
        'boxes' => 0, 'sent' => []
      )
    end

    it 'comes back after the line it stood at' do
      check = <<~JS
        #{pause}const log = document.getElementById('log');
        const box = log.querySelectorAll('.live_shell')[0];
        const kids = box?.parent?.children ?? [];
        return { boxes: #{boxes}, after: kids[kids.indexOf(box) - 1]?.dataset.put };
      JS
      expect(reloaded(opened('dude ls'), check)).to eq(
        'boxes' => 1, 'after' => 'dude ls'
      )
    end

    it 'comes back at the end of the topic when its line is gone' do
      check = <<~JS
        #{pause}const log = document.getElementById('log');
        const box = log.querySelectorAll('.live_shell')[0];
        return { boxes: log.querySelectorAll('.live_shell').length, end: log.children.at(-1) === box };
      JS
      expect(reloaded(opened('dude top'), check)).to eq(
        'boxes' => 1, 'end' => true
      )
    end

    it 'comes back under the second line clicked, once' do
      before = opened('dude ls') + pause + clicked('dude cat')
      check = "#{pause}return { boxes: #{boxes}, note: #{note} };"
      expect(reloaded(before, check)).to eq(
        'boxes' => 1, 'note' => { 'topic' => '#one', 'line' => 'dude cat' }
      )
    end

    it 'comes back under the line of the topic it is in now' do
      turn = "location.hash = '#two';\n"
      before = opened('dude ls') + pause + turn + clicked('dude cat')
      check = "#{pause}return { boxes: #{boxes}, note: #{note} };"
      expect(reloaded(before, check, at: '#two')).to eq(
        'boxes' => 1, 'note' => { 'topic' => '#two', 'line' => 'dude cat' }
      )
    end

    it 'says the lost line after a reload when the server is gone' do
      check = <<~JS
        #{pause}return { boxes: #{boxes}, lost: #{count('I lost the line to your machine')} };
      JS
      expect(reloaded(opened('dude ls'), check, answer: 503)).to eq(
        'boxes' => 0, 'lost' => 1
      )
    end

    it 'does not come back after the box ended, and keeps no note' do
      ended = <<~'JS'
        feed.push({ value: bytesOf('hi\x1b]777;exit=0\x07') }, { done: true });
      JS
      check = "#{pause}return { boxes: #{boxes}, sent, kept: #{notes} };"
      expect(reloaded(ended + opened('dude ls'), check)).to eq(
        'boxes' => 0, 'sent' => [], 'kept' => 0
      )
    end

    it 'keeps no note once another tab takes the shell' do
      taken = <<~'JS'
        feed.push({ value: bytesOf('hi\x1b]777;taken\x07') }, { done: true });
      JS
      check = "#{pause}return { boxes: #{boxes}, sent, kept: #{notes} };"
      expect(reloaded(opened('dude ls') + taken, check)).to eq(
        'boxes' => 0, 'sent' => [], 'kept' => 0
      )
    end

    it 'takes no box and no note when the shell has ended' do
      check = "#{pause}return { boxes: #{boxes}, sent, kept: #{notes} };"
      expect(reloaded(opened('dude ls'), check, answer: 204)).to eq(
        'boxes' => 0, 'sent' => living, 'kept' => 0
      )
    end

    it 'does not come back after the screen was cleared' do
      check = "#{pause}return { boxes: #{boxes}, sent };"
      expect(reloaded(opened('dude ls') + pause + typed('clear'), check)).to eq(
        'boxes' => 0, 'sent' => []
      )
    end

    it 'says /here one time after a reload' do
      first = visit({}, opened('dude ls') + broken)
      check = "#{pause}return { sent };"
      sent = visit(first['kept'], check, nav: 'reload')['sent']
      expect(sent.count('/here')).to eq(1)
    end

    describe 'a shell that stays silent' do
      def quiet(body)
        script = [
          dom, prelude({}, 'navigate', 200, '#one'), holding_runs,
          page_with(report(body))
        ].join("\n")
        JSON.parse(Open3.capture2('node', '-', stdin_data: script).first)
      end

      def holding_runs
        <<~JS
          const realTimeout = globalThis.setTimeout;
          globalThis.setTimeout = (done, ms, ...rest) => realTimeout(
            done, ms === 10000 ? 400 : ms === 3000 ? 100 : ms, ...rest
          );
          const runs = [];
          const terms = [];
          class RecordTerm extends FakeTerm {
            constructor() {
              super();
              this.wrote = [];
              terms.push(this);
            }
            write(bytes) { this.wrote.push(new TextDecoder().decode(bytes)); }
          }
          globalThis.Terminal = RecordTerm;
          globalThis.fetch = (path, init) => {
            sent.push(path === '/run' ? `${path} ${init.body}` : path);
            if (path !== '/run') {
              return Promise.resolve({ status: 204, text: async () => '' });
            }
            return new Promise(resolve => {
              const queue = [];
              let wake = null;
              const reader = {
                read: () => (queue.length
                  ? Promise.resolve(queue.shift())
                  : new Promise(done => (wake = done))),
                cancel: async () => {}
              };
              runs.push({
                answer: status => resolve({
                  status, body: { getReader: () => reader }, text: async () => ''
                }),
                push: chunk => {
                  if (wake) wake(chunk);
                  else queue.push(chunk);
                  wake = null;
                }
              });
            });
          };
        JS
      end

      def gives(n, status) = "runs[#{n}]?.answer(#{status});\n"

      def prints(n, words)
        "runs[#{n}]?.push({ value: bytesOf('#{words}') });\n"
      end

      def ends(n) = "runs[#{n}]?.push({ done: true });\n"

      def refused(status, words)
        <<~JS
          const holdPut = globalThis.fetch;
          globalThis.fetch = (path, init) => {
            if (path !== '/put') return holdPut(path, init);
            sent.push(path);
            return Promise.resolve({ status: #{status}, text: async () => '#{words}' });
          };
        JS
      end

      def unanswered
        <<~JS
          const holdPut = globalThis.fetch;
          globalThis.fetch = (path, init) => {
            if (path !== '/put') return holdPut(path, init);
            sent.push(path);
            return new Promise(() => {});
          };
        JS
      end

      def busy = count('A program has the shell now.')

      def click(line) = "{\n#{clicked(line)}}\n"

      def past = "await wait(500);\n"

      def soon = "await wait(100);\n"

      def lost
        count('I lost the line to your machine. Start me again with xvcd.')
      end

      def wrote = "terms.map(term => term.wrote.join(''))"

      def fresh(page) = page['runs'].map { |run| run[/fresh=1/] }

      def after_reload(seed, body)
        script = [
          dom, prelude(seed, 'reload', 200, '#one'), holding_runs,
          page_with(report(body))
        ].join("\n")
        JSON.parse(Open3.capture2('node', '-', stdin_data: script).first)
      end

      def throwing(line)
        <<~JS
          process.on('unhandledRejection', () => {});
          {
            const put = lineOf('#{line}');
            const after = put.after.bind(put);
            let thrown = false;
            put.after = kid => {
              if (thrown) return after(kid);
              thrown = true;
              throw new Error('stuck');
            };
            document.getElementById('log').append(put);
            document.getElementById('shell').fire('click', {
              target: { closest: sel => (sel === '[data-put]' ? put : null) },
              stopPropagation() {}
            });
          }
        JS
      end

      it 'says the lost line once when /run answers and prints nothing' do
        body = click('dude ls') + pause + gives(0, 200) + past +
          "return { lost: #{lost} };\n"
        expect(quiet(body)).to eq('lost' => 1)
      end

      it 'opens a fresh shell on the next click after a lost one' do
        body = click('dude ls') + pause + gives(0, 200) + past +
          click('dude cat') + pause + gives(1, 200) + pause +
          "const shown = #{boxes};\n" + prints(1, 'hi') + pause +
          "return { runs: sent.filter(p => p.startsWith('/run')), " \
          "boxes: shown, lost: #{lost} };\n"
        page = quiet(body)
        expect(fresh(page)).to eq([nil, 'fresh=1'])
        expect(page.values_at('boxes', 'lost')).to eq([1, 0])
      end

      it 'takes the lost note away when a byte comes late' do
        body = click('dude ls') + pause + gives(0, 200) + past +
          "const before = #{lost};\n" + prints(0, 'late') + pause +
          "return { before, lost: #{lost}, boxes: #{boxes}, " \
          "wrote: #{wrote} };\n"
        expect(quiet(body)).to eq(
          'before' => 1, 'lost' => 0, 'boxes' => 1, 'wrote' => ['late']
        )
      end

      it 'says the lost line when /run never answers, then sends fresh' do
        body = click('dude ls') + pause + past +
          "const before = #{lost};\n" + click('dude cat') + pause +
          "return { before, runs: sent.filter(p => p.startsWith('/run')) };\n"
        page = quiet(body)
        expect(page['before']).to eq(1)
        expect(fresh(page)).to eq([nil, 'fresh=1'])
      end

      it 'shows the shell and drops the lost note when /run answers late' do
        body = click('dude ls') + pause + past +
          "const before = #{lost};\n" + gives(0, 200) + prints(0, 'late') +
          pause +
          "return { before, lost: #{lost}, boxes: #{boxes}, " \
          "wrote: #{wrote} };\n"
        expect(quiet(body)).to eq(
          'before' => 1, 'lost' => 0, 'boxes' => 1, 'wrote' => ['late']
        )
      end

      it 'keeps one box when the first /run answers after a second click' do
        body = click('dude ls') + pause + past + click('dude cat') + pause +
          gives(1, 200) + pause + gives(0, 200) + prints(0, 'first') + pause +
          "return { boxes: #{boxes}, wrote: #{wrote} };\n"
        page = quiet(body)
        expect(page['boxes']).to eq(1)
        expect(page['wrote'][1]).to eq('')
      end

      it 'keeps no lost note when a byte comes within the limit' do
        body = click('dude ls') + pause + gives(0, 200) + prints(0, 'hi') +
          pause + "return { lost: #{lost} };\n"
        expect(quiet(body)).to eq('lost' => 0)
      end

      it 'says the lost line after a click throws, and sends the next put' do
        body = click('dude ls') + pause + gives(0, 200) + prints(0, 'hi') +
          pause + throwing('dude cat') + pause +
          "const lost_now = #{lost};\n" \
          "const puts = () => sent.filter(path => path === '/put').length;\n" \
          "const before = puts();\n" +
          click('dude top') + pause +
          "return { lost: lost_now, more: puts() - before };\n"
        expect(quiet(body)).to eq('lost' => 1, 'more' => 1)
      end

      it 'says the lost line after a reload with no click, then sends fresh' do
        seen = click('dude ls') + pause + gives(0, 200) +
          prints(0, 'hi') + pause
        kept = quiet(seen + "return { kept };\n")['kept']
        body = pause + gives(0, 200) + past +
          "const before = #{lost};\n" + click('dude top') + pause +
          gives(1, 200) + pause +
          "return { before, runs: sent.filter(p => p.startsWith('/run')) };\n"
        page = after_reload(kept, body)
        expect(page['before']).to eq(1)
        expect(fresh(page)).to eq([nil, 'fresh=1'])
      end

      it 'opens no shell for a late 410 of a shell that was replaced' do
        hold = <<~JS
          const holdFetch = globalThis.fetch;
          let freePut = null;
          globalThis.fetch = (path, init) => {
            if (path !== '/put' || freePut) return holdFetch(path, init);
            sent.push(path);
            return new Promise(done => (freePut = () => done({ status: 410, text: async () => '' })));
          };
        JS
        body = hold + click('dude ls') + pause + gives(0, 200) + pause +
          click('dude cat') + pause + gives(1, 200) + pause +
          "freePut();\n" + pause +
          "return { runs: sent.filter(p => p.startsWith('/run')).length, " \
          "boxes: #{boxes} };\n"
        expect(quiet(body)).to eq('runs' => 2, 'boxes' => 1)
      end

      it 'says the lost line one time when the stream ends after it' do
        body = click('dude ls') + pause + gives(0, 200) + past +
          "const before = #{lost};\n" + ends(0) + pause +
          "return { before, lost: #{lost}, boxes: #{boxes} };\n"
        expect(quiet(body)).to eq('before' => 1, 'lost' => 1, 'boxes' => 0)
      end

      it 'shows one busy note, no lost note, when /put refuses at the limit' do
        runs = "sent.filter(p => p.startsWith('/run')).length"
        body = refused(409, 'program') + click('dude ls') + pause +
          gives(0, 200) + past + "const sentRuns = #{runs};\n" +
          click('dude cat') + pause +
          "return { busy: #{busy}, lost: #{lost}, boxes: #{boxes}, " \
          "more: #{runs} - sentRuns, " \
          "puts: sent.filter(p => p === '/put').length };\n"
        expect(quiet(body)).to eq(
          'busy' => 1, 'lost' => 0, 'boxes' => 1, 'more' => 0, 'puts' => 2
        )
      end

      it 'shows the busy note with the old shell after a fresh /run' do
        body = refused(409, 'program') + click('dude ls') + pause + past +
          "const before = #{lost};\n" + click('dude cat') + pause +
          gives(1, 200) + prints(1, 'old') + pause +
          "return { before, busy: #{busy}, lost: #{lost}, boxes: #{boxes}, " \
          "runs: sent.filter(p => p.startsWith('/run')), wrote: #{wrote} };\n"
        page = quiet(body)
        expect(page.values_at('before', 'busy', 'lost', 'boxes'))
          .to eq([1, 1, 0, 1])
        expect(fresh(page)).to eq([nil, 'fresh=1'])
        expect(page['wrote'].last).to eq('old')
      end

      it 'says one lost line when /put never answers, then sends fresh' do
        body = unanswered + click('dude ls') + pause + gives(0, 200) +
          past + "const before = #{lost};\n" + click('dude cat') + pause +
          "return { before, runs: sent.filter(p => p.startsWith('/run')) };\n"
        page = quiet(body)
        expect(page['before']).to eq(1)
        expect(fresh(page)).to eq([nil, 'fresh=1'])
      end

      it 'moves the lost line to the second click, fresh on the third' do
        body = unanswered + click('dude ls') + soon + gives(0, 200) +
          click('dude cat') + past +
          "const kids = document.getElementById('log').children;\n" \
          "const note = kids.find(kid => kid.textContent" \
          ".includes('I lost the line to your machine'));\n" \
          "const after = kids[kids.indexOf(note) - 1]?.dataset.put;\n" \
          "const before = #{lost};\n" + click('dude top') + pause +
          "return { before, after, " \
          "runs: sent.filter(p => p.startsWith('/run')) };\n"
        page = quiet(body)
        expect(page.values_at('before', 'after')).to eq([1, 'dude cat'])
        expect(fresh(page)).to eq([nil, 'fresh=1'])
      end

      it 'takes the lost line away when the shell prints after it' do
        body = unanswered + click('dude ls') + soon + gives(0, 200) +
          click('dude cat') + past + "const before = #{lost};\n" +
          prints(0, 'late') + pause +
          "return { before, lost: #{lost}, boxes: #{boxes}, " \
          "wrote: #{wrote} };\n"
        expect(quiet(body)).to eq(
          'before' => 1, 'lost' => 0, 'boxes' => 1, 'wrote' => ['late']
        )
      end
    end

    def refusing
      <<~JS
        sent.length = 0;
        const sendNow = globalThis.fetch;
        globalThis.fetch = async (path, init) => {
          if (path !== '/put') return sendNow(path, init);
          sent.push(path);
          return { status: 409, text: async () => 'program' };
        };
      JS
    end

    describe 'a refused click on the live box' do
      def prelude(seed, nav, answer, hash)
        super(seed, nav, answer, hash) + <<~JS
          class ShownTerm extends FakeTerm {
            constructor() {
              super();
              const lines = ['out', '$ '];
              this.lines = lines;
              globalThis.shown = this;
              this.buffer.active = { baseY: 0, cursorY: 23, viewportY: 0 };
              this.buffer.normal = { get length() { return lines.length; }, getLine: n => ({ isWrapped: false, translateToString: () => lines[n] }) };
            }
            clear() { globalThis.cleared = (globalThis.cleared ?? 0) + 1; this.lines.splice(0, this.lines.length - 1); }
            dispose() { this.dead = true; }
            focus() { if (this.dead) throw new Error('disposed'); super.focus(); }
            open(box) {
              this.area = new Element('textarea');
              this.grid = Object.assign(new Element('div'), { className: 'xterm-screen', rect: { top: 900, height: 768 } });
              box.append(this.area, this.grid);
              box.getBoundingClientRect = () => ({ top: 900, bottom: 1100, height: 200 });
            }
          }
          globalThis.Terminal = ShownTerm;
          Element.prototype.before = function (node) { document.getElementById('log').append(node); };
          Object.defineProperty(Element.prototype, 'previousElementSibling', { get() { return this.parent?.children[this.parent.children.indexOf(this) - 1] ?? null; } });
          document.getElementById('screen').rect = { top: 300, bottom: 866, height: 566 };
          let scrolled = 0;
          Object.defineProperty(document.getElementById('screen'), 'scrollTop', { get: () => scrolled, set: v => { scrolled = Math.max(0, v); } });
        JS
      end

      def answering(*codes)
        <<~JS
          const sendNow = globalThis.fetch;
          const codes = #{codes.to_json};
          globalThis.fetch = async (path, init) => {
            if (path !== '/put') return sendNow(path, init);
            sent.push(path);
            return { status: codes.shift(), text: async () => 'program' };
          };
        JS
      end

      def by_hand
        <<~JS
          const wake = {};
          reader.read = () => (feed.length ? Promise.resolve(feed.shift()) : new Promise(done => (wake.done = done)));
        JS
      end

      def holding(status, later = status)
        <<~JS
          let release = null;
          const gate = new Promise(done => (release = done));
          const sendNow = globalThis.fetch;
          let answers = 0;
          globalThis.fetch = async (path, init) => {
            if (path !== '/put') return sendNow(path, init);
            sent.push(path);
            answers += 1;
            if (answers === 1) await gate;
            return { status: answers === 1 ? #{status} : #{later}, text: async () => 'program' };
          };
        JS
      end

      def shell_ends
        <<~'JS'
          feed.push({ done: true });
          wake.done({ value: bytesOf('\x1b]777;exit=0\x07') });
        JS
      end

      def counting
        <<~'JS'
          const shells = () => document.getElementById('log').querySelectorAll('.live_shell').length;
          const runs = () => sent.filter(path => path.startsWith('/run')).length;
          const puts = () => sent.filter(path => path === '/put').length;
        JS
      end

      def ends_before(status)
        by_hand + counting + opened('dude ls') + pause + holding(status) + gone
      end

      def gone
        "{\n#{clicked('dude cat')}}\nawait wait(20);\n#{shell_ends}#{pause}" \
          "release();\n#{pause}" + state
      end

      def reopened
        by_hand + counting + opened('dude ls') + pause + holding(410, 204) +
          "{\n#{clicked('dude cat')}}\nawait wait(20);\n#{shell_ends}#{pause}" \
            "release();\nawait wait(3500);\n" + found
      end

      def found
        "const box = kept.dude_box ? JSON.parse(kept.dude_box) : null;\n" \
          "const kept_line = box?.line ?? null;\n" \
          "const counts = { shells: shells(), runs: runs(), puts: puts() };\n" \
          "return { ...counts, kept_line };\n"
      end

      def state
        "const kept_box = kept.dude_box !== undefined;\n" \
          "const ended = { shells: shells(), kept: kept_box };\n" \
          "{\n#{clicked('dude top')}}\nawait wait(3500);\n" \
          "const again = { shells: shells(), runs: runs(), puts: puts() };\n" \
          "return { ended, again };\n"
      end

      def scene
        <<~JS
          const log = document.getElementById('log');
          const box = log.querySelectorAll('.live_shell')[0];
          const kids = log.children;
          const note = kids.find(kid => kid.textContent?.startsWith('A program'));
          const place = kid => (kid === note ? 'note' : kid?.dataset?.put);
          return {
            boxes: log.querySelectorAll('.live_shell').length,
            after: place(kids[kids.indexOf(box) - 1]),
            before: place(kids[kids.indexOf(box) - 2]),
            shown: document.getElementById('screen').scrollTop > 0,
            typed: box.contains(document.activeElement),
            notes: kids.filter(kid => kid.textContent?.startsWith('A program')).length,
            keys: sent.filter(path => path === '/keys').length,
            tapes: log.querySelectorAll('.tape').length,
            cleared: globalThis.cleared ?? 0
          };
        JS
      end

      let(:landed) do
        {
          'boxes' => 1, 'after' => 'note', 'before' => 'dude cat',
          'shown' => true,
          'typed' => true, 'notes' => 1, 'keys' => 0, 'tapes' => 0,
          'cleared' => 0
        }
      end

      it 'after a reload puts the box at the clicked line and focuses it' do
        check = "#{refusing}#{clicked('dude cat')}await wait(3500);\n#{scene}"
        expect(reloaded(opened('dude ls'), check)).to eq(landed)
      end

      it 'with no reload puts the box at the clicked line and focuses it' do
        body = opened('dude ls') + pause + refusing +
          clicked('dude cat') + pause + scene
        expect(visit({}, body)).to eq(landed)
      end

      it 'keeps one note and moves the box on a second refused click' do
        body = opened('dude ls') + pause + refusing +
          "{\n#{clicked('dude cat')}}\n" + pause +
          "{\n#{clicked('dude top')}}\n" + pause + scene
        expect(visit({}, body)).to eq(landed.merge('before' => 'dude top'))
      end

      it 'puts the box back after the line when the same line gets 204' do
        body = opened('dude ls') + pause + holding(409, 204) +
          "const line = lineOf('dude cat');\n" \
          "document.getElementById('log').append(line);\n" +
          "{\n#{on('line')}}\n" + "release();\n" + pause +
          "{\n#{on('line')}}\n" + pause + scene
        expect(visit({}, body)).to include(
          'boxes' => 1, 'after' => 'dude cat', 'notes' => 0,
          'tapes' => 0, 'cleared' => 0
        )
      end

      it 'drops the box when the shell ends before a 409 answer' do
        expect(visit({}, ends_before(409))).to eq(
          'ended' => { 'shells' => 0, 'kept' => false },
          'again' => { 'shells' => 1, 'runs' => 2, 'puts' => 3 }
        )
      end

      it 'runs the line in a new shell when the shell ends before a 410' do
        expect(visit({}, reopened)).to eq(
          'shells' => 1, 'runs' => 2, 'puts' => 3, 'kept_line' => 'dude cat'
        )
      end

      it 'drops the box when the shell ends before a 204 answer' do
        expect(visit({}, ends_before(204))).to eq(
          'ended' => { 'shells' => 0, 'kept' => false },
          'again' => { 'shells' => 1, 'runs' => 2, 'puts' => 3 }
        )
      end

      it 'moves the box with no old text left once the program ends' do
        check = <<~JS
          const log = document.getElementById('log');
          const box = log.querySelectorAll('.live_shell')[0];
          const kids = log.children;
          const tapes = [...log.querySelectorAll('.tape')].map(tape => tape.textContent).join('');
          return {
            boxes: log.querySelectorAll('.live_shell').length,
            after: kids[kids.indexOf(box) - 1]?.dataset.put,
            tapes: log.querySelectorAll('.tape').length,
            tape: tapes.split('out').length - 1,
            box: globalThis.shown.lines.join('').split('out').length - 1
          };
        JS
        body = opened('dude ls') + pause + answering(409, 204) +
          "{\n#{clicked('dude cat')}}\n" + pause +
          "{\n#{clicked('dude top')}}\n" + pause + check
        expect(visit({}, body)).to eq(
          'boxes' => 1, 'after' => 'dude top', 'tapes' => 1,
          'tape' => 1, 'box' => 0
        )
      end
    end

    shared_context 'shell in view helpers' do
      def prelude(seed, nav, answer, hash)
        super(seed, nav, answer, hash) + <<~JS
          globalThis.boxAt = [70, 120];
          const view = #{scroller};
          let scrollAt = 0;
          let cursorAt = 23;
          Object.defineProperty(view, 'scrollTop', { get: () => scrollAt, set: v => { scrollAt = Math.max(0, v); } });
          view.clientHeight = 100;
          const band = (top, bottom) => ({ top: top - view.scrollTop, bottom: bottom - view.scrollTop, height: bottom - top });
          view.getBoundingClientRect = () => ({ top: 0, bottom: 100, height: 100 });
          class Placed extends FakeTerm {
            open(box) {
              super.open(box);
              this.buffer.active = { baseY: 0, cursorY: cursorAt, viewportY: 0 };
              this.grid = Object.assign(new Element('div'), { className: 'xterm-screen' });
              box.append(this.grid);
              box.getBoundingClientRect = () => band(...boxAt);
              this.grid.getBoundingClientRect = () => band(...boxAt);
              globalThis.placed = this;
            }
            onRender(run) { this.render = run; }
          }
          globalThis.Terminal = Placed;
        JS
      end

      def first = "feed.push({ value: bytesOf('hi') });\n"

      def cursor(row) = "cursorAt = #{row};\n"

      def tap(line, top)
        <<~JS
          {
            const put = lineOf('#{line}');
            put.getBoundingClientRect = () => band(#{top}, #{top + 10});
            view.append(put);
            document.getElementById('shell').fire('click', { target: { closest: sel => (sel === '[data-put]' ? put : null) }, stopPropagation() {} });
          }
        JS
      end

      def boxed(top, bottom) = "boxAt = [#{top}, #{bottom}];\n"

      def scrolled = "await wait(300);\nreturn { top: view.scrollTop };\n"
    end

    describe 'the shell in view in Matrix' do
      include_context 'shell in view helpers'

      let(:look) { matrix }

      def scroller = "document.getElementById('screen')"

      it 'scrolls the smallest amount to show the shell after a first click' do
        body = cursor(2) + look + first + tap('dude cat', 60) + pause + scrolled
        expect(visit({}, body)).to eq('top' => 20)
      end

      it 'scrolls the same after a move on 204' do
        body = cursor(2) + look + first + boxed(10, 60) +
          tap('dude ls', 0) + pause +
          boxed(70, 120) + tap('dude cat', 60) + pause + scrolled
        expect(visit({}, body)).to eq('top' => 20)
      end

      it 'scrolls the same after a refused click on 409' do
        body = cursor(2) + look + first + boxed(10, 60) +
          tap('dude ls', 0) + pause +
          refusing + boxed(70, 120) + tap('dude cat', 60) + pause + scrolled
        expect(visit({}, body)).to eq('top' => 20)
      end

      it 'does not scroll when the shell is in view' do
        body = look + first + boxed(30, 80) + tap('dude cat', 20) +
          pause + scrolled
        expect(visit({}, body)).to eq('top' => 0)
      end

      it 'brings the row of the cursor into view when the shell is too high' do
        body = look + first + boxed(70, 220) + tap('dude cat', 60) +
          pause + scrolled
        expect(visit({}, body)).to eq('top' => 128)
      end

      it 'does not scroll when a reload brings the shell back' do
        before = look + first + tap('dude cat', 60) + pause
        check = look + <<~JS
          await wait(300);
          const boxes = [view, document.getElementById('log')].reduce((all, el) => all + el.querySelectorAll('.live_shell').length, 0);
          return { boxes, top: view.scrollTop };
        JS
        expect(reloaded(before, check)).to eq('boxes' => 1, 'top' => 0)
      end

      it 'keeps a shell that fits whole in view when the terminal draws' do
        body = look + first + boxed(70, 120) + tap('dude cat', 60) + pause +
          "placed.render();\n" + scrolled
        expect(visit({}, body)).to eq('top' => 20)
      end

      it 'brings the whole shell into view on a draw with the shell out' do
        body = look + first + boxed(70, 120) + tap('dude cat', 60) + pause +
          "view.scrollTop = 0;\nplaced.render();\n" + scrolled
        expect(visit({}, body)).to eq('top' => 20)
      end
    end
  end

  def frame
    File.read(File.expand_path('../../lib/xvcd/page/frame.html', __dir__))
  end

  describe 'the row of the cursor in the live box' do
    let(:stub) do
      <<~'JS'
        const made = [];
        class FakeTerm {
          constructor() {
            this.cols = 80; this.rows = 24;
            this.buffer = { normal: { length: 0, getLine: () => null }, active: { baseY: 0, cursorY: 23, viewportY: 0 } };
            made.push(this);
          }
          loadAddon() {}
          attachCustomKeyEventHandler() {}
          open(box) {
            this.area = new Element('textarea');
            this.grid = Object.assign(new Element('div'), { className: 'xterm-screen', rect: { top: 100, height: 768 } });
            box.getBoundingClientRect = () => this.grid.getBoundingClientRect();
            box.append(this.area, this.grid);
          }
          write() {}
          focus() { document.activeElement = this.area; }
          clear() {}
          dispose() {}
          onData(run) { this.data = run; }
          onRender(run) { this.render = run; }
          scrollLines(n) { (this.moves ??= []).push(n); }
        }
        class FakeFit { fit() {} }
        termKit = Promise.resolve({ Terminal: FakeTerm, Fit: FakeFit });
        document.getElementById('screen').rect = { top: 300, bottom: 866, height: 566 };
        const parts = [];
        let finishRead = null;
        const reader = { read: () => Promise.resolve(parts.shift()), cancel: async () => {} };
        globalThis.fetch = async path => ({ status: path === '/run' ? 200 : 204, body: { getReader: () => reader }, text: async () => '' });
        const bytesOf = words => new TextEncoder().encode(words);
        const wait = ms => new Promise(done => setTimeout(done, ms));
        const theLog = document.getElementById('log');
        const theTty = liveShell((path, body) => fetch(path, { method: 'POST', body }), theLog, LOST, () => {});
        const theSpot = { after: node => theLog.append(node) };
      JS
    end

    let(:arrived) do
      <<~'JS'
        await wait(20);
        const term = made.at(-1);
        const screen = document.getElementById('screen');
        term.grid.rect = { top: 100, height: 768 };
      JS
    end

    def cursor_run(body)
      steps = [
        stub, 'parts.push(new Promise(done => { finishRead = done; }));',
        "theTty.at(theSpot, 'dude ls');", report(arrived + body)
      ]
      play(*steps)
    end

    it 'scrolls the screen down by the part of the cursor row below it' do
      body = <<~'JS'
        screen.scrollTop = 0;
        term.render();
        return { scroll: screen.scrollTop };
      JS
      expect(cursor_run(body)).to eq('scroll' => 10)
    end

    it 'does not scroll when the cursor row is in view' do
      body = <<~'JS'
        screen.scrollTop = 50;
        term.buffer.active.cursorY = 10;
        term.render();
        return { scroll: screen.scrollTop };
      JS
      expect(cursor_run(body)).to eq('scroll' => 50)
    end

    it 'scrolls the screen up by the part of the cursor row above it' do
      body = <<~'JS'
        screen.scrollTop = 300;
        term.buffer.active.cursorY = 0;
        term.render();
        return { scroll: screen.scrollTop };
      JS
      expect(cursor_run(body)).to eq('scroll' => 100)
    end

    it 'does not pull the page back after a wheel away, until a key' do
      body = <<~'JS'
        screen.scrollTop = 200;
        screen.fire('wheel');
        term.grid.rect = { top: -600, height: 768 };
        screen.fire('scroll');
        term.render();
        const quiet = screen.scrollTop;
        term.data('x');
        return { quiet, back: screen.scrollTop };
      JS
      expect(cursor_run(body)).to eq('quiet' => 200, 'back' => 36)
    end

    it 'does not follow the cursor in the scrollback of the terminal' do
      body = <<~'JS'
        screen.scrollTop = 0;
        term.buffer.active.baseY = 100;
        term.buffer.active.viewportY = 50;
        term.render();
        return { scroll: screen.scrollTop };
      JS
      expect(cursor_run(body)).to eq('scroll' => 0)
    end

    it 'takes its listeners off the screen when the terminal ends' do
      counts = <<~'JS'
        const counts = () => ['wheel', 'touchmove', 'scroll'].map(type => (document.getElementById('screen').runs[type] ?? []).length);
      JS
      body = <<~'JS'
        await wait(20);
        const open = counts();
        parts.push({ done: true });
        finishRead({ value: bytesOf('\x1b]777;exit=0\x07') });
        await wait(20);
        return { added: open.map((n, i) => n - before[i]), left: counts().map((n, i) => n - before[i]) };
      JS
      steps = [
        stub, 'parts.push(new Promise(done => { finishRead = done; }));',
        counts, 'const before = counts();',
        "theTty.at(theSpot, 'dude ls');", report(body)
      ]
      expect(play(*steps)).to eq('added' => [1, 1, 1], 'left' => [0, 0, 0])
    end

    it 'keeps the wheeled screen when the row is out of view' do
      body = <<~'JS'
        screen.scrollTop = 200;
        term.buffer.active.cursorY = 10;
        screen.fire('wheel');
        screen.fire('scroll');
        term.grid.rect = { top: -600, height: 768 };
        screen.fire('scroll');
        term.render();
        return { scroll: screen.scrollTop };
      JS
      expect(cursor_run(body)).to eq('scroll' => 200)
    end

    it 'does not pull the screen when the focus is outside the box' do
      body = <<~'JS'
        screen.scrollTop = 200;
        term.grid.rect = { top: -600, height: 768 };
        document.activeElement = theLog;
        term.render();
        return { scroll: screen.scrollTop };
      JS
      expect(cursor_run(body)).to eq('scroll' => 200)
    end

    it 'brings the row back when a put line lands after a wheel away' do
      steps = [
        stub,
        'parts.push({ value: bytesOf("hi") }, ' +
          'new Promise(done => { finishRead = done; }));',
        "theTty.at(theSpot, 'dude ls');"
      ]
      body = <<~'JS'
        await wait(300);
        screen.scrollTop = 200;
        screen.fire('wheel');
        term.grid.rect = { top: -600, height: 768 };
        screen.fire('scroll');
        theTty.at(theSpot, 'dude cat');
        await wait(300);
        return { scroll: screen.scrollTop };
      JS
      expect(play(*steps, report(arrived + body))).to eq('scroll' => 36)
    end

    def buffer(base, at)
      "term.buffer.active.baseY = #{base};\n" \
        "term.buffer.active.viewportY = #{at};"
    end

    def start(y)
      "shell.fire('touchstart', { touches: [{ clientX: 0, clientY: #{y} }] });"
    end

    def drag(y, x: 0, fingers: 1)
      point = "{ clientX: #{x}, clientY: #{y} }"
      touches = ([point] * fingers).join(', ')
      "shell.fire('touchmove', { touches: [#{touches}], " \
        "cancelable: true, preventDefault() { blocked += 1; } });"
    end

    def lift = "shell.fire('touchend', { touches: [] });"

    def swipe(*steps)
      <<~JS
        let blocked = 0;
        const shell = theLog.querySelectorAll('.live_shell')[0];
        #{steps.join("\n")}
        return { blocked, moves: term.moves ?? [] };
      JS
    end

    it 'takes a finger down over the rows above and cancels its move' do
      body = swipe(buffer(10, 5), start(100), drag(140))
      expect(cursor_run(body)).to eq('blocked' => 1, 'moves' => [-1])
    end

    it 'leaves a finger up at the bottom of the buffer to the page' do
      body = swipe(buffer(10, 10), start(200), drag(160))
      expect(cursor_run(body)).to eq('blocked' => 0, 'moves' => [])
    end

    it 'leaves a finger down with no scrollback to the page' do
      body = swipe(buffer(0, 0), start(100), drag(140))
      expect(cursor_run(body)).to eq('blocked' => 0, 'moves' => [])
    end

    it 'cancels a move under one row and counts its pixels later' do
      body = swipe(buffer(10, 5), start(100), drag(110), drag(130), drag(140))
      expect(cursor_run(body)).to eq('blocked' => 3, 'moves' => [-1])
    end

    it 'leaves a sideways swipe and a two finger swipe to the page' do
      body = swipe(
        buffer(10, 5), start(100), drag(140, x: 100), lift,
        start(100), drag(140, fingers: 2)
      )
      expect(cursor_run(body)).to eq('blocked' => 0, 'moves' => [])
    end

    it 'leaves two fingers that come down at once to the page, no throw' do
      down = <<~JS
        shell.fire('touchstart', {
          touches: [{ clientX: 0, clientY: 100 }, { clientX: 0, clientY: 100 }]
        });
      JS
      body = swipe(buffer(10, 5), down, drag(140, fingers: 2))
      expect(cursor_run(body)).to eq('blocked' => 0, 'moves' => [])
    end

    it 'keeps the owner of one swipe until its touchend' do
      body = swipe(
        buffer(10, 5), start(100), drag(100, x: 100), drag(140), lift,
        start(100), drag(140), drag(140, x: 100)
      )
      expect(cursor_run(body)).to eq('blocked' => 2, 'moves' => [-1])
    end

    it 'keeps the owner when a second finger comes and goes, no jump' do
      second = <<~JS
        shell.fire('touchstart', {
          touches: [{ clientX: 0, clientY: 140 }, { clientX: 0, clientY: 300 }]
        });
      JS
      lift_first = <<~JS
        shell.fire('touchend', { touches: [{ clientX: 0, clientY: 300 }] });
      JS
      body = swipe(
        buffer(10, 5), start(100), drag(140), second, lift_first, drag(310)
      )
      expect(cursor_run(body)).to eq('blocked' => 2, 'moves' => [-1])
    end

    it 'lets a move the browser cannot cancel go on, not cancelled' do
      lone = <<~JS
        shell.fire('touchmove', {
          touches: [{ clientX: 0, clientY: 190 }], cancelable: false,
          preventDefault() { blocked += 1; }
        });
      JS
      body = swipe(buffer(10, 5), start(100), drag(140), lone)
      expect(cursor_run(body)).to eq('blocked' => 1, 'moves' => [-1, -1])
    end
  end

  describe 'the log at its limit of 30 with the live box in it' do
    def log_with(*kids)
      <<~JS
        const log = document.getElementById('log');
        const entry = words => {
          const it = new Element('div');
          it.className = 'entry';
          it.append(words);
          return it;
        };
        const box = new Element('div');
        box.className = 'live_shell';
        #{kids.join("\n")}
      JS
    end

    def fill(total)
      "for (let n = 1; n <= #{total}; n++) log.append(entry(`old ${n}`));"
    end

    def state
      <<~JS
        const log = document.getElementById('log');
        const kids = log.children;
        return {
          box: log.querySelectorAll('.live_shell').length,
          kids: kids.length,
          first: kids.some(kid => kid.textContent === 'first'),
          old1: kids.some(kid => kid.textContent === 'old 1'),
          old2: kids.some(kid => kid.textContent === 'old 2')
        };
      JS
    end

    let(:submit) do
      "document.getElementById('command').value = 'nope';\n" \
        "document.getElementById('prompt').fire('submit');"
    end

    it 'keeps the entry that holds the live box and takes the next' do
      holder = 'const top = entry("first"); top.append(box); log.append(top);'
      steps = [log_with(holder, fill(29)), submit, report(state)]
      expect(play(*steps)).to eq(
        'box' => 1, 'kids' => 30, 'first' => true,
        'old1' => false, 'old2' => true
      )
    end

    it 'keeps the live box when it is a child of the log' do
      steps = [
        log_with('log.append(box);', 'log.append(entry("first"));', fill(28)),
        submit, report(state)
      ]
      expect(play(*steps)).to eq(
        'box' => 1, 'kids' => 30, 'first' => false,
        'old1' => true, 'old2' => true
      )
    end

    it 'takes the first entry when no live box is in the log' do
      steps = [
        log_with('log.append(entry("first"));', fill(29)),
        submit, report(state)
      ]
      expect(play(*steps)).to eq(
        'box' => 0, 'kids' => 30, 'first' => false,
        'old1' => true, 'old2' => true
      )
    end
  end

  it 'has no picture of the author in the gem' do
    files = Dir.glob(File.expand_path('../../lib/**/*', __dir__))
    found = files.select do |f|
      File.file?(f) && File.binread(f).include?('author_matrix')
    end
    expect(found).to eq([])
  end

  it 'keeps the place of the author photo, with no picture in it' do
    author = frame[%r{<div class="author">.*?</div>}m].to_s
    expect(author).to include('<span class="avatar" aria-hidden="true"></span>')
    expect(author).not_to include('<img')
  end

  it 'has no exit in the foot bar' do
    expect(frame[%r{<nav id="status".*?</nav>}m].to_s).not_to include('>exit<')
  end

  it 'takes the typed exit to the light look' do
    setup = <<~JS
      const clicked = [];
      const realQuery = document.querySelector.bind(document);
      document.querySelector = sel => (sel === '[data-pick="classic"]' ? { click: () => clicked.push(sel) } : realQuery(sel));
    JS
    steps = [
      setup, "document.getElementById('command').value = 'exit';",
      "document.getElementById('prompt').fire('submit');"
    ]
    body = report('return { clicked: clicked.length };')
    expect(play(*steps, body, live: false)).to eq('clicked' => 1)
  end

  def here_stub(reply)
    <<~JS
      const calls = [];
      const later = setTimeout;
      globalThis.setTimeout = (fn, ms) => (ms === 1000 ? fn() : later(fn, ms));
      #{reply}
    JS
  end

  it 'opens the here stream and stops on 204' do
    stub = here_stub(<<~JS)
      globalThis.fetch = async path => { calls.push(path); return { status: 204, text: async () => '' }; };
    JS
    expect(play(stub, 'hereOpen();', report('return calls;')))
      .to eq(['/here'])
  end

  it 'opens the here stream again when a stream ends' do
    stub = here_stub(<<~JS)
      let n = 0;
      globalThis.fetch = async path => { calls.push(path); n += 1; return { status: n === 1 ? 200 : 204, text: async () => '' }; };
    JS
    expect(play(stub, 'hereOpen();', report('return calls;')))
      .to eq(['/here', '/here'])
  end

  it 'stops when the here stream is refused' do
    stub = here_stub(<<~JS)
      globalThis.fetch = async path => { calls.push(path); throw new TypeError('refused'); };
    JS
    expect(play(stub, 'hereOpen();', report('return calls;')))
      .to eq(['/here'])
  end
end
