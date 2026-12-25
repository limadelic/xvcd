const vm = require('node:vm');

const attributes = tag =>
  Object.fromEntries([...tag.matchAll(/ data-(\w+)="([^"]*)"/g)].map(([, key, value]) => [key, value]));
const scripts = html => [...html.matchAll(/<script>([^]*?)<\/script>/g)].map(([, code]) => code);

function control(dataset) {
  const runs = {};
  return {
    dataset,
    focus() {},
    addEventListener: (type, run) => (runs[type] = run),
    click: () => runs.click({ detail: 1 })
  };
}

function reader(pages, saved = {}, blocked = false) {
  const it = { saved, visits: 0 };
  const deny = () => {
    if (blocked) throw new Error('blocked');
  };
  const localStorage = {
    getItem: key => (deny(), saved[key] ?? null),
    setItem: (key, value) => (deny(), (saved[key] = value))
  };
  it.open = url => {
    const [, file, search, hash] = url.match(/^([^?#]*)(\?[^#]*)?(#.*)?$/);
    const html = pages[file];
    if (++it.visits > 9) throw new Error('loop');
    let next = null;
    const root = { dataset: attributes(html.match(/<html[^>]*>/)[0]) };
    const tale = control(attributes(html.match(/<button id="tale"[^>]*>/)[0]));
    const themes = [...html.matchAll(/<button[^>]* data-pick="[^>]*>/g)].map(([tag]) => control(attributes(tag)));
    const location = {
      search: search ?? '', hash: hash ?? '', pathname: file,
      replace: to => (next = to),
      set href(to) { next = to; }
    };
    const world = {
      localStorage, location, Event,
      history: { replaceState: () => (location.search = '') },
      document: {
        documentElement: root, dispatchEvent() {},
        getElementById: () => tale, querySelectorAll: () => themes
      }
    };
    vm.createContext(world);
    it.look = () => ({ page: file + location.search + location.hash, theme: root.dataset.theme ?? 'classic' });
    const [head, body] = html.split('</head>');
    scripts(head).forEach(code => next ?? vm.runInContext(code, world));
    it.first = root.dataset.theme ?? 'classic';
    if (next === null) scripts(body).forEach(code => vm.runInContext(code, world));
    const follow = () => next && it.open(next);
    it.tale = () => (tale.click(), follow());
    it.theme = () => themes.find(b => b.dataset.pick !== (root.dataset.theme ?? 'classic')).click();
    follow();
  };
  return it;
}
