const getComputedStyle = () => ({ fontSize: '16px' });

function show(room, line, before, names) {
  const classList = { contains: name => names.split(' ').includes(name) };
  const pre = { classList, style: { whiteSpace: '', fontSize: before }, clientWidth: room, scrollWidth: Math.max(room, line) };
  narrow(pre);
  console.log(JSON.stringify(pre.style));
}
