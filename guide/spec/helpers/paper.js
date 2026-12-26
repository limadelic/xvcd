if (THEME === 'matrix') document.documentElement.dataset.theme = 'matrix';

const inside = (box, x, y) => x >= box.left && x <= box.right && y >= box.top && y <= box.bottom;
const chrome = [
  { el: away, box: { left: 20, top: 20, right: 64, bottom: 64 } },
  { el: theme, box: { left: view.W - 64, top: 20, right: view.W - 20, bottom: 64 } }
];
const topAt = (x, y) => {
  const shown = pages.find(p => p.classList.contains('open') && inside(p.getBoundingClientRect(), x, y));
  return shown ?? chrome.find(c => inside(c.box, x, y))?.el ?? book;
};
const shownIds = () => pages.filter(p => p.classList.contains('open')).map(p => p.id).join(' ');

const run = (states, step) => states.map(state => {
  const wrong = [];
  for (let y = 0; y <= view.H; y += step) {
    for (let x = 0; x <= view.W; x += step) {
      view.side = state.side ?? 0;
      location.hash = state.hash;
      spins = [];
      fire('popstate', {});
      state.pre();
      const before = shownIds();
      const hit = topAt(x, y);
      fire('click', { target: hit, clientX: x, clientY: y });
      const turned = shownIds() !== before;
      const expected = pages.includes(hit);
      if (turned !== expected) wrong.push([x, y, expected, turned]);
    }
  }
  return { name: state.name, count: wrong.length, wrong: wrong.slice(0, 10) };
});
