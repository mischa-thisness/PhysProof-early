// Scoped to the empirical modal; other metric reports keep their own styles.
export const VALIDATION_REPORT_CSS = String.raw`
#validation-modal .modal-content { max-width:1320px; background:var(--bg1); border:1px solid var(--border3); animation:none; border-radius:14px; }
#validation-modal .modal-body { white-space:normal; padding:0; }
#validation-modal .modal-close { position:sticky; float:right; top:12px; margin:12px 12px -52px 0; width:40px; height:40px; border-radius:50%; z-index:6; background:var(--bg1); }
#validation-modal .ev-report { --ev-line:var(--border); padding:44px 40px 30px; font:15px/1.6 var(--font-ui); color:var(--text2); }
#validation-modal .ev-report * { box-sizing:border-box; }
#validation-modal .ev-report [hidden] { display:none!important; }
#validation-modal .ev-report button, #validation-modal .ev-report input, #validation-modal .ev-report select { font:inherit; }
#validation-modal .ev-report button { cursor:pointer; color:inherit; }
#validation-modal .ev-report a { color:var(--cyan); text-underline-offset:4px; }
#validation-modal .ev-report :focus-visible { outline:2px solid var(--cyan); outline-offset:4px; }
#validation-modal .ev-kicker { display:block; color:var(--cyan); text-transform:uppercase; letter-spacing:.13em; font:600 11px/1.5 var(--font-ui); }
#validation-modal .ev-hero { display:grid; grid-template-columns:1.3fr 1fr; gap:65px; align-items:center; padding:12px 0 38px; }
#validation-modal .ev-hero h2 { font:500 clamp(38px,4.3vw,58px)/1.06 var(--font-reading); letter-spacing:-.035em; color:var(--text); margin:16px 0 21px; }
#validation-modal .ev-hero h2 span { color:var(--cyan); }
#validation-modal .ev-hero p:not(.ev-note):not(.ev-stamp) { font-size:17px; line-height:1.7; margin:0 0 19px; }
#validation-modal .ev-hero a { font-size:13px; }
#validation-modal .ev-census { border-left:1px solid var(--ev-line); padding:14px 0 12px 34px; }
#validation-modal .ev-big-number { font:400 clamp(72px,8vw,108px)/1.05 var(--font-reading); color:var(--cyan); letter-spacing:-.055em; margin-top:8px; }
#validation-modal .ev-count-label { font-size:18px; color:var(--text); }
#validation-modal .ev-census-bar { display:flex; height:8px; gap:4px; margin:22px 0 10px; }
#validation-modal .ev-census-bar span { background:var(--cyan); border-radius:2px; }
#validation-modal .ev-census-bar i { background:var(--amber); border-radius:2px; }
#validation-modal .ev-census-bar em { background:var(--text3); border-radius:2px; }
#validation-modal .ev-counts { display:flex; flex-wrap:wrap; gap:10px 22px; font-size:12px; margin-bottom:14px; }
#validation-modal .ev-counts b { color:var(--text); font-size:17px; font-weight:500; }
#validation-modal .ev-note { font-size:12px; line-height:1.65; color:var(--text3); margin:8px 0; }
#validation-modal .ev-stamp { font:10px/1.5 var(--mono); color:var(--text3); margin-top:15px; }
#validation-modal .ev-stories { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:12px; margin:2px 0 32px; }
#validation-modal .ev-story { display:flex; flex-direction:column; text-align:left; gap:11px; padding:20px; border:1px solid var(--ev-line); background:linear-gradient(150deg,var(--bg2),var(--bg1)); border-radius:9px; transition:border-color .15s,transform .15s; }
#validation-modal .ev-story:hover { border-color:var(--cyan); transform:translateY(-2px); }
#validation-modal .ev-story:nth-child(2) .ev-kicker { color:var(--amber); }
#validation-modal .ev-story:nth-child(3) .ev-kicker { color:var(--purple); }
#validation-modal .ev-story-title { font:500 23px/1.15 var(--font-reading); color:var(--text); display:flex; justify-content:space-between; gap:8px; }
#validation-modal .ev-story-title > span { font-size:32px; color:var(--cyan); opacity:.7; }
#validation-modal .ev-story > span:nth-child(3) { font-size:13px; line-height:1.6; }
#validation-modal .ev-story-link { margin-top:auto; padding-top:7px; font-size:11px; color:var(--cyan); }
#validation-modal .ev-nav { display:flex; gap:7px; padding:0 0 14px; margin:0 0 26px; border-bottom:1px solid var(--ev-line); flex-wrap:wrap; }
#validation-modal .ev-nav button { border:1px solid transparent; background:transparent; border-radius:6px; padding:11px 15px; font-size:14px; min-height:44px; }
#validation-modal .ev-nav button[aria-pressed=true] { border-color:var(--cyan); color:var(--cyan); background:var(--bg2); }
#validation-modal .ev-nav button span { margin-left:6px; color:var(--amber); }
#validation-modal .ev-section-heading { display:flex; justify-content:space-between; gap:20px; align-items:center; }
#validation-modal .ev-report h3 { font:500 27px/1.25 var(--font-reading); color:var(--text); margin:7px 0 12px; letter-spacing:-.02em; }
#validation-modal .ev-map-key { display:flex; align-items:center; gap:6px; flex-wrap:wrap; font-size:11px; flex-shrink:0; }
#validation-modal .ev-map-key i { width:7px; height:7px; border-radius:50%; background:var(--cyan); margin-left:6px; }
#validation-modal .ev-map-key i.ev-key-flag { background:var(--amber); border-radius:0; transform:rotate(45deg); }
#validation-modal .ev-map-key i.ev-key-unknown { background:transparent; border:1px solid var(--text3); }
#validation-modal .ev-intro { max-width:88ch; margin:0 0 21px; font-size:14px; }
#validation-modal .ev-controls { display:grid; grid-template-columns:2fr 1.2fr 1fr auto; gap:10px; align-items:end; margin:16px 0 10px; }
#validation-modal .ev-controls label { display:block; font-size:11px; color:var(--text3); }
#validation-modal .ev-controls input, #validation-modal .ev-controls select { display:block; width:100%; min-width:0; height:43px; margin-top:5px; border:1px solid var(--border3); border-radius:5px; padding:8px 11px; background:var(--bg2); color:var(--text); font-size:13px; }
#validation-modal .ev-controls button { min-height:43px; padding:8px 12px; border:1px solid var(--ev-line); background:var(--bg2); border-radius:5px; font-size:12px; }
#validation-modal .ev-workbench { display:grid; grid-template-columns:minmax(0,1.8fr) minmax(290px,1fr); gap:22px; margin-top:19px; align-items:start; }
#validation-modal .ev-main-column { min-width:0; }
#validation-modal .ev-atlas-scroll { max-width:100%; overflow-x:auto; border:1px solid var(--ev-line); border-radius:8px; padding:12px 6px; background:var(--bg2); }
#validation-modal .ev-atlas { display:block; width:100%; min-width:570px; overflow:visible; }
#validation-modal .ev-atlas text { fill:var(--text3); font:11px var(--font-ui); }
#validation-modal .ev-point { cursor:pointer; }
#validation-modal .ev-point-dot { fill:var(--cyan); opacity:.78; }
#validation-modal .ev-point.ev-flagged .ev-point-dot { fill:var(--amber); stroke:var(--text); stroke-width:1px; }
#validation-modal .ev-point.ev-unscored .ev-point-dot { fill:var(--bg2); stroke:var(--text3); stroke-width:1.5px; }
#validation-modal .ev-point:hover .ev-point-dot, #validation-modal .ev-point:focus .ev-point-dot { opacity:1; stroke:var(--text); stroke-width:2px; }
#validation-modal .ev-plot-note { margin:10px 4px 22px; }
#validation-modal .ev-list-heading { display:flex; justify-content:space-between; align-items:center; border-bottom:1px solid var(--ev-line); padding:8px 0 10px; font-size:12px; }
#validation-modal .ev-list-heading h4 { font-size:13px; font-weight:500; color:var(--text); }
#validation-modal .ev-record { display:grid; grid-template-columns:20px minmax(0,1fr) 15px; width:100%; text-align:left; gap:9px; border:0; border-bottom:1px solid var(--ev-line); background:transparent; padding:13px 10px; align-items:start; }
#validation-modal .ev-record[aria-pressed=true] { background:var(--bg3); box-shadow:inset 3px 0 var(--cyan); }
#validation-modal .ev-record:hover { background:var(--bg2); }
#validation-modal .ev-record strong { display:block; color:var(--text); font-size:13px; font-weight:500; line-height:1.5; overflow-wrap:anywhere; }
#validation-modal .ev-record-meta { display:block; font-size:11px; color:var(--text3); margin-top:4px; }
#validation-modal .ev-record-glyph { color:var(--cyan); }
#validation-modal .ev-record.ev-flagged .ev-record-glyph { color:var(--amber); }
#validation-modal .ev-record.ev-unscored .ev-record-glyph { color:var(--text3); }
#validation-modal .ev-record-story { display:block; font-size:13px; line-height:1.6; margin-top:9px; }
#validation-modal .ev-more { width:100%; min-height:44px; border:1px solid var(--ev-line); border-radius:5px; background:var(--bg2); margin-top:12px; font-size:13px; }
#validation-modal .ev-inspector { border:1px solid var(--border3); background:var(--bg2); border-radius:9px; padding:21px; position:sticky; top:20px; min-width:0; overflow-wrap:anywhere; }
#validation-modal .ev-inspector-head { display:flex; flex-wrap:wrap; gap:10px; justify-content:space-between; align-items:center; margin-bottom:15px; }
#validation-modal .ev-badge { display:inline-block; white-space:nowrap; font-size:11px; padding:3px 8px; border:1px solid var(--ev-line); border-radius:4px; }
#validation-modal .ev-badge.ev-pass { color:var(--cyan); }
#validation-modal .ev-badge.ev-flagged { color:var(--amber); }
#validation-modal .ev-badge.ev-unscored { color:var(--text3); }
#validation-modal .ev-inspector h3 { font-size:24px; margin-bottom:14px; scroll-margin-top:65px; }
#validation-modal .ev-interpretation { font-size:13px; line-height:1.7; }
#validation-modal .ev-interval { margin:20px -6px 18px; background:var(--bg1); border-radius:6px; padding:12px 5px; }
#validation-modal .ev-interval svg { display:block; width:100%; }
#validation-modal .ev-interval text { fill:var(--text3); font:10px var(--font-ui); letter-spacing:1px; }
#validation-modal .ev-interval figcaption { padding:0 12px; font-size:11px; color:var(--text3); }
#validation-modal .ev-facts > div { border-bottom:1px solid var(--ev-line); padding:9px 0; }
#validation-modal .ev-facts dt { font-size:11px; color:var(--text3); }
#validation-modal .ev-facts dd { font-family:var(--mono); font-size:14px; color:var(--text); margin:4px 0 0; }
#validation-modal .ev-facts dd span { display:block; color:var(--text2); font-size:12px; }
#validation-modal .ev-provenance { border-top:1px solid var(--ev-line); margin-top:22px; padding-top:18px; }
#validation-modal .ev-provenance > p { font-size:12px; margin-top:9px; }
#validation-modal .ev-actions { display:flex; flex-wrap:wrap; gap:9px 14px; align-items:center; margin-top:14px; }
#validation-modal .ev-actions button { padding:8px 12px; min-height:40px; border:1px solid var(--cyan); background:transparent; color:var(--cyan); border-radius:4px; font-size:12px; }
#validation-modal .ev-actions a { font-size:12px; }
#validation-modal .ev-empty { padding:32px 18px; background:var(--bg2); border:1px dashed var(--border3); border-radius:7px; font-size:14px; }
#validation-modal .ev-check-totals { font-size:12px; white-space:nowrap; }
#validation-modal .ev-check-totals b { font:500 23px var(--font-reading); color:var(--text); padding-left:12px; }
#validation-modal .ev-check-list { display:grid; grid-template-columns:1fr 1fr; gap:12px; margin-top:24px; }
#validation-modal .ev-check { display:grid; grid-template-columns:1fr auto; gap:10px; padding:19px; border:1px solid var(--ev-line); border-radius:7px; background:var(--bg2); align-items:start; }
#validation-modal .ev-check h4 { font-size:15px; font-weight:500; color:var(--text); }
#validation-modal .ev-check p { font-size:12px; overflow-wrap:anywhere; }
#validation-modal .ev-check > .ev-actions { grid-column:1/-1; }
#validation-modal .ev-check-detail { grid-column:1/-1; border-top:1px solid var(--ev-line); padding-top:10px; color:var(--text3); }
#validation-modal .ev-footer { display:grid; grid-template-columns:1fr 1fr; gap:50px; margin-top:40px; padding-top:25px; border-top:1px solid var(--ev-line); }
#validation-modal .ev-footer p { font-size:13px; margin:12px 0; }
#validation-modal .ev-footer a { font-size:13px; }
#validation-modal .ev-unification { margin:28px 0 34px; padding:26px; border:1px solid var(--border3); border-radius:10px; background:var(--bg2); }
#validation-modal .ev-unification-goal { max-width:90ch; font-size:14px; margin:0 0 14px; }
#validation-modal .ev-unification-formula { padding:14px 16px; border-left:3px solid var(--cyan); background:var(--bg1); overflow-wrap:anywhere; }
#validation-modal .ev-unification-formula code { font:13px/1.65 var(--mono); color:var(--text); }
#validation-modal .ev-unification-formula span { display:block; margin-top:7px; font-size:12px; }
#validation-modal .ev-unification-metrics { display:flex; flex-wrap:wrap; gap:20px 34px; margin:22px 0 8px; }
#validation-modal .ev-unification-metrics > div { display:flex; flex-direction:column-reverse; min-width:0; }
#validation-modal .ev-unification-metrics dt { font-size:12px; color:var(--text3); }
#validation-modal .ev-unification-metrics dd { margin:0; font:500 30px/1.25 var(--font-reading); color:var(--text); }
#validation-modal .ev-unification-heading { margin:23px 0 13px; }
#validation-modal .ev-unification h4 { font-size:15px; color:var(--text); margin:0 0 7px; }
#validation-modal .ev-unification-connections { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:10px; align-items:start; }
#validation-modal .ev-unification-connection { min-width:0; border:1px solid var(--ev-line); border-radius:7px; background:var(--bg1); overflow-wrap:anywhere; }
#validation-modal .ev-unification-connection summary { cursor:pointer; padding:15px; min-height:44px; }
#validation-modal .ev-unification-connection summary strong { display:block; font-size:14px; font-weight:500; color:var(--text); margin-top:7px; }
#validation-modal .ev-unification-status { font-size:11px; color:var(--cyan); }
#validation-modal .ev-unification-conditional { color:var(--amber); }
#validation-modal .ev-unification-open { display:block; margin-top:6px; color:var(--text3); font-size:11px; }
#validation-modal .ev-unification-status.ev-unification-open { display:inline; margin:0; color:var(--purple); }
#validation-modal .ev-unification-connection > div { border-top:1px solid var(--ev-line); padding:0 15px 15px; font-size:13px; }
#validation-modal .ev-unification-connection nav { display:flex; flex-wrap:wrap; gap:8px 14px; margin-top:13px; font-size:12px; }
#validation-modal .ev-unification-next { margin-top:22px; border-top:1px solid var(--ev-line); padding-top:20px; font-size:13px; }
#validation-modal .ev-unification-next ol { padding-left:20px; margin:10px 0; }
#validation-modal .ev-unification-next li { margin:8px 0; }
@media (max-width:760px) {
 #validation-modal .ev-unification { padding:18px 13px; }
 #validation-modal .ev-unification-connections { grid-template-columns:1fr; }
 #validation-modal .ev-unification-metrics { gap:14px 25px; }
}
@media (max-width:1000px) {
 #validation-modal .ev-report { padding:32px 25px 25px; }
 #validation-modal .ev-hero { gap:30px; }
 #validation-modal .ev-section-heading { align-items:start; flex-direction:column; gap:3px; }
 #validation-modal .ev-map-key { margin-bottom:15px; }
 #validation-modal .ev-workbench { grid-template-columns:minmax(0,1fr) minmax(275px,.8fr); gap:15px; }
}
@media (max-width:760px) {
 #validation-modal .ev-report { padding:36px 17px 23px; }
 #validation-modal .ev-hero { grid-template-columns:1fr; gap:24px; padding-bottom:25px; }
 #validation-modal .ev-hero h2 { font-size:42px; }
 #validation-modal .ev-census { border-left:0; border-top:1px solid var(--ev-line); padding:20px 0 0; }
 #validation-modal .ev-big-number { font-size:76px; }
 #validation-modal .ev-stories { grid-template-columns:1fr; gap:9px; margin-bottom:25px; }
 #validation-modal .ev-story { padding:17px; gap:7px; }
 #validation-modal .ev-story-title { font-size:25px; }
 #validation-modal .ev-controls { grid-template-columns:1fr 1fr; }
 #validation-modal .ev-controls label:first-child { grid-column:1/-1; }
 #validation-modal .ev-controls input, #validation-modal .ev-controls select { font-size:16px; }
 #validation-modal .ev-controls button { grid-column:1/-1; }
 #validation-modal .ev-workbench { display:flex; flex-direction:column; gap:20px; }
 #validation-modal .ev-main-column { width:100%; display:contents; }
 #validation-modal #ev-plot { width:100%; order:0; }
 #validation-modal .ev-inspector { position:static; width:100%; order:1; }
 #validation-modal #ev-list { width:100%; order:2; }
 #validation-modal #ev-explore[data-mode=exceptions] #ev-list { order:0; }
 #validation-modal .ev-nav { gap:3px; }
 #validation-modal .ev-nav button { font-size:12px; padding:9px; }
 #validation-modal .ev-check-list, #validation-modal .ev-footer { grid-template-columns:1fr; gap:15px; }
 #validation-modal .ev-check-totals { white-space:normal; margin:10px 0; }
 #validation-modal .ev-check { grid-template-columns:1fr; }
 #validation-modal .ev-check .ev-badge { justify-self:start; }
}
@media (prefers-reduced-motion:reduce) { #validation-modal .ev-story { transition:none; } }
#derived-modal .modal-content { max-width:980px; }
#derived-modal .dv-trail-grid { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:10px; margin:12px 0 14px; }
#derived-modal .dv-trail-card { border:1px solid var(--border); border-radius:7px; padding:12px 14px; background:linear-gradient(155deg,var(--bg2),var(--bg1)); font-size:12.5px; line-height:1.6; transition:border-color .15s; }
#derived-modal .dv-trail-card:hover { border-color:color-mix(in srgb,var(--green) 55%,var(--border)); }
#derived-modal .dv-trail-card summary { cursor:pointer; color:var(--text); font-weight:600; min-height:26px; display:flex; flex-direction:column; gap:4px; list-style:none; }
#derived-modal .dv-trail-card summary::-webkit-details-marker { display:none; }
#derived-modal .dv-trail-head { display:flex; align-items:center; justify-content:space-between; gap:8px; }
#derived-modal .dv-trail-tag { font:600 9.5px/1.3 var(--mono); text-transform:uppercase; letter-spacing:.07em; color:var(--green); background:color-mix(in srgb,var(--green) 12%,transparent); border:1px solid color-mix(in srgb,var(--green) 32%,transparent); padding:2px 6px; border-radius:4px; }
#derived-modal .dv-trail-open-hint { font:500 10px/1 var(--mono); color:var(--text3); }
#derived-modal .dv-trail-card details[open] .dv-trail-open-hint { color:var(--green); }
#derived-modal .dv-trail-title { font-size:13px; color:var(--text); font-weight:600; line-height:1.35; }
#derived-modal .dv-trail-sub { font:10.5px/1.4 var(--mono); color:var(--text3); }
#derived-modal .dv-trail-body { padding-top:10px; margin-top:10px; border-top:1px solid var(--border); overflow-wrap:anywhere; }
#derived-modal .dv-hom-aside { border:1px solid color-mix(in srgb,var(--cyan) 38%,var(--border)); background:color-mix(in srgb,var(--cyan) 6%,var(--bg2)); border-radius:7px; padding:11px 14px; margin:10px 0 18px; font-size:12px; line-height:1.6; color:var(--text2); }
#derived-modal .dv-edu-wrap { display:flex; flex-direction:column; gap:18px; margin-top:16px; padding-top:16px; border-top:1px solid var(--border); }
#derived-modal .dv-edu-sec { border:1px solid var(--border); border-radius:9px; padding:16px 18px; background:var(--bg2); }
#derived-modal .dv-kicker { display:inline-block; font:600 10px/1.4 var(--mono); text-transform:uppercase; letter-spacing:.11em; color:var(--green); margin-bottom:4px; }
#derived-modal .dv-sec-title { font:600 15px/1.3 var(--font-ui); color:var(--text); margin:0 0 8px; }
#derived-modal .dv-lead { font-size:12.5px; line-height:1.65; color:var(--text2); margin:0 0 12px; max-width:92ch; }
#derived-modal .dv-analogy-box { border-left:3px solid var(--cyan); background:var(--bg1); border-radius:0 7px 7px 0; padding:11px 14px; margin:0 0 14px; font-size:12px; line-height:1.6; color:var(--text2); }
#derived-modal .dv-analogy-box strong { color:var(--text); }
#derived-modal .dv-novel-grid { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:10px; }
#derived-modal .dv-novel-card { border:1px solid var(--border); border-radius:7px; padding:12px 14px; background:var(--bg1); }
#derived-modal .dv-novel-num { font:600 10px/1.2 var(--mono); color:var(--cyan); text-transform:uppercase; letter-spacing:.08em; margin-bottom:4px; display:block; }
#derived-modal .dv-novel-card h4 { font:600 13px/1.35 var(--font-ui); color:var(--text); margin:0 0 6px; }
#derived-modal .dv-novel-card p { font-size:11.8px; line-height:1.6; color:var(--text2); margin:0; }
#derived-modal .dv-arch-flow { display:grid; grid-template-columns:repeat(4,minmax(0,1fr)); gap:8px; margin-top:10px; }
#derived-modal .dv-arch-step { border:1px solid var(--border); border-top:2px solid var(--green); border-radius:7px; padding:11px 12px; background:var(--bg1); display:flex; flex-direction:column; gap:5px; }
#derived-modal .dv-arch-step:nth-child(1) { border-top-color:var(--cyan); }
#derived-modal .dv-arch-step:nth-child(2) { border-top-color:var(--green); }
#derived-modal .dv-arch-step:nth-child(3) { border-top-color:var(--amber); }
#derived-modal .dv-arch-step:nth-child(4) { border-top-color:var(--purple); }
#derived-modal .dv-arch-layer { font:600 9.5px/1.2 var(--mono); text-transform:uppercase; letter-spacing:.08em; color:var(--text3); }
#derived-modal .dv-arch-step strong { font-size:12.5px; color:var(--text); line-height:1.3; }
#derived-modal .dv-arch-code { font:10.5px/1.35 var(--mono); color:var(--green); background:color-mix(in srgb,var(--green) 8%,var(--bg2)); padding:3px 6px; border-radius:4px; overflow-wrap:anywhere; }
#derived-modal .dv-arch-step p { font-size:11.3px; line-height:1.55; color:var(--text2); margin:0; }
#derived-modal .dv-decomp-bar { display:flex; height:12px; border-radius:6px; overflow:hidden; gap:3px; margin:10px 0 6px; background:var(--bg1); padding:2px; border:1px solid var(--border); }
#derived-modal .dv-decomp-seg-core { background:var(--green); border-radius:4px 2px 2px 4px; }
#derived-modal .dv-decomp-seg-wave { background:var(--cyan); opacity:.72; border-radius:2px; }
#derived-modal .dv-decomp-seg-sess { background:var(--purple); opacity:.72; border-radius:2px 4px 4px 2px; }
#derived-modal .dv-decomp-legend { display:flex; flex-wrap:wrap; gap:8px 18px; font-size:11px; color:var(--text3); margin-bottom:12px; font-variant-numeric:tabular-nums; }
#derived-modal .dv-decomp-dot { display:inline-block; width:8px; height:8px; border-radius:2px; margin-right:5px; vertical-align:middle; }
#derived-modal .dv-decomp-cards { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:10px; margin-bottom:12px; }
#derived-modal .dv-decomp-card { border:1px solid var(--border); border-radius:7px; padding:12px 14px; background:var(--bg1); }
#derived-modal .dv-decomp-head { display:flex; align-items:baseline; justify-content:space-between; gap:8px; margin-bottom:6px; }
#derived-modal .dv-decomp-num { font:700 22px/1.1 var(--mono); color:var(--green); }
#derived-modal .dv-decomp-card.dv-wave .dv-decomp-num { color:var(--cyan); }
#derived-modal .dv-decomp-card h4 { font:600 13px/1.3 var(--font-ui); color:var(--text); margin:0 0 5px; }
#derived-modal .dv-decomp-card p { font-size:11.6px; line-height:1.6; color:var(--text2); margin:0; }
#derived-modal .dv-qa-grid { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:10px; }
#derived-modal .dv-qa-card { border:1px solid color-mix(in srgb,var(--amber) 35%,var(--border)); border-radius:7px; padding:12px 14px; background:color-mix(in srgb,var(--amber) 4%,var(--bg1)); }
#derived-modal .dv-qa-card.dv-next { border-color:color-mix(in srgb,var(--cyan) 38%,var(--border)); background:color-mix(in srgb,var(--cyan) 4%,var(--bg1)); }
#derived-modal .dv-qa-card h4 { font:600 12.8px/1.35 var(--font-ui); color:var(--text); margin:0 0 6px; }
#derived-modal .dv-qa-card p, #derived-modal .dv-qa-card li { font-size:11.5px; line-height:1.58; color:var(--text2); }
#derived-modal .dv-qa-card ul { margin:6px 0 0; padding-left:17px; }
#derived-modal .dv-qa-card li { margin:4px 0; }
#derived-modal .dv-pillar-grid { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:10px; margin-top:10px; }
#derived-modal .dv-pillar-card { border:1px solid var(--border); border-radius:7px; padding:12px 13px; background:var(--bg1); display:flex; flex-direction:column; gap:6px; }
#derived-modal .dv-pillar-card.dv-frontier { border-color:color-mix(in srgb,var(--purple) 42%,var(--border)); background:color-mix(in srgb,var(--purple) 5%,var(--bg1)); }
#derived-modal .dv-pillar-top { display:flex; align-items:center; justify-content:space-between; gap:6px; }
#derived-modal .dv-pillar-domain { font:600 9.5px/1.2 var(--mono); text-transform:uppercase; letter-spacing:.07em; color:var(--cyan); }
#derived-modal .dv-pillar-card.dv-frontier .dv-pillar-domain { color:var(--purple); }
#derived-modal .dv-pillar-status { font:600 9px/1.2 var(--mono); padding:2px 5px; border-radius:3px; color:var(--green); background:color-mix(in srgb,var(--green) 12%,transparent); }
#derived-modal .dv-pillar-card.dv-frontier .dv-pillar-status { color:var(--purple); background:color-mix(in srgb,var(--purple) 14%,transparent); }
#derived-modal .dv-pillar-card h4 { font:600 12.8px/1.3 var(--font-ui); color:var(--text); margin:0; }
#derived-modal .dv-pillar-math { font:11px/1.4 var(--mono); color:var(--green); background:var(--bg2); padding:4px 7px; border-radius:4px; border-left:2px solid var(--green); }
#derived-modal .dv-pillar-card.dv-frontier .dv-pillar-math { color:var(--purple); border-left-color:var(--purple); }
#derived-modal .dv-pillar-card p { font-size:11.4px; line-height:1.56; color:var(--text2); margin:0; flex:1; }
#derived-modal .dv-pillar-links { display:flex; flex-wrap:wrap; gap:5px 10px; margin-top:4px; padding-top:6px; border-top:1px solid var(--border); font-size:10.8px; }
#derived-modal .dv-pillar-links a { color:var(--cyan); text-decoration:none; }
#derived-modal .dv-pillar-links a:hover { text-decoration:underline; }
#derived-modal .dv-ledger-toolbar { display:flex; flex-wrap:wrap; align-items:center; justify-content:space-between; gap:8px; margin:8px 0 10px; padding:8px 10px; background:var(--bg2); border:1px solid var(--border); border-radius:6px; }
#derived-modal .dv-filter-group { display:flex; flex-wrap:wrap; gap:5px; }
#derived-modal .dv-filter-btn { border:1px solid var(--border); background:var(--bg1); color:var(--text2); border-radius:5px; padding:4px 9px; font:600 10.5px/1.3 var(--mono); cursor:pointer; }
#derived-modal .dv-filter-btn[aria-pressed=true] { border-color:var(--green); color:var(--green); background:color-mix(in srgb,var(--green) 12%,var(--bg1)); }
#derived-modal .dv-search-input { border:1px solid var(--border); background:var(--bg1); color:var(--text); border-radius:5px; padding:4px 9px; font:11px/1.3 var(--mono); min-width:190px; }
#derived-modal .dv-badge-core, #derived-modal .dv-badge-wave { display:inline-block; font:600 8.5px/1.2 var(--mono); text-transform:uppercase; letter-spacing:.05em; padding:1px 5px; border-radius:3px; margin-right:5px; vertical-align:middle; }
#derived-modal .dv-badge-core { color:var(--green); background:color-mix(in srgb,var(--green) 14%,transparent); border:1px solid color-mix(in srgb,var(--green) 35%,transparent); }
#derived-modal .dv-badge-wave { color:var(--cyan); background:color-mix(in srgb,var(--cyan) 12%,transparent); border:1px solid color-mix(in srgb,var(--cyan) 30%,transparent); }
@media (max-width:860px) {
 #derived-modal .dv-arch-flow { grid-template-columns:repeat(2,minmax(0,1fr)); }
 #derived-modal .dv-pillar-grid { grid-template-columns:repeat(2,minmax(0,1fr)); }
}
@media (max-width:680px) {
 #derived-modal .dv-trail-grid, #derived-modal .dv-novel-grid, #derived-modal .dv-decomp-cards, #derived-modal .dv-qa-grid, #derived-modal .dv-arch-flow, #derived-modal .dv-pillar-grid { grid-template-columns:1fr; }
}
`;
