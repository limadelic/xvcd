const TERM_NAMES = [
  'black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white',
  'brightBlack', 'brightRed', 'brightGreen', 'brightYellow',
  'brightBlue', 'brightMagenta', 'brightCyan', 'brightWhite'
];

const termHex = rgb =>
  `#${rgb.map(part => part.toString(16).padStart(2, '0')).join('')}`;

const termNamed = () => Object.fromEntries(
  TERM_NAMES.map((name, n) => [name, termHex(tapeHex(TAPE_NAMED[n]))]));

const termTheme = () => ({
  ...termNamed(),
  background: termHex(TAPE_PAGE), foreground: termHex(TAPE_TEXT),
  cursor: '#39ff6a', cursorAccent: termHex(TAPE_PAGE),
  selectionBackground: '#1f5a30'
});

const termLook = () => ({
  theme: termTheme(),
  drawBoldTextInBrightColors: false,
  minimumContrastRatio: 4.5
});

let termKit = null;

const termTag = (tag, props) => new Promise((onload, onerror) => {
  const el = document.createElement(tag);
  document.head.append(Object.assign(el, props, { onload, onerror }));
});

async function termFetch() {
  const css = { rel: 'stylesheet', href: '/term/xterm.css' };
  const scripts = ['/term/xterm.js', '/term/fit.js'];
  const tags = scripts.map(src => termTag('script', { src }));
  await Promise.all([termTag('link', css), ...tags]);
  return { Terminal: globalThis.Terminal, Fit: globalThis.FitAddon.FitAddon };
}

const termLoad = () => (termKit ??= termFetch().catch(e => {
  termKit = null;
  throw e;
}));

const termPost = send => (path, body) =>
  send(path, new URLSearchParams(body))
    .then(res => res.status, () => 0);

const termFirst = text => text.match(/^.{1,5000}/su)[0];

function termKeys(post, lost) {
  let held = '';
  let busy = false;
  let over = false;
  const stop = () => (over = true);
  const give = async () => {
    const keys = termFirst(held);
    held = held.slice(keys.length);
    const status = await post('/keys', { keys });
    if (over || status === 204) return;
    stop();
    if (status !== 410) lost();
  };
  const drain = async () => {
    busy = true;
    while (held && !over) await give();
    busy = false;
  };
  const add = text => {
    held += text;
    if (!busy) drain();
  };
  return { add, stop };
}

function termSize(post, term, fit) {
  let last = '';
  let line = Promise.resolve();
  return () => {
    if (!term.element?.offsetParent) return;
    fit.fit();
    const { rows, cols } = term;
    if (last === `${rows} ${cols}`) return;
    last = `${rows} ${cols}`;
    line = line.then(() => post('/size', { rows, cols }));
  };
}

function termQuiet(act) {
  let timer = null;
  const stop = () => clearTimeout(timer);
  const later = () => {
    stop();
    timer = setTimeout(act, 100);
  };
  return { later, stop };
}

function termJoin(one, two) {
  const all = new Uint8Array(one.length + two.length);
  all.set(one);
  all.set(two, one.length);
  return all;
}

function termCut(bytes) {
  const at = bytes.lastIndexOf(27);
  const tail = String.fromCharCode(...bytes.slice(at).slice(0, 32));
  const end = at >= 0 && liveCut(tail).rest ? at : bytes.length;
  return { out: bytes.slice(0, end), rest: bytes.slice(end) };
}

async function termPour(reader, write) {
  let rest = new Uint8Array();
  for (let part = await reader.read(); !part.done; part = await reader.read()) {
    const cut = termCut(termJoin(rest, part.value));
    if (cut.out.length) write(cut.out);
    rest = cut.rest;
  }
  return liveEnd(String.fromCharCode(...rest));
}

function termOpen(kit, stage) {
  const term = new kit.Terminal({ ...stage.font, ...termLook() });
  const fit = new kit.Fit();
  term.loadAddon(fit);
  term.attachCustomKeyEventHandler(e => !e.metaKey);
  term.open(stage.box);
  return { term, size: fit, box: stage.box };
}

function termWire(post, { term, size, box }, lost) {
  const keys = termKeys(post, lost);
  const fit = termSize(post, term, size);
  const quiet = termQuiet(fit);
  const row = rowFollow(term, box);
  const finger = fingerFollow(term, box);
  term.onData(data => {
    keys.add(data);
    row.key();
  });
  term.onRender(row.pull);
  addEventListener('resize', quiet.later);
  document.addEventListener('themed', fit);
  fit();
  const close = () => {
    removeEventListener('resize', quiet.later);
    document.removeEventListener('themed', fit);
    quiet.stop();
    keys.stop();
    row.close();
    finger.close();
    term.dispose();
  };
  return { keys, fit, close, show: row.show };
}

