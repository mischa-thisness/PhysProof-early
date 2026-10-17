// Universal Lean source-reference linking.
//
// The project refers to its own source four ways, and until now only the first
// was ever clickable:
//
//   1. file paths          PhysProof/Analysis/Spectral/BorelPVM.lean, Core.lean
//   2. module names        PhysProof.Foundations.Awareness.Core
//   3. declaration names   spectral_theorem_axiom, norm_cfcApply_sq_eq_integral
//   4. build locations     BorelPVM.lean:311:14
//
// Declaration names dominate: several hundred distinct resolvable ones appear
// across the recent journals, several hundred more in the heartbeats, and over
// a thousand file references sat dead in the papers, essays and glossary —
// standalone pages that never even had openLeanFile() in scope. (Exact counts
// deliberately not carried here; they drift every session and this is a
// module comment, not a measurement.)
//
// This module is the one implementation, shared by both surfaces. In the SPA it
// upgrades references in place and hands clicks to the rich viewer already
// there; on a standalone page it carries its own compact viewer overlay. Every
// resolution is confirmed against /api/decl-index first — a confidently wrong
// link is worse than plain text in a project whose subject is honesty about
// what a claim points at.
//
// String.raw is deliberate: this source is embedded into HTML template
// literals, where ordinary backslash escapes are consumed at build time (see
// the shell.js hazard notes). String.raw makes the payload immune to that.

export const LEAN_REFS_JS = String.raw`
(function () {
  'use strict';
  if (window.PPLeanRefs) return;

  var idx = null;          // raw /api/decl-index payload
  var state = 'idle';      // idle | loading | ready | failed
  var byName = null;       // name -> [fileIdx, line, kindCode, fullName], or null when ambiguous
  var byBase = null;       // "Core.lean" -> full path, or null when ambiguous
  var pathSet = null;      // full path -> 1
  var waiters = [];
  var requestId = 0;
  var loading = false;
  var retryAt = 0;
  var originalAttrs = new WeakMap();
  var linkAttrs = ['data-lean-file', 'data-lean-line', 'role', 'tabindex', 'title'];

  var KIND_LABEL = {
    t: 'theorem', l: 'lemma', d: 'def', a: 'abbrev', s: 'structure',
    c: 'class', i: 'instance', x: 'axiom', n: 'inductive', o: 'opaque'
  };

  // ---------------------------------------------------------------- index

  function addName(names, name, fi, line, kind, fullName) {
    var cur = names[name];
    if (cur === undefined) { names[name] = [fi, line, kind, fullName]; return; }
    // Distinct declarations can share a file or even a source line. Only an
    // exact repeated index entry is harmless; ambiguous names stay plain text.
    if (cur && (cur[0] !== fi || cur[1] !== line || cur[2] !== kind || cur[3] !== fullName)) names[name] = null;
  }

  function buildMaps(j) {
    var names = Object.create(null);
    var bases = Object.create(null);
    var paths = Object.create(null);
    var files = j.f || [], ns = j.ns || [], outlines = j.o || [];
    for (var i = 0; i < files.length; i++) {
      paths[files[i]] = 1;
      var base = files[i].split('/').pop();
      // A basename shared by two files is not resolvable; refuse rather than
      // pick one. Three currently collide (Basic, Spectrum, QuantumInfoBridge).
      bases[base] = (bases[base] === undefined) ? files[i] : null;
    }
    for (var fi = 0; fi < outlines.length; fi++) {
      var list = outlines[fi];
      if (!Array.isArray(list) || fi >= files.length) throw new Error('Invalid declaration outline');
      for (var k = 0; k < list.length; k++) {
        var d = list[k];
        if (!Array.isArray(d) || !Number.isFinite(d[0]) || typeof d[1] !== 'string'
            || typeof d[2] !== 'string') throw new Error('Invalid declaration row');
        var fullName = d.length > 3 && ns[d[3]] ? ns[d[3]] + '.' + d[2] : d[2];
        addName(names, d[2], fi, d[0], d[1], fullName);
        if (fullName !== d[2]) addName(names, fullName, fi, d[0], d[1], fullName);
      }
    }
    return {names: names, bases: bases, paths: paths};
  }

  function flush(ok) {
    var w = waiters; waiters = [];
    for (var i = 0; i < w.length; i++) { try { w[i](ok); } catch (e) {} }
  }

  function resetLinks() {
    var nodes = document.body.querySelectorAll('[data-lr]');
    for (var i = 0; i < nodes.length; i++) {
      var el = nodes[i], attrs = originalAttrs.get(el);
      if (attrs) {
        el.classList.remove('lean-ref');
        linkAttrs.forEach(function(k) {
          if (attrs[k] === null) el.removeAttribute(k); else el.setAttribute(k, attrs[k]);
        });
        originalAttrs.delete(el);
      }
      el.removeAttribute('data-lr');
    }
  }

  function load(cb, force, retry) {
    if (!force && state === 'ready') { if (cb) cb(true); return; }
    if (!force && state === 'failed' && Date.now() < retryAt) { if (cb) cb(false); return; }
    if (cb) waiters.push(cb);
    if (loading && !force) return;
    loading = true;
    if (!idx) state = 'loading';
    var current = ++requestId;
    var controller = typeof AbortController === 'function' ? new AbortController() : null;
    var timeout = controller ? setTimeout(function() { controller.abort(); }, 15000) : null;
    fetch('/api/decl-index', {cache: force ? 'no-cache' : 'default', signal: controller ? controller.signal : undefined}).then(function (r) {
      if (!r.ok) throw new Error('decl-index ' + r.status);
      return r.json();
    }).then(function (j) {
      if (current !== requestId) return;
      if (!j || !Array.isArray(j.f) || !Array.isArray(j.o)) throw new Error('Invalid declaration index');
      // Validate and build off to the side. A malformed refresh must not
      // partially replace the last usable name/path maps.
      var maps = buildMaps(j);
      idx = j; byName = maps.names; byBase = maps.bases; pathSet = maps.paths;
      state = 'ready';
      loading = false; retryAt = 0;
      try { resetLinks(); } catch (e) {}
      flush(true);
      try { enhance(document.body); } catch (e) {}
    }).catch(function () {
      if (current !== requestId) return;
      loading = false;
      state = idx ? 'ready' : 'failed';
      retryAt = Date.now() + 30000;
      if (window.console && console.warn) console.warn('[lean-refs] index refresh unavailable; retaining prior references');
      if (!retry) {
        // One retry per publication, including a cold-load failure. Keep the
        // refresh callbacks until it settles so an open panel also repaints.
        setTimeout(function() { if (current === requestId) load(null, true, true); }, 5000);
      } else flush(false);
    }).finally(function() { if (timeout !== null) clearTimeout(timeout); });
  }

  // ------------------------------------------------------------- resolving

  // A path with no directory part, resolved through the basename table.
  function resolveBare(base) {
    if (!byBase) return null;
    var hit = byBase[base];
    return hit || null;    // null covers both "unknown" and "ambiguous"
  }

  // "PhysProof/A/B.lean" | "A/B.lean" | "B.lean" -> a path /api/file accepts.
  function resolvePath(p) {
    if (!p) return null;
    if (p === 'PhysProof.lean') return p;
    if (p.indexOf('PhysProof/') === 0) return pathSet && pathSet[p] ? p : null;
    if (p.indexOf('/') >= 0) {
      var full = 'PhysProof/' + p;
      return pathSet && pathSet[full] ? full : null;
    }
    return resolveBare(p);
  }

  // "PhysProof.Foundations.Awareness.Core" -> the module's file.
  function resolveModule(m) {
    if (!m || m.indexOf('PhysProof.') !== 0) return null;
    if (m === 'PhysProof.lean') return null;
    var p = m.split('.').join('/') + '.lean';
    return pathSet && pathSet[p] ? p : null;
  }

  function resolveDecl(name) {
    if (!byName || !name) return null;
    var d = byName[name];
    if (!d) return null;
    return {
      file: idx.f[d[0]], line: d[1],
      kind: KIND_LABEL[d[2]] || '', ambiguous: false
    };
  }

  // The single entry point: given the text of a code span, decide whether it
  // names something in the library and where that something lives.
  var PATH_RE = /^((?:[A-Za-z][A-Za-z0-9_-]*\/)*[A-Za-z][A-Za-z0-9_.'-]*\.lean)(?::([0-9]+))?(?::[0-9]+)?$/;

  function resolveToken(text) {
    var t = (text || '').trim();
    if (!t || t.length > 200 || t.indexOf(' ') >= 0) return null;

    var pm = PATH_RE.exec(t);
    if (pm) {
      var f = resolvePath(pm[1]);
      if (!f) return null;
      return { file: f, line: pm[2] ? parseInt(pm[2], 10) : 0, what: 'file' };
    }

    var mod = resolveModule(t);
    if (mod) return { file: mod, line: 0, what: 'module' };

    // Short bare tokens in prose are usually local variables. A unique index
    // match alone is not evidence that C, D, or run refers to that declaration.
    // Explicit qualified names and file references remain available.
    if (t.indexOf('.') < 0 && t.length <= 3) return null;

    var d = resolveDecl(t);
    if (d) {
      return {
        file: d.file, line: d.line, what: d.kind || 'declaration',
        ambiguous: d.ambiguous
      };
    }
    return null;
  }

  // -------------------------------------------------------------- enhancing

  function titleFor(hit) {
    var leaf = hit.file.split('/').pop();
    var where = leaf + (hit.line ? ':' + hit.line : '');
    var t = 'View source: ' + where;
    if (hit.what && hit.what !== 'file' && hit.what !== 'module') t = hit.what + ' in ' + where;
    return t;
  }

  // Walk code spans under root and mark the ones that name library source.
  // Elements are stamped so repeated passes (MutationObserver, re-render) stay
  // cheap and idempotent.
  function enhance(root) {
    if (!root || state !== 'ready') return 0;
    var nodes;
    try { nodes = root.querySelectorAll('code:not([data-lr]), .lean-ref-scan:not([data-lr])'); }
    catch (e) { return 0; }
    var n = 0;
    for (var i = 0; i < nodes.length; i++) {
      var el = nodes[i];
      el.setAttribute('data-lr', '1');
      if (el.querySelector('a')) continue;          // already linked
      if (el.closest && el.closest('a')) continue;  // inside a link
      // Never rewrite inside a source view: the code there IS the source, and
      // a rendered line is not a reference to itself.
      if (el.closest && el.closest('.lean-source, .lrv-body, .lean-lines')) continue;
      var hit = resolveToken(el.textContent);
      if (!hit) continue;
      var attrs = {};
      linkAttrs.forEach(function(k) { attrs[k] = el.getAttribute(k); });
      originalAttrs.set(el, attrs);
      el.classList.add('lean-ref');
      el.setAttribute('data-lean-file', hit.file);
      if (hit.line) el.setAttribute('data-lean-line', String(hit.line));
      el.setAttribute('role', 'button');
      el.setAttribute('tabindex', '0');
      el.setAttribute('title', titleFor(hit));
      n++;
    }
    return n;
  }

  // ---------------------------------------------------------------- opening

  function open(file, line) {
    // In the dashboard the rich viewer already exists — use it, so the sorry
    // bar, outline, honesty marks and history stack all apply.
    if (typeof window.openLeanFile === 'function') { window.openLeanFile(file, line || undefined); return; }
    openOverlay(file, line);
  }

  var overlay = null, overlayBody = null, overlayTitle = null, overlayRaw = '';
  var overlayTrigger = null, overlayRequest = 0, overlayAbort = null, overlayOverflow = '', overlayInert = [];

  function buildOverlay() {
    overlay = document.createElement('div');
    overlay.className = 'lrv-overlay';
    overlay.setAttribute('role', 'dialog');
    overlay.setAttribute('aria-modal', 'true');
    overlay.setAttribute('aria-labelledby', 'lrv-title');
    overlay.innerHTML =
      '<div class="lrv-panel">'
    +   '<div class="lrv-bar">'
    +     '<span class="lrv-title" id="lrv-title"></span>'
    +     '<span class="lrv-spacer"></span>'
    +     '<a class="lrv-btn lrv-open" target="_blank" rel="noopener">open in dashboard</a>'
    +     '<button class="lrv-btn lrv-copy" type="button">copy</button>'
    +     '<button class="lrv-btn lrv-close" type="button" aria-label="Close">&times;</button>'
    +   '</div>'
    +   '<div class="lrv-body" id="lrv-body" tabindex="0" role="region" aria-label="Lean source"></div>'
    + '</div>';
    document.body.appendChild(overlay);
    overlayBody = overlay.querySelector('#lrv-body');
    overlayTitle = overlay.querySelector('#lrv-title');
    overlay.addEventListener('click', function (e) { if (e.target === overlay) close(); });
    overlay.querySelector('.lrv-close').addEventListener('click', close);
    overlay.querySelector('.lrv-copy').addEventListener('click', function () {
      if (!overlayRaw || !navigator.clipboard) return;
      var b = overlay.querySelector('.lrv-copy');
      navigator.clipboard.writeText(overlayRaw).then(function () {
        b.textContent = 'copied'; setTimeout(function () { b.textContent = 'copy'; }, 1200);
      });
    });
    document.addEventListener('keydown', function (e) {
      if (!overlay || !overlay.classList.contains('lrv-on')) return;
      if (e.key === 'Escape') { e.preventDefault(); close(); return; }
      if (e.key === 'Tab') {
        var items = Array.prototype.slice.call(overlay.querySelectorAll('a[href],button:not([disabled]),[tabindex="0"]'));
        var first = items[0], last = items[items.length-1];
        if (e.shiftKey && (document.activeElement === first || !overlay.contains(document.activeElement))) { e.preventDefault(); last.focus(); }
        else if (!e.shiftKey && (document.activeElement === last || !overlay.contains(document.activeElement))) { e.preventDefault(); first.focus(); }
      }
    });
  }

  function close() {
    if (!overlay || !overlay.classList.contains('lrv-on')) return;
    overlay.classList.remove('lrv-on');
    overlayRequest++;
    if (overlayAbort) overlayAbort.abort();
    document.body.style.overflow = overlayOverflow;
    overlayInert.forEach(function(item) { item.node.inert = item.value; }); overlayInert=[];
    if (overlayTrigger && overlayTrigger.isConnected) overlayTrigger.focus({preventScroll:true});
  }

  function esc(s) {
    return String(s == null ? '' : s)
      .split('&').join('&amp;').split('<').join('&lt;').split('>').join('&gt;');
  }

  // Minimal Lean tokenizer. Shiki is 1 MB from a CDN and this overlay is a
  // reading aid on a paper page, not an editor — keywords, comments, strings
  // and sorry are enough to make the structure legible.
  var KW = /\b(theorem|lemma|def|abbrev|structure|class|instance|axiom|inductive|opaque|noncomputable|private|protected|partial|where|with|match|fun|let|have|show|from|by|do|if|then|else|at|in|open|import|namespace|end|section|variable|universe|deriving|attribute|example|calc|exact|apply|intro|intros|simp|rw|ring|linarith|norm_num|omega|constructor|refine|cases|rcases|obtain|induction|use|rfl|trivial|decide|sorry)\b/g;

  function keywords(s) {
    return s.replace(KW, function (m) {
      return '<span class="lrv-' + (m === 'sorry' ? 'sorry' : 'k') + '">' + m + '</span>';
    });
  }

  // Every module here opens with a long /- @dashboard ... -/ metadata block, so
  // a tokenizer that only knows -- comments paints ordinary English prose ("in",
  // "by", "with", "open") as Lean keywords. depth is carried across lines.
  function highlight(line, state) {
    var s = esc(line);
    if (state.depth > 0) {
      var close = s.indexOf('-/');
      if (close < 0) return '<span class="lrv-c">' + s + '</span>';
      state.depth--;
      return '<span class="lrv-c">' + s.slice(0, close + 2) + '</span>' + highlight(line.slice(close + 2), state);
    }
    var openB = s.indexOf('/-');
    var lineC = s.indexOf('--');
    if (openB >= 0 && (lineC < 0 || openB < lineC)) {
      var head = keywords(s.slice(0, openB));
      var rest = s.slice(openB);
      var end = rest.indexOf('-/', 2);
      if (end < 0) { state.depth++; return head + '<span class="lrv-c">' + rest + '</span>'; }
      return head + '<span class="lrv-c">' + rest.slice(0, end + 2) + '</span>'
        + highlight(line.slice(openB + end + 2), state);
    }
    if (lineC >= 0) return keywords(s.slice(0, lineC)) + '<span class="lrv-c">' + s.slice(lineC) + '</span>';
    return keywords(s);
  }

  function render(code, file, line) {
    overlayRaw = code;
    var lines = code.split('\n');
    var out = [];
    var state = { depth: 0 };
    for (var i = 0; i < lines.length; i++) {
      var num = i + 1;
      var cls = 'lrv-line' + (num === line ? ' lrv-hit' : '');
      out.push('<div class="' + cls + '" id="lrv-L' + num + '">'
        + '<span class="lrv-n">' + num + '</span>'
        + '<span class="lrv-t">' + highlight(lines[i], state) + '</span></div>');
    }
    overlayBody.innerHTML = out.join('');
    if (line) {
      var el = document.getElementById('lrv-L' + line);
      if (el) el.scrollIntoView({ block: 'center' });
    } else {
      overlayBody.scrollTop = 0;
    }
  }

  function openOverlay(file, line) {
    if (!overlay) buildOverlay();
    if (!overlay.classList.contains('lrv-on')) {
      overlayTrigger = document.activeElement;
      overlayOverflow = document.body.style.overflow;
      overlayInert = Array.prototype.slice.call(document.body.children).filter(function(node) { return node !== overlay && !['SCRIPT','STYLE','LINK'].includes(node.tagName); }).map(function(node) { var value=node.inert; node.inert=true; return {node:node,value:value}; });
      document.body.style.overflow = 'hidden';
    }
    if (overlayAbort) overlayAbort.abort();
    overlayAbort = new AbortController();
    var request = ++overlayRequest;
    overlayRaw = '';
    overlay.querySelector('.lrv-copy').disabled = true;
    overlay.classList.add('lrv-on');
    overlay.querySelector('.lrv-close').focus();
    overlayTitle.textContent = file + (line ? ':' + line : '');
    overlay.querySelector('.lrv-open').href = '/?file=' + encodeURIComponent(file) + (line ? '#L' + line : '');
    overlayBody.setAttribute('aria-busy','true');
    overlayBody.innerHTML = '<div class="lrv-msg" role="status">Loading ' + esc(file) + '...</div>';
    fetch('/api/file?path=' + encodeURIComponent(file), {signal:overlayAbort.signal}).then(function (r) {
      if (!r.ok) throw new Error(r.status === 404 ? 'Not synced to the dashboard yet' : 'Could not load this file');
      return r.text();
    }).then(function (code) {
      if (request !== overlayRequest) return;
      overlayBody.setAttribute('aria-busy','false');
      overlay.querySelector('.lrv-copy').disabled = false;
      render(code, file, line);
    }).catch(function (err) {
      if (request !== overlayRequest || err.name === 'AbortError') return;
      overlayBody.setAttribute('aria-busy','false');
      overlayBody.innerHTML = '<div class="lrv-msg lrv-err" role="alert">' + esc(err.message) + '<p><button type="button" class="lrv-btn lrv-retry">Retry source</button></p></div>';
      overlay.querySelector('.lrv-retry').addEventListener('click',function() { openOverlay(file,line); });
    });
  }

  // ------------------------------------------------------------- delegation

  function hitFor(target) {
    return target && target.closest ? target.closest('[data-lean-file]') : null;
  }

  document.addEventListener('click', function (e) {
    var el = hitFor(e.target);
    if (!el || !el.classList.contains('lean-ref')) return;
    e.preventDefault();
    var ln = el.getAttribute('data-lean-line');
    open(el.getAttribute('data-lean-file'), ln ? parseInt(ln, 10) : 0);
  });

  document.addEventListener('keydown', function (e) {
    if (e.key !== 'Enter' && e.key !== ' ') return;
    var el = hitFor(e.target);
    if (!el || !el.classList.contains('lean-ref')) return;
    e.preventDefault();
    var ln = el.getAttribute('data-lean-line');
    open(el.getAttribute('data-lean-file'), ln ? parseInt(ln, 10) : 0);
  });

  // New content arrives constantly in the SPA and lazily in papers; a debounced
  // observer keeps "every reference is clickable" true without wiring a call
  // into each of the twenty-odd render paths.
  var pending = null;
  function scheduleScan() {
    if (pending) return;
    pending = setTimeout(function () { pending = null; enhance(document.body); }, 120);
  }

  function start() {
    // Reference linking is a progressive enhancement: enhance() is a no-op until
    // the index is ready (state !== 'ready' returns 0), and the MutationObserver
    // below re-scans whatever arrives later, so nothing is lost by starting late.
    // It was fetching 118 KB and running a full-document scan during boot --
    // measured at 90 ms of main-thread time in a load profile, competing with the
    // first render for no user-visible gain, since there is nothing to click yet.
    // On idle instead; the timeout keeps it prompt on a busy main thread.
    var warm = function () { load(function () { enhance(document.body); }); };
    if (window.requestIdleCallback) window.requestIdleCallback(warm, { timeout: 4000 });
    else setTimeout(warm, 600);
    try {
      new MutationObserver(function (muts) {
        for (var i = 0; i < muts.length; i++) {
          if (muts[i].addedNodes && muts[i].addedNodes.length) { scheduleScan(); return; }
        }
      }).observe(document.body, { childList: true, subtree: true });
    } catch (e) {}
  }

  window.PPLeanRefs = {
    load: load, enhance: enhance, resolveToken: resolveToken,
    refresh: function(cb) { load(cb, true); },
    resolveDecl: resolveDecl, resolvePath: resolvePath, open: open,
    isReady: function () { return state === 'ready'; },
    index: function () { return idx; },
    outlineFor: function (file) {
      // Tolerate a malformed or empty index payload (a stubbed /api/decl-index
      // returns {}): report "nothing indexed" rather than throwing — s764,
      // caught by the node-inspect regression harness.
      if (state !== 'ready' || !idx || !idx.f || !idx.o) return null;
      var i = idx.f.indexOf(file);
      if (i < 0) return null;
      var ns = idx.ns || [];
      return (idx.o[i] || []).map(function (d) {
        return { line: d[0], kind: KIND_LABEL[d[1]] || d[1], name: d[2],
                 ns: d.length > 3 ? ns[d[3]] : '' };
      });
    },
    marksFor: function (file) {
      if (state !== 'ready' || !idx || !idx.f || !idx.marks) return [];
      var i = idx.f.indexOf(file);
      if (i < 0) return [];
      return idx.marks[String(i)] || [];
    },
    axioms: function () { return (state === 'ready' && idx.axioms) || {}; }
  };

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', start);
  else start();
})();
`;

export const LEAN_REFS_CSS = String.raw`
.lean-ref { cursor: pointer; border-bottom: 1px dotted currentColor; }
code.lean-ref { display:inline-block; max-width:100%; overflow-wrap:anywhere; vertical-align:baseline; }
.lean-ref:hover { filter: brightness(1.25); text-decoration: none; }
.lean-ref:focus-visible { outline: 2px solid #e3b341; outline-offset: 2px; }
code.lean-ref::after { content: " \2197"; font-size: 0.8em; opacity: 0.55; }

.lrv-overlay { display: none; position: fixed; inset: 0; z-index: 9999;
  background: rgba(0,0,0,0.62); padding: 4vh 3vw; }
.lrv-overlay.lrv-on { display: flex; align-items: stretch; justify-content: center; }
.lrv-panel { background: #0d1117; color: #c9d1d9; border: 1px solid #30363d;
  border-radius: 8px; width: min(1100px, 100%); max-height: 92vh;
  display: flex; flex-direction: column; overflow: hidden;
  font-family: ui-monospace, SFMono-Regular, Menlo, monospace; }
.lrv-bar { display: flex; align-items: center; gap: 8px; padding: 8px 10px;
  border-bottom: 1px solid #30363d; background: #161b22; flex-wrap: wrap; }
.lrv-title { font-size: 12px; color: #e3b341; word-break: break-all; }
.lrv-spacer { flex: 1 1 auto; }
.lrv-btn { font: inherit; font-size: 13px; min-height:44px; display:inline-flex; align-items:center; background: #21262d; color: #c9d1d9;
  border: 1px solid #30363d; border-radius: 4px; padding: 3px 9px;
  cursor: pointer; text-decoration: none; }
.lrv-btn:hover { background: #30363d; }
.lrv-btn:disabled { opacity:.45; cursor:default; }
.lrv-btn:focus-visible { outline:2px solid #e3b341; outline-offset:2px; }
.lrv-close { font-size: 15px; line-height: 1; padding: 2px 8px; }
.lrv-body { overflow: auto; padding: 8px 0 16px; font-size: 12px; line-height: 1.55; }
.lrv-line { display: flex; }
.lrv-line:hover { background: rgba(255,255,255,0.035); }
.lrv-hit { background: rgba(227,179,65,0.16); }
.lrv-n { flex: 0 0 4em; text-align: right; padding-right: 12px; color: #6e7681;
  user-select: none; }
.lrv-t { flex: 1 1 auto; white-space: pre-wrap; word-break: break-word;
  padding-right: 14px; }
.lrv-k { color: #ff7b72; }
.lrv-c { color: #8b949e; font-style: italic; }
.lrv-sorry { color: #e3b341; font-weight: 700; }
.lrv-msg { padding: 24px; color: #8b949e; font-size: 12px; }
.lrv-err { color: #f85149; }
@media (max-width: 600px) {
  .lrv-overlay { padding: 0; }
  .lrv-panel { border-radius: 0; max-height: 100vh; }
  .lrv-n { flex-basis: 3em; padding-right: 8px; }
}
`;

// Inject the module into a standalone HTML page (papers, essays, glossary).
// Appends before </body> so it never delays first paint; falls back to
// appending at the end when the page has no closing body tag.
export function injectLeanRefs(html) {
  const block = "<style>" + LEAN_REFS_CSS + "</style><script>" + LEAN_REFS_JS + "<\/script>";
  const i = html.lastIndexOf("</body>");
  return i < 0 ? html + block : html.slice(0, i) + block + html.slice(i);
}
