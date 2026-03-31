// Base layout CSS — restored from pre-modular-split monolith
// These rules were lost during the ES module refactor (commit fac1cd9)
export const BASE_CSS = `
* { margin: 0; padding: 0; box-sizing: border-box; }
html { height: 100%; overflow: hidden; }
body {
  background: var(--bg); color: var(--text);
  font-family: 'JetBrains Mono', 'SF Mono', 'Fira Code', monospace;
  height: 100vh; height: 100dvh; overflow: hidden;
  display: flex; flex-direction: column;
}
#app-shell { display: flex; flex-direction: column; height: 100vh; height: 100dvh; overflow: hidden; }
#header { flex-shrink: 0; padding: 12px 20px 8px; }
#content { flex: 1; min-height: 0; overflow: hidden; padding: 0 20px; }
#footer { flex-shrink: 0; padding: 3px 20px 7px; margin-top: -2px; }
.nav-link {
  font-size: 10px; color: var(--text4); text-decoration: none;
  padding: 4px 12px; border-radius: 4px;
  display: inline-flex; align-items: center; justify-content: center;
  background: var(--bg2); border: 1px solid var(--border);
  cursor: pointer;
}
.nav-link:hover { color: var(--amber); border-color: var(--amber); }
.nav-link.active { color: var(--amber); border-color: var(--amber); background: color-mix(in srgb, var(--amber) 7%, transparent); }
.search-bar { display: flex; gap: 4px; align-items: center; }
.search-bar input { background: var(--bg2); border: 1px solid var(--border); border-radius: 4px; color: var(--text); font-family: inherit; font-size: 10px; padding: 4px 10px; width: 220px; outline: none; transition: border-color 0.2s; }
.search-bar input:focus { border-color: var(--amber); }
.search-bar input::placeholder { color: var(--text3); font-style: italic; }
.search-bar button { font-size: 16px; color: var(--text4); background: var(--bg2); border: 1px solid var(--border); border-radius: 4px; padding: 2px 10px; cursor: pointer; font-family: inherit; line-height: 1; }
.search-bar button:hover { color: var(--amber); border-color: var(--amber); }
.search-result-item { padding: 10px 12px; border-bottom: 1px solid var(--border); cursor: pointer; transition: background 0.15s; }
.search-result-item:hover { background: var(--bg2); }
.search-result-name { font-size: 12px; font-weight: 700; color: var(--heading-color); }
.search-result-file { font-size: 9px; color: var(--text3); margin-top: 2px; }
.search-result-snippet { font-size: 10px; color: var(--text2); margin-top: 6px; line-height: 1.5; max-height: 60px; overflow: hidden; padding: 6px 8px; background: var(--bg2); border-radius: 4px; border-left: 2px solid var(--border); white-space: pre-wrap; word-break: break-word; }
.search-result-score { font-size: 8px; color: var(--text3); margin-top: 3px; }
.search-clear-link { font-size: 9px; color: var(--amber); cursor: pointer; margin-left: 6px; }
.search-clear-link:hover { text-decoration: underline; }
@keyframes spark-in {
  0% { transform: scale(0); opacity: 0; }
  40% { transform: scale(1.3); opacity: 1; }
  60% { transform: scale(1); opacity: 1; }
  80% { transform: scale(1.1); opacity: 1; fill: var(--bg3); }
  100% { transform: scale(0); opacity: 0; }
}
.logo-spark-active .logo-spark { animation: spark-in 0.6s ease-out forwards; }
.logo-spark-active .logo-spark:nth-child(1) { animation-delay: 0s; }
.logo-spark-active .logo-spark:nth-child(2) { animation-delay: 0.15s; }
.logo-spark-active .logo-spark:nth-child(3) { animation-delay: 0.3s; }
.logo-spark-active .logo-spark:nth-child(4) { animation-delay: 0.45s; }
.pp-header { display: flex; align-items: flex-end; margin-bottom: 16px; }
.pp-header h1 { font-size: 28px; font-weight: 700; color: var(--heading-color); letter-spacing: -0.03em; }
.pp-subtitle { font-size: 11px; color: var(--text4); margin-top: 0px; }
.pp-sync { font-size: 9px; color: var(--text3); }
.srht-link { color: var(--text4); text-decoration: none; transition: color 0.2s; }
.srht-link:hover { color: var(--amber); }
.claude-spinner { display: inline-block; width: 13px; text-align: center; font-weight: bold; line-height: 13px; vertical-align: middle; }
.pp-stats { display: flex; gap: 18px; margin-top: 8px; align-items: baseline; flex-wrap: nowrap; margin-left: 18px; overflow-x: auto; }
.pp-stat { display: flex; align-items: baseline; gap: 5px; white-space: nowrap; flex-shrink: 0; }
.pp-stat-clickable { cursor: pointer; border-bottom: 1px dotted var(--border); padding-bottom: 1px; }
.pp-stat-clickable:hover .pp-stat-value { filter: brightness(1.3); }
.pp-stat-value { font-size: 14px; font-weight: 700; }
.pp-stat-label { font-size: 9px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.04em; }
.pp-stat-sub { font-size: 10px; color: var(--text3); margin-left: 2px; }
.pp-stat-sep { color: var(--border); font-size: 12px; user-select: none; opacity: 0.5; }
.pp-progress { display: flex; align-items: center; gap: 8px; }
.pp-progress-bar { width: 80px; height: 4px; background: var(--border); border-radius: 2px; overflow: hidden; }
.pp-progress-fill { height: 100%; border-radius: 2px; transition: width .3s; }
.pp-progress-pct { font-size: 10px; color: var(--text2); font-weight: 600; }
@keyframes node-pulse { 0%,100% { opacity: 0.3; } 50% { opacity: 0.7; } }
@keyframes proven-glow { 0%,100% { opacity: 0.35; } 50% { opacity: 1; } }
@keyframes node-spin-color { 0% { fill: #FF4444; } 17% { fill: #FF8822; } 33% { fill: #FFCC00; } 50% { fill: #22DD77; } 67% { fill: #3399FF; } 83% { fill: #AA55FF; } 100% { fill: #FF4444; } }
@keyframes node-glow-rainbow { 0% { stroke: #FF4444; filter: drop-shadow(0 0 43px #FF4444); } 17% { stroke: #FF8822; filter: drop-shadow(0 0 43px #FF8822); } 33% { stroke: #FFCC00; filter: drop-shadow(0 0 43px #FFCC00); } 50% { stroke: #22DD77; filter: drop-shadow(0 0 43px #22DD77); } 67% { stroke: #3399FF; filter: drop-shadow(0 0 43px #3399FF); } 83% { stroke: #AA55FF; filter: drop-shadow(0 0 43px #AA55FF); } 100% { stroke: #FF4444; filter: drop-shadow(0 0 43px #FF4444); } }
@keyframes rainbow-flow { 0%,100% { opacity: 0.7; } 50% { opacity: 1.0; } }

/* === Logo Tooltip === */
.logo-wrap { position: relative; cursor: pointer; flex-shrink: 0; color: light-dark(#111, #eee); }
@keyframes rainbow-border {
  0% { border-color: var(--red); }
  16% { border-color: var(--coral); }
  33% { border-color: var(--amber); }
  50% { border-color: var(--green); }
  66% { border-color: var(--blue); }
  83% { border-color: var(--purple); }
  100% { border-color: var(--red); }
}
@keyframes rainbow-border-subtle {
  0% { border-color: color-mix(in srgb, var(--red) 33%, transparent); }
  16% { border-color: color-mix(in srgb, var(--coral) 33%, transparent); }
  33% { border-color: color-mix(in srgb, var(--amber) 33%, transparent); }
  50% { border-color: color-mix(in srgb, var(--green) 33%, transparent); }
  66% { border-color: color-mix(in srgb, var(--blue) 33%, transparent); }
  83% { border-color: color-mix(in srgb, var(--purple) 33%, transparent); }
  100% { border-color: color-mix(in srgb, var(--red) 33%, transparent); }
}
.logo-tooltip {
  display: none; position: absolute; top: 100%; left: 0; z-index: 1000;
  margin-top: 10px; width: 520px; max-height: calc(100vh - 120px); overflow-y: auto;
  background: var(--bg1); border: 3px solid var(--amber); border-radius: 10px;
  padding: 20px 24px; font-size: 11.5px; line-height: 1.65; color: var(--text);
  box-shadow: var(--modal-shadow);
  animation: rainbow-border 12s linear infinite;
}
.logo-tooltip.visible { display: block; }
.logo-tooltip strong { color: var(--heading-color); }
.logo-tooltip p { margin-bottom: 12px; }
.logo-tooltip p:last-child { margin-bottom: 0; }
.tooltip-close { position: sticky; top: 0; float: right; font-size: 14px; color: var(--text3); cursor: pointer; background: var(--bg1); border: 2px solid var(--border3); border-radius: 50%; width: 28px; height: 28px; display: flex; align-items: center; justify-content: center; font-family: inherit; z-index: 1; line-height: 1; }
.tooltip-close:hover { color: var(--text); border-color: var(--text2); }
.strachey-wrap { position: relative; display: inline; cursor: pointer; }
.strachey-dots { color: var(--text3); letter-spacing: 2px; }
.strachey-dots:hover { color: var(--text2); }
.strachey-tooltip {
  display: none; position: absolute; top: 100%; left: 50%; transform: translateX(-50%); z-index: 1000;
  margin-top: 10px; width: 520px;
  background: var(--bg1); border: 3px solid var(--amber); border-radius: 10px;
  padding: 20px 24px; font-size: 11.5px; line-height: 1.65; color: var(--text);
  box-shadow: var(--modal-shadow);
  animation: rainbow-border 12s linear infinite;
  font-style: italic;
}
.strachey-tooltip.visible { display: block; }
.strachey-tooltip .strachey-attr { font-style: normal; margin-top: 12px; color: var(--text2); }
.strachey-tooltip .strachey-attr a { color: var(--text2); text-decoration: none; border-bottom: 1px solid var(--border); }
/* === Stickbug Speech Bubble === */
.stickbug-speech {
  position: absolute; bottom: calc(100% + 25px); right: 228px; z-index: 11;
  background: var(--bg1); color: var(--amber); border: 1px solid var(--amber);
  border-radius: 12px; padding: 6px 12px; font-size: 10px; font-weight: 600;
  text-decoration: none; white-space: nowrap; pointer-events: auto;
  box-shadow: 0 2px 8px rgba(0,0,0,0.4);
}
.stickbug-speech:hover { background: color-mix(in srgb, var(--warning-text) 13%, transparent); color: var(--amber); }
.stickbug-speech:hover::before { display: none; }
.stickbug-speech::before {
  content: ''; position: absolute; top: -6px; right: 20px;
  width: 0; height: 0; border-left: 6px solid transparent;
  border-right: 6px solid transparent; border-bottom: 6px solid var(--amber);
}

/* === Alffa Video Popup === */
.alffa-wrap { cursor: pointer; display: inline-flex; }
.alffa-video-popup {
  display: none; position: fixed; z-index: 1000;
  width: 533px; aspect-ratio: 4/3;
  background: var(--bg); border: 3px solid var(--amber); border-radius: 10px;
  overflow: hidden; box-shadow: var(--modal-shadow);
  animation: rainbow-border 12s linear infinite;
}
.alffa-video-popup.visible { display: block; }
#alffa-video-content, #wheeler-video-content { width: 100%; height: 100%; }
#alffa-video-content iframe, #wheeler-video-content iframe { width: 100%; height: 100%; border: none; }
.alffa-video-close {
  position: absolute; top: 8px; right: 8px; z-index: 1001;
  width: 30px; height: 30px; border-radius: 50%;
  background: var(--overlay-bg); border: 2px solid var(--text3); color: var(--text);
  font-size: 14px; display: flex; align-items: center; justify-content: center;
  cursor: pointer; line-height: 1;
}
.alffa-video-close:hover { border-color: var(--text); color: var(--heading-color); }

/* === Graph View CSS === */
.header { display: flex; justify-content: space-between; align-items: baseline; margin-bottom: 16px; }
h1 { font-size: 28px; font-weight: 700; color: var(--heading-color); letter-spacing: -0.03em; }
.subtitle { font-size: 11px; color: var(--text4); margin-top: 4px; }
.last-sync { font-size: 9px; color: var(--text3); margin-top: 4px; }

.stats { display: grid; grid-template-columns: repeat(6, 1fr); gap: 8px; margin-bottom: 20px; }
.stat { background: var(--bg1); border-radius: 6px; padding: 10px 8px; text-align: center; border: 1px solid var(--border); }
.stat-value { font-size: 22px; font-weight: 700; }
.stat-label { font-size: 10px; color: var(--text4); text-transform: uppercase; letter-spacing: 0.05em; margin-top: 2px; }

.main-3col { display: grid; grid-template-columns: 1fr 386px; gap: 12px; height: 100%; overflow: hidden; }
.right-sidebar { display: flex; flex-direction: column; gap: 12px; overflow-y: auto; min-height: 0; }
.lessons-panel { background: var(--bg1); border-radius: 8px; border: 1px solid var(--bg2); padding: 12px; overflow-y: auto; flex: 1; min-height: 0; }
.panel-title { font-size: 10px; color: var(--text3); font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 10px; border-bottom: 1px solid var(--border); padding-bottom: 6px; }
.graph-wrap { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); overflow: auto; -webkit-overflow-scrolling: touch; min-height: 0; }
.graph-wrap::-webkit-scrollbar { width: 4px; height: 4px; }
.graph-wrap::-webkit-scrollbar-track { background: transparent; }
.graph-wrap::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
.graph-wrap svg { width: 100%; min-width: 320px; display: block; }
.detail-panel { background: var(--bg1); border-radius: 8px; border: 1px solid var(--border); flex-shrink: 0; overflow-y: auto; max-height: 100%; }
.sidebar-mascot { position: fixed; bottom: 32px; right: 0; width: 386px; pointer-events: none; z-index: 0; display: flex; justify-content: center; }
.sidebar-mascot svg { width: 160%; max-width: none; display: block; height: auto; opacity: 0.85; }
.detail-panel::-webkit-scrollbar { width: 4px; }
.detail-panel::-webkit-scrollbar-track { background: transparent; }
.detail-panel::-webkit-scrollbar-thumb { background: var(--border3); border-radius: 2px; }
.detail-empty { padding: 16px; color: var(--text3); font-size: 10px; text-align: center; font-style: italic; height: 100%; display: flex; align-items: center; justify-content: center; }

/* Detail panel — unified type scale: 13px name, 10px body, 8px labels */
.detail-content { padding: 12px; font-size: 10px; color: var(--text); line-height: 1.5; }
.detail-content a { color: var(--amber); text-decoration: none; }
.detail-content a:hover { text-decoration: underline; }

/* Header: icon + name + phase badge on one line */
.detail-header { display: flex; align-items: baseline; gap: 6px; margin-bottom: 6px; }
.detail-header-icon { font-size: 13px; flex-shrink: 0; }
.detail-name { font-size: 13px; font-weight: 700; color: var(--heading-color); flex: 1; }
.detail-badge { font-size: 8px; padding: 2px 5px; border-radius: 3px; font-weight: 600; letter-spacing: 0.03em; flex-shrink: 0; }

/* Meta: status, difficulty, sorrys, file — all inline */
.detail-meta { display: flex; flex-wrap: wrap; gap: 8px; color: var(--text3); font-size: 10px; margin-bottom: 8px; }
.detail-meta .v { color: var(--text); }

/* Integrity bar: thin 4px strip, no labels */
.detail-integrity { height: 4px; background: var(--bg2); border-radius: 2px; overflow: hidden; margin-bottom: 8px; }
.detail-integrity-fill { height: 100%; border-radius: 2px; transition: width 0.3s; }

/* Sections: one consistent title style */
.detail-section { margin-bottom: 10px; }
.detail-section-title { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; color: var(--text3); margin-bottom: 4px; }

/* Narrative: primary prose block with subtle left border */
.detail-narrative { font-size: 10px; line-height: 1.6; color: var(--text); padding: 8px 10px; border-left: 2px solid var(--border3); margin-bottom: 8px; }

/* Description: secondary muted prose */
.detail-desc { font-size: 10px; line-height: 1.6; color: var(--text2); margin-bottom: 8px; }

/* Dependencies: compact clickable lists */
.detail-dep { font-size: 10px; color: var(--text2); display: flex; align-items: center; gap: 4px; padding: 1px 0; }
.detail-dep a { color: var(--text2); text-decoration: none; }
.detail-dep a:hover { color: var(--amber); }

/* Sorry items: compact, name + desc only */
.detail-sorry { padding: 3px 0; border-bottom: 1px solid var(--border); }
.detail-sorry:last-child { border-bottom: none; }
.detail-sorry-name { font-size: 10px; color: var(--text); font-weight: 600; }
.detail-sorry-desc { font-size: 10px; color: var(--text3); margin-top: 1px; }
.detail-goal-state { margin-top: 4px; }
.detail-goal-state-label { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.06em; color: var(--cyan); margin-bottom: 2px; }
.detail-goal-state-code { font-family: 'Berkeley Mono', 'JetBrains Mono', monospace; font-size: 10px; line-height: 1.5; color: var(--text); background: var(--bg); border-left: 3px solid var(--cyan); padding: 6px 10px; margin: 0; white-space: pre-wrap; word-break: break-all; max-height: 160px; overflow-y: auto; border-radius: 0 4px 4px 0; }

/* References: small type tags */
.detail-ref { display: flex; align-items: baseline; gap: 5px; padding: 2px 0; font-size: 10px; }
.detail-ref-tag { font-size: 8px; padding: 1px 4px; border-radius: 2px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.02em; flex-shrink: 0; color: var(--text3); background: var(--bg2); }

/* Documentation prose */
.detail-doc { font-size: 10px; line-height: 1.6; color: var(--text); }

/* Proof Replay */
.proof-replay-step { display: flex; align-items: baseline; gap: 6px; padding: 2px 0; font-size: 10px; }
.proof-replay-num { color: var(--text3); font-size: 8px; font-weight: 600; min-width: 14px; text-align: right; flex-shrink: 0; }
.proof-replay-tactic { font-family: 'Berkeley Mono', 'JetBrains Mono', monospace; font-size: 10px; color: var(--cyan); word-break: break-all; }
.proof-replay-src { font-size: 7px; padding: 1px 4px; border-radius: 2px; background: var(--bg2); color: var(--text3); flex-shrink: 0; white-space: nowrap; }

/* Attempt Timeline */
.attempt-timeline { display: flex; flex-wrap: wrap; gap: 4px; align-items: center; }
.attempt-entry { display: flex; flex-direction: column; align-items: center; gap: 1px; padding: 3px 5px; border-radius: 3px; background: var(--bg); border: 1px solid var(--border); font-size: 8px; min-width: 32px; }
.attempt-entry.success { border-color: color-mix(in srgb, var(--green) 40%, transparent); }
.attempt-entry.fail { border-color: color-mix(in srgb, var(--red) 40%, transparent); }
.attempt-entry.partial { border-color: color-mix(in srgb, var(--amber) 40%, transparent); }
.attempt-card { padding: 6px 8px; margin-bottom: 4px; border-radius: 4px; background: color-mix(in srgb, var(--bg2) 60%, transparent); }
.attempt-card-header { display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
.attempt-journal-link { font-size: 10px; font-weight: 600; color: var(--cyan); text-decoration: none; cursor: pointer; }
.attempt-journal-link:hover { text-decoration: underline; color: var(--link-hover, var(--cyan)); }
.attempt-result-badge { font-size: 9px; font-weight: 600; }
.attempt-card-strategy { font-size: 9px; color: var(--text2); margin-top: 3px; line-height: 1.4; }
.attempt-card-reason { font-size: 9px; color: var(--red); margin-top: 2px; font-style: italic; opacity: 0.85; }
.attempt-session { font-weight: 600; color: var(--text2); }
.attempt-icon { font-size: 10px; }
.attempt-approach { font-size: 7px; color: var(--text3); max-width: 60px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; text-align: center; }

/* Critical Path Chain */
.critical-chain { display: flex; flex-wrap: wrap; gap: 2px; align-items: center; font-size: 9px; }
.critical-chain-node { padding: 2px 5px; border-radius: 3px; background: var(--bg); border: 1px solid var(--border); color: var(--text2); cursor: pointer; white-space: nowrap; }
.critical-chain-node:hover { color: var(--amber); border-color: var(--amber); }
.critical-chain-node.is-target { border-color: var(--pink); color: var(--pink); font-weight: 600; }
.critical-chain-arrow { color: var(--text3); font-size: 8px; }
.critical-chain-hops { font-size: 8px; color: var(--text3); margin-left: 4px; }

/* Similar Sorrys */
.similar-sorry-link { font-size: 10px; color: var(--text2); cursor: pointer; display: inline-block; padding: 1px 0; }
.similar-sorry-link:hover { color: var(--amber); }
.similar-sorry-shared { font-size: 8px; color: var(--text3); margin-left: 4px; }

/* Dead-end Summary */
.dead-end-item { font-size: 10px; color: var(--text3); padding: 2px 0; display: flex; gap: 4px; align-items: baseline; }
.dead-end-tactic { font-family: 'Berkeley Mono', 'JetBrains Mono', monospace; color: var(--red); font-size: 10px; flex-shrink: 0; }
.dead-end-reason { font-size: 9px; color: var(--text3); overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }

/* Difficulty Gauge */
.difficulty-gauge { display: flex; gap: 8px; align-items: center; }
.difficulty-label { font-size: 10px; padding: 3px 8px; border-radius: 3px; font-weight: 600; text-align: center; min-width: 60px; }
.difficulty-label.rated { background: var(--bg); border: 1px solid var(--border); }
.difficulty-label.measured { background: var(--bg); border: 1px solid var(--border); }
.difficulty-vs { font-size: 8px; color: var(--text3); }
.difficulty-verdict { font-size: 9px; font-weight: 600; margin-left: 4px; }
.difficulty-verdict.accurate { color: var(--green); }
.difficulty-verdict.over { color: var(--amber); }
.difficulty-verdict.under { color: var(--red); }

/* Millennium special box */
.millennium-box { margin-top: 8px; padding: 8px 10px; border-radius: 4px; background: color-mix(in srgb, var(--pink) 7%, transparent); border: 1px solid color-mix(in srgb, var(--pink) 15%, transparent); font-size: 10px; color: var(--pink); line-height: 1.5; }

.legend { display: flex; gap: 14px; flex-wrap: wrap; margin-top: 12px; margin-bottom: 4px; justify-content: center; padding: 0 16px; }
.legend-item { display: flex; align-items: center; gap: 4px; font-size: 10px; color: var(--text3); }
.legend-dot { width: 7px; height: 7px; border-radius: 50%; display: inline-block; }
.legend-ms { width: 12px; height: 7px; border-radius: 2px; border: 1px dashed color-mix(in srgb, var(--pink) 53%, transparent); display: inline-block; }

.critical-path { margin-top: 16px; }
.cp-title { font-size: 10px; color: var(--text3); font-weight: 600; text-transform: uppercase; letter-spacing: 0.08em; margin-bottom: 8px; }
.cp-items { display: flex; gap: 2px; align-items: center; flex-wrap: wrap; }
.cp-node { font-size: 9px; padding: 3px 6px; border-radius: 3px; font-weight: 600; white-space: nowrap; }
.cp-arrow { color: var(--border3); font-size: 10px; }

.modal-overlay { display:none; position:fixed; top:0; left:0; width:100%; height:100%; background:var(--overlay-bg); z-index:100; align-items:center; justify-content:center; }
.modal-content { background:var(--bg1); border:2px solid var(--border3); border-radius:10px; width:90%; max-width:800px; max-height:85vh; overflow-y:auto; padding:20px; position:relative; animation: rainbow-border-subtle 12s linear infinite; }
.modal-close { position:sticky; top:0; float:right; font-size:16px; color:var(--text3); cursor:pointer; background:var(--bg1); border:2px solid var(--border3); border-radius:50%; width:30px; height:30px; display:flex; align-items:center; justify-content:center; z-index:2; font-family:inherit; line-height:1; }
.modal-close:hover { color:var(--text); border-color:var(--text2); }
.lean-copy { font-size:12px; color:var(--text3); cursor:pointer; background:none; border:1px solid var(--border); padding:2px 6px; border-radius:3px; font-family:inherit; }
.lean-copy:hover { color:var(--green); border-color:var(--green); }
#lean-file-body pre { background:var(--bg2) !important; border-radius:6px; padding:16px; overflow-x:auto; color:var(--text) !important; }
#lean-file-body code { background:none !important; }
#lean-file-body .shiki { background:var(--bg2) !important; }
.phase-title-link:hover text { opacity:0.8; }
.phase-title-link:hover rect { opacity:1 !important; }
.lean-source { white-space:pre !important; overflow-x:auto; }
.lean-source pre { white-space:pre !important; }
.lean-source .shiki .comment, .lean-source span[style*="color:#6A737D"], .lean-source span[style*="color: #6A737D"] { color:#8b949e !important; }
.lean-file-header { display:flex; justify-content:space-between; align-items:center; margin-bottom:10px; padding-right:30px; }
.modal-body { font-size:11px; color:var(--text-dim); line-height:1.7; white-space:pre-wrap; }
.modal-body h1,.modal-body h2,.modal-body h3 { color:var(--heading-color); margin:12px 0 4px; }
#wheeler-essay-modal .modal-body { white-space:normal; }
#privacy-modal .modal-body { white-space:normal; }
#analytics-modal .modal-body { white-space:normal; }
#analytics-modal .modal-content { max-width:720px; }
.analytics-periods { display:flex; gap:4px; margin-bottom:14px; }
.analytics-periods button { font-size:9px; padding:3px 10px; border:1px solid var(--border); background:transparent; color:var(--text3); border-radius:3px; cursor:pointer; font-family:inherit; }
.analytics-periods button.active { border-color:var(--blue); color:var(--blue); background:rgba(69,136,232,0.1); }
.analytics-summary { display:flex; gap:16px; flex-wrap:wrap; margin-bottom:16px; }
.analytics-stat { background:var(--bg1); border:1px solid var(--border); border-radius:6px; padding:10px 14px; min-width:100px; }
.analytics-stat-val { font-size:18px; font-weight:700; color:var(--heading-color); }
.analytics-stat-label { font-size:9px; color:var(--text3); text-transform:uppercase; letter-spacing:0.05em; margin-top:2px; }
.analytics-chart { margin-bottom:16px; }
.analytics-chart canvas { width:100%; height:120px; display:block; }
.analytics-grid { display:grid; grid-template-columns:1fr 1fr; gap:12px; }
.analytics-table { width:100%; }
.analytics-table-title { font-size:10px; font-weight:600; color:var(--blue); text-transform:uppercase; letter-spacing:0.05em; margin-bottom:6px; }
.analytics-table table { width:100%; border-collapse:collapse; font-size:10px; }
.analytics-table td { padding:3px 0; border-bottom:1px solid var(--border); color:var(--text-dim); }
.analytics-table td:last-child { text-align:right; font-variant-numeric:tabular-nums; color:var(--text-bright); font-weight:600; }
.analytics-bar { display:inline-block; height:3px; background:var(--blue); border-radius:1px; margin-right:6px; vertical-align:middle; opacity:0.6; }
#wheeler-essay-modal h2 { margin:0 0 2px; }
#wheeler-essay-modal h3 { margin:0 0 4px; }
#wheeler-essay-modal p { margin:0 0 8px; }
#wheeler-essay-modal ol { margin-top:0; }
.bp-title { font-size:18px; color:var(--heading-color); font-weight:700; margin:0 0 8px; }
.bp-section { font-size:13px; color:var(--amber); font-weight:600; margin:16px 0 6px; text-transform:uppercase; letter-spacing:0.04em; }
.bp-text { font-size:11px; color:var(--text-dim); line-height:1.6; margin:2px 0; white-space:normal; }
.bp-bullet { font-size:11px; color:var(--text4); line-height:1.5; padding:2px 0 2px 12px; border-left:2px solid var(--border); margin:2px 0; white-space:normal; }
.bp-bullet .bp-name { color:var(--cyan); font-size:10px; }
.bp-inline { color:var(--cyan); font-size:10px; background:var(--bg2); padding:1px 3px; border-radius:2px; }
.bp-spacer { height:6px; }
.bp-divider { border-top:1px solid var(--border); margin:16px 0; }
.bp-decl { margin:10px 0; padding:10px 12px; background:var(--bg); border-radius:6px; border-left:3px solid var(--border); }
.bp-decl-open { border-left-color:var(--amber); }
.bp-decl-head { display:flex; align-items:center; gap:8px; margin-bottom:6px; flex-wrap:wrap; }
.bp-kind { font-size:9px; font-weight:700; text-transform:uppercase; letter-spacing:0.04em; }
.bp-decl-name { font-size:13px; font-weight:600; color:var(--heading-color); font-family:monospace; }
.bp-proved { font-size:8px; padding:2px 6px; border-radius:3px; background:color-mix(in srgb, var(--phase-4) 13%, transparent); color:var(--phase-4); font-weight:600; }
.bp-sorry { font-size:8px; padding:2px 6px; border-radius:3px; background:color-mix(in srgb, var(--phase-2) 13%, transparent); color:var(--phase-2); font-weight:600; }
.bp-complete { font-size:8px; padding:2px 6px; border-radius:3px; background:color-mix(in srgb, var(--gray) 13%, transparent); color:var(--text2); font-weight:600; }
.bp-doc { font-size:11px; color:var(--text-dim); line-height:1.5; margin:4px 0; white-space:normal; }
.bp-doc-detail { font-size:10px; color:var(--text2); margin:4px 0; }
.bp-sig { font-size:10px; color:var(--text); background:var(--code-block-bg); padding:8px 10px; border-radius:4px; overflow-x:auto; line-height:1.5; margin:6px 0; white-space:pre-wrap; word-break:break-word; }
.bp-open-box { margin:6px 0; padding:8px 10px; background:color-mix(in srgb, var(--phase-2) 3%, transparent); border:1px solid color-mix(in srgb, var(--phase-2) 20%, transparent); border-radius:4px; }
.bp-diff { font-size:9px; font-weight:600; }
.bp-strategy { font-size:10px; color:var(--green); line-height:1.5; margin-top:4px; white-space:normal; opacity:0.8; }
.bp-ref { font-size:10px; color:var(--amber); line-height:1.4; margin-top:2px; white-space:normal; }
.bp-desc { font-size:10px; color:var(--text4); line-height:1.4; margin-top:2px; white-space:normal; }
.modal-body code { color:var(--green); background:var(--bg2); padding:1px 4px; border-radius:2px; }
.workflow { margin-top: 20px; padding: 12px 0; font-size: 10px; color: var(--text3); line-height: 1.6; }
.workflow .wf-label { color: var(--text3); font-weight: 600; }

.loading { text-align: center; padding: 60px; color: var(--text3); }
.error { text-align: center; padding: 60px; color: var(--red); }

/* === Live View CSS === */
.live-container { width: 100%; height: 100%; display: flex; flex-direction: column; overflow: hidden; }

.main { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; height: 100%; overflow: hidden; position: relative; flex: 1; min-height: 0; }
.left-col { display: flex; flex-direction: column; gap: 12px; min-height: 0; overflow: hidden; }
.right-col { display: flex; flex-direction: column; gap: 12px; min-height: 0; overflow: hidden; }

/* === Ant Swarm Animation === */
/* Path: start(title) → bite(5h bar) → deposit(ctx bar end) → bite → deposit → exit(title) */
/* CSS vars set by JS: --ant-start, --ant-bite, --ant-deposit, --ant-bite-y, --ant-deposit-y */
.ant-trail { position: fixed; top: 0; left: 0; right: 0; height: 0; pointer-events: none; z-index: 50; }
.ant { position: absolute; top: -10px; line-height: 1; opacity: 0; will-change: opacity, transform; }
.ant-1, .ant-2, .ant-3 { animation: none; }
.ants-active .ant-1 { animation: ant1 120s linear 1 forwards; }
.ants-active .ant-2 { animation: ant2 130s linear 15s 1 forwards; }
.ants-active .ant-3 { animation: ant3 115s linear 35s 1 forwards; }
.ant-svg { width: 16px; height: 10px; display: block; }
.ant-svg .ant-legs-l { animation: legs-walk-l 0.2s linear infinite; transform-origin: center; }
.ant-svg .ant-legs-r { animation: legs-walk-r 0.2s linear infinite; transform-origin: center; }
.ant-cargo { position: absolute; top: -1px; left: 5px; width: 5px; height: 4px; background: var(--ant-cargo); border-radius: 1px; opacity: 0; }
.ant-1 .ant-cargo, .ant-2 .ant-cargo, .ant-3 .ant-cargo { animation: none; }
.ants-active .ant-1 .ant-cargo { animation: cargo1 120s linear 1 forwards; }
.ants-active .ant-2 .ant-cargo { animation: cargo2 130s linear 15s 1 forwards; }
.ants-active .ant-3 .ant-cargo { animation: cargo3 115s linear 35s 1 forwards; }

@keyframes legs-walk-l { 0%,100% { transform: rotate(-15deg); } 50% { transform: rotate(15deg); } }
@keyframes legs-walk-r { 0%,100% { transform: rotate(15deg); } 50% { transform: rotate(-15deg); } }

/* BY = var(--ant-bite-y, 18px), DY = var(--ant-deposit-y, 18px) — vertical position of bars */
/* ── Ant 1 (120s) — steady, moderate wobble ── */
/* rotate() is FIRST = applied last in screen space, so it rotates the already-flipped ant */
/* negative = head tilts down, positive = head tilts up */
/* Bite: dive to bar → chomp → pull chunk below bar → climb back carrying chunk */
/* Drop: dive to bar → push chunk below bar → release → climb back empty */
@keyframes ant1 {
  0%    { left:var(--ant-start,71%); opacity:0; transform:rotate(0deg) scaleX(1) translate(0,0); }
  0.8%  { left:var(--ant-start,71%); opacity:1; transform:rotate(0deg) scaleX(1) translate(0,0); }
  2%    { left:65%; opacity:1; transform:rotate(-6deg) scaleX(1) translate(0,3px); }
  3.5%  { left:58%; opacity:1; transform:rotate(8deg) scaleX(1) translate(0,-4px); }
  5%    { left:51%; opacity:1; transform:rotate(-8deg) scaleX(1) translate(0,5px); }
  6.5%  { left:44%; opacity:1; transform:rotate(6deg) scaleX(1) translate(0,-3px); }
  8%    { left:37%; opacity:1; transform:rotate(-10deg) scaleX(1) translate(0,6px); }
  9.5%  { left:30%; opacity:1; transform:rotate(4deg) scaleX(1) translate(0,-2px); }
  10.5% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-25deg) scaleX(1) translate(0,4px); }
  11.2% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-80deg) scaleX(1) translate(0,var(--ant-bite-y,18px)); }
  11.8% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-80deg) scaleX(1) translate(0,var(--ant-bite-y,18px)) scale(1.25); }
  12.1% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-85deg) scaleX(1) translate(0,calc(var(--ant-bite-y,18px) + 16px)) scale(1.1); }
  12.5% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-70deg) scaleX(1) translate(0,calc(var(--ant-bite-y,18px) + 12px)); }
  12.8% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,calc(var(--ant-bite-y,18px) + 10px)); }
  13.4% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-40deg) scaleX(-1) translate(0,calc(var(--ant-bite-y,18px) + 4px)); }
  14%   { left:var(--ant-bite,21%); opacity:1; transform:rotate(70deg) scaleX(-1) translate(0,4px); }
  15.2% { left:30%; opacity:1; transform:rotate(8deg) scaleX(-1) translate(0,-5px); }
  16.5% { left:40%; opacity:1; transform:rotate(-7deg) scaleX(-1) translate(0,4px); }
  18%   { left:50%; opacity:1; transform:rotate(6deg) scaleX(-1) translate(0,-3px); }
  19.5% { left:60%; opacity:1; transform:rotate(-8deg) scaleX(-1) translate(0,5px); }
  21%   { left:70%; opacity:1; transform:rotate(7deg) scaleX(-1) translate(0,-4px); }
  22.5% { left:80%; opacity:1; transform:rotate(-6deg) scaleX(-1) translate(0,3px); }
  23.5% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-25deg) scaleX(-1) translate(0,-2px); }
  24.2% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,var(--ant-deposit-y,18px)); }
  24.6% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-85deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 14px)) scale(1.15); }
  25%   { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 10px)); }
  25.5% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-50deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 4px)); }
  26%   { left:var(--ant-deposit,86%); opacity:1; transform:rotate(70deg) scaleX(-1) translate(0,-3px); }
  26.3% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(0deg) scaleX(1) translate(0,-3px); }
  28%   { left:var(--ant-start,71%); opacity:1; transform:rotate(-4deg) scaleX(1) translate(0,2px); }
  28.5% { left:var(--ant-start,71%); opacity:0; transform:rotate(0deg) scaleX(1) translate(0,0); }
  100%  { left:var(--ant-start,71%); opacity:0; }
}
@keyframes cargo1 {
  0%,12.1% { opacity:0; } 12.5% { opacity:1; } 23.5% { opacity:1; } 24.6% { opacity:0; }
  100% { opacity:0; }
}

/* ── Ant 2 (130s) — nervous, pauses mid-stride ── */
@keyframes ant2 {
  0%    { left:var(--ant-start,71%); opacity:0; transform:rotate(0deg) scaleX(1) translate(0,0); }
  0.7%  { left:var(--ant-start,71%); opacity:1; transform:rotate(0deg) scaleX(1) translate(0,0); }
  2%    { left:63%; opacity:1; transform:rotate(10deg) scaleX(1) translate(0,-5px); }
  3.5%  { left:56%; opacity:1; transform:rotate(-8deg) scaleX(1) translate(0,4px); }
  4.5%  { left:55%; opacity:1; transform:rotate(2deg) scaleX(1) translate(0,1px); }
  5.5%  { left:48%; opacity:1; transform:rotate(8deg) scaleX(1) translate(0,-4px); }
  7%    { left:40%; opacity:1; transform:rotate(-9deg) scaleX(1) translate(0,5px); }
  8%    { left:39%; opacity:1; transform:rotate(-5deg) scaleX(1) translate(0,3px); }
  9.5%  { left:31%; opacity:1; transform:rotate(6deg) scaleX(1) translate(0,-3px); }
  11%   { left:var(--ant-bite,20%); opacity:1; transform:rotate(-25deg) scaleX(1) translate(0,4px); }
  11.7% { left:var(--ant-bite,20%); opacity:1; transform:rotate(-80deg) scaleX(1) translate(0,var(--ant-bite-y,18px)); }
  12.3% { left:var(--ant-bite,20%); opacity:1; transform:rotate(-80deg) scaleX(1) translate(0,var(--ant-bite-y,18px)) scale(1.25); }
  12.6% { left:var(--ant-bite,20%); opacity:1; transform:rotate(-85deg) scaleX(1) translate(0,calc(var(--ant-bite-y,18px) + 18px)) scale(1.1); }
  13%   { left:var(--ant-bite,20%); opacity:1; transform:rotate(-70deg) scaleX(1) translate(0,calc(var(--ant-bite-y,18px) + 14px)); }
  13.3% { left:var(--ant-bite,20%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,calc(var(--ant-bite-y,18px) + 12px)); }
  13.8% { left:var(--ant-bite,20%); opacity:1; transform:rotate(-45deg) scaleX(-1) translate(0,calc(var(--ant-bite-y,18px) + 5px)); }
  14.3% { left:var(--ant-bite,20%); opacity:1; transform:rotate(65deg) scaleX(-1) translate(0,3px); }
  15.5% { left:28%; opacity:1; transform:rotate(8deg) scaleX(-1) translate(0,-5px); }
  17%   { left:37%; opacity:1; transform:rotate(-7deg) scaleX(-1) translate(0,4px); }
  18%   { left:38%; opacity:1; transform:rotate(4deg) scaleX(-1) translate(0,-2px); }
  19.5% { left:48%; opacity:1; transform:rotate(-8deg) scaleX(-1) translate(0,5px); }
  21%   { left:58%; opacity:1; transform:rotate(7deg) scaleX(-1) translate(0,-4px); }
  22.5% { left:67%; opacity:1; transform:rotate(-7deg) scaleX(-1) translate(0,4px); }
  24%   { left:77%; opacity:1; transform:rotate(6deg) scaleX(-1) translate(0,-3px); }
  25.5% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-25deg) scaleX(-1) translate(0,3px); }
  26.2% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,var(--ant-deposit-y,18px)); }
  26.6% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-85deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 16px)) scale(1.15); }
  27%   { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 10px)); }
  27.5% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-45deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 4px)); }
  28%   { left:var(--ant-deposit,86%); opacity:1; transform:rotate(65deg) scaleX(-1) translate(0,-3px); }
  28.3% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(0deg) scaleX(1) translate(0,-3px); }
  30%   { left:var(--ant-start,71%); opacity:1; transform:rotate(-4deg) scaleX(1) translate(0,2px); }
  30.5% { left:var(--ant-start,71%); opacity:0; transform:rotate(0deg) scaleX(1) translate(0,0); }
  100%  { left:var(--ant-start,71%); opacity:0; }
}
@keyframes cargo2 {
  0%,12.6% { opacity:0; } 13% { opacity:1; } 25.5% { opacity:1; } 26.6% { opacity:0; }
  100% { opacity:0; }
}

/* ── Ant 3 (115s) — wanderer, biggest vertical drift ── */
@keyframes ant3 {
  0%    { left:var(--ant-start,71%); opacity:0; transform:rotate(0deg) scaleX(1) translate(0,0); }
  1%    { left:var(--ant-start,71%); opacity:1; transform:rotate(0deg) scaleX(1) translate(0,0); }
  3%    { left:61%; opacity:1; transform:rotate(12deg) scaleX(1) translate(0,-6px); }
  5%    { left:52%; opacity:1; transform:rotate(-10deg) scaleX(1) translate(0,5px); }
  7%    { left:44%; opacity:1; transform:rotate(8deg) scaleX(1) translate(0,-4px); }
  9%    { left:36%; opacity:1; transform:rotate(-12deg) scaleX(1) translate(0,6px); }
  11%   { left:28%; opacity:1; transform:rotate(10deg) scaleX(1) translate(0,-5px); }
  12.5% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-25deg) scaleX(1) translate(0,4px); }
  13.2% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-80deg) scaleX(1) translate(0,var(--ant-bite-y,18px)); }
  13.8% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-80deg) scaleX(1) translate(0,var(--ant-bite-y,18px)) scale(1.25); }
  14.1% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-85deg) scaleX(1) translate(0,calc(var(--ant-bite-y,18px) + 20px)) scale(1.1); }
  14.5% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-70deg) scaleX(1) translate(0,calc(var(--ant-bite-y,18px) + 14px)); }
  14.8% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,calc(var(--ant-bite-y,18px) + 10px)); }
  15.4% { left:var(--ant-bite,21%); opacity:1; transform:rotate(-35deg) scaleX(-1) translate(0,calc(var(--ant-bite-y,18px) + 4px)); }
  16%   { left:var(--ant-bite,21%); opacity:1; transform:rotate(75deg) scaleX(-1) translate(0,5px); }
  17.5% { left:32%; opacity:1; transform:rotate(12deg) scaleX(-1) translate(0,-6px); }
  19.5% { left:43%; opacity:1; transform:rotate(-10deg) scaleX(-1) translate(0,5px); }
  21.5% { left:53%; opacity:1; transform:rotate(8deg) scaleX(-1) translate(0,-4px); }
  23.5% { left:63%; opacity:1; transform:rotate(-12deg) scaleX(-1) translate(0,6px); }
  25.5% { left:74%; opacity:1; transform:rotate(10deg) scaleX(-1) translate(0,-5px); }
  27.5% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-25deg) scaleX(-1) translate(0,4px); }
  28.2% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,var(--ant-deposit-y,18px)); }
  28.6% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-85deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 18px)) scale(1.15); }
  29%   { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-80deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 12px)); }
  29.5% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(-40deg) scaleX(-1) translate(0,calc(var(--ant-deposit-y,18px) + 5px)); }
  30%   { left:var(--ant-deposit,86%); opacity:1; transform:rotate(70deg) scaleX(-1) translate(0,-4px); }
  30.3% { left:var(--ant-deposit,86%); opacity:1; transform:rotate(0deg) scaleX(1) translate(0,-4px); }
  32%   { left:var(--ant-start,71%); opacity:1; transform:rotate(-5deg) scaleX(1) translate(0,3px); }
  32.5% { left:var(--ant-start,71%); opacity:0; transform:rotate(0deg) scaleX(1) translate(0,0); }
  100%  { left:var(--ant-start,71%); opacity:0; }
}
@keyframes cargo3 {
  0%,14.1% { opacity:0; } 14.5% { opacity:1; } 27.5% { opacity:1; } 28.6% { opacity:0; }
  100% { opacity:0; }
}

.journal-panel { display: flex; flex-direction: column; gap: 0; background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; overflow-y: auto; min-height: 0; }
.journal-panel::-webkit-scrollbar { width: 4px; }
.journal-panel::-webkit-scrollbar-track { background: transparent; }
.journal-panel::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
.journal-header { padding: 12px 16px; border-bottom: 1px solid var(--border); font-size: 10px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: .06em; position: sticky; top: 0; background: var(--bg1); z-index: 1; display: flex; align-items: center; gap: 10px; flex-wrap: wrap; }
.journal-rss { margin-left: auto; display: flex; align-items: center; gap: 4px; color: var(--text3); text-decoration: none; font-size: 9px; font-weight: 600; letter-spacing: .04em; transition: color .15s; flex-shrink: 0; }
.journal-rss:hover { color: var(--warning-text); }
.journal-rss svg { opacity: .7; }
.journal-rss:hover svg { opacity: 1; }
.journal-entry { border-bottom: 1px solid color-mix(in srgb, var(--heading-color) 2%, transparent); transition: background .15s; }
.journal-entry:last-child { border-bottom: none; }
.journal-entry-header { padding: 10px 16px; cursor: pointer; display: flex; align-items: center; gap: 8px; }
.journal-entry-header:hover { background: color-mix(in srgb, var(--heading-color) 2%, transparent); }
.journal-chevron { font-size: 8px; color: var(--text3); transition: transform .2s; flex-shrink: 0; }
.journal-entry.open .journal-chevron { transform: rotate(90deg); }
.journal-id { font-size: 11px; font-weight: 600; color: var(--purple); }
.journal-goal-short { font-size: 10px; color: var(--text2); flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.journal-meta { display: flex; gap: 8px; align-items: center; font-size: 9px; color: var(--text3); flex-shrink: 0; }
.journal-badge { background: var(--green); color: #000; font-size: 8px; font-weight: 700; padding: 1px 5px; border-radius: 3px; }
/* #000 on .journal-badge intentional: dark text on colored bg in both themes */
.journal-content { display: none; padding: 0 16px 12px; font-size: 11px; line-height: 1.6; color: var(--text); }
.journal-entry.open .journal-content { display: block; }
.journal-content h1,.journal-content h2,.journal-content h3 { color: var(--heading-color); margin: 10px 0 4px; }
.journal-content ul,.journal-content ol { margin: 4px 0 4px 16px; }
.journal-content li { margin: 2px 0; }
.journal-content code { background: var(--bg2); padding: 1px 4px; border-radius: 3px; font-size: 10px; }
.journal-content pre { background: var(--bg2); border: 1px solid var(--border3); border-radius: 4px; padding: 8px; overflow-x: auto; font-size: 10px; line-height: 1.4; margin: 6px 0; }
.journal-empty { padding: 20px 16px; font-size: 10px; color: var(--text3); text-align: center; line-height: 1.6; }

.feed { background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; overflow-y: auto; min-height: 0; flex: 2; }
.feed-header { padding: 12px 16px; border-bottom: 1px solid var(--border); display: flex; align-items: center; gap: 10px; position: sticky; top: 0; background: var(--bg1); z-index: 1; flex-wrap: wrap; }
.feed-header-sep { color: var(--border); font-size: 12px; opacity: 0.5; user-select: none; }
.feed-ctx-title { font-size: 9px; font-weight: 600; color: var(--text3); text-transform: uppercase; letter-spacing: .05em; white-space: nowrap; }
.feed-ctx { display: flex; align-items: center; gap: 6px; flex: 1; min-width: 0; }
.feed-ctx-bar { flex: 1; height: 4px; background: var(--bg); border-radius: 2px; overflow: hidden; border: 1px solid var(--border); min-width: 40px; display: flex; }
.feed-ctx-pct { font-size: 9px; font-weight: 700; white-space: nowrap; color: var(--text3); }
.feed-title { font-size: 10px; font-weight: 600; color: var(--text2); text-transform: uppercase; letter-spacing: .06em; }
.feed::-webkit-scrollbar { width: 4px; }
.feed::-webkit-scrollbar-track { background: transparent; }
.feed::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }

/* === System Metrics Widget === */
.sysmetrics-widget { padding: 6px 16px; border-bottom: 1px solid var(--border); background: var(--bg1); font-size: 9px; }
.sysmetrics-widget.gauge-stale { opacity: 0.5; }
.sysmetrics-row { display: flex; align-items: center; gap: 12px; margin-bottom: 3px; }
.sysmetrics-row:last-child { margin-bottom: 0; }
.sysmetrics-row > .sysmetrics-cell + .sysmetrics-cell,
.sysmetrics-row > .sysm-group + .sysmetrics-cell,
.sysmetrics-row > .sysmetrics-cell + .sysm-group,
.sysmetrics-row > .sysm-group + .sysm-group { border-left: 1px solid var(--border); padding-left: 12px; }
.sysmetrics-cell { display: flex; align-items: center; gap: 4px; min-width: 0; flex: 1 1 0; }
.sysmetrics-cell svg { flex: 1 1 0; min-width: 40px; }
.sysmetrics-label { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: .06em; color: #a08be4; min-width: 30px; flex-shrink: 0; }
.sysmetrics-val { font-size: 9px; font-weight: 600; white-space: nowrap; font-variant-numeric: tabular-nums; flex-shrink: 0; color: #a08be4; }
.sysmetrics-bar { flex: 1 1 0; min-width: 40px; height: 4px; background: var(--bg); border-radius: 2px; overflow: hidden; border: 1px solid var(--border); display: flex; }
.sysmetrics-core { flex: 0 0 auto; width: 3px; height: 10px; border-radius: 1px; }
.sysmetrics-dot { width: 6px; height: 6px; border-radius: 50%; flex-shrink: 0; }
/* Opalite sphere — 3D floating orb with iridescent shimmer, only during LAKE BUILD */
.sysmetrics-dot-active {
  width: 14px; height: 14px; border-radius: 50%; overflow: visible; position: relative; z-index: 1;
  background: radial-gradient(circle at 36% 30%,
    rgba(255,255,255,0.95) 0%,
    rgba(210,195,255,0.75) 20%,
    rgba(175,155,240,0.55) 45%,
    rgba(140,115,210,0.4) 70%,
    rgba(100,80,180,0.3) 100%);
  box-shadow:
    0 3px 6px rgba(0,0,0,0.4),
    0 0 24px 8px rgba(160,139,228,0.7),
    0 0 50px 18px rgba(160,139,228,0.3),
    0 0 80px 30px rgba(160,139,228,0.1),
    inset 0 -3px 5px rgba(180,120,220,0.3),
    inset 0 2px 3px rgba(255,255,255,0.5);
  animation: opalite-glow 5s ease-in-out infinite;
  margin-top: -4px;
}
/* Rotating shimmer overlay — conic iridescence creates the spin illusion */
.sysmetrics-dot-active::before {
  content: ''; position: absolute; inset: -1px; border-radius: 50%; pointer-events: none;
  background: conic-gradient(from 0deg,
    transparent 0deg,
    rgba(255,255,255,0.5) 30deg,
    rgba(200,180,255,0.3) 70deg,
    transparent 110deg,
    rgba(180,240,255,0.4) 180deg,
    transparent 220deg,
    rgba(255,190,220,0.25) 300deg,
    transparent 360deg);
  animation: opalite-spin 2.5s linear infinite;
  mix-blend-mode: screen;
}
/* Orbiting file moons — 1 per lake build file, dynamically generated */
.opalite-orbit { position: absolute; top: 50%; left: 50%; width: 0; height: 0; pointer-events: none; }
.opalite-moon {
  position: absolute; border-radius: 50%; pointer-events: none;
  width: 3.5px; height: 3.5px; top: -1.75px; left: -1.75px;
  background: radial-gradient(circle at 40% 35%, #fff 0%, #c4b3f0 50%, #a08be4 100%);
  box-shadow: 0 0 5px 2px rgba(160,139,228,0.5), 0 0 10px 3px rgba(160,139,228,0.2);
}
.sysmetrics-dot-agents { background: #a08be4; box-shadow: 0 0 4px rgba(160,139,228,0.53); }
.sysmetrics-dot-lean { background: #a08be4; box-shadow: 0 0 3px rgba(160,139,228,0.4); }
.sysmetrics-dot-idle { background: var(--text3); opacity: 0.3; }
@keyframes opalite-glow {
  0%,100% { transform: scale(0.7); opacity: 0.45; box-shadow: 0 2px 4px rgba(0,0,0,0.3), 0 0 10px 4px rgba(160,139,228,0.35), 0 0 20px 8px rgba(160,139,228,0.15), 0 0 30px 12px rgba(160,139,228,0.05), inset 0 -2px 3px rgba(160,139,228,0.2), inset 0 1px 2px rgba(255,255,255,0.3); }
  50% { transform: scale(1.2); opacity: 1; box-shadow: 0 3px 6px rgba(0,0,0,0.4), 0 0 28px 10px rgba(160,139,228,0.75), 0 0 55px 20px rgba(160,139,228,0.35), 0 0 80px 30px rgba(160,139,228,0.12), inset 0 -3px 5px rgba(160,139,228,0.4), inset 0 2px 3px rgba(255,255,255,0.6); }
}
@keyframes opalite-spin { from { transform: rotate(0deg); } to { transform: rotate(360deg); } }
@keyframes opalite-orbit { from { transform: var(--orb-tilt) rotate(0deg) translateX(var(--orb-r)) rotate(0deg); } to { transform: var(--orb-tilt) rotate(360deg) translateX(var(--orb-r)) rotate(-360deg); } }
.sysm-group { display: inline-flex; align-items: center; gap: 5px; flex-shrink: 0; margin-right: 4px; }
.sysm-right { display: flex; align-items: center; gap: 6px; flex-shrink: 0; margin-left: auto; color: var(--text3); font-size: 8px; border-left: 1px solid var(--border); padding-left: 12px; }
.sysmetrics-tags { gap: 4px; flex-wrap: wrap; }
.sysmetrics-module { font-size: 8px; padding: 1px 5px; background: rgba(160,139,228,0.08); border: 1px solid rgba(160,139,228,0.19); border-radius: 3px; color: #a08be4; white-space: nowrap; }

/* === Computational Universe Panel === */
.universe-panel { flex: 1; min-height: 0; overflow-y: auto; background: var(--bg1); border: 1px solid var(--border); border-radius: 8px; padding: 0; display: flex; flex-direction: column; }
.universe-panel::-webkit-scrollbar { width: 4px; }
.universe-panel::-webkit-scrollbar-track { background: transparent; }
.universe-panel::-webkit-scrollbar-thumb { background: var(--border); border-radius: 2px; }
.univ-header { padding: 10px 16px; border-bottom: 1px solid var(--border); font-size: 10px; font-weight: 600; color: var(--purple); text-transform: uppercase; letter-spacing: .06em; position: sticky; top: 0; background: var(--bg1); z-index: 1; }
.univ-section { padding: 8px 16px; }
.univ-row { display: flex; gap: 12px; padding: 4px 16px; }
.univ-card { flex: 1; background: var(--bg); border: 1px solid var(--border); border-radius: 6px; padding: 8px 10px; min-width: 0; }
.univ-label { font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: .06em; color: var(--text3); margin-bottom: 4px; }
.univ-big { font-size: 18px; font-weight: 700; color: var(--text); font-variant-numeric: tabular-nums; line-height: 1.2; }
.univ-sub { font-size: 8px; color: var(--text3); margin-top: 2px; line-height: 1.4; }
.univ-dim { font-size: 8px; color: var(--text3); font-weight: 400; }
.univ-bar { height: 4px; background: var(--bg1); border-radius: 2px; overflow: hidden; border: 1px solid var(--border); margin-top: 4px; }
.univ-bar-fill { height: 100%; border-radius: 2px; transition: width .3s; }
.univ-bootstrap { width: 100%; height: auto; display: block; }
.univ-krow { display: flex; align-items: center; gap: 4px; margin-bottom: 2px; }
.univ-kname { font-size: 7px; color: var(--text3); width: 80px; flex-shrink: 0; text-align: right; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-family: var(--font-mono, monospace); }
.univ-kbar { flex: 1; height: 3px; background: var(--bg1); border-radius: 1px; overflow: hidden; }
.univ-kbar-fill { height: 100%; background: var(--purple); border-radius: 1px; opacity: 0.6; }
.univ-kval { font-size: 7px; color: var(--text3); width: 28px; flex-shrink: 0; text-align: right; font-variant-numeric: tabular-nums; }
.univ-chain { margin-top: 4px; font-size: 7px; line-height: 1.6; }
.univ-chain-node { color: var(--purple); background: color-mix(in srgb, var(--purple) 8%, transparent); padding: 1px 4px; border-radius: 2px; border: 1px solid color-mix(in srgb, var(--purple) 15%, transparent); }
/* === Bootstrap Chain Bar (journal header) === */
.bootstrap-bar { padding: 6px 16px 4px; border-bottom: 1px solid var(--border); }
.bootstrap-bar { display: flex; flex-direction: column; gap: 2px; }
.bootstrap-bar > div:first-child { display: none; }
.bootstrap-bar { display: block; }
.bootstrap-bar > .bs-labels { display: flex; }
.bs-segs { display: flex; gap: 2px; }
.bs-seg { flex: 1; height: 14px; background: var(--bg); border: 1px solid var(--border); border-radius: 2px; position: relative; cursor: pointer; overflow: hidden; vertical-align: top; margin: 0 1px; }
.bs-seg:hover { border-color: var(--text3); }
.bs-fill { position: absolute; bottom: 0; left: 0; height: 100%; border-radius: 1px; transition: width 0.3s; }
.bs-complete .bs-fill { width: 100% !important; background: var(--green); opacity: 0.7; }
.bs-partial .bs-fill { background: var(--purple); opacity: 0.7; }
.bs-empty .bs-fill { background: var(--border); opacity: 0.3; }
.bs-pct { position: absolute; inset: 0; display: flex; align-items: center; justify-content: center; font-size: 7px; font-weight: 600; color: var(--text); pointer-events: none; font-variant-numeric: tabular-nums; }
.bs-complete .bs-pct { color: var(--green); }
.bs-labels { display: flex; gap: 2px; padding: 0 1px; }
.bs-labels span { flex: 1; text-align: center; font-size: 6px; color: var(--text3); font-family: var(--font-mono, monospace); text-transform: uppercase; letter-spacing: 0.03em; }
/* Bootstrap segment tooltip popup — styled like alffa video popups */
.bs-tip-popup { display: none; position: fixed; z-index: 1000; width: 280px; background: var(--bg); border: 2px solid var(--purple); border-radius: 8px; padding: 12px 14px; box-shadow: var(--modal-shadow); animation: rainbow-border-subtle 12s linear infinite; }
.bs-tip-popup.visible { display: block; }
.bs-tip-title { font-size: 12px; font-weight: 700; color: var(--purple); margin-bottom: 4px; }
.bs-tip-stats { font-size: 10px; color: var(--text2); margin-bottom: 6px; font-variant-numeric: tabular-nums; }
.bs-tip-desc { font-size: 10px; color: var(--text3); line-height: 1.5; }

.event { padding: 10px 16px; border-bottom: 1px solid color-mix(in srgb, var(--heading-color) 2%, transparent); transition: background .15s; }
.event:hover { background: color-mix(in srgb, var(--heading-color) 1%, transparent); }
.event-top { display: flex; align-items: center; gap: 8px; margin-bottom: 4px; }
.event-icon { width: 18px; height: 18px; border-radius: 4px; display: flex; align-items: center; justify-content: center; font-size: 10px; flex-shrink: 0; }
.event-type { font-size: 9px; font-weight: 600; text-transform: uppercase; letter-spacing: .05em; }
.event-target { font-size: 11px; color: var(--text); font-weight: 500; }
.event-time { font-size: 9px; color: var(--text3); margin-left: auto; white-space: nowrap; }
.event-message { font-size: 11px; color: var(--text2); line-height: 1.5; padding-left: 26px; }
.event-code { font-size: 10px; color: var(--cyan); background: var(--bg); border: 1px solid var(--border); border-radius: 4px; padding: 8px 10px; margin: 6px 0 0 26px; white-space: pre-wrap; word-break: break-all; max-height: 120px; overflow-y: auto; }
.event-branch { font-size: 8px; color: var(--text3); padding-left: 26px; margin-top: 2px; }

.ev-attempt .event-icon { background: color-mix(in srgb, var(--blue) 12%, transparent); color: var(--blue); }
.ev-error .event-icon { background: color-mix(in srgb, var(--red) 12%, transparent); color: var(--red); }
.ev-insight .event-icon { background: color-mix(in srgb, #a28de8 12%, transparent); color: #a28de8; }
.ev-proved .event-icon { background: color-mix(in srgb, var(--green) 12%, transparent); color: var(--green); }
.ev-stuck .event-icon { background: color-mix(in srgb, var(--amber) 12%, transparent); color: var(--amber); }
.ev-code .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-strategy .event-icon { background: color-mix(in srgb, var(--pink) 12%, transparent); color: var(--pink); }
.ev-milestone .event-icon { background: color-mix(in srgb, var(--coral) 12%, transparent); color: var(--coral); }
.ev-build .event-icon { background: color-mix(in srgb, var(--gray) 12%, transparent); color: var(--text2); }
.ev-lakebuild .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-lakebuild { border-left: 2px solid color-mix(in srgb, var(--cyan) 40%, transparent); }
.ev-lakebuild .event-code { max-height: 200px; font-size: 9px; border-color: color-mix(in srgb, var(--cyan) 20%, transparent); }
.ev-lakebuild-raw { opacity: 0.7; }
.ev-lakebuild-raw:hover { opacity: 1; }
.ev-session_start .event-icon { background: color-mix(in srgb, var(--purple) 12%, transparent); color: var(--purple); }
.ev-session_end .event-icon { background: color-mix(in srgb, var(--green) 12%, transparent); color: var(--green); }
.ev-note .event-icon { background: color-mix(in srgb, var(--gray) 12%, transparent); color: var(--text3); }
.ev-pivot .event-icon { background: color-mix(in srgb, var(--ev-pivot) 12%, transparent); color: var(--ev-pivot); }
.ev-discovery .event-icon { background: color-mix(in srgb, var(--ev-discovery) 12%, transparent); color: var(--ev-discovery); }
.ev-translation .event-icon { background: color-mix(in srgb, var(--ev-translation) 12%, transparent); color: var(--ev-translation); }
.ev-counterexample .event-icon { background: color-mix(in srgb, var(--ev-counterexample) 12%, transparent); color: var(--ev-counterexample); }
.ev-dependency .event-icon { background: color-mix(in srgb, var(--ev-dependency-bg) 12%, transparent); color: var(--ev-dependency); }
.ev-difficulty_revision .event-icon { background: color-mix(in srgb, var(--warning-text) 12%, transparent); color: var(--warning-text); }
.ev-axiom_alarm .event-icon { background: color-mix(in srgb, var(--ev-axiom-alarm) 12%, transparent); color: var(--ev-axiom-alarm); }
.ev-pattern .event-icon { background: color-mix(in srgb, var(--ev-pattern) 12%, transparent); color: var(--ev-pattern); }
.ev-pivot { border-left: 2px solid var(--ev-pivot); }
.ev-axiom_alarm { background: color-mix(in srgb, var(--ev-axiom-alarm) 3%, transparent); border-left: 2px solid var(--ev-axiom-alarm); }
.ev-discovery { border-left: 2px solid var(--ev-discovery); }
.ev-counterexample { border-left: 2px solid var(--ev-counterexample); }

.ev-proved { background: color-mix(in srgb, var(--green) 3%, transparent); border-left: 2px solid var(--green); }
.ev-milestone { background: color-mix(in srgb, var(--coral) 3%, transparent); border-left: 2px solid var(--coral); }
.ev-error .event-message { color: var(--error-msg); }
.ev-context .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-sysmetrics .event-icon { background: color-mix(in srgb, var(--text3) 12%, transparent); color: var(--text3); }
.ev-limits .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-goal_state .event-icon { background: color-mix(in srgb, var(--cyan) 12%, transparent); color: var(--cyan); }
.ev-tactic_progress .event-icon { background: color-mix(in srgb, var(--text2) 12%, transparent); color: var(--text2); }
.ev-eureka .event-icon { background: color-mix(in srgb, #FFD700 18%, transparent); color: #FFD700; font-weight: 700; }
.ev-loogle_hit .event-icon { background: color-mix(in srgb, var(--ev-discovery) 12%, transparent); color: var(--ev-discovery); }
.ev-leansearch_hit .event-icon { background: color-mix(in srgb, var(--ev-discovery) 12%, transparent); color: var(--ev-discovery); }
.ev-eureka-card { border-left: 4px solid #FFD700; background: color-mix(in srgb, #FFD700 5%, transparent); }
.ev-eureka-card .event-message { font-style: italic; }
.ev-goal_state { border-left: 2px solid var(--cyan); }
.ev-infra { opacity: 0.5; }
.ev-infra:hover { opacity: 0.8; }
.infra-toggle { display: inline-flex; align-items: center; gap: 4px; cursor: pointer; user-select: none; }
.infra-toggle input[type="checkbox"] { appearance: none; -webkit-appearance: none; width: 12px; height: 12px; border: 1px solid var(--border); border-radius: 2px; background: var(--bg); cursor: pointer; position: relative; flex-shrink: 0; }
.infra-toggle input[type="checkbox"]:checked { background: var(--text3); border-color: var(--text3); }
.infra-toggle input[type="checkbox"]:checked::after { content: ''; position: absolute; left: 3px; top: 1px; width: 4px; height: 7px; border: solid var(--bg); border-width: 0 1.5px 1.5px 0; transform: rotate(45deg); }
.infra-toggle-label { font-size: 8px; color: var(--text3); text-transform: uppercase; letter-spacing: 0.04em; }
.hypothesis-badge { display: inline-block; background: color-mix(in srgb, var(--warning-text) 13%, transparent); color: var(--warning-text); border: 1px solid color-mix(in srgb, var(--warning-text) 27%, transparent); border-radius: 3px; padding: 0 5px; font-size: 8px; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; margin: 0 6px 2px 0; vertical-align: middle; }

/* === Gauge Shared === */
.gauge-group { display: inline-flex; align-items: center; gap: 6px; white-space: nowrap; }
.gauge-group-bar { flex: 1 1 0; min-width: 80px; }
.gauge-reset { font-weight: 400; font-size: 8px; color: var(--text3); letter-spacing: 0; text-transform: none; white-space: nowrap; }
.gauge-age { font-weight: 400; font-size: 8px; color: var(--text3); letter-spacing: 0; white-space: nowrap; }
.gauge-stale { opacity: 0.5; }
.context-meter-fill { height: 100%; border-radius: 2px; transition: width .5s ease, background .5s ease; }

.sorry-item { padding: 8px 14px; border-bottom: 1px solid color-mix(in srgb, var(--heading-color) 2%, transparent); display: grid; grid-template-columns: 8px 1fr auto; gap: 8px; align-items: center; font-size: 10px; }
.sorry-meta { color: var(--text3); font-size: 9px; }

.footer { margin-top: 20px; padding: 20px 24px; background: var(--bg1); border: 1px solid var(--border); border-radius: 6px; font-size: 10px; color: var(--text3); line-height: 1.7; }
.footer code { color: var(--green); }

.empty { padding: 40px; text-align: center; color: var(--text3); font-size: 11px; }

.wheeler-fierce-row { display:flex; align-items:center; justify-content:flex-start; gap:16px; padding:6px 0; font-size:10px; color:var(--text-muted); }
.wheeler-fierce-row .wheeler-text { font-style:italic; cursor:pointer; }
.wheeler-fierce-row .fierce-text { font-style:italic; letter-spacing:0.03em; white-space:nowrap; margin-left:auto; padding-right:60px; }
.hyper-flag { display:none; }

/* === TABLET TIER (600-1023px) — also applies to phone === */
@media (max-width: 1023px) {
  /* Grid layouts: single column */
  .main-3col { grid-template-columns: 1fr; height: 100%; overflow-y: auto; }
  .main { grid-template-columns: 1fr; height: 100%; overflow-y: auto; }
  .stats { grid-template-columns: repeat(3, 1fr); }

  /* Hide decorative elements */
  #stickbug-canvas, .stickbug-speech { display: none !important; }
  .ant-trail { display: none; }
  .sysmetrics-widget { display: none; }

  /* Sidebar: stack below graph */
  .right-sidebar { position: static; }

  /* Constrain popups */
  .logo-tooltip, .strachey-tooltip { width: 380px !important; }
  .alffa-video-popup { width: 400px !important; }

  /* Tablet: narrower sidebar */
  .main-3col { gap: 8px; }
}

/* === PHONE TIER (<600px) — stacks with tablet rules above === */
@media (max-width: 599px) {
  /* Header: compact on phone */
  .pp-header { flex-direction: column; align-items: flex-start !important; gap: 4px; margin-bottom: 4px !important; }
  .pp-header-left { gap: 6px !important; width: 100%; }
  .pp-header-title { margin-top: 2px !important; margin-left: 0 !important; }
  .pp-header h1 { font-size: 20px !important; flex-wrap: wrap; }
  .pp-subtitle { font-size: 10px !important; }

  /* Hide nav links, search, and nav bar on phone — bottom tab bar replaces them */
  .pp-header-nav { display: none !important; }

  /* Stats: smaller, tighter, less margin, allow wrap for expanded extras */
  .pp-stats { gap: 8px !important; margin-left: 0 !important; margin-top: 2px !important; font-size: 12px; flex-wrap: wrap !important; overflow-x: visible !important; }
  .pp-stat-value { font-size: 12px !important; }
  .pp-stat-label { font-size: 8px !important; }
  .pp-stat-sep { display: none; }
  .pp-progress-bar { width: 40px !important; }

  /* Tooltips: constrain to screen */
  .logo-tooltip, .strachey-tooltip {
    width: calc(100vw - 40px) !important; max-width: 100vw !important;
    left: 0 !important; transform: none !important;
    font-size: 10.5px !important;
  }

  /* Content: allow scroll on phone */
  #content { overflow: visible !important; overflow-y: auto !important; padding: 0 12px; }

  /* Graph layout: hide sidebar on phone, use drawer instead */
  .right-sidebar { display: none !important; }
  .main-3col { height: auto; overflow: visible; grid-template-columns: 1fr; }

  /* Live view: show only one panel based on active mobile sub-view */
  .main { gap: 12px !important; height: auto !important; overflow: visible !important; }
  .journal-panel, .feed { max-height: none; }
  /* Default: show feed (Live tab), hide journals */
  body.mobile-view-live .journal-panel { display: none !important; }
  body.mobile-view-live .feed { display: block !important; }
  body.mobile-view-live .ant-trail { display: none !important; }
  body.mobile-view-journals .feed { display: none !important; }
  body.mobile-view-journals .journal-panel { display: block !important; }
  body.mobile-view-journals .ant-trail { display: none !important; }

  /* Video popups */
  .alffa-video-popup { width: calc(100vw - 20px) !important; }

  /* Modals */
  .modal-content { width: 95% !important; padding: 14px !important; max-height: 90vh !important; }

  /* Hide decorative elements on phone to save space */
  .pp-header h1 a[onclick*="fun100"] { display: none; }
  .pp-header h1 a[onclick*="crazy200"] { display: none; }
  .pp-header h1 a[onclick*="curious300"] { display: none; }
  .alffa-wrap { display: none !important; }

  /* Logo: smaller on mobile */
  .logo-wrap svg { width: 40px !important; height: 58px !important; }

  /* sr.ht link: reposition */
  a[href*="sr.ht"][style*="position:absolute"] { position: static !important; display: block; font-size: 10px !important; }

  /* Hide footer on phone — saves vertical space */
  #footer { display: none !important; }
  .wheeler-fierce-row { display: none !important; }

  /* Event feed: tighter on phone */
  .event { padding: 8px 10px; }
  .event-message { padding-left: 18px; font-size: 10px; }
  .event-code { margin-left: 18px; font-size: 9px; }

  /* Analytics grid */
  .analytics-grid { grid-template-columns: 1fr; }

  /* Bottom padding for fixed tab bar */
  body { padding-bottom: 56px; }
  #footer { padding-bottom: 56px; }
}

.hyp-panel-toggle {
    position: fixed; top: 50%; right: 0; z-index: 9999;
    transform: translateY(-50%);
    width: 24px; height: 72px;
    background: var(--bg2); border: 1px solid var(--border);
    border-right: none; border-radius: 6px 0 0 6px;
    color: var(--text2); font-size: 14px;
    cursor: pointer; display: flex; align-items: center; justify-content: center;
    transition: background 0.2s, color 0.2s;
  }
  .hyp-panel-toggle:hover { background: var(--amber); color: #000; }
  /* #000 on .hyp-panel-toggle:hover intentional: dark text on amber bg in both themes */
  .hyp-panel-toggle.open { right: 320px; }
  .hyp-panel {
    position: fixed; top: 0; right: -320px; z-index: 9998;
    width: 320px; height: 100vh;
    background: var(--bg1); border-left: 1px solid var(--border);
    transition: right 0.25s ease;
    overflow: hidden;
  }
  .hyp-panel.open { right: 0; }
  .hyp-panel-header {
    display: flex; align-items: center; justify-content: space-between;
    padding: 10px 14px; border-bottom: 1px solid var(--border);
    font-size: 11px; color: var(--text2); text-transform: uppercase;
    letter-spacing: 0.06em;
  }
  .hyp-panel-header a {
    color: var(--amber); text-decoration: none; font-size: 10px;
  }
  .hyp-panel-header a:hover { text-decoration: underline; }
  #hypothesis-container {
    height: calc(100vh - 38px); overflow: hidden;
  }
  #hypothesis-container > iframe,
  #hypothesis-container > div {
    width: 125% !important; height: 125% !important;
    border: none !important;
    filter: invert(0.92) hue-rotate(180deg);
    transform: scale(0.8);
    transform-origin: top left;
  }

/* === Skip Navigation Link === */
.skip-nav {
  position: absolute;
  top: -100%;
  left: 16px;
  z-index: 200;
  padding: 8px 16px;
  background: var(--bg1);
  color: var(--text);
  border: 2px solid var(--amber);
  border-radius: 4px;
  font-size: 12px;
  font-weight: 600;
  text-decoration: none;
}
.skip-nav:focus {
  top: 8px;
}
`;
