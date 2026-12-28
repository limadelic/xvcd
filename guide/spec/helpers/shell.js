globalThis.window = globalThis;
const listeners = {};
const listen = (type, run) => (listeners[type] ||= []).push(run);
class Element {
  constructor(tag = 'div') {
    Object.assign(this, { tagName: tag.toUpperCase(), children: [], dataset: {}, style: {}, runs: {}, value: '', hidden: false });
    const names = new Set();
    this.classList = { contains: name => names.has(name), add: name => names.add(name), remove: name => names.delete(name) };
  }
  get textContent() { return this.children.map(kid => kid.textContent ?? kid).join(''); }
  set textContent(text) { this.children = [text]; }
  get lastElementChild() { return this.children.at(-1); }
  get firstChild() { return this.children[0]; }
  append(...kids) { this.children.push(...kids.flat()); }
  replaceChildren(...kids) { this.children = kids; }
  contains(it) { return it === this || this.children.some(kid => kid.contains?.(it)); }
  cloneNode() { return Object.assign(new Element(this.tagName), { children: [...this.children] }); }
  addEventListener(type, run) { (this.runs[type] ||= []).push(run); }
  fire(type, event = {}) { this.runs[type].forEach(run => run({ target: this, preventDefault() {}, ...event })); }
  click() { this.fire('click', { detail: 0 }); }
  querySelector(sel) { return this.children.find(kid => kid.classList?.contains(sel.slice(1))) ?? null; }
  querySelectorAll() { return []; }
  getBoundingClientRect() { return { top: 0 }; }
  setAttribute() {}
  removeAttribute() {}
  scrollIntoView() {}
  focus() {}
}
const text = (id, words) => {
  const it = new Element();
  const title = new Element('h1');
  title.textContent = words;
  it.append(title);
  return Object.assign(it, { parentElement: { id } });
};
const row = id => Object.assign(new Element('li'), { dataset: { id } });
const byId = Object.fromEntries(['screen', 'log', 'prompt', 'command', 'tree', 'at', 'motd', 'shell', 'ghost', 'tapes'].map(id => [id, new Element()]));
byId.prompt.querySelector = () => new Element();
byId.motd.content = { querySelector: () => null, cloneNode: () => ({ querySelector: () => new Element() }) };
byId.tapes.textContent = JSON.stringify({ 6: [{ command: 'dude ls', pieces: [[0, 'one dude']] }], 7: [{ command: 'dude new', pieces: [[0, 'two dudes']] }] });
const buttons = ['classic', 'matrix'].map(pick => Object.assign(new Element('button'), { dataset: { pick } }));
const lists = {
  '#book > .page[id] > .text': [text('one', 'First'), text('two', 'Second'), text('glossary', 'Words'), text('index', 'Index')],
  '#book .contents li': [row('one'), row('two')],
  '.themes button': buttons
};
const saved = {};
globalThis.localStorage = { getItem: key => saved[key] ?? null, setItem: (key, value) => (saved[key] = value) };
globalThis.matchMedia = query => ({ matches: query.includes('reduce'), addEventListener() {} });
globalThis.location = { hash: '', search: '', pathname: 'matrix.html', href: 'matrix.html' };
globalThis.history = { pushState: (state, title, hash) => (location.hash = hash), replaceState() {} };
globalThis.addEventListener = listen;
globalThis.getComputedStyle = () => ({ fontSize: '16px' });
globalThis.setTimeout = run => queueMicrotask(run);
globalThis.document = {
  documentElement: { dataset: { theme: 'matrix' } },
  getElementById: id => byId[id],
  querySelector: query => (query === '[data-pick="classic"]' ? buttons[0] : new Element()),
  querySelectorAll: query => lists[query] ?? [],
  createElement: tag => new Element(tag),
  addEventListener: listen,
  dispatchEvent: event => (listeners[event.type] ?? []).forEach(run => run(event))
};
const type = line => {
  byId.command.value = line;
  byId.prompt.fire('submit');
};
const paper = () => buttons[0].click();
const matrix = () => buttons[1].click();
const settled = () => new Promise(setImmediate);
const result = () => ({
  page: location.href, hash: location.hash, saved: saved.book_theme,
  theme: document.documentElement.dataset.theme ?? 'classic',
  last: byId.log.lastElementChild?.textContent
});
