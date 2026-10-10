document.addEventListener('DOMContentLoaded', function () {
  'use strict';
  const explanations = Array.from(document.querySelectorAll('details.pp-plg'));
  document.querySelectorAll('.pp-plg-buttons').forEach(function (group) { group.hidden = false; });
  document.querySelectorAll('[data-plg-open]').forEach(function (button) {
    button.addEventListener('click', function () {
      const open = button.dataset.plgOpen === 'true';
      explanations.forEach(function (item) { item.open = open; });
    });
  });
  let beforePrint;
  window.addEventListener('beforeprint', function () {
    beforePrint = explanations.map(function (item) { return item.open; });
    explanations.forEach(function (item) { item.open = true; });
  });
  window.addEventListener('afterprint', function () {
    if (beforePrint) explanations.forEach(function (item, index) { item.open = beforePrint[index]; });
    beforePrint = undefined;
  });
});
