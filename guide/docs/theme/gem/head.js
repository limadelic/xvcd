let guideKey = '';
try { guideKey = sessionStorage.getItem('xvcd_key') ?? ''; } catch (e) {}
const hashKey = location.hash.match(/^#key=(.*)$/);
if (hashKey) {
  guideKey = hashKey[1];
  try { sessionStorage.setItem('xvcd_key', guideKey); } catch (e) {}
  history.replaceState(null, '', location.pathname + location.search);
}
let theme = location.search.slice(1)
try { if (!['matrix', 'classic'].includes(theme)) theme = localStorage.getItem('book_theme') } catch (e) {}
if (theme === 'matrix') document.documentElement.dataset.theme = 'matrix'
if (theme === 'classic') delete document.documentElement.dataset.theme
