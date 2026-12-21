// The Menu button opens and closes the folded navigation (under 900 wide).
(function () {
  const docs = document.querySelector('.docs');
  const btn = document.querySelector('.menubtn');
  if (!docs || !btn) return;
  const set = (open) => {
    docs.classList.toggle('navopen', open);
    btn.setAttribute('aria-expanded', String(open));
    btn.textContent = open ? 'Close' : 'Menu';
  };
  btn.addEventListener('click', () => set(!docs.classList.contains('navopen')));
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') set(false); });
})();
