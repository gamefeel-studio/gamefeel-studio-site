(() => {
  const root = document.documentElement;
  const system = window.matchMedia('(prefers-color-scheme: dark)');
  let choice;
  try {
    const saved = localStorage.getItem('gamefeel-theme');
    if (saved === 'light' || saved === 'dark') choice = saved;
  } catch { /* The system preference still works when storage is unavailable. */ }

  function apply(theme) {
    root.dataset.theme = theme;
    const meta = document.querySelector('meta[name="theme-color"]');
    if (meta) meta.content = theme === 'dark' ? '#14181e' : '#f6f5f1';
    const button = document.querySelector('.theme-toggle');
    if (button) {
      button.hidden = false;
      button.setAttribute('aria-pressed', String(theme === 'dark'));
      button.setAttribute('aria-label', theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode');
      button.title = button.getAttribute('aria-label');
    }
  }

  // This script runs in the head, before the stylesheet, to avoid a bright first frame.
  apply(choice ?? (system.matches ? 'dark' : 'light'));
  system.addEventListener('change', () => {
    if (!choice) apply(system.matches ? 'dark' : 'light');
  });
  document.addEventListener('DOMContentLoaded', () => {
    apply(root.dataset.theme);
    document.querySelector('.theme-toggle')?.addEventListener('click', () => {
      choice = root.dataset.theme === 'dark' ? 'light' : 'dark';
      try { localStorage.setItem('gamefeel-theme', choice); } catch { /* Keep this tab usable. */ }
      apply(choice);
    });
  });
})();
