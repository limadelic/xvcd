function fingerRoom(term, down) {
  const { viewportY, baseY } = term.buffer.active;
  return down ? viewportY > 0 : viewportY < baseY;
}

function fingerFollow(term, box) {
  let mine = null;
  let last = null;
  let part = 0;
  const grid = () => box.querySelector('.xterm-screen');
  const high = () => grid().getBoundingClientRect().height / term.rows;
  const at = e => ({ x: e.touches[0].clientX, y: e.touches[0].clientY });
  const decide = (e, now) => {
    if (e.touches.length !== 1 || !e.cancelable) return false;
    const dy = now.y - last.y;
    const dx = now.x - last.x;
    return Math.abs(dy) > Math.abs(dx) && fingerRoom(term, dy > 0);
  };
  const begin = e => {
    if (e.touches.length === 1) last = at(e);
  };
  const end = e => {
    if (e.touches.length > 0) {
      last = at(e);
      return;
    }
    mine = null;
    part = 0;
  };
  const move = e => {
    const now = at(e);
    mine ??= decide(e, now);
    if (!mine) return;
    if (e.cancelable) e.preventDefault();
    const size = high();
    part += now.y - last.y;
    last = now;
    const lines = Math.trunc(part / size);
    part -= lines * size;
    if (lines) term.scrollLines(-lines);
  };
  box.addEventListener('touchstart', begin);
  box.addEventListener('touchmove', move, { passive: false });
  box.addEventListener('touchend', end);
  box.addEventListener('touchcancel', end);
  const close = () => {
    box.removeEventListener('touchstart', begin);
    box.removeEventListener('touchmove', move);
    box.removeEventListener('touchend', end);
    box.removeEventListener('touchcancel', end);
  };
  return { close };
}
