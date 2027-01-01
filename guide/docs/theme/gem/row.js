const ROW_GAP = 8;

function rowShift(term, box, screen) {
  const view = screen.getBoundingClientRect();
  if (!view.height) return 0;
  const { active } = term.buffer;
  const row = active.baseY + active.cursorY - active.viewportY;
  if (row < 0 || row >= term.rows) return 0;
  const grid = box.querySelector('.xterm-screen').getBoundingClientRect();
  const high = grid.height / term.rows;
  const top = grid.top + row * high;
  if (top < view.top) return top - view.top;
  const low = top + high - (view.bottom - ROW_GAP);
  return low > 0 ? low : 0;
}

function fits(box, view) {
  return box.getBoundingClientRect().height <= view.getBoundingClientRect().height;
}

function wholeShift(box, spot, view) {
  const frame = view.getBoundingClientRect();
  if (!frame.height) return 0;
  const shell = box.getBoundingClientRect();
  const line = spot.getBoundingClientRect();
  const head = shell.bottom - line.top <= frame.height ? line.top : shell.top;
  if (head < frame.top) return head - frame.top;
  return Math.max(0, shell.bottom - frame.bottom);
}

function rowFollow(term, box) {
  const screen = document.getElementById('screen');
  let away = false;
  let moved = false;
  const along = () => {
    const shift = rowShift(term, box, screen);
    return shift && fits(box, screen) ? wholeShift(box, box, screen) : shift;
  };
  const pull = () => {
    if (!away && box.contains(document.activeElement)) screen.scrollTop += along();
  };
  const key = () => {
    away = false;
    moved = false;
    screen.scrollTop += along();
  };
  const show = spot => {
    away = false;
    moved = false;
    const view = box.closest('.text') ?? screen;
    view.scrollTop += fits(box, view) ? wholeShift(box, spot, view) : rowShift(term, box, view);
  };
  const wheel = () => {
    moved = true;
  };
  const scroll = () => {
    if (moved) away = rowShift(term, box, screen) !== 0;
  };
  screen.addEventListener('wheel', wheel, { passive: true });
  screen.addEventListener('touchmove', wheel, { passive: true });
  screen.addEventListener('scroll', scroll);
  const close = () => {
    screen.removeEventListener('wheel', wheel);
    screen.removeEventListener('touchmove', wheel);
    screen.removeEventListener('scroll', scroll);
  };
  return { pull, key, show, close };
}
