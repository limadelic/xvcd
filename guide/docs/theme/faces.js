(() => {
  const wrap = document.querySelector('.tale');
  const tale = document.getElementById('tale');
  const faces = [...wrap.querySelectorAll('.faces button')];
  const isOpen = () => wrap.classList.contains('open');
  const current = () => faces.find(face => face.getAttribute('aria-current') === 'true');
  const isMatrix = () => document.documentElement.dataset.theme === 'matrix';
  const open = () => {
    wrap.classList.add('open');
    tale.setAttribute('aria-expanded', 'true');
    (current() || faces[0]).focus();
  };
  const close = () => {
    wrap.classList.remove('open');
    tale.setAttribute('aria-expanded', 'false');
    (isMatrix() && document.getElementById('command') || tale).focus();
  };
  const hashTopic = () => location.hash.replace('#', '').replace(/_\d+$/, '');
  const topicsOf = text => faces.find(face => face.dataset.text === text).dataset.topics.split(' ');
  const pick = (text, file, topics, topic) => {
    const at = topics.includes(topic) ? '#' + topic : '';
    try { localStorage.setItem('book_text', text) } catch (e) {}
    location.href = file + location.search + at;
  };
  const choose = face => {
    if (face === current()) return close();
    pick(face.dataset.text, face.dataset.file, face.dataset.topics.split(' '), hashTopic());
  };
  window.bookPick = (text, file, topic = hashTopic()) => pick(text, file, topicsOf(text), topic);
  const step = d => {
    const i = faces.indexOf(document.activeElement);
    faces[Math.min(Math.max(i + d, 0), faces.length - 1)].focus();
  };
  const keys = [' ', 'Enter'];
  tale.addEventListener('click', () => isOpen() ? close() : open());
  faces.forEach(pick => pick.addEventListener('click', () => choose(pick)));
  wrap.addEventListener('keydown', e => {
    if (!isOpen()) return keys.includes(e.key) && e.stopPropagation();
    e.stopPropagation();
    const i = faces.indexOf(document.activeElement);
    if (e.key === 'ArrowDown') step(1);
    else if (e.key === 'ArrowUp') step(-1);
    else if (e.key === 'Escape') close();
    else if (keys.includes(e.key) && i >= 0) choose(faces[i]);
    else return;
    e.preventDefault();
  });
  document.addEventListener('click', e => {
    if (isOpen() && !wrap.contains(e.target)) close();
  }, true);
})();
