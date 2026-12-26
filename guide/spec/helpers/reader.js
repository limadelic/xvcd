const listeners = {};
const listen = (type, run) => (listeners[type] ||= []).push(run);
const fire = (type, event) => listeners[type].forEach(run => run({ preventDefault() {}, ...event }));
const list = names => {
  const set = new Set(names);
  return {
    contains: name => set.has(name),
    add: (...all) => all.forEach(name => set.add(name)),
    remove: (...all) => all.forEach(name => set.delete(name)),
    toggle: (name, on) => (on ? set.add(name) : set.delete(name))
  };
};
let spins = [];
const page = (id, kinds, terms = []) => {
  const text = {};
  const it = { id, terms, classList: list(['page', ...kinds]), closest: () => null };
  it.querySelector = query => (query === '.text' ? text : null);
  it.contains = el => el === it || terms.includes(el?.id);
  it.animate = frames => {
    if (frames[0].transform) spins.push(`${id} ${frames.map(f => f.transform.match(/\((-?\d+)deg/)[1]).join(' ')}`);
    return { cancel() {}, finished: new Promise(() => {}) };
  };
  return it;
};
const pages = (globalThis.PAGES ?? [
  ['cover', ['cover']], ['one', ['left']], ['two', ['right']], ['back', ['back']]
]).map(leaf => page(...leaf));
const term = id => pages.some(p => p.terms.includes(id)) ? { id, offsetTop: 0 } : undefined;
const spot = () => [location.hash, pages.filter(p => p.classList.contains('open')).flatMap(p => [p.id, ...p.terms])];
const book = { classList: list([]), querySelectorAll: () => pages, contains: el => pages.includes(el), addEventListener: listen };
globalThis.document = {
  getElementById: id => (id === 'book' ? book : pages.find(p => p.id === id) ?? term(id)),
  documentElement: { dataset: {} }, addEventListener: listen, dispatchEvent() {}
};
globalThis.matchMedia = query => ({ matches: PHONE && query.includes('width'), addEventListener() {} });
globalThis.location = { hash: START };
globalThis.history = {
  pushState: (state, title, hash) => (location.hash = hash),
  replaceState: (state, title, hash) => (location.hash = hash)
};
globalThis.window = globalThis;
globalThis.innerWidth = 1000;
globalThis.addEventListener = listen;
globalThis.getSelection = () => ({ isCollapsed: true });
globalThis.getComputedStyle = () => ({ getPropertyValue: () => (PHONE ? '44px' : '56px') });
const target = { closest: () => null };
const tale = { closest: sel => (sel.includes('#tale') ? {} : null) };
const theme = { closest: sel => (sel.includes('.themes') ? {} : null) };
const away = { closest: () => null };
const click = (x, at = pages[0]) => fire('click', { target: at, clientX: x });
const key = (name, at = target) => {
  let prevented = false;
  fire('keydown', { key: name, target: at, preventDefault: () => (prevented = true) });
  return prevented;
};
const swipe = dx => {
  const at = x => ({ target, changedTouches: [{ clientX: x, clientY: 0 }] });
  fire('touchstart', at(500));
  fire('touchend', at(500 + dx));
};
