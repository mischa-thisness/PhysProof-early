// Proof Atlas — session scrubber (time-lapse). ▶ plays at 8 sessions/s, with
// ×4 / ×16 speeds; [ ] step from the keyboard (interact.js → app.stepSession).
import { TIMELAPSE_CAPTION } from './guide.js';

export function createTimeline(el, opts) {
  opts = opts || {};
  const min = Math.max(1, opts.min | 0), max = Math.max(min + 1, opts.max | 0);
  let value = opts.value === null || opts.value === undefined ? max : Math.min(max, Math.max(min, opts.value | 0));
  let playing = false, speed = 1, raf = 0, lastT = 0, acc = 0;
  const onChange = opts.onChange || (() => {});
  const motionOK = opts.motionOK !== false;

  el.innerHTML = '';
  const play = document.createElement('button'); play.className = 'a-btn a-small'; play.type = 'button'; play.setAttribute('aria-label', 'Play time-lapse'); play.textContent = '▶';
  const spd = document.createElement('button'); spd.className = 'a-btn a-small'; spd.type = 'button'; spd.title = 'Playback speed'; spd.textContent = '×1';
  const range = document.createElement('input'); range.type = 'range'; range.min = String(min); range.max = String(max); range.step = '1'; range.value = String(value); range.setAttribute('aria-label', 'Session');
  const num = document.createElement('span'); num.className = 'a-tl-num'; num.textContent = String(value);
  const live = document.createElement('button'); live.className = 'a-btn a-small'; live.type = 'button'; live.title = 'Jump to the latest session'; live.textContent = 'latest';
  const x = document.createElement('button'); x.className = 'a-btn a-small'; x.type = 'button'; x.setAttribute('aria-label', 'Close time-lapse'); x.innerHTML = '&times;';
  const cap = document.createElement('div'); cap.className = 'a-tl-cap';
  el.append(play, spd, range, num, live, x, cap);

  function caption() { cap.textContent = TIMELAPSE_CAPTION.replace('{t}', String(value)) + (value >= max ? ' (latest)' : ''); }
  function set(v, silent) {
    v = Math.min(max, Math.max(min, Math.round(v)));
    if (v === value && !silent) return;
    value = v; range.value = String(v); num.textContent = String(v); caption();
    if (!silent) onChange(value);
  }
  function tick(ts) {
    if (!playing) return;
    const dt = lastT ? (ts - lastT) / 1000 : 0; lastT = ts;
    acc += dt * 8 * speed;
    if (acc >= 1) { const n = Math.floor(acc); acc -= n; set(value + n); }
    if (value >= max) { stop(); return; }
    raf = requestAnimationFrame(tick);
  }
  function start() { if (playing) return; if (value >= max) set(min); playing = true; lastT = 0; acc = 0; play.textContent = '⏸'; play.setAttribute('aria-label', 'Pause time-lapse'); if (motionOK) raf = requestAnimationFrame(tick); else { const id = setInterval(() => { if (!playing) { clearInterval(id); return; } set(value + 4 * speed); if (value >= max) stop(); }, 250); } }
  function stop() { playing = false; if (raf) cancelAnimationFrame(raf); raf = 0; play.textContent = '▶'; play.setAttribute('aria-label', 'Play time-lapse'); }
  play.addEventListener('click', () => (playing ? stop() : start()));
  spd.addEventListener('click', () => { speed = speed === 1 ? 4 : speed === 4 ? 16 : 1; spd.textContent = '×' + speed; });
  range.addEventListener('input', () => { stop(); set(+range.value); });
  live.addEventListener('click', () => { stop(); set(max); });
  x.addEventListener('click', () => { stop(); if (opts.onClose) opts.onClose(); });
  caption();
  return {
    get value() { return value; }, min, max,
    set: (v) => { stop(); set(v); },
    step: (dir, n) => { stop(); set(value + dir * (n || 1)); },
    stop, start,
    isLatest: () => value >= max,
  };
}
