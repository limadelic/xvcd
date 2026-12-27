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
const book = {
  classList: list([]), querySelectorAll: () => pages, contains: el => el === book || pages.includes(el),
  closest: () => null, addEventListener: listen
};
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
const theme = { closest: sel => (sel.includes('.themes') ? {} : null) };
const away = { closest: () => null };
const view = globalThis.VIEW ?? { W: 1000, H: 800, side: 0 };
const sheet = () => {
  const { W, H } = view;
  if (PHONE) {
    const ph = H - 112;
    return { pw: W - 32, ph, x: 16, y: Math.min(H / 2 - (ph - 40) / 2, H - ph - 56) };
  }
  const ph = Math.min(H - 48, (W - Math.max(view.side, 56) - 104) / 1.44);
  return { pw: ph * 0.72, ph, y: Math.min(H / 2 - ph / 2, H - ph - 16) };
};
const mid = () => view.W / 2 + Math.max(0, view.side - 56) / 2;
const shift = () => {
  if (pages.find(p => p.id === 'cover')?.classList.contains('open')) return -0.5;
  return pages.find(p => p.id === 'back')?.classList.contains('open') ? 0.5 : 0;
};
const paper = p => {
  const s = sheet();
  const onRight = p.classList.contains('right') || p.classList.contains('cover');
  const x = PHONE ? s.x : mid() + (onRight ? shift() : shift() - 1) * s.pw;
  return { left: x, top: s.y, right: x + s.pw, bottom: s.y + s.ph };
};
pages.forEach(p => (p.getBoundingClientRect = () => paper(p)));
const click = (x, at = pages[0], y = 400) => fire('click', { target: at, clientX: x, clientY: y });
const key = (name, at = target) => {
  let prevented = false;
  fire('keydown', { key: name, target: at, preventDefault: () => (prevented = true) });
  return prevented;
};
const stands = (...names) => ({
  closest: sel => (sel.split(',').some(part => names.includes(part.trim())) ? {} : null)
});
const swipe = (dx, from = target, cancelable = true) => {
  const at = x => ({ target: from, changedTouches: [{ clientX: x, clientY: 400 }] });
  let count = 0;
  fire('touchstart', at(500));
  fire('touchend', { ...at(500 + dx), cancelable, preventDefault: () => count++ });
  return count;
};
