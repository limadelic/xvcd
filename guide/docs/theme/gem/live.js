const LIVE_END = /\x1b\]777;(?:exit=(\d+)|(taken))\x07$/;
const LIVE_HOLD = /^\x1b\]777;(?:exit=\d*|taken)\x07?$/;
const LIVE_MARKS = ['\x1b]777;exit=', '\x1b]777;taken'];

const isLive = text => /^(dude|claude)(\s|$)/.test(text.trim());

const isStop = e => e.key === 'c' && e.ctrlKey && !e.metaKey && !e.shiftKey && !e.altKey;

function liveCut(raw) {
  const at = raw.lastIndexOf('\x1b');
  const tail = raw.slice(at);
  const held = at >= 0 && (LIVE_MARKS.some(mark => mark.startsWith(tail)) || LIVE_HOLD.test(tail));
  return held ? { text: raw.slice(0, at), rest: tail } : { text: raw, rest: '' };
}

function liveEnd(raw) {
  const end = raw.match(LIVE_END);
  if (!end) return { text: raw, exit: null, taken: false };
  const exit = end[1] === undefined ? null : Number(end[1]);
  return { text: raw.slice(0, end.index), exit, taken: end[2] !== undefined };
}

const putFill = (put, collapsed) => (collapsed && put ? put.trim() : '');

const shellSpot = put => put.closest('pre, p, li, dd, table, blockquote') ?? put;

const shellPast = (term, box, cut) => {
  const { normal } = term.buffer;
  const rows = Array.from({ length: normal.length }, (_, n) => normal.getLine(n));
  let keep = rows.length;
  while (keep && !rows[keep - 1].translateToString(true)) keep--;
  if (cut && keep) {
    keep--;
    while (keep && rows[keep].isWrapped) keep--;
  }
  const lines = [];
  rows.slice(0, keep).forEach(row => {
    const text = row.translateToString(true);
    if (row.isWrapped && lines.length) lines[lines.length - 1] += text;
    else lines.push(text);
  });
  const words = lines.join('\n');
  if (!words.trim()) return;
  box.before(Object.assign(document.createElement('pre'), { className: 'tape', textContent: words }));
};

const shellNote = (box, words) => {
  const line = Object.assign(document.createElement('p'), { className: 'say', textContent: words });
  box.replaceWith(line);
  return line;
};

const PLAIN = 'Only plain ASCII, up to 500 characters.';
const BUSY_LINE = {
  claude: 'Claude has the shell now. Leave Claude first, then click again.',
  program: 'A program has the shell now. Leave it first, then click again.'
};
const plain = line => /^[\x20-\x7e]*$/.test(line) && line.length <= 500;
const LOST = 'I lost the line to your machine. Start me again with xvcd.';
const TAKEN = 'Another tab has the shell now. Click a line to bring it here.';
const SILENT = 10000;

const BOX = 'dude_box';
const keepBox = line => {
  try {
    sessionStorage.setItem(BOX, JSON.stringify({ topic: location.hash, line }));
  } catch (e) {}
};
const dropBox = () => {
  try {
    sessionStorage.removeItem(BOX);
  } catch (e) {}
};
const takeBox = () => {
  try {
    const note = JSON.parse(sessionStorage.getItem(BOX));
    sessionStorage.removeItem(BOX);
    return note;
  } catch (e) {
    return null;
  }
};
const reloaded = () => performance.getEntriesByType('navigation')[0]?.type === 'reload';

function liveShell(send, log, lost, back) {
  let now = null;
  let note = null;
  let queue = Promise.resolve();
  let last = null;
  const post = termPost(send);
  const hush = () => {
    note?.remove();
    note = null;
  };
  const fontOf = () => {
    const { fontFamily, fontSize } = getComputedStyle(log);
    return { fontFamily, fontSize: parseFloat(fontSize) };
  };
  const shut = cur => {
    if (now === cur) now = null;
    clearTimeout(cur.clock);
    if (note === cur.lag) hush();
    if (cur.wire) cur.wire.close();
    else cur.term?.dispose();
  };
  const heard = cur => {
    clearTimeout(cur.clock);
    cur.silent = false;
    cur.lagged = new Promise(() => {});
    if (note === cur.lag) hush();
  };
  const leave = cur => {
    if (cur.box.contains(document.activeElement)) back();
  };
  const halt = (cur, words) => {
    leave(cur);
    shut(cur);
    return shellNote(cur.box, words);
  };
  const fail = cur => halt(cur, lost);
  const take = cur => {
    hush();
    dropBox();
    note = halt(cur, TAKEN);
  };
  const ended = (cur, end) => {
    if (end.taken) return take(cur);
    if (end.exit === null) return fail(cur);
    return finish(cur);
  };
  const finish = cur => {
    leave(cur);
    shellPast(cur.term, cur.box, false);
    shut(cur);
    dropBox();
    cur.box.remove();
  };
  const gone = cur => {
    shut(cur);
    dropBox();
    cur.box.remove();
  };
  const move = (cur, spot) => {
    shellPast(cur.term, cur.box, true);
    spot.after(cur.box);
    cur.term.clear();
    cur.wire.fit();
  };
  const settle = () => {
    let quiet = null;
    let end = null;
    const done = new Promise(finished => {
      end = finished;
      setTimeout(finished, 3000);
    });
    const write = () => {
      quiet ??= termQuiet(end);
      quiet.later();
    };
    return { done, write };
  };
  const putLine = async line => {
    try {
      const res = await send('/put', new URLSearchParams({ line }));
      return { status: res.status, text: res.status === 409 ? (await res.text()).trim() : '' };
    } catch (e) {
      return { status: 0, text: '' };
    }
  };
  const noteAt = (spot, words) => {
    hush();
    note = Object.assign(document.createElement('p'), { className: 'say', textContent: words });
    spot.after(note);
    return note;
  };
  const busyWords = got => (Object.hasOwn(BUSY_LINE, got.text) ? BUSY_LINE[got.text] : got.text);
  const reveal = (cur, job) => {
    keepBox(job.line);
    cur.term.focus();
    cur.wire.show(job.spot);
  };
  const land = async (cur, job, got) => {
    if (got.status === 204) {
      if (cur.box.previousElementSibling !== job.spot) move(cur, job.spot);
      reveal(cur, job);
      if (job.press && (await post('/keys', { keys: '\r' })) !== 204) fail(cur);
    } else if (got.status === 409) {
      heard(cur);
      noteAt(job.spot, busyWords(got));
      note.after(cur.box);
      reveal(cur, job);
    } else if (got.status === 400) noteAt(job.spot, PLAIN);
    else fail(cur);
  };
  const deliver = async (job, cur, again) => {
    const got = await putLine(job.line);
    if (now && now !== cur) return;
    if (got.status !== 410 && now !== cur) return;
    if (got.status !== 410) return land(cur, job, got);
    if (again) return fail(cur);
    shut(cur);
    dropBox();
    cur.box.remove();
    return open(job, true);
  };
  const cancel = cur => cur.reader?.cancel().catch(() => {});
  const quit = cur => {
    cancel(cur);
    gone(cur);
  };
  const run = async (cur, job, again, fresh) => {
    try {
      const xterm = await termLoad();
      if (now !== cur) return;
      const view = termOpen(xterm, { font: fontOf(), box: cur.box });
      cur.term = view.term;
      view.size.fit();
      const res = await send('/run', new URLSearchParams({ rows: 24, cols: view.term.cols, ...(job.back && { living: 1 }), ...(fresh && { fresh: 1 }) }));
      if (now !== cur) return res.body?.cancel().catch(() => {});
      if (res.status === 204) return gone(cur);
      if (res.status !== 200) return fail(cur);
      keepBox(job.line);
      cur.reader = res.body.getReader();
      cur.wire = termWire(post, view, () => cancel(cur));
      if (!job.back) {
        view.term.focus();
        cur.wire.show(job.spot);
      }
      const ready = settle();
      let closed = false;
      termPour(cur.reader, bytes => {
        if (now !== cur) return;
        heard(cur);
        view.term.write(bytes);
        ready.write();
      }).then(end => now === cur && ended(cur, end), () => now === cur && fail(cur)).finally(() => (closed = true));
      await ready.done;
      if (job === last && !closed) await deliver(job, cur, again);
    } catch (e) {
      if (now === cur) fail(cur);
    }
  };
  const open = (job, again = false, fresh = false) => {
    const box = Object.assign(document.createElement('div'), { className: 'live_shell' });
    job.spot.after(box);
    const cur = { box, term: null, wire: null, reader: null, lag: null, silent: false, clock: null, lagged: null };
    now = cur;
    cur.lagged = new Promise(free => {
      cur.clock = setTimeout(() => {
        cur.silent = true;
        cur.lag = noteAt((last || job).spot, lost);
        free();
      }, SILENT);
    });
    return Promise.race([cur.lagged, run(cur, job, again, fresh)]);
  };
  const go = async job => {
    if (job !== last) return;
    const cur = now;
    if (!cur) return open(job);
    if (cur.silent) {
      quit(cur);
      return open(job, false, true);
    }
    return Promise.race([cur.lagged, deliver(job, cur, false)]);
  };
  const at = (spot, line, press = false) => {
    hush();
    const job = { spot, line, press };
    if (!plain(line)) return noteAt(spot, PLAIN);
    last = job;
    queue = queue.then(() => go(job)).catch(() => noteAt(spot, lost));
    return queue;
  };
  const reopen = (spot, line) => {
    queue = queue.then(() => open({ spot, line, press: false, back: true })).catch(() => noteAt(spot, lost));
  };
  return { at, reopen };
}

function liveGuest(page) {
  const live = document.querySelector('meta[name="dude-live"]') !== null;
  const said = document.querySelector('meta[name="dude-line"]')?.content ?? '';
  const { log, input, form, screen } = page;
  const post = (path, body) => fetch(path, { method: 'POST', body, credentials: 'same-origin', headers: { 'X-Guide-Key': guideKey } });
  const tty = liveShell(post, log, LOST, () => input.focus({ preventScroll: true }));
  const inTty = e => e.target.closest('.live_shell') !== null;
  const picked = () => !getSelection().isCollapsed || input.selectionStart !== input.selectionEnd;
  const echoed = command => {
    const entry = page.node('div', { className: 'entry' }, page.node('p', { className: 'echo' }, page.node('span', {}, page.ps()), ' ' + command));
    log.append(entry);
    return entry;
  };
  const typed = command => {
    input.value = command;
    page.look();
    input.focus({ preventScroll: true });
    form.scrollIntoView({ block: 'nearest' });
    input.setSelectionRange(command.length, command.length);
  };
  const drop = () => {
    const entry = echoed(input.value + '^C');
    page.rewind();
    page.clear();
    page.follow(entry);
  };
  const stop = e => {
    if (!live || inTty(e) || !page.on() || !isStop(e) || picked()) return;
    e.preventDefault();
    drop();
  };
  const putKey = put => {
    if (live) return tty.at(shellSpot(put), putFill(put.dataset.put, true));
    typed(putFill(put.dataset.put, true));
  };
  let lineSaid = false;
  const tell = () => {
    if (lineSaid || !said) return;
    lineSaid = true;
    log.append(page.line(said));
  };
  let shown = null;
  let place = 0;
  screen.addEventListener('scroll', () => {
    if (page.on()) place = screen.scrollTop;
  });
  return {
    live: text => live && isLive(text),
    send: text => tty.at(echoed(text), text, true),
    busy: inTty,
    click: e => {
      if (inTty(e)) return true;
      const put = e.target.closest('[data-put]');
      const fill = put && putFill(put.dataset.put, getSelection().isCollapsed);
      if (!fill) return false;
      if (live) tty.at(shellSpot(put), fill);
      else typed(fill);
      return true;
    },
    key: e => {
      const put = e.target.closest('#shell [data-put]');
      if (put && ['Enter', ' '].includes(e.key)) {
        e.preventDefault();
        return putKey(put);
      }
      stop(e);
    },
    ran: command => {
      shown = location.hash;
      if (command === 'home') tell();
    },
    wiped: dropBox,
    comeBack: () => {
      if (!live || !reloaded()) return;
      const note = takeBox();
      if (note?.topic !== location.hash) return;
      const put = [...log.querySelectorAll('[data-put]')].find(el => putFill(el.dataset.put, true) === note.line);
      tty.reopen(put ? shellSpot(put) : log.lastElementChild, note.line);
    },
    begin: first => {
      if (first !== 'home') tell();
    },
    resume: () => {
      if (!log.querySelector('.live_shell')) return false;
      const first = page.runFor(location.hash.slice(1));
      if (location.hash !== shown && first !== 'home') page.run(first, false);
      else screen.scrollTop = place;
      return true;
    }
  };
}
