const hereOpen = () => fetch('/here', { credentials: 'same-origin' })
  .then(res => (res.status === 200 ? hereWait(res) : null), () => null);

const hereWait = res => res.text().catch(() => {})
  .then(() => setTimeout(hereOpen, 1000));

hereOpen();
