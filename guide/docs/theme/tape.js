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

const TAPE_PAGE = [3, 6, 4];
const TAPE_TEXT = [169, 216, 181];
const TAPE_NAMED = [
  0x000000, 0xf2544b, 0x3fc45f, 0xd9a520,
  0x5f9bff, 0xd670d6, 0x2cc3c3, 0xd0d0d0,
  0x8a8a8a, 0xff8078, 0x7dffa0, 0xffe066,
  0x8fbcff, 0xf0a0f0, 0x7fe9e9, 0xffffff
];

const tapeHex = hex => [hex >> 16, (hex >> 8) & 255, hex & 255];

function tapeCube(n) {
  const steps = [Math.floor(n / 36), Math.floor(n / 6) % 6, n % 6];
  return steps.map(step => (step ? step * 40 + 55 : 0));
}

function tapeIndexed(n) {
  if (!(n <= 255)) return null;
  if (n < 16) return tapeHex(TAPE_NAMED[n]);
  return n < 232 ? tapeCube(n - 16) : Array(3).fill(n * 10 - 2312);
}

function tapeTrue(rgb) {
  return rgb.length === 3 && rgb.every(part => part <= 255) ? rgb : null;
}

function tapeLong(codes) {
  const [kind, ...rest] = codes.splice(0, codes[0] === 5 ? 2 : 4);
  if (kind === 5) return tapeIndexed(rest[0]);
  return kind === 2 ? tapeTrue(rest) : null;
}

function tapeShort(code) {
  const base = [30, 40, 90, 100].find(at => code >= at && code < at + 8);
  if (!base) return {};
  const color = tapeHex(TAPE_NAMED[code - base + (base < 90 ? 0 : 8)]);
  return base % 60 === 30 ? { fg: color } : { bg: color };
}

const TAPE_CODES = {
  9: () => ({ gone: true }),
  29: () => ({ gone: false }),
  38: codes => ({ fg: tapeLong(codes) }),
  39: () => ({ fg: null }),
  48: codes => ({ bg: tapeLong(codes) }),
  49: () => ({ bg: null })
};

function tapeCode(mode, codes) {
  const code = codes.shift();
  if (code === 0) return {};
  return { ...mode, ...(TAPE_CODES[code]?.(codes) ?? tapeShort(code)) };
}

function tapeSgr(mode, params) {
  const codes = params.split(';').map(Number);
  let next = mode;
  while (codes.length) next = tapeCode(next, codes);
  return next;
}

function tapeLinear(part) {
  const v = part / 255;
  return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
}

function tapeLight(rgb) {
  const [r, g, b] = rgb.map(tapeLinear);
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

function tapeContrast(one, two) {
  const [low, high] = [one, two].map(tapeLight).sort((a, b) => a - b);
  return (high + 0.05) / (low + 0.05);
}

function tapeRead(text, back) {
  if (tapeContrast(text, back) >= 4.5) return text;
  const [black, white] = [[0, 0, 0], [255, 255, 255]];
  const dark = tapeContrast(black, back) > tapeContrast(white, back);
  return dark ? black : white;
}

const tapeRgb = rgb => `rgb(${rgb.join(', ')})`;

function tapeStyle({ fg, bg }) {
  if (!fg && !bg) return {};
  const color = tapeRgb(tapeRead(fg ?? TAPE_TEXT, bg ?? TAPE_PAGE));
  return bg ? { color, backgroundColor: tapeRgb(bg) } : { color };
}
