globalThis.window = globalThis;
class Event {
  constructor(type) {
    this.type = type;
  }
}
globalThis.Event = Event;
class Element {
  constructor(tag = 'div') {
    Object.assign(this, { tagName: tag.toUpperCase(), children: [], parent: null, dataset: {}, style: {}, runs: {}, value: '', hidden: false, scrollTop: 0, clientHeight: 100, names: new Set() });
    this.classList = { contains: name => this.names.has(name), add: name => this.names.add(name), remove: name => this.names.delete(name), toggle: (name, on = !this.names.has(name)) => (on ? this.names.add(name) : this.names.delete(name)) };
  }
  get form() { return (this.formEl ??= new Element('form')); }
  get className() { return [...this.names].join(' '); }
  set className(text) { this.names = new Set(text.split(' ')); }
  get textContent() { return this.children.map(kid => kid.textContent ?? kid).join(''); }
  set textContent(text) { this.replaceChildren(text); }
  get firstChild() { return this.children[0]; }
  get lastElementChild() { return this.children.at(-1); }
  append(...kids) { kids.flat().forEach(kid => this.attach(kid)); }
  attach(kid) {
    if (typeof kid !== 'object') return this.children.push(kid);
    kid.remove();
    kid.parent = this;
    this.children.push(kid);
  }
  replaceChildren(...kids) {
    this.children.forEach(kid => { if (typeof kid === 'object') kid.parent = null; });
    this.children = [];
    this.append(...kids);
  }
  remove() {
    if (!this.parent) return;
    this.parent.children = this.parent.children.filter(kid => kid !== this);
    this.parent = null;
  }
  contains(it) { return it === this || this.children.some(kid => kid.contains?.(it)); }
  cloneNode() { return Object.assign(new Element(this.tagName), { children: [...this.children], names: new Set(this.names), dataset: { ...this.dataset } }); }
  descendants() { return this.children.flatMap(kid => (kid instanceof Element ? [kid, ...kid.descendants()] : [])); }
  matches(sel) {
    const cls = sel.match(/^\.([\w-]+)$/);
    const data = sel.match(/^\[data-(\w+)\]$/);
    if (data) return this.dataset[data[1]] !== undefined;
    return cls ? this.names.has(cls[1]) : this.tagName === sel.toUpperCase();
  }
  querySelectorAll(sel) { return this.descendants().filter(kid => kid.matches(sel)); }
  querySelector(sel) { return this.querySelectorAll(sel)[0] ?? null; }
  closest() { return null; }
  addEventListener(type, run) { (this.runs[type] ||= []).push(run); }
  removeEventListener(type, run) { this.runs[type] = (this.runs[type] ?? []).filter(kept => kept !== run); }
  fire(type, event = {}) { (this.runs[type] ?? []).forEach(run => run({ target: this, preventDefault() {}, ...event })); }
  getBoundingClientRect() { return this.rect ?? { top: 0, bottom: 0, left: 0, width: 0, height: 0 }; }
  removeAttribute() {}
  setAttribute() {}
  focus() { document.activeElement = this; }
  after(kid) {
    if (!this.parent) return;
    kid.remove();
    const at = this.parent.children.indexOf(this) + 1;
    kid.parent = this.parent;
    this.parent.children.splice(at, 0, kid);
  }
  before() {}
  replaceWith(next) {
    if (!this.parent) return;
    this.parent.children = this.parent.children.map(kid => (kid === this ? next : kid));
    next.parent = this.parent;
    this.parent = null;
  }
  setSelectionRange() {}
  click() {}
  blur() {}
  scrollIntoView() {}
}
const text = (id, words) => {
  const it = new Element();
  const title = new Element('h1');
  title.textContent = words;
  it.append(title);
  it.parentElement = { id };
  return it;
};
const row = id => Object.assign(new Element('li'), { dataset: { id } });
const byId = Object.fromEntries(['screen', 'log', 'prompt', 'command', 'tree', 'at', 'motd', 'shell', 'ghost', 'book', 'drawer', 'drawer_panel', 'found', 'search', 'search_index'].map(id => [id, new Element()]));
byId.search_index.textContent = '[]';
byId.book.querySelectorAll = () => [Object.assign(new Element('section'), { id: 'paper' })];
byId.prompt.querySelector = () => new Element('label');
byId.drawer.querySelector = () => new Element();
byId.motd.content = { querySelector: () => null, cloneNode: () => new Element() };
const lists = {
  '#book > .page[id] > .text': [text('one', 'First'), text('two', 'Second'), text('glossary', 'Glossary'), text('index', 'Index')],
  '#book .contents li': [row('one'), row('two')]
};
const docListeners = {};
globalThis.document = {
  documentElement: { dataset: { theme: 'matrix' } },
  activeElement: null,
  getElementById: id => (id === 'tapes' ? null : (byId[id] ??= new Element())),
  querySelector: sel => (sel.includes('dude-live') ? Object.assign(new Element('meta')) : sel.includes('dude-line') ? Object.assign(new Element('meta'), { content: 'Hi dude' }) : new Element()),
  querySelectorAll: sel => lists[sel] ?? [],
  createElement: tag => new Element(tag),
  addEventListener(type, run) {
    if (type === 'DOMContentLoaded') return run();
    (docListeners[type] ||= []).push(run);
  },
  removeEventListener(type, run) { docListeners[type] = (docListeners[type] ?? []).filter(kept => kept !== run); },
  dispatchEvent(event) { (docListeners[event.type] ?? []).forEach(run => run(event)); }
};
const windowListeners = {};
globalThis.addEventListener = (type, run) => (windowListeners[type] ||= []).push(run);
globalThis.removeEventListener = () => {};
globalThis.location = { hash: '#one', search: '', pathname: 'matrix.html', href: 'matrix.html' };
globalThis.history = { pushState: (state, title, hash) => (location.hash = hash), replaceState() {} };
globalThis.matchMedia = () => ({ matches: true, addEventListener() {} });
globalThis.getComputedStyle = () => ({ fontFamily: '', fontSize: '16px' });
globalThis.localStorage = { getItem: () => null, setItem() {} };
globalThis.getSelection = () => ({ isCollapsed: true });
globalThis.requestAnimationFrame = () => {};
