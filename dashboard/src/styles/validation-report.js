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
`;
