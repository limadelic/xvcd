const { rows, terms: words } = JSON.parse(process.env.PLACE);
const listed = ([id, kinds]) => {
  const li = row(id);
  kinds.forEach(kind => li.classList.add(kind));
  return li;
};
lists['#book .contents li'] = rows.map(listed);
lists['#book > .page[id] > .text'] = [...rows.map(([id]) => id), 'glossary', 'index'].map(id => text(id, id));
lists['#book dt[id]'] = words.map(id => Object.assign(new Element('dt'), { id, nextElementSibling: new Element('dd') }));
globalThis.rain = () => {};
const opened = () => byId.log.lastElementChild.children[0].textContent.split('$ ')[1];
