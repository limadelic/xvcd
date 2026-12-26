const listeners = [];
const docs = [];
const timers = new Map();
let timer = 0;
const startTheme = globalThis.startTheme ?? 'matrix';
const startHash = globalThis.startHash ?? '';
globalThis.window = globalThis;
globalThis.addEventListener = (type, fn, capture = false) => listeners.push({ type, fn, capture });
globalThis.removeEventListener = (type, fn, capture = false) => {
  const at = listeners.findIndex(l => l.type === type && l.fn === fn && l.capture === capture);
  if (at >= 0) listeners.splice(at, 1);
};
globalThis.NodeFilter = { SHOW_TEXT: 4 };
globalThis.requestAnimationFrame = () => 0;
globalThis.rain = () => {};
globalThis.setTimeout = run => (timers.set(++timer, run), timer);
globalThis.clearTimeout = id => timers.delete(id);
globalThis.settle = () => {
  for (let n = 0; timers.size && n < 1000; n++) {
    const [id, run] = timers.entries().next().value;
    timers.delete(id);
    run();
  }
};
globalThis.localStorage = { getItem: () => null, setItem() {} };
globalThis.matchMedia = () => ({ matches: false, addEventListener() {} });
globalThis.location = { hash: startHash, search: '', href: '' };
const thing = () => new Proxy(function () {}, {
  get: (t, k) => (k === Symbol.toPrimitive ? () => 0 : (t[k] ??= thing())),
  set: (t, k, v) => ((t[k] = v), true),
  apply: () => thing()
});
let active = null;
const element = props => ({
  handlers: [],
  addEventListener(type, fn) { this.handlers.push({ type, fn }); },
  closest: () => null,
  focus() { active = this; },
  blur() { if (active === this) active = null; },
  ...props
});
const command = thing();
command.focus = () => (active = command);
command.closest = () => null;
const classes = new Set(['shell']);
const shell = element({
  classList: { add: c => classes.add(c), remove: c => classes.delete(c), contains: c => classes.has(c) },
  append() {}
});
const tale = element({
  dataset: { text: 'clear', file: 'index.html', topics: 'observer', here: 'observer' },
  closest: sel => (sel.includes('#tale') ? tale : null)
});
const other = element();
other.addEventListener('click', () => (location.href = 'other'));
const theme = element({ closest: sel => (sel.includes('.themes') ? {} : null) });
theme.addEventListener('click', () => (location.href = 'theme'));
const buttons = ['classic', 'matrix'].map(pick => element({
  dataset: { pick },
  closest: sel => (sel.includes('.themes') ? {} : null)
}));
const byId = { shell, tale, command, tapes: null };
globalThis.document = {
  documentElement: { dataset: startTheme === 'matrix' ? { theme: 'matrix' } : {} },
  get activeElement() { return active; },
  getElementById: id => (id in byId ? byId[id] : thing()),
  querySelector: () => thing(),
  querySelectorAll: sel => {
    if (sel === '.themes button') return buttons;
    return sel.includes('.text') ? [{ parentElement: { id: 'glossary' } }, { parentElement: { id: 'index' } }] : [];
  },
  createElement: () => thing(),
  createTreeWalker: () => ({ nextNode: () => false }),
  addEventListener: (type, fn) => docs.push({ type, fn }),
  dispatchEvent: event => docs.filter(l => l.type === event.type).forEach(l => l.fn(event))
};
const fire = (type, target, extra = {}) => {
  const event = {
    type, target, ...extra, stopped: false, prevented: false,
    stopPropagation() { this.stopped = true; },
    preventDefault() { this.prevented = true; }
  };
  const pass = list => list.filter(l => l.type === type).forEach(l => event.stopped || l.fn(event));
  pass(listeners.filter(l => l.capture));
  pass(target.handlers);
  pass(docs);
  pass(listeners.filter(l => !l.capture));
  return event;
};
const press = (key, target) => {
  active = target;
  const { prevented } = fire('keydown', target, { key });
  if (!prevented && active === target) fire('click', target, { detail: 0 });
};
const mouse = target => {
  target.focus();
  fire('click', target, { detail: 1 });
};
const result = () => ({
  href: location.href,
  hash: location.hash,
  waking: classes.has('waking'),
  focus: active === command ? 'command' : buttons.includes(active) ? active.dataset.pick : null
});
