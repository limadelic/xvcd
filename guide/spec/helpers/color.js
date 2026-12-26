const reelOf = (...texts) => {
  const pieces = texts.map(text => [0, text]);
  const tapes = { 6: [{ command: 'dude ls', pieces }] };
  byId.tapes.textContent = JSON.stringify(tapes);
};
const shown = () => {
  const spans = byId.log.lastElementChild.children.at(-1).children;
  return spans.map(it => [it.textContent, it.className, it.style]);
};
const tellShown = () => settled().then(() => {
  console.log(JSON.stringify(shown()));
});
