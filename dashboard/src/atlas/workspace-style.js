// Atlas workspace chrome. Kept after the shared design tokens and legacy
// drawing styles so the technical sheet remains a supported optional view.
export const WORKSPACE_CSS = String.raw`
#atlas-bar { display:grid; grid-template-columns:auto minmax(200px,1fr) minmax(220px,360px); gap:12px 24px; padding:14px 20px 0; }
#atlas-bar .a-back { padding:8px 0; }
.a-identity { min-width:0; }
#atlas-bar .a-title { display:block; margin:0; font:500 27px/1.1 var(--font-reading); letter-spacing:-.025em; }
.a-subtitle { margin:4px 0 0; color:var(--text3); font-size:12px; }
#atlas-search-wrap { min-width:0; width:100%; }
#atlas-search { min-height:40px; padding:8px 12px; }
#atlas-search-results { min-width:320px; left:auto; width:max(100%,400px); max-width:calc(100vw - 24px); }
.a-search-empty { padding:18px; color:var(--text2); font-size:13px; line-height:1.6; }
.a-workbar { grid-column:1/-1; display:flex; align-items:center; gap:6px; min-width:0; border-top:1px solid var(--border); padding:9px 0; }
.a-workbar .a-btn { background:transparent; border-color:transparent; min-height:36px; padding:6px 10px; font-size:13px; }
.a-workbar .a-btn:hover { background:var(--bg2); border-color:var(--border); }
.a-workbar .a-btn[aria-pressed="true"] { background:var(--accent-soft); color:var(--accent); border-color:var(--border); }
.a-workbar .a-primary { background:var(--accent-soft); border-color:var(--border); }
.a-toolbar-spacer { flex:1; }
.a-settings { position:relative; }
.a-settings > summary { list-style:none; cursor:pointer; display:flex; align-items:center; gap:8px; }
.a-settings > summary::-webkit-details-marker { display:none; }
.a-settings > summary::after { content:'⌄'; }
.a-settings-pop { position:absolute; z-index:35; right:0; top:calc(100% + 8px); width:250px; padding:10px; background:var(--bg1); border:1px solid var(--border2); border-radius:12px; box-shadow:var(--shadow-popover); }
.a-settings-pop h3 { margin:6px 8px; font:600 11px var(--font-ui); color:var(--text3); letter-spacing:.08em; text-transform:uppercase; }
.a-settings-pop .a-btn { display:block !important; width:100%; text-align:left; min-height:40px; }
.a-settings-pop .a-btn[aria-pressed="true"]::after { content:' ✓'; }
.a-settings-pop p { margin:8px; font-size:12px; color:var(--text3); }
.a-settings-pop { max-height:calc(100dvh - 180px); overflow:auto; }
.a-menu { left:0; right:auto; width:min(360px,calc(100vw - 100px)); min-width:0; max-height:min(65dvh,440px); overflow:auto; }
#atlas-crumb { flex:none; max-width:50%; font-size:12px; }
#atlas-crumb button { max-width:22ch; min-height:32px; }
#atlas-context { position:absolute; top:18px; left:24px; right:24px; pointer-events:none; color:#bdcbd4; z-index:4; }
#atlas-context strong { display:block; font:500 26px/1.15 var(--font-reading); color:#eef3f5; }
#atlas-context strong { overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
#atlas-context span { display:block; margin-top:6px; font-size:12px; }
#atlas-app.has-explorer #atlas-context { left:288px; }
#atlas-explorer { position:absolute; left:16px; top:16px; bottom:68px; width:246px; z-index:10; display:flex; flex-direction:column; border:1px solid var(--a-mg-line); border-radius:14px; background:var(--a-mg-bg); color:#bdcbd4; box-shadow:0 12px 36px #0002; overflow:hidden; }
.a-ex-head { display:flex; align-items:center; padding:14px 14px 10px; gap:8px; }
.a-ex-head h2 { margin:0; font:600 15px var(--font-ui); color:#edf3f5; }
.a-ex-head .a-x { margin-left:auto; width:32px; height:32px; border:0; background:none; color:inherit; cursor:pointer; font-size:22px; }
.a-ex-body { padding:0 10px 12px; overflow:auto; min-height:0; scrollbar-width:thin; }
.a-ex-intro { margin:0 4px 16px; font-size:12px; line-height:1.55; }
.a-ex-label { font:600 10px var(--font-ui); letter-spacing:.12em; text-transform:uppercase; margin:18px 8px 7px; color:#93a4b2; }
.a-ex-overview,.a-ex-region,.a-ex-route { width:100%; text-align:left; background:transparent; color:inherit; border:1px solid transparent; border-radius:8px; padding:10px 8px; cursor:pointer; font:13px var(--font-ui); }
.a-ex-overview { font-weight:600; color:#eef3f5; }
.a-ex-count { display:block; color:#9eafba; font:11px var(--font-ui); margin-top:4px; }
.a-ex-region { display:flex; align-items:center; gap:10px; min-height:57px; }
.a-ex-region:hover,.a-ex-route:hover,.a-ex-overview:hover { background:#ffffff0a; }
.a-ex-region[aria-pressed="true"],.a-ex-overview[aria-pressed="true"] { background:#ffffff0c; border-color:#ffffff26; }
.a-ex-dot { width:7px; height:7px; flex:0 0 7px; border-radius:50%; background:var(--region); box-shadow:0 0 12px color-mix(in srgb,var(--region),transparent 60%); }
.a-ex-region-text { display:flex; flex-direction:column; gap:4px; flex:1; min-width:0; }
.a-ex-region strong { color:#e5edf1; font-size:12px; font-weight:500; }
.a-ex-region-text > span { font-size:11px; color:#9eafba; }
.a-ex-arrow { color:#718494; }
.a-ex-foot { font-size:11px; line-height:1.6; margin:0; padding:12px 16px; border-top:1px solid var(--a-mg-line); color:#95a7b5; }
.a-ex-tours { margin-top:16px; border-top:1px solid var(--a-mg-line); padding-top:12px; }
.a-ex-tours summary { padding:8px; font-size:12px; cursor:pointer; color:#e5edf1; }
#atlas-map-tools { position:absolute; right:20px; bottom:18px; display:flex; gap:4px; z-index:10; padding:4px; border:1px solid var(--a-mg-line); border-radius:10px; background:var(--a-mg-bg); color:#d5e1e8; }
#atlas-map-tools button { min-width:36px; min-height:36px; padding:6px 10px; color:inherit; background:none; border:0; border-radius:6px; cursor:pointer; font-size:17px; }
#atlas-map-tools button:hover { background:#ffffff12; }
#atlas-map-tools #atlas-fit { font:12px var(--font-ui); }
#atlas-map-key { position:absolute; bottom:20px; left:24px; right:230px; display:flex; align-items:center; gap:14px; color:#aebdc8; font-size:11px; z-index:4; pointer-events:none; }
#atlas-map-key span { white-space:nowrap; }
#atlas-map-key i { display:inline-block; width:6px; height:6px; margin-right:6px; border-radius:50%; background:var(--atlas-pure); }
#atlas-map-key .a-key-open { background:var(--red); }
#atlas-map-key .a-key-axiom { background:var(--red); border-radius:0; width:8px; height:8px; clip-path:polygon(50% 0,62% 38%,100% 50%,62% 62%,50% 100%,38% 62%,0 50%,38% 38%); }
#atlas-app[data-stage="blueprint"] #atlas-map-key i { background:var(--atlas-bp-pure); }
#atlas-app[data-stage="blueprint"] #atlas-map-key .a-key-open { background:var(--atlas-bp-ember); }
#atlas-app[data-stage="blueprint"] #atlas-map-key .a-key-axiom { background:var(--atlas-bp-red); }
#atlas-map-key .a-key-label { color:#e4edf3; font-weight:500; }
#atlas-app:not(.drawing-details) #atlas-margin { display:none; }
#atlas-app.drawing-details #atlas-explorer { display:none; }
#atlas-app.drawing-details #atlas-context,#atlas-app.drawing-details #atlas-map-key { display:none; }
#atlas-app.drawing-details #atlas-map-tools { right:318px; bottom:104px; }
#atlas-app:not(.drawing-details) #atlas-legend { position:absolute; right:16px; top:16px; bottom:auto; left:auto; max-height:calc(100% - 90px); border-radius:12px; }
#atlas-app:not(.drawing-details) #atlas-guide { left:50% !important; transform:translateX(-50%); bottom:78px; max-height:calc(100% - 100px); }
#atlas-app:not(.drawing-details) #atlas-timeline { bottom:74px; }
#atlas-app:not(.drawing-details) #atlas-tour { bottom:78px; }
#atlas-fabs { display:none; }
#atlas-app.has-selection #atlas-map-tools { right:430px; }
#atlas-app.has-selection #atlas-context { right:430px; }
#atlas-app.has-selection #atlas-map-key { display:none; }
#atlas-inspect { top:16px; bottom:16px; right:16px; border-radius:14px; }
#atlas-status { top:80px; }
#atlas-app.has-book #atlas-explorer { display:none; }
#atlas-app.has-book #atlas-context { left:24px; }
@media(max-width:1100px) {
  #atlas-bar { gap:10px 16px; padding:10px 14px 0; }
  .a-subtitle { display:none; }
  #atlas-crumb { display:none; }
  #atlas-context strong { font-size:22px; }
  #atlas-map-key span:not(.a-key-label) { display:none; }
}
@media(max-width:1023px),(max-height:500px) {
  #atlas-bar { grid-template-columns:auto 1fr minmax(180px,30%); }
  #atlas-bar .a-btn,#atlas-bar button,#atlas-bar summary { min-height:44px; }
  #atlas-explorer { bottom:16px; max-height:calc(100% - 32px); width:min(300px,calc(100% - 32px)); z-index:16; }
  .a-ex-head .a-x { width:44px; height:44px; }
  #atlas-app.has-explorer #atlas-context { left:24px; }
  #atlas-map-tools button { min-height:44px; min-width:44px; }
  #atlas-app.has-selection #atlas-map-tools { right:20px; }
  #atlas-app.has-selection #atlas-context { right:24px; }
  #atlas-app.has-selection #atlas-context,#atlas-app.has-selection #atlas-map-tools { display:none; }
  #atlas-map-key { max-width:calc(100% - 230px); overflow:hidden; }
}
@media(max-width:599px) {
  #atlas-bar { grid-template-columns:auto 1fr; padding:6px 10px 0; gap:6px 12px; }
  #atlas-bar .a-title { display:block; font-size:22px; }
  #atlas-bar .a-back { font-size:12px; }
  .a-identity { text-align:right; }
  #atlas-search-wrap { grid-column:1/-1; }
  #atlas-search-results { min-width:0; width:100%; max-width:100%; }
  .a-workbar { gap:2px; padding:4px 0; }
  .a-workbar .a-btn { padding:6px 9px; }
  #atlas-btn-layout,#atlas-btn-stage { display:none; }
  .a-settings-pop #atlas-btn-layout,.a-settings-pop #atlas-btn-stage,.a-settings-pop #atlas-btn-book,.a-settings-pop #atlas-btn-guide,.a-settings-pop #atlas-btn-legend,.a-settings-pop #atlas-btn-time,.a-settings-pop #atlas-btn-keys,.a-settings-pop #atlas-btn-drawing { display:block !important; }
  #atlas-fabs { display:flex; left:12px; bottom:12px; gap:6px; z-index:11; }
  #atlas-app.has-selection #atlas-fabs { display:none; }
  #atlas-context { top:16px; left:16px; right:16px; }
  #atlas-context strong { font-size:22px; }
  #atlas-context span { max-width:42ch; line-height:1.5; }
  #atlas-map-key { display:none; }
  #atlas-map-tools { right:12px; bottom:12px; }
  #atlas-inspect { top:auto; left:0; right:0; bottom:0; width:100%; max-height:62%; border-radius:14px 14px 0 0; }
  #atlas-app:not(.drawing-details) #atlas-legend { top:auto; bottom:0; left:0; right:0; width:100%; max-height:75%; }
  #atlas-app.drawing-details #atlas-map-tools { display:none; }
}
@media(max-height:500px) {
  .a-settings-pop { max-height:calc(100dvh - 120px); }
  #atlas-bar { grid-template-columns:auto 1fr minmax(180px,30%); padding:4px 12px 0; gap:2px 12px; }
  #atlas-bar .a-title { font-size:20px; }
  #atlas-search-wrap { grid-column:auto; }
  .a-workbar { padding:2px 0; }
  #atlas-context { top:10px; }
  #atlas-context span { display:none; }
  #atlas-explorer { top:8px; bottom:8px; max-height:calc(100% - 16px); }
  .a-ex-intro,.a-ex-foot { display:none; }
}
`;
