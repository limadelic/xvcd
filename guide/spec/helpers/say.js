const flat = x => {
  if (typeof x === 'string') return x;
  return x?.kids ? x.kids.map(flat).join('') : '';
};
const link = nodes => nodes.reduceRight((after, [textContent, cls = '']) => ({ textContent, classList: { contains: c => cls.split(' ').includes(c) }, nextSibling: after }), null);
const fronts = FRONTS.map(front => (typeof front === 'string' ? { textContent: front, nextSibling: null } : { textContent: front[0], nextSibling: link(front[1]) }));
const glossary = ['glossary', 'index'].map(id => ({ parentElement: { id } }));
const reel = { 6: [{ command: 'dude ls', pieces: [[0, 'one dude']] }] };
class El {
  constructor(tag) {
    Object.assign(this, {
      tag, kids: [], dataset: {}, style: {}, className: '',
      classList: { add() {}, remove() {}, contains: () => false },
    });
  }
  get textContent() { return flat(this); }
  set textContent(text) { this.kids = [text]; }
  get children() { return this.kids; }
  get firstChild() { return this.kids[0]; }
  get lastElementChild() { return this.kids.at(-1); }
  append(...kids) { this.kids.push(...kids.flat()); }
  replaceChildren(...kids) { this.kids = kids; }
  cloneNode() { return new El(this.tag); }
  addEventListener() {}
  querySelector(sel) {
    return sel === '.hit' ? Object.assign(new El('a'), { dataset: { run: 'cat riley', at: 'hit' } }) : new El('div');
  }
  querySelectorAll() { return []; }
  closest() { return null; }
  contains() { return false; }
  getBoundingClientRect() { return { top: 0, bottom: 0, left: 0, right: 0 }; }
  setAttribute() {}
  removeAttribute() {}
  scrollIntoView() {}
  scrollBy() {}
  focus() {}
  remove() {}
  animate() { return {}; }
}
const log = new El('log');
const prompt = new El('form');
prompt.listeners = {};
prompt.addEventListener = (type, fn) => (prompt.listeners[type] = fn);
prompt.querySelector = () => new El('label');
const els = {
  tapes: { textContent: JSON.stringify(reel) },
  command: { value: '', focus() {}, addEventListener() {} },
  motd: { get content() { return new El('content'); } },
  search_index: { textContent: '[]' },
  prompt,
  log,
};
globalThis.window = globalThis;
globalThis.document = {
  documentElement: { dataset: { theme: 'matrix' } },
  getElementById: id => els[id] ?? new El('div'),
  querySelector: () => new El('div'),
  querySelectorAll: sel => {
    if (sel === '#book .front') return fronts;
    return sel.endsWith('> .text') ? glossary : [];
  },
  createElement: tag => new El(tag),
  createTreeWalker: () => ({ nextNode: () => false }),
  addEventListener() {},
};
globalThis.addEventListener = () => {};
globalThis.removeEventListener = () => {};
globalThis.localStorage = { getItem: () => null, setItem() {} };
globalThis.matchMedia = () => ({ matches: true, addEventListener() {} });
globalThis.location = { hash: '', search: '', href: '' };
globalThis.history = { pushState() {}, replaceState() {} };
globalThis.getComputedStyle = () => ({ fontSize: '16px' });
globalThis.requestAnimationFrame = () => 0;
globalThis.performance = { now: () => 0 };
globalThis.rain = () => {};
globalThis.NodeFilter = { SHOW_TEXT: 4 };
globalThis.setTimeout = fn => (fn(), 0);
globalThis.clearTimeout = () => {};
const reply = command => {
  const before = log.kids.length;
  els.command.value = command;
  prompt.listeners.submit({ preventDefault() {} });
  const added = log.kids.length - before;
  const entry = added ? log.lastElementChild : null;
  return {
    text: entry ? flat(entry.children[1]) : null,
    prompt: els.command.value,
    added,
  };
};
