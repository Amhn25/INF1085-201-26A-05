(() => {
  const search = document.querySelector('#search');
  const cards = [...document.querySelectorAll('.card')];
  const filters = [...document.querySelectorAll('.filter')];
  const count = document.querySelector('#count');
  const empty = document.querySelector('#empty');
  const toast = document.querySelector('#toast');
  let active = 'all';
  let timer;
  function update() {
    const query = search.value.trim().toLocaleLowerCase('fr');
    let shown = 0;
    cards.forEach(card => {
      const text = `${card.dataset.search} ${card.textContent}`.toLocaleLowerCase('fr');
      card.hidden = !((active === 'all' || card.dataset.category === active) && (!query || text.includes(query)));
      if (!card.hidden) shown++;
    });
    count.textContent = `${shown} commande${shown === 1 ? '' : 's'} affichée${shown === 1 ? '' : 's'}`;
    empty.hidden = shown !== 0;
  }
  search.addEventListener('input', update);
  filters.forEach(button => button.addEventListener('click', () => {
    active = button.dataset.filter;
    filters.forEach(item => {
      const selected = item === button;
      item.classList.toggle('active', selected);
      item.setAttribute('aria-pressed', String(selected));
    });
    update();
  }));
  document.addEventListener('click', async event => {
    const button = event.target.closest('[data-copy]');
    if (!button) return;
    let copied = false;
    if (navigator.clipboard && window.isSecureContext) {
      try { await navigator.clipboard.writeText(button.dataset.copy); copied = true; } catch {}
    }
    if (!copied) {
      const field = document.createElement('textarea');
      field.value = button.dataset.copy;
      field.setAttribute('readonly', '');
      field.style.position = 'fixed';
      field.style.opacity = '0';
      document.body.append(field);
      field.select();
      try { copied = document.execCommand('copy'); } catch {}
      field.remove();
    }
    toast.textContent = copied ? 'Commande copiée.' : `Copie impossible. Commande : ${button.dataset.copy}`;
    toast.classList.add('show');
    clearTimeout(timer);
    timer = setTimeout(() => toast.classList.remove('show'), 2200);
  });
  document.addEventListener('keydown', event => {
    if (event.key === '/' && document.activeElement !== search && !event.ctrlKey && !event.metaKey && !event.altKey) {
      event.preventDefault(); search.focus();
    }
  });
  update();
})();