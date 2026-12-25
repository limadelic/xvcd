(() => {
  const aside = document.getElementById('drawer');
  const button = aside.querySelector('.menu');
  const panel = document.getElementById('drawer_panel');
  const scrim = aside.querySelector('.scrim');
  const glass = aside.querySelector('.find');
  const field = document.getElementById('search');
  const list = panel.querySelector('.list');
  const hits = panel.querySelector('.hits');
  const isOpen = () => aside.classList.contains('open');

  function mark() {
    const pages = [...document.querySelectorAll('#book > .page')];
    const at = pages.findIndex(p => p.classList.contains('open'));
    const end = pages.indexOf(document.getElementById(panel.dataset.end));
    const links = [...panel.querySelectorAll('.group a')];
    const past = at >= end ? [] : links.filter(a => pages.indexOf(document.getElementById(a.hash.slice(1))) <= at);
    links.forEach(a => a.removeAttribute('aria-current'));
    past.at(-1)?.setAttribute('aria-current', 'page');
  }

  function item(hit) {
    const a = Object.assign(document.createElement('a'), { href: '#' + hit.id });
    const top = document.createElement('span');
    top.className = 'top';
    top.append(finder.show(hit.title, 'name'), Object.assign(document.createElement('span'), { className: 'number', textContent: hit.number }));
    a.append(top, finder.show(hit.line, 'line'));
    const li = document.createElement('li');
    li.append(a);
    return li;
  }

  function look() {
    const found = finder.find(field.value);
    const blank = finder.blank(field.value);
    list.hidden = !blank;
    hits.hidden = blank;
    const out = document.createElement(found.length ? 'ul' : 'p');
    out.append(...(found.length ? found.map(item) : [finder.none(field.value)]));
    hits.replaceChildren(out);
    hits.scrollTop = 0;
  }

  function clear() {
    field.value = '';
    look();
  }

  function search() {
    if (!isOpen()) openIt();
    field.focus();
    field.select();
  }

  function step(d) {
    const stops = [field, ...hits.querySelectorAll('a')];
    stops[stops.indexOf(document.activeElement) + d]?.focus();
  }

  function openIt() {
    aside.classList.add('open');
    panel.inert = false;
    button.setAttribute('aria-expanded', 'true');
    (panel.querySelector('[aria-current]') ?? panel).focus();
  }

  function close(entry) {
    clear();
    aside.classList.remove('open');
    panel.inert = true;
    button.setAttribute('aria-expanded', 'false');
    if (entry) document.activeElement.blur();
    else button.focus();
  }

  aside.removeAttribute('hidden');
  panel.inert = true;
  mark();
  document.addEventListener('opened', mark);
  button.addEventListener('click', () => (isOpen() ? close() : openIt()));
  glass.addEventListener('click', search);
  field.addEventListener('input', look);
  field.form.addEventListener('submit', e => {
    e.preventDefault();
    hits.querySelector('a')?.click();
  });
  panel.addEventListener('keydown', e => {
    if (e.key === 'Escape' && field.value) {
      e.preventDefault();
      e.stopPropagation();
      clear();
      field.focus();
    } else if (!hits.hidden && ['ArrowDown', 'ArrowUp'].includes(e.key)) {
      e.preventDefault();
      step(e.key === 'ArrowDown' ? 1 : -1);
    }
  });
  document.addEventListener('keydown', e => {
    if (e.key !== '/' || e.metaKey || e.ctrlKey || e.altKey) return;
    if (document.documentElement.dataset.theme === 'matrix' || e.target.closest?.('input, textarea, select, [contenteditable]')) return;
    e.preventDefault();
    e.stopPropagation();
    search();
  }, true);
  scrim.addEventListener('click', () => close());
  document.addEventListener('click', e => {
    if (e.defaultPrevented && isOpen()) close(true);
  });
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape' && isOpen()) close();
  });
  aside.addEventListener('keydown', e => {
    if (e.key !== 'Escape' && (isOpen() || e.key === ' ' || e.key === 'Enter')) e.stopPropagation();
  });
})();
