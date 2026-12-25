const tapeWords = text => text.trim().split(/\s+/).join(' ');

function tapeRun(tapes) {
  return Object.keys(tapes).sort((a, b) => a - b).flatMap(mark => tapes[mark].map(take => ({ ...take, mark })));
}

function tapeStart(run) {
  return Math.max(0, run.findIndex(take => take.mark === '6'));
}

function tapeStep(run, place, typed) {
  const want = tapeWords(typed);
  const ls = want === 'dude ls';
  const hits = run.flatMap((take, i) => (tapeWords(take.command) === want ? [i] : []));
  const i = hits.find(n => (ls ? n >= place : n > place)) ?? hits.findLast(n => n <= place);
  if (i === undefined) return null;
  return { take: run[i], place: ls ? place : i };
}
