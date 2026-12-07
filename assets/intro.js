(() => {
  const reducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)');
  if (reducedMotion.matches || window.scrollY || location.hash || document.hidden) return;
  const logo = document.querySelector('.wordmark .brand-logo');
  const backdrop = document.querySelector('.intro-backdrop');
  if (!logo || !backdrop || typeof logo.animate !== 'function') return;

  try {
    if (sessionStorage.getItem('gamefeel-intro-seen')) return;
    sessionStorage.setItem('gamefeel-intro-seen', '1');
  } catch { /* The intro still works when storage is unavailable. */ }

  const bounds = logo.getBoundingClientRect();
  const scale = Math.min(440, document.documentElement.clientWidth * .76) / bounds.width;
  const x = (document.documentElement.clientWidth - bounds.width * scale) / 2 - bounds.left;
  const y = (window.innerHeight - bounds.height * scale) / 2 - bounds.top;
  const centered = `translate(${x}px, ${y}px) scale(${scale})`;
  const events = new AbortController();
  const listener = { signal: events.signal };
  const delay = 2580;
  document.body.classList.add('intro-playing');

  const flight = logo.animate([{ transform: centered }, { transform: 'none' }], {
    delay,
    duration: 520,
    easing: 'cubic-bezier(.58,.04,.22,1)',
    fill: 'both',
  });
  const fade = backdrop.animate([{ opacity: 1 }, { opacity: 0 }], {
    delay: delay + 310,
    duration: 210,
    easing: 'ease-out',
    fill: 'both',
  });

  function finish() {
    events.abort();
    document.body.classList.remove('intro-playing');
    fade.cancel();
    flight.cancel();
  }

  window.addEventListener('pointerdown', finish, { ...listener, capture: true });
  window.addEventListener('keydown', finish, { ...listener, capture: true });
  window.addEventListener('scroll', finish, listener);
  window.addEventListener('resize', finish, listener);
  window.addEventListener('pagehide', finish, listener);
  reducedMotion.addEventListener('change', finish, listener);
  flight.finished.then(finish, finish);
})();
