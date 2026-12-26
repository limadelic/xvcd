(() => {
  const list = document.querySelector('#drawer_panel .list:not(.hits)');
  const node = (tag, value, cls) => {
    const out = document.createElement(tag);
    if (value != null) out.textContent = value;
    if (cls) out.className = cls;
    return out;
  };
  const text = (row, selector) => row.querySelector(selector)?.textContent;
  const target = row => row.querySelector('a')?.getAttribute('href') ?? '';
  const linked = (href, nodes) => {
    if (!href.startsWith('#')) return nodes;
    const a = node('a');
    a.setAttribute('href', href);
    a.append(...nodes);
    return [a];
  };
  let group = null;
  let ul = null;
  for (const row of document.querySelectorAll('#book .contents li')) {
    if (row.classList.contains('part')) {
      group = node('section', null, 'group');
      const h2 = node('h2');
      const name = text(row, 'span.name') ?? '';
      const href = target(row);
      if (href.startsWith('#')) h2.append(linked(href, [name])[0]);
      else h2.textContent = name;
      group.append(h2);
      ul = null;
      list.append(group);
    } else if (group && row.classList.contains('pattern')) {
      ul ??= group.appendChild(node('ul'));
      const item = node('li', null, row.className);
      if (row.dataset.id) item.dataset.id = row.dataset.id;
      const chapter = text(row, 'span.chapter');
      if (chapter != null) item.append(node('span', chapter, 'chapter'));
      const nodes = [node('span', text(row, 'span.name') ?? '', 'name')];
      const number = text(row, 'span.number');
      if (number != null) nodes.push(node('span', number, 'number'));
      item.append(...linked(target(row), nodes));
      ul.append(item);
    }
  }
})();
