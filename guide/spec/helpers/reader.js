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
const page = (id, ...kinds) => {
  const it = { id, classList: list(['page', ...kinds]), querySelector: () => null, closest: () => null };
  it.contains = el => el === it;
  it.animate = frames => {
    if (frames[0].transform) spins.push(`${id} ${frames.map(f => f.transform.match(/\((-?\d+)deg/)[1]).join(' ')}`);
    return { cancel() {}, finished: new Promise(() => {}) };
  };
  return it;
};
const pages = [
  page('cover', 'cover'), page('one', 'left'), page('two', 'right'), page('back', 'back')
];
const book = { classList: list([]), querySelectorAll: () => pages, contains: el => pages.includes(el), addEventListener: listen };
globalThis.document = {
  getElementById: id => (id === 'book' ? book : pages.find(p => p.id === id)),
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
const target = { closest: () => null };
const click = x => fire('click', { target: pages[0], clientX: x });
const key = name => fire('keydown', { key: name, target });
const swipe = dx => {
  const at = x => ({ target, changedTouches: [{ clientX: x, clientY: 0 }] });
  fire('touchstart', at(500));
  fire('touchend', at(500 + dx));
};
