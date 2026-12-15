const book = document.getElementById('invitation');
  const openButton = document.getElementById('openButton');
  const closeButton = document.getElementById('closeButton');
  openButton.addEventListener('click', () => {
    book.setAttribute('aria-expanded', 'true');
    openButton.setAttribute('aria-expanded', 'true');
    closeButton.setAttribute('aria-expanded', 'true');
    closeButton.focus({ preventScroll: true });
  });
  closeButton.addEventListener('click', () => {
    book.classList.add('is-closing');
    closeButton.disabled = true;
    const delay = window.matchMedia('(prefers-reduced-motion: reduce)').matches ? 0 : 800;
    window.setTimeout(() => {
      book.classList.remove('is-closing');
      book.setAttribute('aria-expanded', 'false');
      openButton.setAttribute('aria-expanded', 'false');
      closeButton.setAttribute('aria-expanded', 'false');
      closeButton.disabled = false;
      openButton.focus({ preventScroll: true });
    }, delay);
  });
