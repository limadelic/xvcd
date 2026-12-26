const { script, dataset, hashes } = JSON.parse(process.env.PLACE);
const click = hash => {
  let to = '';
  let go = null;
  const tale = { dataset, addEventListener: (type, run) => type === 'click' && (go = run) };
  const location = { hash, search: '', set href(url) { to = url; } };
  const document = { documentElement: { dataset: {} }, getElementById: () => tale };
  new Function('document', 'location', 'localStorage', script)(document, location, { setItem() {} });
  go();
  return to;
};
console.log(JSON.stringify(hashes.map(click)));
