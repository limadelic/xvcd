const finder = (() => {
  const fold = text => text.toLowerCase().replace(/’/g, "'");
  const tidy = text => fold(text).split(/\s+/).filter(Boolean).join(' ');

  function split(text, word) {
    const at = fold(text).indexOf(word);
    if (at < 0) return { before: text, hit: '', after: '' };
    const from = at > 24 ? text.lastIndexOf(' ', at - 12) + 1 : 0;
    return { before: (from ? '… ' : '') + text.slice(from, at), hit: text.slice(at, at + word.length), after: text.slice(at + word.length) };
  }

  function hits(pages, query) {
    const word = tidy(query);
    if (!word) return [];
    const has = text => fold(text).includes(word);
    const result = (page, line = '') => ({ ...page, title: split(page.name, word), line: split(line, word) });
    const named = pages.filter(p => p.id === p.chapter && has(p.name));
    const told = pages.filter(p => !named.includes(p) && p.lines.some(has));
    return [...named.map(p => result(p, p.lines.find(has) ?? p.lines[0])), ...told.map(p => result(p, p.lines.find(has)))];
  }

  function show(part, className) {
    const el = document.createElement('span');
    el.className = className;
    el.append(part.before);
    if (part.hit) el.append(Object.assign(document.createElement('mark'), { textContent: part.hit }));
    el.append(part.after);
    return el;
  }

  const none = query => `No page has “${query.trim()}”.`;

  function find(query) {
    const list = hits(JSON.parse(document.getElementById('search_index').textContent), query);
    const count = list.length === 1 ? '1 result' : `${list.length} results`;
    document.getElementById('found').textContent = tidy(query) ? (list.length ? count : none(query)) : '';
    return list;
  }

  return { hits, find, show, none, blank: query => !tidy(query) };
})();
