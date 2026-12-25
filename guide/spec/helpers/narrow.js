const getComputedStyle = () => ({ fontSize: '16px' });

function show(room, line, before) {
  const pre = { style: { whiteSpace: '', fontSize: before }, clientWidth: room, scrollWidth: Math.max(room, line) };
  narrow(pre);
  console.log(JSON.stringify(pre.style));
}
