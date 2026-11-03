// Additive reading/navigation layer; the underlying journals and events stay intact.
// String.raw preserves regexes through CLIENT_APP_JS's template-literal boundary.
export const SESSION_CONTINUITY_CSS = String.raw`
.sc-live { --sc-prose:system-ui,-apple-system,BlinkMacSystemFont,"Segoe UI",sans-serif; }
.sc-live .sc-controls { flex:none; padding:8px 12px; border:1px solid var(--border3); border-radius:8px; background:var(--bg1); margin-bottom:12px; color:var(--text); }
.sc-live .sc-controls-row { display:flex; align-items:center; flex-wrap:wrap; gap:8px 14px; }
.sc-live .sc-controls,.sc-live .sc-controls label,.sc-live .sc-controls select,.sc-live .sc-current>div { min-width:0; }
.sc-live .sc-controls label { display:flex; flex:1 1 240px; flex-direction:row; align-items:center; gap:8px; font-size:12px; color:var(--text2); max-width:420px; white-space:nowrap; }
.sc-live .sc-controls label>select { flex:1 1 0; width:auto; }
.sc-live select,.sc-live .sc-button { min-height:44px; max-width:100%; padding:8px 10px; border:1px solid var(--border3); border-radius:5px; color:var(--text); background:var(--bg2); font:inherit; font-size:14px; }
.sc-live .sc-button { cursor:pointer; }
.sc-live .sc-button[aria-pressed="true"] { border-color:var(--cyan); color:var(--cyan); }
.sc-live .sc-focus-bar { display:flex; gap:12px; align-items:center; justify-content:space-between; font-family:var(--sc-prose); font-size:14px; }
.sc-live .sc-focus-bar .sc-button { flex:none; }
.sc-live a { overflow-wrap:anywhere; }
.sc-live :is(a,button,select,summary):focus-visible { outline:2px solid var(--cyan); outline-offset:3px; }
.sc-live .sc-notice { font-family:var(--sc-prose); font-size:13px; line-height:1.5; margin:8px 0 0; color:var(--text2); }
.sc-live .sc-warning { border-left:3px solid var(--amber); padding:8px 12px; color:var(--text); background:var(--bg2); }
.sc-live .sc-current { display:grid; grid-template-columns:1.4fr 1fr; gap:12px 22px; padding:12px 0 0; margin-top:10px; border-top:1px solid var(--border); font-family:var(--sc-prose); font-size:14px; line-height:1.55; }
.sc-live .sc-reader-context-body { max-height:45vh; overflow-y:auto; overscroll-behavior:contain; }
.sc-live .sc-context { display:flex; flex-direction:column; min-height:0; overflow:hidden; background:var(--bg1); border:1px solid var(--border); border-radius:8px; color:var(--text); }
.sc-live .sc-context-head { flex:none; display:flex; align-items:center; gap:10px; width:100%; min-height:40px; padding:8px 14px; border:0; border-bottom:1px solid var(--border); border-radius:8px 8px 0 0; background:var(--bg1); color:var(--text2); font:inherit; text-align:left; cursor:pointer; }
.sc-live .sc-context[data-open="false"] .sc-context-head { border-bottom-color:transparent; border-radius:8px; }
.sc-live .sc-context-head:hover .sc-context-title { color:var(--text-bright); }
.sc-live .sc-context-chevron { flex:none; font-size:9px; color:var(--text3); transition:transform .15s ease; }
.sc-live .sc-context[data-open="true"] .sc-context-chevron { transform:rotate(90deg); }
.sc-live .sc-context-title { flex:none; font-size:10px; font-weight:600; text-transform:uppercase; letter-spacing:.06em; }
.sc-live .sc-context-preview { flex:1 1 auto; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; font:12px/1.4 var(--sc-prose); color:var(--text3); }
.sc-live .sc-context[data-open="true"] .sc-context-preview { visibility:hidden; }
.sc-live .sc-context-body { flex:1 1 auto; min-height:0; overflow-y:auto; overscroll-behavior:contain; padding:10px 14px 12px; }
.sc-live .sc-context-body[hidden] { display:none; }
.sc-live .sc-context .sc-current { grid-template-columns:minmax(0,1fr); margin-top:0; padding-top:0; border-top:0; }
.sc-live .sc-current h3 { margin:0 0 4px; color:var(--text2); font-size:12px; font-weight:500; text-transform:uppercase; letter-spacing:.06em; }
.sc-live .sc-current p { margin:0; overflow-wrap:anywhere; }
.sc-live .sc-update { grid-column:1/-1; font-size:12px; color:var(--text2); }
.sc-live .sc-current-target { grid-column:1/-1; font-size:13px; color:var(--text2); }
.sc-live .sc-investigation-banner { grid-column:1/-1; padding:0 0 8px; border-bottom:1px solid var(--border); }
.sc-live .sc-investigation-banner h2 { font-size:17px; margin:0 0 5px; color:var(--heading-color); }
.sc-live .sc-links { display:flex; flex-wrap:wrap; gap:6px 12px; margin:8px 0; }
.sc-live .sc-links a,.sc-live .sc-session-link { color:var(--cyan); font-size:13px; text-underline-offset:3px; min-height:30px; display:inline-flex; align-items:center; }
.sc-live .sc-journal-reader,.sc-live .hb-card-body,.sc-live .event-message,.sc-live .plg-card,.sc-live .sc-followup { font-family:var(--sc-prose); font-size:15px; line-height:1.7; }
.sc-live .sc-journal-reader { max-width:76ch; margin:0 auto; padding:10px 0 20px; overflow-wrap:anywhere; }
.sc-live .sc-journal-reader h2 { font-size:24px; line-height:1.3; color:var(--heading-color); margin:6px 0 14px; letter-spacing:-.025em; }
.sc-live .sc-journal-reader h3 { font-size:16px; line-height:1.4; color:var(--heading-color); margin:16px 0 5px; }
.sc-live .sc-journal-reader p { margin:8px 0; }
.sc-live .sc-byline { color:var(--text2); font-size:12px; margin:0 0 10px; }
.sc-live .sc-capsule-outcome { color:var(--text-bright); font-size:17px; line-height:1.6; }
.sc-live .sc-capsule-facts { border-top:1px solid var(--border); margin-top:16px; padding-top:4px; }
.sc-live .sc-capsule-facts dt { color:var(--text2); font-size:13px; margin-top:12px; }
.sc-live .sc-capsule-facts dd { margin:3px 0 0; }
.sc-live .sc-journal-technical { border-top:1px solid var(--border3); margin-top:20px; padding-top:4px; }
.sc-live :is(.sc-journal-technical,.sc-investigation-events,.sc-controls,.sc-followup) summary { min-height:44px; padding:10px 0; cursor:pointer; color:var(--text-bright); font-size:14px; }
.sc-live :is(.sc-journal-reader,.hb-card-body) :is(pre,code),.sc-live .event-code { font-family:"JetBrains Mono",monospace; }
.sc-live :is(.sc-journal-reader,.hb-card-body) pre { font-size:13px!important; line-height:1.6!important; white-space:pre; overflow:auto; }
.sc-live :is(.sc-journal-reader,.hb-card-body) code { font-size:.87em; }
.sc-live .sc-technical-body { padding:0 0 12px; }
.sc-live .sc-technical-body p,.sc-live .hb-card-body p { line-height:1.75!important; }
.sc-live .sc-technical-body>div[style*="font-weight:600"] { font-size:17px!important; margin-top:22px!important; }
.sc-live .sc-event-meta { font:12px/1.5 var(--sc-prose); color:var(--text2); margin:4px 0 8px 26px; display:flex; gap:4px 10px; flex-wrap:wrap; }
.sc-live .sc-event-meta a { color:var(--cyan); }
.sc-live .sc-followup { border-left:3px solid var(--cyan); background:var(--bg2); padding:10px 14px; margin:12px 0; font-size:14px; }
.sc-live .sc-followup.sc-unresolved { border-color:var(--amber); }
.sc-live .sc-followup p { margin:6px 0; }
.sc-live .sc-status { color:var(--text-bright); font-weight:600; }
.sc-live .sc-investigation-group { border:1px solid var(--border3); border-radius:6px; margin:10px; overflow:hidden; }
.sc-live .sc-investigation-head { padding:10px 14px; background:var(--bg2); font-family:var(--sc-prose); }
.sc-live .sc-investigation-head h3 { font-size:15px; line-height:1.5; color:var(--text-bright); margin:0; }
.sc-live .sc-investigation-events>summary { padding:10px 14px; }
.sc-live .sc-panel-empty { padding:20px; color:var(--text2); font:14px/1.65 var(--sc-prose); }
.sc-live.sc-reader-focus .main { grid-template-columns:minmax(0,920px); grid-template-rows:minmax(0,1fr); grid-template-areas:"journal"; justify-content:center; }
.sc-live.sc-reader-focus .feed,.sc-live.sc-reader-focus .heartbeats-panel,.sc-live.sc-reader-focus .sc-context { display:none!important; }
.sc-live.sc-reader-focus .journal-panel { display:flex!important; }
.sc-live.sc-reader-focus .journal-content { padding-left:clamp(14px,4vw,45px); padding-right:clamp(14px,4vw,45px); }
.sc-live .sc-journal-technical[open] .journal-svg { margin-bottom:22px; }
@media(max-width:1023px) { .sc-live .sc-controls { margin:0 0 12px; border-radius:0; } .sc-live .sc-controls-row { align-items:stretch; } .sc-live .sc-controls label { max-width:none; } .sc-live .sc-context { overflow:visible; margin:0 0 12px; } .sc-live .sc-context-head { min-height:44px; } .sc-live .sc-context-title,.sc-live .sc-context-chevron { font-size:11px; } .sc-live .sc-context-body,.sc-live .sc-reader-context-body { max-height:none; overflow:visible; } }
@media(max-width:599px) { .sc-live .sc-controls { padding:12px; } .sc-live .sc-context-title,.sc-live .sc-context-chevron { font-size:12px; } .sc-live .sc-context-preview { font-size:13px; } .sc-live .sc-controls label { flex-basis:100%; } .sc-live .sc-current { grid-template-columns:1fr; } .sc-live .sc-journal-reader { font-size:16px; } .sc-live .sc-journal-reader h2 { font-size:23px; } .sc-live .sc-notice,.sc-live .sc-byline,.sc-live .sc-event-meta,.sc-live .sc-update,.sc-live .sc-controls label,.sc-live .sc-links a,.sc-live .sc-session-link { font-size:14px; } .sc-live .sc-links a,.sc-live .sc-session-link { min-height:44px; } .sc-live .sc-investigation-group { margin:8px 0; } }
@media(prefers-reduced-motion:reduce) { .sc-live,.sc-live * { scroll-behavior:auto!important; animation:none!important; transition:none!important; } }
/* Research journal: two independent frames, one composed reading surface. */
.sc-live.sc-unified .main { display:grid; grid-template-columns:minmax(0,1.35fr) minmax(340px,1fr); grid-template-rows:minmax(0,1fr); grid-template-areas:"journal feed"; gap:14px; min-height:0; }
.sc-live.sc-unified .research-journal { grid-area:journal; min-width:0; min-height:0; overflow-y:auto; overflow-x:hidden; display:block; overscroll-behavior:contain; }
.sc-live.sc-unified .feed { grid-area:feed; min-width:0; min-height:0; }
.sc-live.sc-unified.sc-reader-focus .main { grid-template-columns:minmax(0,960px); grid-template-areas:"journal"; justify-content:center; }
.sc-live.sc-unified .journal-header { position:sticky; top:0; z-index:2; display:flex; align-items:center; justify-content:space-between; gap:12px; background:var(--bg1); min-height:42px; padding:8px 16px; }
.sc-unified .research-rss { display:flex; gap:12px; font-size:10px; text-transform:none; letter-spacing:0; }
.sc-unified .research-rss a { color:var(--text2); }
.sc-unified #research-reflection-status { color:var(--text2); font:12px/1.5 var(--sc-prose); padding:0 16px; }
.sc-unified #research-reflection-status:empty { display:none; }
.sc-unified .research-context { border-bottom:1px solid var(--border); padding:0 16px; font:14px/1.65 var(--sc-prose); }
.sc-unified .research-context>summary { display:flex; align-items:center; justify-content:space-between; gap:12px; cursor:pointer; color:var(--text2); min-height:40px; font-size:12px; }
.sc-unified .research-context>summary:before { content:'+'; color:var(--cyan); font-size:18px; }
.sc-unified .research-context[open]>summary:before { content:'−'; }
.sc-unified .research-context>summary>span:first-of-type { flex:1; }
.sc-unified .research-context>summary>span:last-of-type { font-size:11px; max-width:35%; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
.sc-unified .research-context[open] { padding-bottom:16px; }
.sc-unified .research-context .sc-current { margin-top:0; padding-top:0; border:0; grid-template-columns:1fr; }
.sc-live.sc-unified .journal-content { padding:12px clamp(16px,2vw,32px) 20px; }
.sc-unified .research-edition { max-width:78ch; padding-top:0; }
.sc-live .research-edition-label { font:600 10px/1.5 var(--font-ui,var(--sc-prose)); text-transform:uppercase; letter-spacing:.12em; color:var(--cyan); margin:4px 0 12px; }
.sc-unified .research-lesson { border:1px solid var(--border2); border-radius:8px; margin:10px 0; overflow:hidden; background:var(--bg1); }
.sc-unified .research-lesson>summary { display:flex; align-items:center; gap:12px; padding:13px 16px; cursor:pointer; color:var(--heading-color); font:600 clamp(17px,1.4vw,22px)/1.3 var(--font-reading,var(--sc-prose)); letter-spacing:-.02em; }
.sc-unified .research-lesson>summary:after { content:'+'; margin-left:auto; color:var(--text2); font:18px var(--font-ui,var(--sc-prose)); }
.sc-unified .research-lesson[open]>summary:after { content:'−'; }
.sc-unified .research-lesson-number { width:26px; height:26px; border:1px solid var(--border2); border-radius:50%; display:grid; place-items:center; flex:none; color:var(--cyan); font:12px var(--font-ui,var(--sc-prose)); }
.sc-unified .research-lesson-body { padding:0 18px 18px; }
.sc-live.sc-unified .research-question { color:var(--cyan); font-size:14px; line-height:1.55; margin:4px 0 12px; }
.sc-live.sc-unified .research-lede { color:var(--text-bright); font-size:16px; line-height:1.65; margin:10px 0 16px; }
.sc-unified .research-figure { margin:18px -4px 14px; min-width:0; }
.sc-unified .research-figure svg { display:block; width:100%; height:auto; max-height:none; }
.sc-unified .research-figure figcaption { margin:9px 4px 0; color:var(--text2); font:12px/1.6 var(--sc-prose); }
.sc-unified .research-steps { display:grid; grid-template-columns:repeat(3,minmax(0,1fr)); gap:12px; list-style:none; padding:0; margin:16px 0; counter-reset:step; }
.sc-unified .research-steps li { border-top:2px solid var(--border2); padding-top:10px; font-size:12px; line-height:1.55; counter-increment:step; }
.sc-unified .research-steps strong { display:block; font-size:13px; color:var(--heading-color); margin-bottom:5px; }
.sc-unified .research-steps strong:before { content:counter(step) '. '; color:var(--cyan); }
.sc-unified .research-steps span { color:var(--text2); }
.sc-unified .research-takeaway { border-left:3px solid var(--cyan); padding:8px 12px; background:var(--bg2); margin:16px 0; }
.sc-unified .research-takeaway>strong { font-size:12px; color:var(--cyan); }
.sc-live.sc-unified .research-takeaway p { font-size:14px; margin:4px 0; line-height:1.6; }
.sc-live.sc-unified .research-limit { font-size:13px; line-height:1.65; color:var(--text2); margin:14px 0; }
.sc-unified .research-limit strong { color:var(--amber); }
.sc-unified :is(.research-source-note,.research-originals)>summary { color:var(--text2); font:12px/1.5 var(--sc-prose); min-height:40px; padding:10px 0; cursor:pointer; }
.sc-unified .research-source-note { border-top:1px solid var(--border); margin-top:12px; font-size:13px; }
.sc-unified .research-reflections:empty { display:none; }
.sc-unified .research-reflections { margin-top:24px; }
.sc-unified .research-reflection { border-top:1px solid var(--border2); padding:16px 0 0; margin-top:12px; }
.sc-unified .research-reflection-label { color:var(--cyan); font:600 10px/1.5 var(--sc-prose); text-transform:uppercase; letter-spacing:.08em; }
.sc-live.sc-unified .research-reflection h3 { font:600 20px/1.35 var(--font-reading,var(--sc-prose)); margin:7px 0; }
.sc-unified .research-reflection-excerpt { color:var(--text2); font-size:14px; line-height:1.65; }
.sc-unified .research-reflection .hb-card { margin:0; border:0; }
.sc-unified .research-reflection .hb-card-body { max-height:none!important; }
.sc-unified .research-next { padding:14px 0; margin-top:14px; border-top:1px solid var(--border2); }
.sc-unified .research-next>span { color:var(--amber); font:600 10px var(--sc-prose); text-transform:uppercase; letter-spacing:.1em; }
.sc-live.sc-unified .research-next p { font-size:14px; color:var(--text2); margin:8px 0 0; }
.sc-unified .research-originals { border-top:1px solid var(--border2); margin-top:16px; }
.sc-unified #research-unassigned { padding:0 16px; }
@media(max-width:1023px) {
 .sc-live.sc-unified .main { display:block; min-height:0; }
 .sc-live.sc-unified .research-journal { overflow:visible; border-radius:6px; }
 .sc-live.sc-unified .journal-header { position:static; }
 body.mobile-view-heartbeats .sc-live.sc-unified .journal-panel { display:block!important; }
 .sc-live.sc-unified .research-lesson>summary { min-height:48px; }
 .sc-unified .research-rss a { display:inline-flex; align-items:center; min-height:36px; }
}
@media(max-width:599px) {
 .sc-live.sc-unified .journal-content { padding:12px 12px 20px; }
 .sc-unified .research-lesson-body { padding:0 12px 14px; }
 .sc-unified .research-lesson>summary { padding:12px; font-size:19px; }
 .sc-unified .research-steps { grid-template-columns:1fr; gap:8px; }
 .sc-unified .research-steps li { border-top:0; border-left:2px solid var(--border2); padding:0 0 0 10px; font-size:14px; }
 .sc-live.sc-unified .research-lede { font-size:16px; }
 .sc-unified .research-rss { gap:8px; font-size:10px; }
 .sc-live.sc-unified .research-question,.sc-live.sc-unified .research-limit { font-size:14px; }
}

`;

export const SESSION_CONTINUITY_JS = String.raw`
var SC={data:null,phase:'idle',error:'',fetchedAt:0,promise:null,session:'',investigation:'',reader:false,allEvents:[],views:{},renderedKey:'',bound:false};
var scArchiveHashes=new WeakMap();
function scText(v) { return typeof v==='string'||typeof v==='number'?String(v):''; }
function scEsc(v) { return scText(v).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;').replace(/'/g,'&#39;'); }
function scArray(v) { return Array.isArray(v)?v:[]; }
function scId(v) { var s=scText(v); return /^[a-zA-Z0-9][a-zA-Z0-9_.:-]{0,159}$/.test(s)?s:''; }
function scSid(s) { return scId(s && (s.session_id||s.id)); }
function scCapsuleFor(id) { var rows=SC.data&&SC.data.sessions;return rows&&Object.prototype.hasOwnProperty.call(rows,id)?rows[id]:null; }
function scDate(v) { var d=new Date(v); return v && Number.isFinite(d.getTime())?d.toISOString().slice(0,16).replace('T',' ')+' UTC':'Date not recorded'; }
function scStatus(v) { return ({open:'Open',answered:'Answered',resolved:'Resolved',revised:'Revised',verified:'Verified',paused:'Paused'})[v]||'Status unknown'; }
function scURL(session,investigation,panel,reader) {
  var q=new URLSearchParams(); if(scId(session)) q.set('session',session); if(scId(investigation)) q.set('investigation',investigation);
  if(panel==='live') q.set('panel','activity'); else if(['journals','heartbeats','activity'].indexOf(panel)>=0) q.set('panel',panel); if(reader) q.set('reader','1');
  return '/live'+(q.toString()?'?'+q.toString():'');
}
function scReadURL() {
  var q=new URLSearchParams(window.location.search); SC.session=scId(q.get('session')); SC.investigation=scId(q.get('investigation')); SC.reader=q.get('reader')==='1';
  var panel=q.get('panel'); window._mobileSubView=panel==='activity'?'live':'journals'; SC.reflectionJump=panel==='heartbeats';
  if(typeof _isCompact==='function' && _isCompact()) { document.body.classList.remove('mobile-view-live','mobile-view-journals','mobile-view-heartbeats'); document.body.classList.add('mobile-view-'+window._mobileSubView); }
}
function scCurrentURL(panel) { return scURL(SC.session,SC.investigation,panel||window._mobileSubView,SC.reader); }
function scKey() { return SC.session+'|'+SC.investigation+'|'+SC.reader; }
function scCaptureReading() {
  if(SC.restoring||!SC.renderedKey || typeof document==='undefined') return;
  var root=document.querySelector('.sc-live'); if(!root) return;
  var previous=SC.views[SC.renderedKey];var saved={scroll:{},details:[],detailState:Object.assign({},previous&&previous.detailState||{}),journals:[],focus:null,summaryFocus:null};
  ['#content','.journal-panel','#hb-scroll','#event-list','.feed','.sc-context-body','.sc-reader-context-body'].forEach(function(selector){var el=document.querySelector(selector);if(el)saved.scroll[selector]=el.scrollTop;});
  root.querySelectorAll('details[open][data-sc-detail]:not([data-sc-auto-open])').forEach(function(el){saved.details.push(el.getAttribute('data-sc-detail'));});
  root.querySelectorAll('details[data-sc-detail]').forEach(function(el){if(!el.hasAttribute('data-sc-auto-open')||!el.open)saved.detailState[el.getAttribute('data-sc-detail')]=el.open;});
  root.querySelectorAll('.journal-entry.open').forEach(function(el){saved.journals.push(el.id);});
  var active=document.activeElement; if(active && root.contains(active)){if(active.id)saved.focus=active.id;else if(active.tagName==='SUMMARY'&&active.parentElement.hasAttribute('data-sc-detail'))saved.summaryFocus=active.parentElement.getAttribute('data-sc-detail');}
  SC.views[SC.renderedKey]=saved;
}
function scRestoreReading() {
  if(SC.restoring)return;
  SC.renderedKey=scKey(); var saved=SC.views[SC.renderedKey],root=document.querySelector('.sc-live'); if(!root||!saved)return;
  SC.restoring=true;
  try {
    root.querySelectorAll('.journal-entry').forEach(function(el){var open=saved.journals.indexOf(el.id)>=0;el.classList.toggle('open',open);var head=el.querySelector('.journal-entry-header');if(head)head.setAttribute('aria-expanded',String(open));});
    saved.journals.forEach(function(id){var el=document.getElementById(id);if(el&&typeof renderLazyJournalContent==='function')renderLazyJournalContent(el);});
    // Cached lazy journals now exist, so restore their nested disclosures too.
    root.querySelectorAll('details[data-sc-detail]').forEach(function(el){var key=el.getAttribute('data-sc-detail');if(saved.detailState&&Object.prototype.hasOwnProperty.call(saved.detailState,key))el.open=saved.detailState[key];else if(saved.details.indexOf(key)>=0)el.open=true;});
    Object.keys(saved.scroll).forEach(function(selector){var el=document.querySelector(selector);if(el)el.scrollTop=saved.scroll[selector];});
    if(saved.focus){var focus=document.getElementById(saved.focus);if(focus)focus.focus({preventScroll:true});}
    else if(saved.summaryFocus){var detail=Array.from(root.querySelectorAll('details[data-sc-detail]')).find(function(el){return el.getAttribute('data-sc-detail')===saved.summaryFocus;});if(detail&&detail.firstElementChild)detail.firstElementChild.focus({preventScroll:true});}
  } finally {SC.restoring=false;}
}

function scNavigate(session,investigation,panel,reader,replace) {
  scCaptureReading(); SC.session=scId(session); SC.investigation=scId(investigation); if(typeof reader==='boolean')SC.reader=reader;
  if(panel)window._mobileSubView=panel;
  var url=scCurrentURL(); history[replace?'replaceState':'pushState']({view:'live'},'',url);
  scReadURL(); if(typeof currentView!=='undefined')currentView='live';
  if(typeof renderLiveView==='function')renderLiveView(); if(typeof _syncSubviewControls==='function')_syncSubviewControls(window._mobileSubView||'live');
}
function scMergeEvents(ring,archive) {
  var out=[],seen=Object.create(null),archived=scArray(archive);
  scArray(archive).concat(scArray(ring)).forEach(function(e,index){
    if(!e||typeof e!=='object')return; var id=scId(e.event_id);
    if(id && seen[id]!==undefined){
      var prev=out[seen[id]];
      var fromRing=prev._scArchived&&index>=archived.length,fingerprint=scText(e._identity_sha256),hasFingerprint=/^[a-f0-9]{64}$/.test(fingerprint);
      if(fromRing&&hasFingerprint&&prev._scOriginalHash&&prev._scOriginalHash!==fingerprint)prev._scConflict=true;
      if(scEventIdentityValue(prev)!==scEventIdentityValue(e)) {
        if(fromRing&&scEventIdentityValue(scDisplayEvent(prev))===scEventIdentityValue(e)){prev._scDisplayNormalized=true;if(!hasFingerprint||!prev._scOriginalHash)prev._scIdentityUnverified=true;}
        else prev._scConflict=true;
      }
      if(fromRing&&hasFingerprint&&!prev._scOriginalHash)prev._scIdentityUnverified=true;
      return;
    }
    var copy=Object.assign({},e,{_scArchived:index<archived.length,_scOriginalHash:scArchiveHashes.get(e)});if(id)seen[id]=out.length;out.push(copy);
  });
  return out.sort(function(a,b){return (Date.parse(a.timestamp||a.received_at)||0)-(Date.parse(b.timestamp||b.received_at)||0);});
}
function scCanonicalValue(v) { if(Array.isArray(v))return v.map(scCanonicalValue);if(v&&typeof v==='object'){var out=Object.create(null);Object.keys(v).sort().forEach(function(k){out[k]=scCanonicalValue(v[k]);});return out;}return v; }
function scEventIdentityValue(event,originalPayload) {
  var original=Object.create(null);Object.keys(event).forEach(function(k){if(['received_at','_identity_sha256'].indexOf(k)<0&&(originalPayload||k.indexOf('_sc')!==0))original[k]=event[k];});
  return JSON.stringify(scCanonicalValue(original));
}
async function scHashArchiveEvents(events) {
  if(typeof crypto==='undefined'||!crypto.subtle||typeof TextEncoder==='undefined')return;
  await Promise.all(scArray(events).map(async function(e){
    if(!e||typeof e!=='object'||scArchiveHashes.has(e))return;
    try{var hash=await crypto.subtle.digest('SHA-256',new TextEncoder().encode(scEventIdentityValue(e,true)));scArchiveHashes.set(e,Array.from(new Uint8Array(hash)).map(function(n){return n.toString(16).padStart(2,'0');}).join(''));}catch(_){}
  }));
}
function scDisplayEvent(event) {
  var e=Object.assign({},event);
  if(e.type==='insight'&&scText(e.message).indexOf('[hypothesis]')===0){e.type='hypothesis';e.message=e.message.slice(12).trimStart();}
  var limit=scText(e.message).indexOf('<svg')>=0?4000:2000;
  if(['sysmetrics','vitals','inverter'].indexOf(e.type)<0&&scText(e.message).length>limit)e.message=e.message.slice(0,limit)+'...';
  if(scText(e.target).length>120)e.target=e.target.slice(0,120)+'...';return e;
}
function scAnchor(e) {
  if(!e||['session_start','session_end'].indexOf(e.type)<0)return '';
  var explicit=scId(e.session_id);if(explicit)return explicit;
  var m=scText(e.target).match(/^session[_ -]([a-zA-Z0-9][a-zA-Z0-9_.-]*)$/);return m?scId(m[1]):'';
}
function scAttributeEvents(events) {
  var out=scArray(events).map(function(e){var sid=scId(e.session_id);return Object.assign({},e,{_scSession:sid,_scAttribution:sid?(e.attribution==='inferred'?'inferred':'explicit'):'unassigned'});});
  var start=-1,session='';
  function assign(end) { for(var j=start;j<=end;j++){if(!out[j]._scSession){out[j]._scSession=session;out[j]._scAttribution='inferred';}} }
  for(var i=0;i<out.length;i++) {
    var e=out[i],anchor=scAnchor(e);if(!anchor)continue;
    if(e.type==='session_start') { if(start>=0)assign(i-1); start=i;session=anchor; }
    else if(e.type==='session_end') { if(start>=0 && anchor===session)assign(i);start=-1;session=''; }
    if(!e._scSession){e._scSession=anchor;e._scAttribution='inferred';}
  }
  return out;
}
function scInvestigations() { return scArray(SC.data && SC.data.investigations); }
function scInvestigationFor(e) {
  var id=scId(e && e.investigation_id);
  if(id){var explicit=scInvestigations().find(function(r){return r.investigation_id===id;});return {id:id,title:explicit&&explicit.title||id,attribution:'explicit'};}
  var matches=scInvestigations().filter(function(r){return !r.conflict && scArray(r.session_ids).map(String).indexOf(e._scSession)>=0 && scArray(r.targets).indexOf(e.target)>=0;});
  var ids=Array.from(new Set(matches.map(function(r){return r.investigation_id;})));
  return ids.length===1?{id:ids[0],title:matches[0].title||ids[0],attribution:'reviewed link'}:null;
}
function scInvestigationSessions() {
  var ids=[];scInvestigations().filter(function(r){return r.investigation_id===SC.investigation;}).forEach(function(r){scArray(r.session_ids).forEach(function(id){if(scId(id)&&ids.indexOf(String(id))<0)ids.push(String(id));});});
  Object.keys(SC.data&&SC.data.sessions||{}).forEach(function(id){if(scCapsuleRows(SC.data.sessions[id]).some(function(c){return scCapsuleScopes(c).indexOf(SC.investigation)>=0;})&&ids.indexOf(id)<0)ids.push(id);});
  scArray(typeof heartbeatsData!=='undefined'&&heartbeatsData&&heartbeatsData.entries).forEach(function(e){var scopes=scArray(e.investigation_ids).concat(e.investigation_id?[e.investigation_id]:[]),id=scId(e.session_id||e.session);if(id&&scopes.indexOf(SC.investigation)>=0&&ids.indexOf(id)<0)ids.push(id);});
  SC.allEvents.forEach(function(e){var inv=scInvestigationFor(e);if(inv&&inv.id===SC.investigation&&e._scSession&&ids.indexOf(e._scSession)<0)ids.push(e._scSession);});return ids;
}
function scSessionAllowed(id) { return (!SC.session||String(id)===SC.session) && (!SC.investigation||scInvestigationSessions().indexOf(String(id))>=0); }
function scFilterEvents(events) { return events.filter(function(e){var inv=scInvestigationFor(e);return (!SC.session||e._scSession===SC.session)&&(!SC.investigation||inv&&inv.id===SC.investigation);}); }
function scFilterHeartbeats(entries) { return scArray(entries).filter(function(e){var scopes=scArray(e.investigation_ids).concat(e.investigation_id?[e.investigation_id]:[]);return scSessionAllowed(scId(e.session_id||e.session))&&(!SC.investigation||!scopes.length||scopes.indexOf(SC.investigation)>=0);}); }
function scEventMessage(e) {
  var msg=scText(e&&e.message),analogy=scText(e&&e.analogy).trim(); if(!analogy||msg.indexOf('<svg')>=0)return msg;
  var norm=function(s){return s.trim().replace(/\s+/g,' ');};
  return msg.split('||').filter(function(part,i){return i===0||norm(part)!==norm(analogy);}).join('||').trim();
}
function scSafePath(value) {
  var p=scText(value),parts=p.split('/'),dots=['.roads.json','.proof-kind-summary.json','.axiom-closure-census.json','.progress-observatory.json'];
  if(!p||p.length>512||/[\\%\x00-\x1f]/.test(p)||parts.some(function(s){return !s||s==='.'||s==='..';}))return '';
  if(dots.indexOf(p)>=0)return p;if(parts.some(function(s){return s.charAt(0)==='.';}))return '';
  return ['JOURNAL','META','docs','PhysProof','Papers','dashboard','scripts','tests','data'].indexOf(parts[0])>=0||parts.length===1&&/\.(md|lean)$/.test(p)?p:'';
}
function scEvidence(items) {
  if(!scArray(items).length)return '';
  return '<div class="sc-links">'+items.map(function(e){
    var label=scEsc(e.label||e.path||'Evidence'),path=scSafePath(e.path),url='',attrs='';
    if(path){
      if((path.indexOf('PhysProof/')===0||path==='PhysProof.lean')&&path.endsWith('.lean')){url='/?file='+encodeURIComponent(path);attrs=' data-sc-source="'+scEsc(path)+'"';}
      else {var rev=scText(SC.data&&SC.data.source_revision);if(/^[a-f0-9]{7,64}$/i.test(rev))url='https://git.sr.ht/~thisness-us/PhysProof-alpha/tree/'+rev+'/item/'+path.split('/').map(encodeURIComponent).join('/');}
    } else if(e.url && scText(e.url).length<=2048 && !/[\s\\\x00-\x1f]/.test(e.url)) {try{var u=new URL(e.url);if(['https:','http:'].indexOf(u.protocol)>=0&&!u.username&&!u.password)url=u.href;}catch(_){} }
    return url?'<a href="'+scEsc(url)+'"'+attrs+(attrs?'':' target="_blank" rel="noopener noreferrer"')+'>'+label+'</a>':'<span>'+label+' (link unavailable)</span>';
  }).join('')+'</div>';
}
function scFollowupHTML(r,matched,inferred) {
  var affirmative=['answered','resolved','verified'].indexOf(r.status)>=0;
  var valid=matched && !r.conflict && (!affirmative||r.evidence_valid===true&&scArray(r.evidence).length>0);
  var label=valid?scStatus(r.status):r.conflict?'Conflicting follow-ups':!matched?'Unresolved link':'Resolution evidence unavailable';
  return '<aside class="sc-followup'+(valid?'':' sc-unresolved')+'" data-sc-followup="'+scEsc(r.id)+'"><div class="sc-byline">Follow-up recorded '+scEsc(scDate(r.recorded_at))+' · session '+scEsc(r.session_id||'unknown')+' · '+scEsc(r.author||'author unrecorded')+'</div><span class="sc-status">'+label+'</span><p>'+scEsc(r.summary||'No follow-up summary recorded.')+'</p>'+(inferred?'<p class="sc-byline">Inferred session attribution'+(matched?'; uniquely matched within the available activity.':'; the subject cannot be uniquely established.')+'</p>':'')+scEvidence(r.evidence)+'</aside>';
}
function scEventSubjectMatches(subject,e) {
  if(!subject||subject.kind!=='event')return false;
  if(subject.id)return !!e.event_id && subject.id===e.event_id;
  return !!subject.session_id && String(subject.session_id)===e._scSession && !!subject.target && subject.target===e.target && (!subject.type||subject.type===e.type);
}
function scEventFollowups(e) {
  return scArray(SC.data&&SC.data.followups).filter(function(r){return scEventSubjectMatches(r.subject,e);}).map(function(r){
    var matches=SC.allEvents.filter(function(candidate){return scEventSubjectMatches(r.subject,candidate);});
    var unique=matches.length===1 && r.match_status!=='ambiguous' && !e._scConflict && !e._scIdentityUnverified;
    return scFollowupHTML(r,unique,e._scAttribution==='inferred');
  }).join('');
}
function scHbId(v) { return scText(v).replace(/^heartbeat-/,''); }
function scHeartbeatFollowups(e) {
  var id=scHbId(e.label||e.n);
  var entries=typeof heartbeatsData!=='undefined'&&heartbeatsData?scArray(heartbeatsData.entries):[e];
  var unique=entries.filter(function(candidate){return scHbId(candidate.label||candidate.n)===id;}).length===1;
  return scArray(SC.data&&SC.data.followups).filter(function(r){var s=r.subject;return s&&s.kind==='heartbeat'&&scHbId(s.id)===id&&(!s.session_id||scText(s.session_id)===scText(e.session_id||e.session));}).map(function(r){return scFollowupHTML(r,unique&&r.match_status!=='ambiguous',false);}).join('');
}
function scEventMeta(e) {
  var inv=scInvestigationFor(e),sid=e._scSession;
  return '<div class="sc-event-meta"><span>'+(sid?'Session '+scEsc(sid)+' · '+(e._scAttribution==='inferred'?'inferred':'explicit'):'Session unassigned')+'</span>'+(e.agent?'<span>Agent: '+scEsc(e.agent)+'</span>':'')+(inv?'<a href="'+scURL('',inv.id)+'" data-sc-follow="'+scEsc(inv.id)+'">Follow '+scEsc(inv.title)+(inv.attribution==='reviewed link'?' · reviewed link':'')+'</a>':'')+(e._scConflict?'<span class="sc-warning">Conflicting event identity</span>':'')+(e._scDisplayNormalized?'<span>Live display normalized; original archive shown</span>':'')+(e._scIdentityUnverified?'<span class="sc-warning">Original/live identity unverified; normalized displays agree.</span>':'')+'</div>';
}
function scRenderEventGroups(list,renderOne,threadKey) {
  var grouped=Object.create(null),emitted=Object.create(null),out=[];
  list.forEach(function(e,i){var inv=scInvestigationFor(e);if(inv){if(!grouped[inv.id])grouped[inv.id]={info:inv,rows:[]};grouped[inv.id].rows.push({e:e,i:i});}});
  for(var i=0;i<list.length;i++) {
    var e=list[i],inv=scInvestigationFor(e);
    if(inv) {
      if(emitted[inv.id])continue;emitted[inv.id]=true;var group=grouped[inv.id],rows=group.rows;
      if(rows.length<2){out.push(renderOne(e,i));continue;}
      out.push('<section class="sc-investigation-group" data-sc-investigation="'+scEsc(inv.id)+'"><header class="sc-investigation-head"><h3>'+scEsc(inv.title)+'</h3><a class="sc-session-link" href="'+scURL('',inv.id)+'" data-sc-follow="'+scEsc(inv.id)+'">Follow across sessions · '+rows.length+' linked steps</a></header>'+renderOne(rows[0].e,rows[0].i)+'<details class="sc-investigation-events" data-sc-detail="investigation-'+scEsc(inv.id)+'"><summary>Earlier linked steps · '+(rows.length-1)+'</summary>'+rows.slice(1).map(function(r){return renderOne(r.e,r.i);}).join('')+'</details></section>');
      continue;
    }
    var key=threadKey&&threadKey(e),run=[{e:e,i:i}];
    if(key)while(i+1<list.length&&!scInvestigationFor(list[i+1])&&threadKey(list[i+1])===key){i++;run.push({e:list[i],i:i});}
    if(run.length<2)out.push(renderOne(e,run[0].i));
    else {
      var arc=run.map(function(r){return scText(r.e&&r.e.type);}).filter(Boolean).slice(0,5).join(' → ');
      var inflections=[];
      var INF_MAP={surprise:'⚡ surprise',proved:'✓ proved',deadend:'✗ deadend',counterexample:'✗ counterexample',insight:'💡 insight',discovery:'💡 discovery',pivot:'↻ pivot'};
      var seenInf={};
      run.forEach(function(r){var t=r.e&&r.e.type;if(t&&INF_MAP[t]&&!seenInf[t]){seenInf[t]=1;inflections.push('<span class="sc-inflection-badge sc-inf-'+scEsc(t)+'" style="margin-left:6px;font-size:10px;padding:1px 6px;border-radius:8px;border:1px solid var(--border);background:var(--bg2)">'+INF_MAP[t]+'</span>');}});
      out.push('<details class="sc-investigation-events" data-sc-detail="target-'+scEsc(key)+'"><summary>'+scEsc(e.target)+' · '+run.length+' consecutive steps in session '+scEsc(e._scSession)+(arc?' ('+scEsc(arc)+')':'')+inflections.join('')+'</summary>'+run.map(function(r){return renderOne(r.e,r.i);}).join('')+'</details>');
    }
  }
  return out.join('');
}
function scJournalParts(markdown) {
  var body=scText(markdown).replace(/^\uFEFF/,'');
  if(/^---\r?\n/.test(body)){var end=body.search(/\r?\n---\s*(?:\r?\n|$)/);if(end>=0)body=body.slice(end).replace(/^\r?\n---\s*(?:\r?\n|$)/,'');}
  var title='',m=body.match(/^\s*#\s+([^\r\n]+)\r?\n?/);if(m){title=m[1];body=body.slice(m[0].length);}
  return {title:title,body:body.trim()};
}
function scCapsuleHTML(c) {
  var scopes=scCapsuleScopes(c);
  return '<section class="sc-authored-account"><h3>'+scEsc(c.title||'Authored account')+'</h3><p class="sc-byline">Authored reader capsule · '+scEsc(c.author||'author unrecorded')+' · '+scEsc(scDate(c.recorded_at))+' · '+(scopes.length?'Investigation: '+scopes.map(scEsc).join(', '):'Session account; investigation not specified')+'</p>'+(c.evidence_valid===false?'<p class="sc-warning">Recorded evidence is missing.</p>':'')+'<p class="sc-capsule-outcome">'+scEsc(c.outcome||'Outcome not recorded.')+'</p>'+(scArray(c.changes).length?'<h3>What changed</h3><ul>'+c.changes.map(function(s){return '<li>'+scEsc(s)+'</li>';}).join('')+'</ul>':'')+'<dl class="sc-capsule-facts"><dt>What remains uncertain</dt><dd>'+scEsc(c.uncertainty||'Uncertainty not recorded.')+'</dd><dt>Next decision</dt><dd>'+scEsc(c.next_decision||'No next decision recorded.')+'</dd></dl>'+scEvidence(c.evidence)+'</section>';
}
function scCapsuleRows(c) { return c?(scArray(c.records).length?c.records:[c]):[]; }
function scCapsuleScopes(c) { return Array.from(new Set(scArray(c.investigation_ids).concat(c.investigation_id?[c.investigation_id]:[]))); }
function scContextCapsule(c) {
  var rows=scCapsuleRows(c).filter(function(r){return !SC.investigation||scCapsuleScopes(r).indexOf(SC.investigation)>=0;});
  return rows.length===1&&!rows[0].conflict&&rows[0].evidence_valid!==false?rows[0]:null;
}
function scOriginalJournal(session) {
  var sid=scSid(session),c=scCapsuleFor(sid),parts=scJournalParts(session.markdown),title=scJournalTitle(session);
  var missing=!SC.data||SC.error?'Continuity records are unavailable; capsule presence is unknown.':parseInt(sid,10)>=916?'Required reader capsule missing from the available report.':/^\d+/.test(sid)?'No authored reader capsule is available for this legacy record.':'No authored reader capsule is recorded in the available report.';
  var capsule=c?scCapsuleRows(c).map(scCapsuleHTML).join(''):'<p class="sc-notice">'+missing+' The original journal remains below.</p>';
  if(c&&c.conflict) capsule='<p class="sc-warning">Conflicting capsule records. Accounts sharing a subject need review; no single outcome is selected.</p>'+capsule;
  else if(scCapsuleRows(c).length>1) capsule='<p class="sc-notice">Multiple authored accounts share this session. Each is shown below.</p>'+capsule;
  var svg=typeof ppSvgSlotsHtml==='function'?ppSvgSlotsHtml(session):'';
  return '<article class="sc-journal-reader" data-sc-session="'+scEsc(sid)+'"><h2>'+scEsc(title)+'</h2><div class="sc-session-capsule">'+capsule+'</div>'+(svg?'<div class="journal-svg sc-journal-artwork-stage" title="Click to open in Session Art &amp; Haiku Lightbox" data-sess-id="'+scEsc(sid)+'" onclick="if(window.openSessionArtFromBtn)openSessionArtFromBtn(this)">'+svg+'</div>':'')+'<details class="sc-journal-technical" data-sc-detail="journal-'+scEsc(sid)+'"'+(!c?' open data-sc-auto-open="true"':'')+'><summary>Full technical record</summary><div class="sc-technical-body">'+(parts.body?renderMd(parts.body):'<p>'+scEsc(session.summary||'Journal content is not available.')+'</p>')+'</div></details></article>';
}
// Reading editions are composed from attributed sources. They never replace a
// historical capsule, reflection or journal, and excerpts remain labelled.
function scReadingText(value) {
  return scText(value).replace(/<(svg|style|script)\b[^>]*>[\s\S]*?<\/\1>/gi,' ')
    .replace(/<!--[\s\S]*?-->/g,' ').replace(/\x60\x60\x60[\s\S]*?\x60\x60\x60/g,' ')
    .replace(/<[^>]*>/g,' ').replace(/!?\[([^\]]*)\]\([^)]*\)/g,'$1')
    .replace(/(^|\n)\s*#{1,6}\s+[^\n]*/g,' ').replace(/[*_\x60]/g,'').replace(/\s+/g,' ').trim();
}
function scExcerpt(value,limit) {
  var text=scReadingText(value),max=limit||420;
  if(text.length<=max)return text;
  var end=text.lastIndexOf(' ',max);return text.slice(0,end>max/2?end:max)+'…';
}
function scSessionExplainers(id) {
  var rows=typeof PP_RESEARCH_EXPLAINERS!=='undefined'?PP_RESEARCH_EXPLAINERS:[];
  return scArray(rows).filter(function(r){return scArray(r.session_ids).map(String).indexOf(id)>=0&&(!SC.investigation||scArray(r.investigation_ids).indexOf(SC.investigation)>=0);});
}
function scExplainerHTML(r,index) {
  var analogy=r.analogy||{},figure=typeof ppViewportPairHtml==='function'?ppViewportPairHtml(r.svg,r.svg_mobile):'';
  return '<details class="research-lesson" data-sc-detail="lesson-'+scEsc(r.id)+'"'+(index===0?' open data-sc-auto-open="true"':'')+'>'
    +'<summary><span class="research-lesson-number">'+(index+1)+'</span><span>'+scEsc(r.title)+'</span></summary>'
    +'<div class="research-lesson-body"><p class="research-question">'+scEsc(r.question)+'</p><p class="research-lede">'+scEsc(r.summary)+'</p>'
    +(figure?'<figure class="research-figure">'+figure+'<figcaption>'+scEsc(r.mechanism)+'</figcaption></figure>':'')
    +'<ol class="research-steps">'+scArray(r.steps).map(function(step){return '<li><strong>'+scEsc(step.label)+'</strong><span>'+scEsc(step.text)+'</span></li>';}).join('')+'</ol>'
    +'<div class="research-takeaway"><strong>Why it matters</strong><p>'+scEsc(r.why)+'</p></div>'
    +'<p class="research-limit"><strong>What this leaves open</strong> '+scEsc(r.limitation)+'</p>'
    +'<details class="research-source-note" data-sc-detail="lesson-sources-'+scEsc(r.id)+'"><summary>Analogy, source and scope</summary>'
    +(analogy.text?'<p>'+scEsc(analogy.text)+'</p><p class="sc-byline">Analogy fidelity '+scEsc(analogy.confidence)+'/100 · '+scEsc(analogy.breaks)+'</p>':'')
    +'<p class="sc-byline">Reading note by '+scEsc(r.author)+' · '+scEsc(scDate(r.recorded_at))+'. An explanation of the cited statements; not a new verification receipt.</p>'+scEvidence(r.sources)+'</details></div></details>';
}
function scReflectionRows(id) {
  return scFilterHeartbeats(typeof heartbeatsData!=='undefined'&&heartbeatsData?heartbeatsData.entries:[])
    .filter(function(e){return scId(e.session_id||e.session)===id;});
}
function scReflectionHTML(e,index) {
  var id=scHbId(e.label||e.n),sid=scId(e.session_id||e.session),updates=scHeartbeatFollowups(e);
  var scope=SC.investigation&&!e.investigation_id&&!scArray(e.investigation_ids).length?'<span class="sc-byline">Session reflection; not linked to this investigation individually.</span>':'';
  return '<section class="research-reflection" data-sc-heartbeat-session="'+scEsc(sid)+'"><div class="research-reflection-label">Reflection '+scEsc(id)+(e.date?' · '+scEsc(e.date):'')+'</div>'
    +'<h3>'+scEsc(e.title||'A thought from the work')+'</h3>'+scope
    +(updates?'<p class="research-limit">This reflection has a dated follow-up. Read it alongside the original account.</p>':(index===0?'<p class="research-reflection-excerpt">'+scEsc(scExcerpt(e.body_md||e.haiku,340))+'</p>':''))
    +'<details class="research-source-note" data-sc-detail="reflection-'+scEsc(sid)+'-'+scEsc(id)+'"><summary>'+(updates?'Original reflection and dated follow-up':'Read reflection and original artwork')+'</summary>'
    +renderHeartbeatCardHTML(e,false)+'</details></section>';
}
function scResearchReflections(id) {
  var rows=scReflectionRows(id);
  return rows.slice(0,12).map(scReflectionHTML).join('')+(rows.length>12?'<details class="research-source-note" data-sc-detail="reflection-older-'+scEsc(id)+'"><summary>Earlier reflections · '+(rows.length-12)+'</summary>'+rows.slice(12).map(scReflectionHTML).join('')+'</details>':'');
}
function scRenderJournal(session) {
  var sid=scSid(session),c=scCapsuleFor(sid),accounts=scCapsuleRows(c),lessons=scSessionExplainers(sid);
  var scoped=accounts.filter(function(r){return !SC.investigation||scCapsuleScopes(r).indexOf(SC.investigation)>=0;});
  var primary=scoped.length===1&&!c.conflict&&!scoped[0].conflict&&scoped[0].evidence_valid!==false?scoped[0]:null,parts=scJournalParts(session.markdown);
  var warning=(c&&c.conflict?'<p class="sc-warning">Conflicting authored accounts remain under Sources and full journal; no single outcome is selected.</p>':'')
    +(accounts.some(function(r){return r.evidence_valid===false;})?'<p class="sc-warning">Recorded evidence is missing for an authored account.</p>':'');
  var overview=lessons.length?'<p class="research-edition-label">'+lessons.length+' short explanation'+(lessons.length===1?'':'s')+' · source-guided reading</p>'+lessons.map(scExplainerHTML).join('')
    :'<h2>'+scEsc(scJournalTitle(session))+'</h2>'+(primary?'<p class="research-edition-label">Recorded outcome · '+scEsc(primary.author||'Author unrecorded')+'</p><p class="research-lede">'+scEsc(scExcerpt(primary.outcome,460))+'</p>':accounts.length>1?'<p class="sc-notice">'+accounts.length+' authored accounts are preserved below. Their outcomes are not blended.</p>':'<p class="research-edition-label">Journal excerpt · '+(SC.data&&!SC.error?'no authored short explanation available':'continuity records unavailable')+'</p><p class="research-lede">'+scEsc(scExcerpt(parts.body||session.summary||'No journal text is available for this record.',400))+'</p>')
    +(primary&&primary.changes&&primary.changes.length?'<div class="research-takeaway"><strong>What changed</strong><p>'+scEsc(scExcerpt(primary.changes[0],280))+'</p></div>':'')
    +(primary?'<p class="research-limit"><strong>Still open</strong> '+scEsc(scExcerpt(primary.uncertainty||'Uncertainty not recorded.',240))+'</p>':'');
  var next=primary&&primary.next_decision;
  return '<article class="sc-journal-reader research-edition" data-sc-session="'+scEsc(sid)+'">'+warning+overview
    +'<div class="research-reflections" data-research-reflections="'+scEsc(sid)+'">'+scResearchReflections(sid)+'</div>'
    +(next?'<div class="research-next"><span>Next question</span><p>'+scEsc(scExcerpt(next,320))+'</p></div>':'')
    +'<details class="research-originals" data-sc-detail="originals-'+scEsc(sid)+'"><summary>Sources and full journal</summary>'+scOriginalJournal(session)+scRecordFollowups('session',sid,c&&c.id)+'</details></article>';
}
function scResearchContext(events) {
  return '<details class="research-context" data-sc-detail="research-context"><summary><span>Current context &amp; open questions</span><span>'+scEsc(SC.investigation||'Research notes')+'</span></summary>'+scContextBody(events)+'</details>';
}
function scResearchReflectionStatus() {
  return typeof heartbeatsError!=='undefined'&&heartbeatsError?'<span>Reflections '+(heartbeatsData?'refresh failed; saved records remain.':'could not be loaded.')+'</span> <button type="button" onclick="heartbeatsRetryAt=0;ensureHeartbeats()">Retry reflections</button>':heartbeatsData?'':'Loading reflections…';
}
function scRefreshResearchReflections() {
  var root=document.querySelector('.research-journal');if(!root)return;
  var rows=scFilterHeartbeats(heartbeatsData&&heartbeatsData.entries),missing=rows.some(function(e){var id=scId(e.session_id||e.session);return id&&!document.getElementById('je-'+id);});
  if(missing&&typeof renderLiveView==='function'){renderLiveView();return;}
  var changed=false;
  root.querySelectorAll('[data-research-reflections]').forEach(function(slot){var html=scResearchReflections(slot.getAttribute('data-research-reflections'));if(slot._researchHTML!==html){if(!changed)scCaptureReading();changed=true;slot.innerHTML=html;slot._researchHTML=html;}});
  var orphan=document.getElementById('research-unassigned');
  if(orphan){var html=scResearchReflections('');if(orphan._researchHTML!==html){if(!changed)scCaptureReading();changed=true;orphan.innerHTML=html?'<details data-sc-detail="unassigned-reflections"><summary>Reflections without a session</summary>'+html+'</details>':'';orphan._researchHTML=html;}}
  var status=document.getElementById('research-reflection-status');
  if(status)status.innerHTML=scResearchReflectionStatus();
  if(changed)scRestoreReading();
  if(SC.reflectionJump){
    var target=root.querySelector('.research-reflection');
    if(!target&&rows.length){var entry=document.getElementById('je-'+scId(rows[0].session_id||rows[0].session));if(entry){entry.classList.add('open');var head=entry.querySelector('.journal-entry-header');if(head)head.setAttribute('aria-expanded','true');renderLazyJournalContent(entry);target=entry.querySelector('.research-reflection');}}
    if(target){var ancestor=target.parentElement;while(ancestor&&ancestor!==root){if(ancestor.tagName==='DETAILS')ancestor.open=true;if(ancestor.classList.contains('journal-entry')){ancestor.classList.add('open');var head=ancestor.querySelector('.journal-entry-header');if(head)head.setAttribute('aria-expanded','true');}ancestor=ancestor.parentElement;}var disclosure=target.querySelector('details');if(disclosure)disclosure.open=true;target.scrollIntoView({block:'start'});SC.reflectionJump=false;}
  }
}
function scJournalTitle(session) { var c=scCapsuleFor(scSid(session)),parts=scJournalParts(session.markdown);return c&&scCapsuleRows(c).length===1&&c.title||parts.title||session.title||session.goal||session.summary||'Session '+scSid(session); }
function scFreshness(value) {
  var stamp=Date.parse(value),age=Date.now()-stamp;
  if(!value||!Number.isFinite(stamp)||age<-300000)return {status:'unknown',label:'Update time unknown; worker state unknown.'};
  return {status:age>1800000?'stale':'recent',label:scDate(value)+(age>1800000?' · stale record':' · recent record')+'; worker state unknown.'};
}
function scPendingDecisions() {
  return scArray(SC.data&&SC.data.decisions).filter(function(d){if(!scDecisionAllowed(d))return false;var status=d.effective_status||d.status;return d.conflict||['answered','resolved','verified'].indexOf(status)<0;});
}
function scDecisionAllowed(d) { if(SC.session&&scText(d.session_id)!==SC.session)return false;return !SC.investigation||(d.investigation_id?d.investigation_id===SC.investigation:scInvestigationSessions().indexOf(scText(d.session_id))>=0); }
function scRecordFollowups(kind,id,recordId) {
  return scArray(SC.data&&SC.data.followups).filter(function(r){return r.subject&&r.subject.kind===kind&&(r.subject.id===id||r.subject.id===recordId);}).map(function(r){return scFollowupHTML(r,r.match_status!=='ambiguous',false);}).join('');
}
function scDecisionTrail() {
  var rows=scArray(SC.data&&SC.data.decisions).filter(scDecisionAllowed);if(!rows.length)return '';
  return '<details data-sc-detail="decision-history"><summary>Decision history and dated follow-ups · '+rows.length+'</summary>'+rows.map(function(r){return '<article class="sc-followup"><p class="sc-byline">Original decision · session '+scEsc(r.session_id)+' · '+scEsc(scDate(r.recorded_at))+' · '+scEsc(r.author||'author unrecorded')+'</p>'+(SC.investigation&&!r.investigation_id?'<p class="sc-byline">Session-level context; not explicitly linked to this investigation.</p>':'')+'<p>'+scEsc(r.text)+'</p><p class="sc-byline">Original status: '+scStatus(r.status)+' · Current recorded status: '+(r.conflict?'conflicting records':scStatus(r.effective_status||r.status))+'</p>'+(r.falsifier?'<p>Falsifier: '+scEsc(r.falsifier)+'</p>':'')+scEvidence(r.evidence)+scRecordFollowups('decision',r.decision_id,r.id)+'</article>';}).join('')+'</details>';
}
function scLatestFinding(events) {
  var cognitive=events.filter(function(e){return ['strategy','discovery','pivot','stuck','insight','proved','milestone','counterexample','calibration','note'].indexOf(e.type)>=0&&e.message&&e.message.indexOf('<svg')<0;});
  var aggregate=SC.session&&scCapsuleFor(SC.session);
  if(!aggregate&&SC.investigation)aggregate={records:Object.keys(SC.data&&SC.data.sessions||{}).reduce(function(rows,id){return rows.concat(scCapsuleRows(SC.data.sessions[id]).filter(function(c){return scCapsuleScopes(c).indexOf(SC.investigation)>=0;}));},[])};
  var latest=cognitive[cognitive.length-1],c=scContextCapsule(aggregate);
  return {latest:latest,capsule:c,finding:latest?scEventMessage(latest):c?c.outcome:scCapsuleRows(aggregate).length>1?'Multiple authored accounts are available in the journal; no single finding is selected.':'No finding is recorded in the available selection.'};
}
function scContextHTML(events) {
  var lf=scLatestFinding(events),latest=lf.latest,c=lf.capsule,finding=lf.finding,pending=scPendingDecisions();
  var check=pending.length?pending.map(function(d){return (d.conflict?'Conflicting decision records: ':'')+(SC.investigation&&!d.investigation_id?'Session-level context: ':'')+scText(d.text);}).join(' '):c&&!c.conflict?c.next_decision:'No pending check is recorded in the available selection.';
  var updated=events.reduce(function(v,e){var t=e.timestamp||e.received_at;return Date.parse(t)>Date.parse(v||'1970-01-01')?t:v;},c&&c.recorded_at||'');
  var freshness=scFreshness(updated),investigations=scInvestigations().filter(function(r){return r.investigation_id===SC.investigation;});
  var banner=investigations.length?'<div class="sc-investigation-banner">'+investigations.map(function(r){return '<h2>'+scEsc(r.title||r.investigation_id)+'</h2><p>'+scEsc(r.question)+'</p><p class="sc-byline">'+(r.conflict?'Conflicting investigation records':scStatus(r.effective_status||r.status))+' · authored status, not an automatic verification verdict</p><div class="sc-links">'+scArray(r.session_ids).map(function(s){return '<a href="'+scURL(s,SC.investigation)+'" data-sc-session-link="'+scEsc(s)+'">Session '+scEsc(s)+'</a>';}).join('')+'</div>'+scEvidence(r.evidence)+scRecordFollowups('investigation',r.investigation_id,r.id);}).join('')+'</div>':'';
  return '<div class="sc-current" id="sc-current">'+banner+'<p class="sc-current-target">Recorded target: <code>'+scEsc(latest&&latest.target||'Target not recorded')+'</code></p><div><h3>Latest recorded finding</h3><p>'+scEsc(finding)+'</p></div><div><h3>Pending check / next decision</h3><p>'+scEsc(check)+'</p></div><p class="sc-update" data-sc-freshness="'+freshness.status+'">Last recorded update: '+scEsc(freshness.label)+' Completion does not establish publication or replay.</p></div>';
}
function scSessionOptions(sessions) {
  var map=Object.create(null);scArray(sessions).concat(typeof _fullSessionIndex!=='undefined'?scArray(_fullSessionIndex):[]).forEach(function(s){var id=scSid(s);if(id)map[id]=s;});
  Object.keys(SC.data&&SC.data.sessions||{}).forEach(function(id){if(scId(id)){var c=SC.data.sessions[id],rows=scCapsuleRows(c);map[id]=Object.assign({},map[id]||{},c,{id:id,title:rows.length>1?rows.length+' authored accounts':c.title});}});
  SC.allEvents.forEach(function(e){if(e._scSession&&!map[e._scSession])map[e._scSession]={id:e._scSession};});
  if(SC.session&&!map[SC.session])map[SC.session]={id:SC.session};
  return Object.keys(map).sort(function(a,b){return b.localeCompare(a,undefined,{numeric:true});}).map(function(id){var s=map[id];return '<option value="'+scEsc(id)+'"'+(SC.session===id?' selected':'')+'>Session '+scEsc(id)+(s.title||s.goal?' — '+scEsc(s.title||s.goal):'')+'</option>';}).join('');
}
function scControls(sessions,events) {
  // Default Live has no toolbar. Deep links keep a clear way back to all work.
  var selected=SC.session||SC.investigation||SC.reader;
  var selection=selected?'<div class="sc-selection"><span>'+scEsc(SC.session?'Session '+SC.session:SC.investigation||'Journal reader')+'</span><a href="/live" data-sc-reset="true">Show all activity</a></div>':'';
  var notice=SC.error?'<p class="sc-notice sc-warning" id="sc-continuity-notice" role="status">Continuity records unavailable. '+scEsc(SC.error)+(SC.data?' The previous snapshot remains.':' Original records remain readable.')+' <button type="button" class="sc-button" id="sc-refresh">Retry</button></p>':'';
  return selection+notice;
}
function scContextBody(events) {
  var reportAge=SC.data?'<p class="sc-notice">Continuity snapshot: '+scEsc(scDate(SC.data.generated_at))+' · '+scFreshness(SC.data.generated_at).status+'. Authored records and activity are separate evidence.</p>':'';
  var warnings=scArray(SC.data&&SC.data.warnings);
  if(warnings.length) reportAge+='<details data-sc-detail="record-warnings"><summary>Record notes · '+warnings.length+'</summary><ul>'+warnings.map(function(w){return '<li>'+scEsc(w.message||w)+'</li>';}).join('')+'</ul></details>';
  return scContextHTML(events)+scDecisionTrail()+reportAge;
}
var scContextPref=Object.create(null);
function scContextTier() { return typeof _isCompact==='function'&&_isCompact()?'compact':'wide'; }
function scContextOpen() {
  var tier=scContextTier();if(typeof scContextPref[tier]==='boolean')return scContextPref[tier];
  try{var v=localStorage.getItem('physproof.live.context.'+tier);if(v==='open'||v==='closed')return (scContextPref[tier]=v==='open');}catch(_){}
  return tier==='wide';
}
function scSetContextOpen(open) {
  var tier=scContextTier();scContextPref[tier]=open;
  try{localStorage.setItem('physproof.live.context.'+tier,open?'open':'closed');}catch(_){}
  var panel=document.getElementById('sc-context'),head=document.getElementById('sc-context-toggle'),body=document.getElementById('sc-context-body');
  if(panel)panel.setAttribute('data-open',String(open));if(head)head.setAttribute('aria-expanded',String(open));if(body)body.hidden=!open;
}
function scContextPanel(events) {
  var open=scContextOpen(),inv=SC.investigation?scInvestigations().filter(function(r){return r.investigation_id===SC.investigation;})[0]:null;
  var preview=(inv?scText(inv.title||inv.investigation_id)+' · ':'')+scLatestFinding(events).finding;
  return '<section class="sc-context" id="sc-context" data-open="'+open+'" aria-label="Context for the selected sessions">'
    +'<button type="button" class="sc-context-head" id="sc-context-toggle" aria-expanded="'+open+'" aria-controls="sc-context-body" title="Show or hide the latest finding, pending check and decision history">'
    +'<span class="sc-context-chevron" aria-hidden="true">&#9654;</span><span class="sc-context-title">Context</span><span class="sc-context-preview">'+scEsc(preview)+'</span></button>'
    +'<div class="sc-context-body" id="sc-context-body"'+(open?'':' hidden')+'>'+scContextBody(events)+'</div></section>';
}
function scBind() {
  if(SC.bound)return;SC.bound=true;
  document.addEventListener('change',function(e){if(e.target.id==='sc-session-select')scNavigate(e.target.value,SC.investigation);else if(e.target.id==='sc-investigation-select')scNavigate('',e.target.value);});
  document.addEventListener('click',function(e){
    if(e.defaultPrevented||e.button>0||e.ctrlKey||e.metaKey||e.shiftKey||e.altKey)return;
    var summary=e.target.closest&&e.target.closest('summary');if(summary&&summary.parentElement.hasAttribute('data-sc-auto-open'))summary.parentElement.removeAttribute('data-sc-auto-open');
    var target=e.target.closest&&e.target.closest('[data-sc-reset],[data-sc-follow],[data-sc-session-link],[data-sc-source],#sc-reader-focus,#sc-refresh,#sc-context-toggle');if(!target)return;
    if(target.id==='sc-context-toggle'){e.preventDefault();scSetContextOpen(target.getAttribute('aria-expanded')!=='true');}
    else if(target.id==='sc-refresh'){e.preventDefault();scEnsureContinuity(true);}
    else if(target.hasAttribute('data-sc-reset')){e.preventDefault();scNavigate('','',window._mobileSubView,false);}
    else if(target.id==='sc-reader-focus'){e.preventDefault();scNavigate(SC.session,SC.investigation,SC.reader?window._mobileSubView:'journals',!SC.reader);}
    else if(target.hasAttribute('data-sc-follow')){e.preventDefault();scNavigate('',target.getAttribute('data-sc-follow'));}
    else if(target.hasAttribute('data-sc-session-link')){e.preventDefault();scNavigate(target.getAttribute('data-sc-session-link'),SC.investigation);}
    else if(target.hasAttribute('data-sc-source')&&typeof openLeanFile==='function'){var file=scSafePath(target.getAttribute('data-sc-source'));if(file){e.preventDefault();openLeanFile(file,1);}}
  });
}
function scEnsureContinuity(force) {
  scBind();if(SC.promise)return SC.promise;if(!force&&SC.fetchedAt&&Date.now()-SC.fetchedAt<60000)return Promise.resolve(SC.data);
  SC.phase='loading';SC.error='';
  SC.promise=(async function(){var controller=new AbortController(),timer=setTimeout(function(){controller.abort();},15000);
    try {var response=await fetch('/api/session-continuity',{cache:'no-store',signal:controller.signal});if(!response.ok)throw new Error('HTTP '+response.status);var data=await response.json();if(!data||data.schema_version!==1||!data.sessions||typeof data.sessions!=='object')throw new Error('Unsupported continuity report.');await scHashArchiveEvents(data.events);SC.data=data;SC.phase='ready';}
    catch(error){SC.error=error.name==='AbortError'?'Request timed out.':scText(error.message)||'Fetch failed.';SC.phase='failed';}
    finally {clearTimeout(timer);SC.fetchedAt=Date.now();SC.promise=null;if(typeof currentView!=='undefined'&&currentView==='live'&&typeof renderLiveView==='function')renderLiveView();}
    return SC.data;
  })();return SC.promise;
}
`;
