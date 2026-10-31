// One glossary reader for every rendered prose surface. The source entries and
// conservative match terms are generated together; search aliases are never
// treated as definitions of the words that happen to occur in those aliases.
export function createGlossaryMatcher(entries) {
  const normalize = value => value.normalize('NFC').replace(/[\u2010-\u2015\u2212]/g, '-')
    .replace(/\s*-\s*/g, '-').replace(/\s+/g, ' ').trim().toLowerCase();
  const byId = new Map();
  for (const entry of entries) {
    if (entry && /^[a-z0-9][a-z0-9_-]*$/i.test(entry.id)) byId.set(entry.id, entry);
  }
  function compile(code) {
    const terms = new Map();
    for (const entry of byId.values()) {
      const prose = Array.isArray(entry.match_terms) ? entry.match_terms : [entry.title];
      const names = prose.map(term => [term, false]);
      if (code && Array.isArray(entry.code_terms)) names.push(...entry.code_terms.map(term => [term, true]));
      for (const [value, exactCase] of names) {
        if (typeof value !== 'string' || value.trim().length < 2 || /[$<>]/.test(value)) continue;
        const term = value.normalize('NFC').trim();
        const key = normalize(term);
        const previous = terms.get(key);
        // Ambiguous labels receive no automatic definition. Explicit links
        // still resolve their exact entry; choosing the first would mislead.
        if (previous && previous.id !== entry.id) terms.set(key, { id: null });
        else if (!previous) terms.set(key, { id: entry.id, term,
          caseSensitive: exactCase || /^[A-Z][A-Z0-9]+$/.test(term) });
      }
    }
    const choices = Array.from(terms.values()).filter(term => term.id)
      .sort((a, b) => b.term.length - a.term.length || a.term.localeCompare(b.term));
    const escape = value => value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const pattern = choices.map(({ term }) => term.split(/([\s]+|[-\u2010-\u2015\u2212])/u)
      .map(part => /^\s+$/u.test(part) ? '\\s+' : /^[-\u2010-\u2015\u2212]$/u.test(part)
        ? '\\s*[-\\u2010-\\u2015\\u2212]\\s*' : escape(part)).join('')).join('|');
    const regex = pattern ? new RegExp('(?<![\\p{L}\\p{N}_])(?:' + pattern + ')(?![\\p{L}\\p{N}_])', 'giu') : null;
    return text => {
      if (!regex) return [];
      regex.lastIndex = 0;
      const matches = [];
      let match;
      while ((match = regex.exec(text))) {
        const term = terms.get(normalize(match[0]));
        if (!term?.id || (term.caseSensitive && match[0] !== term.term)) continue;
        matches.push({ start: match.index, end: regex.lastIndex, id: term.id });
      }
      return matches;
    };
  }
  const proseMatcher = compile(false);
  const codeMatcher = compile(true);
  return { byId, find: (text, options = {}) => (options.code ? codeMatcher : proseMatcher)(text) };
}

// The browser entry bundles this reader and its canonical index together.
// Do not serialize function.toString(): Wrangler adds closure helpers such as
// __name, which would become unresolved names in the separately served script.
export function installGlossaryTooltips(entries, makeMatcher) {
  if (window.PPGlossary) return;
  const matcher = makeMatcher(entries);
  const triggerSelector = '[data-pp-glossary],[data-gloss]';
  // Controls and widgets never contain term buttons: a nested focus stop is
  // invalid inside them, and the popup's click would replace their own action.
  // A non-negative tabindex makes any element a control; negative values only
  // mark focus targets, and a focusable region exists only to be scrolled.
  const skipSelector = 'script,style,noscript,template,pre,kbd,samp,svg,math,mjx-container,.katex,.MathJax,'
    + '.shiki,.hljs,[class*="language-"],.lean-source,.lrv-body,.lean-lines,[data-lean-file],.lean-ref,'
    + 'button,label,input,textarea,select,option,summary,[contenteditable]:not([contenteditable="false"]),'
    + '[role="button"],[role="tab"],[role="menuitem"],[role="option"],[role="listbox"],[role="link"],'
    + '[role="checkbox"],[role="radio"],[role="switch"],[role="combobox"],[role="img"],'
    + '[tabindex]:not([tabindex^="-"]):not([role="region"]),[data-gloss],[data-glossary-skip],'
    + '[data-pp-glossary],.glossary-entry-heading,#pp-glossary-popup,#atlas-glosspop';
  // Like an encyclopaedia, link a term once per reading scope rather than at
  // every repeat. A scope is a self-contained article (journal, heartbeat,
  // glossary entry), an aside or named section read on its own (follow-up,
  // inspector, Atlas panel), a disclosure or dialog, the activity log read as
  // one stream, or else the page's main content. Unnamed sections stay part of
  // their article; repeats inside one log entry or card are noise. "First"
  // means first annotated: content inserted above an annotated occurrence,
  // such as a prepended feed row, leaves the link where it is.
  const scopeSelector = 'article,aside,section[aria-label],section[aria-labelledby],details,dialog,'
    + '[role="dialog"],[role="log"],main';
  let active = null;
  let pinned = false;
  let closeTimer;
  let pointerType = 'mouse';
  let touchFocusTrigger = null;
  let restoreFocus = false;
  const priorDescriptions = new WeakMap();
  const style = document.createElement('style');
  style.id = 'pp-glossary-style';
  style.textContent = `
    .pp-glossary-term{display:inline!important;padding:0!important;margin:0!important;border:0!important;
      border-radius:0!important;background:none!important;color:inherit!important;font:inherit!important;
      letter-spacing:inherit!important;text-transform:inherit!important;line-height:inherit!important;
      text-align:inherit!important;box-shadow:none!important;cursor:help;text-decoration:underline dotted;
      text-decoration-color:var(--text3,#888);text-underline-offset:.18em;white-space:normal!important}
    .pp-glossary-term:focus-visible{outline:2px solid var(--accent,#8d80d4)!important;outline-offset:3px}
    .pp-glossary-code{cursor:help;text-decoration:underline dotted;text-underline-offset:.18em}
    .pp-glossary-code:focus-visible{outline:2px solid var(--accent,#8d80d4);outline-offset:3px}
    #pp-glossary-popup{position:fixed;z-index:2147483000;box-sizing:border-box;width:380px;max-width:calc(100vw - 20px);
      max-height:min(65vh,540px);overflow:auto;overscroll-behavior:contain;padding:16px;margin:0;inset:auto;
      border:1px solid var(--border,var(--rule,#707078));border-radius:10px;background:var(--bg1,var(--bg2,#fff));
      color:var(--text,var(--fg,#222));box-shadow:0 8px 30px #0004;font:15px/1.55 system-ui,sans-serif;text-align:left}
    #pp-glossary-popup[hidden]{display:none!important}
    #pp-glossary-title{font:600 17px/1.4 system-ui,sans-serif;margin:0 35px 9px 0;padding:0;border:0;color:inherit;counter-increment:none}
    #pp-glossary-title::before,#pp-glossary-title::after{content:none}
    #pp-glossary-definition{font:inherit;text-align:left;margin:0 0 12px;overflow-wrap:anywhere;white-space:pre-line}
    #pp-glossary-popup a{color:var(--accent,#5346a0);text-decoration:underline;font:inherit}
    #pp-glossary-close{position:absolute;right:2px;top:1px;width:44px;height:44px;min-width:44px;
      padding:0;border:0;border-radius:4px;background:transparent;color:inherit;font:24px/1 system-ui;cursor:pointer}
    #pp-glossary-popup :focus-visible{outline:2px solid var(--accent,#8d80d4);outline-offset:2px}
    @media print{#pp-glossary-popup{display:none!important}.pp-glossary-term{text-decoration:none}}
  `;
  document.head.appendChild(style);
  const popup = document.createElement('div');
  popup.id = 'pp-glossary-popup';
  popup.hidden = true;
  const nativePopover = typeof popup.showPopover === 'function';
  if (nativePopover) popup.setAttribute('popover', 'manual');
  let ownedHost = null;
  let priorOwnership = null;
  // Interactive popovers use dialog semantics: role=tooltip must not contain
  // the keyboard-accessible full-entry link and dismiss button provided here.
  popup.setAttribute('role', 'dialog');
  popup.setAttribute('aria-modal', 'false');
  popup.setAttribute('aria-labelledby', 'pp-glossary-title');
  popup.setAttribute('aria-describedby', 'pp-glossary-definition');
  popup.innerHTML = '<button id="pp-glossary-close" type="button" aria-label="Close glossary definition">×</button>'
    + '<div id="pp-glossary-title" role="heading" aria-level="2"></div><div id="pp-glossary-definition"></div>'
    + '<a id="pp-glossary-full">Read the full glossary entry →</a>';
  document.body.appendChild(popup);
  const title = popup.querySelector('#pp-glossary-title');
  const definition = popup.querySelector('#pp-glossary-definition');
  const fullLink = popup.querySelector('a');
  const closeButton = popup.querySelector('button');

  function position() {
    if (!active?.isConnected || active.getClientRects().length === 0) { close(); return; }
    const box = active.getBoundingClientRect();
    const nativeDialog = !nativePopover && popup.parentElement?.matches('dialog[open]') ? popup.parentElement : null;
    const hostBox = nativeDialog?.getBoundingClientRect();
    const bounds = hostBox ? { left: Math.max(10, hostBox.left + 10), right: Math.min(innerWidth - 10, hostBox.right - 10),
      top: Math.max(10, hostBox.top + 10), bottom: Math.min(innerHeight - 10, hostBox.bottom - 10) }
      : { left: 10, right: innerWidth - 10, top: 10, bottom: innerHeight - 10 };
    popup.style.maxHeight = nativeDialog ? Math.max(44, Math.min(540, innerHeight * .65, bounds.bottom - bounds.top)) + 'px' : '';
    popup.style.maxWidth = nativeDialog ? Math.max(44, bounds.right - bounds.left) + 'px' : '';
    const width = popup.offsetWidth;
    const height = popup.offsetHeight;
    const left = Math.max(bounds.left, Math.min(bounds.right - width, box.left));
    const below = box.bottom + 7;
    const preferredTop = below + height <= bounds.bottom ? below : box.top - height - 7;
    // Focus can precede a smooth page scroll, or intentionally prevent it.
    // Keep the definition reachable while its trigger moves into view.
    const top = Math.max(bounds.top, Math.min(bounds.bottom - height, preferredTop));
    popup.style.left = left + 'px';
    popup.style.top = top + 'px';
    if (nativeDialog) {
      // A native modal makes body portals inert. Keep this fallback inside it
      // and compensate when its CSS transform establishes a containing block.
      const actual = popup.getBoundingClientRect();
      popup.style.left = (left + (left - actual.left) / (actual.width / width || 1)) + 'px';
      popup.style.top = (top + (top - actual.top) / (actual.height / height || 1)) + 'px';
    }
  }
  function close(focus = false) {
    clearTimeout(closeTimer);
    const previous = active;
    if (previous) {
      previous.setAttribute('aria-expanded', 'false');
      const description = priorDescriptions.get(previous);
      if (description) previous.setAttribute('aria-describedby', description);
      else previous.removeAttribute('aria-describedby');
    }
    active = null;
    pinned = false;
    if (nativePopover && popup.matches(':popover-open')) popup.hidePopover();
    popup.hidden = true;
    if (ownedHost) {
      if (priorOwnership) ownedHost.setAttribute('aria-owns', priorOwnership);
      else ownedHost.removeAttribute('aria-owns');
      ownedHost = null;
    }
    if (focus && previous?.isConnected) {
      restoreFocus = true;
      previous.focus({ preventScroll: true });
      restoreFocus = false;
    }
  }
  function open(trigger, pin = false) {
    const entry = matcher.byId.get(trigger?.dataset.ppGlossary);
    if (!entry) return;
    clearTimeout(closeTimer);
    if (active !== trigger) close();
    if (!active) priorDescriptions.set(trigger, trigger.getAttribute('aria-describedby'));
    active = trigger;
    pinned = pinned || pin;
    title.textContent = entry.title;
    definition.textContent = entry.popup_definition || entry.definition || 'Read the full entry for the definition and its scope.';
    if (typeof window.renderMathInElement === 'function') {
      try {
        window.renderMathInElement(definition, { throwOnError: false, trust: false,
          delimiters: [{ left: '$$', right: '$$', display: true }, { left: '$', right: '$', display: false },
            { left: '\\(', right: '\\)', display: false }, { left: '\\[', right: '\\]', display: true }] });
      } catch (_) { /* Plain definition text remains available without KaTeX. */ }
    }
    fullLink.href = '/glossary#' + encodeURIComponent(entry.id);
    // A glossary shown inside the dashboard opens its full entry in the top
    // reader instead of navigating the tiny embedded dictionary unexpectedly.
    fullLink.target = window.self !== window.top ? '_top' : '_self';
    trigger.setAttribute('aria-expanded', 'true');
    trigger.setAttribute('aria-describedby', [priorDescriptions.get(trigger), 'pp-glossary-definition'].filter(Boolean).join(' '));
    // The top layer escapes transformed/scrolling drawers while retaining the
    // modal's DOM subtree and focus trap. Older browsers use an ARIA-owned
    // body portal; our keyboard routing still returns to the original term.
    const modal = trigger.closest('[role="dialog"],dialog');
    const nativeDialog = !nativePopover ? trigger.closest('dialog[open]') : null;
    const host = (nativePopover && modal) || nativeDialog || document.body;
    if (!nativePopover && !nativeDialog && modal && ownedHost !== modal) {
      ownedHost = modal;
      priorOwnership = modal.getAttribute('aria-owns');
      modal.setAttribute('aria-owns', [priorOwnership, popup.id].filter(Boolean).join(' '));
    }
    if (popup.parentElement !== host) host.appendChild(popup);
    popup.hidden = false;
    if (nativePopover && !popup.matches(':popover-open')) popup.showPopover();
    position();
  }
  function scheduleClose() {
    clearTimeout(closeTimer);
    closeTimer = setTimeout(() => {
      if (!pinned && !popup.matches(':hover') && !active?.matches(':hover')
          && !popup.contains(document.activeElement) && document.activeElement !== active) close();
    }, 220);
  }
  function prepare(trigger, id) {
    trigger.dataset.ppGlossary = id;
    trigger.setAttribute('aria-haspopup', 'dialog');
    trigger.setAttribute('aria-controls', popup.id);
    trigger.setAttribute('aria-expanded', 'false');
    if (!trigger.matches('a,button,[role]')) trigger.setAttribute('role', 'button');
    if (!trigger.matches('a,button') && trigger.tabIndex < 0) trigger.tabIndex = 0;
  }
  function enhanceCurated(element) {
    if (element.dataset.ppGlossary) return element;
    const id = element.dataset.gloss;
    if (!matcher.byId.has(id)) return null;
    prepare(element, id);
    return element;
  }
  function enhanceSourceTerm(element) {
    if (!element.matches('code.lean-ref,code[data-lean-file]')) return false;
    if (element.dataset.ppGlossary || element.parentElement?.closest(skipSelector + ',a,code')) return true;
    const label = element.textContent.trim();
    const matches = matcher.find(label, { code: true });
    if (matches.length === 1 && matches[0].start === 0 && matches[0].end === label.length) {
      prepare(element, matches[0].id);
      element.classList.add('pp-glossary-code');
    }
    return true;
  }
  function enhanceLink(link) {
    if (link.dataset.ppGlossary || link.closest('[data-gloss],#pp-glossary-popup,[data-glossary-skip]')) return;
    try {
      const url = new URL(link.getAttribute('href'), location.href);
      if (url.origin === location.origin && url.pathname.replace(/\/$/, '') === '/glossary') {
        const id = decodeURIComponent(url.hash.slice(1));
        if (matcher.byId.has(id)) prepare(link, id);
      } else if (!link.matches('[aria-controls],[aria-haspopup],[role]')) {
        const label = link.textContent.trim();
        const matches = matcher.find(label);
        if (matches.length === 1 && matches[0].start === 0 && matches[0].end === label.length) prepare(link, matches[0].id);
      }
    } catch (_) { /* malformed links remain unchanged */ }
  }
  function proseMatches(text) {
    const math = Array.from(text.matchAll(/\\\([\s\S]*?\\\)|\\\[[\s\S]*?\\\]|\$\$[\s\S]*?\$\$|(?<!\\)\$(?:\\.|[^$])+\$/g),
      match => [match.index, match.index + match[0].length]);
    return matcher.find(text).filter(match => !math.some(([start, end]) => match.start < end && match.end > start));
  }
  function termButton(id) {
    const term = document.createElement('button');
    term.type = 'button';
    term.className = 'pp-glossary-term';
    prepare(term, id);
    return term;
  }
  const scopeOf = element => element.closest(scopeSelector) || document.body;
  // The DOM decides whether a scope already links a term, so re-rendered
  // content links its new first occurrence. The cache only spares queries.
  // Authored links, curated triggers and inline code are left as they are.
  const linked = new WeakMap();
  // A link in a hidden part of its scope, such as a closed panel, serves only
  // the text inside that part: opened, the panel shows it once, and the
  // visible text around it keeps a link of its own. A hidden scope's own links
  // still count for that scope.
  function serves(term, scope, element) {
    if (!term?.isConnected || scopeOf(term) !== scope) return false;
    const hidden = term.closest('[hidden]');
    return !hidden || hidden.contains(scope) || hidden.contains(element);
  }
  function hasLink(scope, id, element) {
    let known = linked.get(scope);
    if (!known) linked.set(scope, known = new Map());
    if (serves(known.get(id), scope, element)) return true;
    // Entry ids are validated identifiers, safe inside a quoted attribute.
    const found = Array.from(scope.querySelectorAll('.pp-glossary-term[data-pp-glossary="' + id + '"]'))
      .find(term => serves(term, scope, element));
    if (found) known.set(id, found);
    else known.delete(id);
    return Boolean(found);
  }
  // Elements holding a scope's unlinked repeats, so a removed link can pass
  // to the next occurrence without walking the whole scope again.
  const repeats = new WeakMap();
  // The leftmost match of each term its scope does not link yet.
  function firstMatches(scope, element, matches) {
    const seen = new Set();
    return matches.filter(match => {
      const first = !seen.has(match.id) && !hasLink(scope, match.id, element);
      seen.add(match.id);
      if (!first) {
        let byId = repeats.get(scope);
        if (!byId) repeats.set(scope, byId = new Map());
        const holders = byId.get(match.id) || [];
        if (!holders.includes(element)) byId.set(match.id, holders.concat(element));
      }
      return first;
    });
  }
  const noteLink = (scope, term) => linked.get(scope).set(term.dataset.ppGlossary, term);
  // A removal can detach a scope's link or repeats. Forget them so old renders
  // can be collected, and hand a lost link to the remaining repeats in order.
  // All of them are offered: a repeat split by emphasis inside a block that
  // already holds a term button no longer matches, and the next one takes it.
  function forget(scope) {
    const links = linked.get(scope);
    const byId = repeats.get(scope);
    byId?.forEach((holders, id) => byId.set(id, holders.filter(element => element.isConnected)));
    links?.forEach((term, id) => {
      if (term.isConnected && scopeOf(term) === scope) return;
      links.delete(id);
      for (const element of byId?.get(id) || []) {
        if (scopeOf(element) === scope && !hasLink(scope, id, element)) enqueue(element);
      }
    });
  }
  const blockSelector = 'p,h1,h2,h3,h4,h5,h6,li,dt,dd,figcaption,td,th';
  function isInlineBlock(element) {
    // Join phrases split only by authored emphasis ("mass <em>gap</em>").
    // Links, code, mathematics, controls and nested blocks remain boundaries.
    return element.matches(blockSelector)
      && !element.querySelector(skipSelector + ',a,code,br,' + blockSelector);
  }
  function annotateBlock(element) {
    const scope = scopeOf(element);
    const matches = firstMatches(scope, element, proseMatches(element.textContent));
    if (!matches.length) return;
    const walker = document.createTreeWalker(element, NodeFilter.SHOW_TEXT);
    const leaves = [];
    let node;
    let offset = 0;
    while ((node = walker.nextNode())) {
      leaves.push({ node, start: offset, end: offset + node.length });
      offset += node.length;
    }
    // Right-to-left preserves the original offsets in the remaining nodes.
    for (const match of matches.reverse()) {
      const first = leaves.find(leaf => leaf.start <= match.start && leaf.end > match.start);
      const last = leaves.find(leaf => leaf.start < match.end && leaf.end >= match.end);
      if (!first || !last) continue;
      const range = document.createRange();
      range.setStart(first.node, match.start - first.start);
      range.setEnd(last.node, match.end - last.start);
      const term = termButton(match.id);
      term.appendChild(range.extractContents());
      range.insertNode(term);
      noteLink(scope, term);
    }
  }
  function annotateText(node) {
    if (!node.parentElement || node.parentElement.closest(skipSelector + ',a')) return;
    const text = node.nodeValue;
    const code = node.parentElement.closest('code');
    // Inline vocabulary such as `sorryAx` is still prose. Syntax-highlighted
    // source and code fragments remain untouched; only an exact inline term
    // is eligible, so we never split identifiers or change code tokenization.
    if (code && code.textContent !== text) return;
    const matches = code ? matcher.find(text, { code: true }) : proseMatches(text);
    if (code && (matches.length !== 1 || text.trim() !== text.slice(matches[0].start, matches[0].end))) return;
    if (!matches.length) return;
    if (code) {
      // Enhance the code element itself. The source-reference scanner may
      // later turn it into a source link; this avoids nested interactive nodes
      // and keeps that click action available alongside the definition.
      prepare(code, matches[0].id);
      code.classList.add('pp-glossary-code');
      code.setAttribute('role', 'button');
      code.setAttribute('tabindex', '0');
      return;
    }
    const scope = scopeOf(node.parentElement);
    const first = firstMatches(scope, node.parentElement, matches);
    if (!first.length) return;
    const fragment = document.createDocumentFragment();
    let offset = 0;
    for (const match of first) {
      fragment.appendChild(document.createTextNode(text.slice(offset, match.start)));
      const term = termButton(match.id);
      term.textContent = text.slice(match.start, match.end);
      fragment.appendChild(term);
      noteLink(scope, term);
      offset = match.end;
    }
    fragment.appendChild(document.createTextNode(text.slice(offset)));
    node.replaceWith(fragment);
  }
  function triggerAt(target) {
    const trigger = target instanceof Element ? target.closest(triggerSelector) : null;
    return trigger?.dataset.gloss ? enhanceCurated(trigger) : trigger;
  }
  document.addEventListener('pointerdown', event => {
    pointerType = event.pointerType || 'mouse';
    touchFocusTrigger = pointerType === 'touch' ? triggerAt(event.target) : null;
  }, true);
  document.addEventListener('pointercancel', () => { touchFocusTrigger = null; }, true);
  document.addEventListener('pointerover', event => {
    if (event.pointerType === 'touch') return;
    const trigger = triggerAt(event.target);
    if (trigger && !trigger.contains(event.relatedTarget)) open(trigger);
    if (popup.contains(event.target)) clearTimeout(closeTimer);
  });
  document.addEventListener('pointerout', event => {
    if (triggerAt(event.target) || popup.contains(event.target)) scheduleClose();
  });
  document.addEventListener('focusin', event => {
    const trigger = triggerAt(event.target);
    // Touch focuses before its synthetic click. Opening a tall top-layer
    // popup here can cover the contact point, retarget that click to body,
    // and immediately dismiss the definition. Let the click pin it instead.
    if (trigger && !restoreFocus) {
      if (trigger !== touchFocusTrigger) open(trigger);
    }
    else if (active && !popup.contains(event.target)) close();
  });
  document.addEventListener('focusout', scheduleClose);
  document.addEventListener('click', event => {
    touchFocusTrigger = null;
    const trigger = triggerAt(event.target);
    if (!trigger) { if (!popup.contains(event.target)) close(); return; }
    if (event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    // Mouse activation of an authored link retains its normal destination.
    // First touch previews; its next tap (or the popup's full-entry link) follows.
    const navigates = trigger.tagName === 'A' || trigger.matches('.lean-ref,[data-lean-file],[data-gloss]');
    if (navigates && (pointerType !== 'touch' || event.detail === 0 || (active === trigger && pinned))) return;
    event.preventDefault();
    event.stopPropagation();
    if (active === trigger && pinned) close();
    else open(trigger, true);
  }, true);
  document.addEventListener('keydown', event => {
    touchFocusTrigger = null;
    if (!active) return;
    if (event.target === active && !active.matches('button,a,.lean-ref,[data-lean-file]')
        && (event.key === 'Enter' || event.key === ' ')) {
      event.preventDefault();
      event.stopPropagation();
      open(active, true);
    } else if (event.key === 'Escape') {
      event.preventDefault();
      event.stopPropagation();
      close(popup.contains(document.activeElement));
    } else if (event.target === active && (event.key === 'ArrowDown' || (event.key === 'Tab' && !event.shiftKey))) {
      event.preventDefault();
      event.stopPropagation();
      pinned = true;
      closeButton.focus();
    } else if (event.target === closeButton && event.key === 'Tab' && event.shiftKey) {
      event.preventDefault();
      event.stopPropagation();
      active.focus();
    } else if (event.target === fullLink && event.key === 'Tab' && !event.shiftKey) {
      // Resume the document's normal tab order immediately after the trigger.
      const trigger = active;
      close(true);
      if (trigger) trigger.focus({ preventScroll: true });
    }
  }, true);
  closeButton.addEventListener('click', () => close(true));
  fullLink.addEventListener('click', event => {
    if (typeof window.openGlossary !== 'function' || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    event.stopPropagation();
    const trigger = active;
    const id = trigger?.dataset.ppGlossary;
    close();
    // The modal must return focus to the visible term, not this popup's hidden
    // link when it closes. Standalone pages retain ordinary link navigation.
    window.openGlossary(id, trigger);
  });
  addEventListener('resize', () => { if (active) position(); }, { passive: true });
  addEventListener('scroll', () => { if (active) position(); }, { passive: true, capture: true });

  // A bounded queue processes only changed subtrees, yielding between slices.
  // Disconnect around our own inserts so annotation never triggers itself.
  const pending = new Set();
  let work = null;
  let timer = null;
  const observerOptions = { childList: true, subtree: true, characterData: true };
  const observer = new MutationObserver(records => {
    if (active && !active.isConnected) close();
    // A feed trimmed one row at a time sends a record per row; forget each
    // affected scope once.
    const trimmed = new Set();
    for (const record of records) {
      if (record.type === 'characterData') { enqueue(record.target); continue; }
      for (const node of record.addedNodes) enqueue(node);
      if (record.target.isConnected && Array.from(record.removedNodes).some(node => node.nodeType === 1)) {
        trimmed.add(scopeOf(record.target));
      }
    }
    trimmed.forEach(forget);
  });
  function enqueue(node) {
    if (!node?.isConnected || ![1, 3].includes(node.nodeType)) return;
    const element = node.nodeType === 1 ? node : node.parentElement;
    const curated = element?.closest('[data-gloss]');
    if (curated) { enhanceCurated(curated); return; }
    if (element && enhanceSourceTerm(element.closest('code') || element)) return;
    if (!element || element.closest(skipSelector)) return;
    const link = element.closest('a');
    if (link) { enhanceLink(link); return; }
    for (const root of pending) if (root.contains(node)) return;
    for (const root of pending) if (node.contains(root)) pending.delete(root);
    pending.add(node);
    if (pending.size > 128) { pending.clear(); pending.add(document.body); }
    if (timer === null) timer = setTimeout(flush, 32);
  }
  function nextWork(root) {
    if (root.nodeType === 3) return { node: root, walker: null };
    if (root.matches('a')) { enhanceLink(root); return null; }
    const walker = document.createTreeWalker(root, NodeFilter.SHOW_ELEMENT | NodeFilter.SHOW_TEXT, {
      acceptNode(node) {
        if (node.nodeType === 3) return NodeFilter.FILTER_ACCEPT;
        if (node.matches('[data-gloss]')) { enhanceCurated(node); return NodeFilter.FILTER_REJECT; }
        if (node.matches('a')) { enhanceLink(node); return NodeFilter.FILTER_REJECT; }
        if (enhanceSourceTerm(node)) return NodeFilter.FILTER_REJECT;
        if (node.matches(skipSelector)) return NodeFilter.FILTER_REJECT;
        return isInlineBlock(node) ? NodeFilter.FILTER_ACCEPT : NodeFilter.FILTER_SKIP;
      },
    });
    return { node: isInlineBlock(root) ? root : walker.nextNode(), walker };
  }
  function flush() {
    timer = null;
    observer.disconnect();
    const start = performance.now();
    let count = 0;
    while (count < 180 && performance.now() - start < 8) {
      if (!work?.node) {
        const root = pending.values().next().value;
        if (!root) { work = null; break; }
        pending.delete(root);
        work = root.isConnected ? nextWork(root) : null;
        if (!work?.node) continue;
      }
      const node = work.node;
      if (node.nodeType === 1) {
        if (node.isConnected) annotateBlock(node);
        work.node = work.walker ? work.walker.nextNode() : null;
      } else {
        // Advance before replacement detaches the current text node.
        work.node = work.walker ? work.walker.nextNode() : null;
        if (node.isConnected) annotateText(node);
      }
      count++;
    }
    observer.observe(document.body, observerOptions);
    if (work?.node || pending.size) timer = setTimeout(flush, 16);
  }
  window.PPGlossary = { annotate: enqueue, close, get pending() { return pending.size + (work?.node ? 1 : 0); }, version: 1 };
  observer.observe(document.body, observerOptions);
  enqueue(document.body);
}

export const GLOSSARY_TOOLTIP_LOADER = '<script defer src="/glossary-tooltips.js"></script>';

// Keep existing paper markup intact, including pages with their own chrome.
// Some readers receive already-enhanced HTML from KV, so injection is idempotent.
export function withGlossaryTooltips(html) {
  if (/<script\b[^>]*\bsrc\s*=\s*["']\/glossary-tooltips\.js(?:\?[^"']*)?["'][^>]*>/i.test(html)) return html;
  return /<\/body\s*>/i.test(html)
    ? html.replace(/<\/body\s*>/i, GLOSSARY_TOOLTIP_LOADER + '$&')
    : html + GLOSSARY_TOOLTIP_LOADER;
}
