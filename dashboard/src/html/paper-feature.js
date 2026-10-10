// Temporary editorial feature. The permanent paper catalogue is independent.
export const PAPER_FEATURE = Object.freeze({
  enabled: false,
  id: 'heritable-whole-2026-10',
  href: '/heritable-whole',
  title: 'The Heritable Whole',
  subtitle: 'A causal framework for computational life',
  startsAt: '2026-10-09T06:00:00Z',
  expiresAt: '2026-10-24T06:00:00Z',
});

export function paperFeatureIsActive(feature, now, dismissed) {
  const start = Date.parse(feature.startsAt);
  const end = Date.parse(feature.expiresAt);
  return feature.enabled === true && !dismissed && Number.isFinite(now) && Number.isFinite(start)
    && Number.isFinite(end) && start <= now && now < end;
}

export const PAPER_FEATURE_JS = 'var PP_PAPER_FEATURE=' + JSON.stringify(PAPER_FEATURE) + ';\n'
  + 'var ppPaperFeatureIsActive=' + paperFeatureIsActive.toString() + ';\n' + String.raw`
var PPPaperFeature = (function() {
  var timer = null, memoryDismissed = false;
  var key = 'physproof.paper-feature.dismissed.' + PP_PAPER_FEATURE.id;
  function dismissed() {
    try { return memoryDismissed || localStorage.getItem(key) === '1'; }
    catch (_) { return memoryDismissed; }
  }
  function refresh() {
    if (timer !== null) { clearTimeout(timer); timer = null; }
    var existing = document.getElementById('pp-paper-feature');
    var now = Date.now();
    if (!ppPaperFeatureIsActive(PP_PAPER_FEATURE, now, dismissed())) {
      if (existing) existing.remove();
      // Also handle a page opened before the promotion starts.
      var untilStart = Date.parse(PP_PAPER_FEATURE.startsAt) - now;
      if (PP_PAPER_FEATURE.enabled && !dismissed() && untilStart > 0) timer = setTimeout(refresh, Math.min(untilStart, 2147483647));
      return;
    }
    var slot = document.querySelector('#header .pp-header');
    if (!slot) return;
    if (!existing) {
      var feature = document.createElement('aside');
      feature.id = 'pp-paper-feature';
      feature.className = 'pp-paper-feature';
      feature.setAttribute('aria-label', 'Featured paper');
      var link = document.createElement('a');
      link.href = PP_PAPER_FEATURE.href;
      link.title = PP_PAPER_FEATURE.subtitle + ' — research synthesis with model derivations and proposed experiments';
      var eyebrow = document.createElement('span');
      eyebrow.className = 'pp-paper-feature-label';
      eyebrow.textContent = 'New paper';
      var title = document.createElement('strong');
      title.textContent = PP_PAPER_FEATURE.title;
      var subtitle = document.createElement('span');
      subtitle.className = 'pp-paper-feature-subtitle';
      subtitle.textContent = PP_PAPER_FEATURE.subtitle;
      var arrow = document.createElement('span');
      arrow.setAttribute('aria-hidden', 'true');
      arrow.textContent = '↗';
      link.append(eyebrow, title, subtitle, arrow);
      var close = document.createElement('button');
      close.type = 'button';
      close.className = 'pp-paper-feature-dismiss';
      close.setAttribute('aria-label', 'Dismiss featured paper');
      close.title = 'Dismiss; the paper stays on the Papers page';
      close.textContent = '×';
      close.addEventListener('click', function() {
        memoryDismissed = true;
        try { localStorage.setItem(key, '1'); } catch (_) {}
        var papersLink = document.querySelector('#header a[href="/papers"]');
        refresh();
        if (papersLink) papersLink.focus();
      });
      feature.append(link, close);
      slot.insertAdjacentElement('afterend', feature);
    }
    // Expiry also removes a feature from a page left open overnight.
    timer = setTimeout(refresh, Math.min(Date.parse(PP_PAPER_FEATURE.expiresAt) - now, 2147483647));
  }
  document.addEventListener('visibilitychange', function() {
    if (!document.hidden) refresh();
  });
  window.addEventListener('storage', function(event) {
    if (event.key === key) refresh();
  });
  return { refresh: refresh };
})();
`;

export const PAPER_FEATURE_CSS = String.raw`
.pp-paper-feature{display:flex;align-items:center;max-width:100%;margin:0 0 8px;border:1px solid color-mix(in srgb,var(--accent,#a28de8) 42%,var(--border));border-radius:7px;background:color-mix(in srgb,var(--accent,#a28de8) 7%,var(--bg));color:var(--text)}
.pp-paper-feature a{display:flex;flex:1;align-items:center;gap:9px;min-height:44px;min-width:0;padding:0 10px;color:inherit;text-decoration:none;font-size:12px;line-height:1.3}
.pp-paper-feature-label{font-size:10px;letter-spacing:.07em;text-transform:uppercase;color:var(--text3);white-space:nowrap}
.pp-paper-feature strong{font-weight:600}
.pp-paper-feature-subtitle{color:var(--text3);font-size:12px}
.pp-paper-feature a:hover strong{text-decoration:underline;text-underline-offset:3px}
.pp-paper-feature-dismiss{display:flex;align-items:center;justify-content:center;align-self:stretch;min-width:44px;min-height:44px;padding:0;border:0;border-left:1px solid var(--border);border-radius:0 6px 6px 0;background:transparent;color:var(--text3);font-size:20px;line-height:1;font-family:inherit;cursor:pointer}
.pp-paper-feature-dismiss:hover{background:var(--bg2);color:var(--text)}
.pp-paper-feature a:focus-visible,.pp-paper-feature-dismiss:focus-visible{outline:2px solid var(--accent,#a28de8);outline-offset:2px}
@media(max-width:1023px){.pp-paper-feature a{font-size:12px}.pp-paper-feature-label{font-size:11px}}
@media(max-width:599px){.pp-paper-feature a{gap:7px;padding:0 9px}.pp-paper-feature-label{letter-spacing:.03em}.pp-paper-feature-subtitle{display:none}}
@media print{.pp-paper-feature{display:none}}
`;
