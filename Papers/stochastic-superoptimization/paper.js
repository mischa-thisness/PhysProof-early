(() => {
  'use strict';
  const panel = document.querySelector('.lab-interactive');
  const status = document.getElementById('not-status');
  const result = document.getElementById('not-incumbent');
  let incumbent = 2;
  function display() {
    result.textContent = `${incumbent} NOT${incumbent === 1 ? '' : 's'} · correct · cost ${incumbent}`;
  }
  panel.hidden = false;
  document.querySelectorAll('[data-not-count]').forEach(button => {
    button.addEventListener('click', () => {
      const proposed = Number(button.dataset.notCount);
      document.querySelectorAll('[data-card]').forEach(card => card.classList.toggle('selected', Number(card.dataset.card) === proposed));
      if (proposed % 2 !== 0) {
        status.textContent = `The search visits ${proposed} NOT: wrong on both inputs. The gate rejects it; the incumbent stays at ${incumbent}.`;
      } else if (proposed <= incumbent) {
        incumbent = proposed;
        status.textContent = `Accepted: ${proposed} NOTs preserve both inputs and do not increase cost.`;
      } else {
        status.textContent = `Correct, but more expensive. The gate rejects ${proposed} NOTs; the incumbent stays at ${incumbent}.`;
      }
      display();
    });
  });
  document.getElementById('not-reset').addEventListener('click', () => {
    incumbent = 2; display();
    document.querySelectorAll('[data-card]').forEach(card => card.classList.remove('selected'));
    status.textContent = 'Reset to the correct two-NOT incumbent. Offer the one-NOT candidate first.';
  });
  document.getElementById('print-paper').hidden = false;
  document.getElementById('print-paper').addEventListener('click', () => window.print());
})();
