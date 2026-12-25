const getComputedStyle = () => ({ fontSize: '16px' });

function show(room, line) {
  const pre = { style: { whiteSpace: '', fontSize: '' }, clientWidth: room, scrollWidth: Math.max(room, line) };
  narrow(pre);
  console.log(JSON.stringify(pre.style));
}
