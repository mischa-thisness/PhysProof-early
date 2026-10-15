// Roadmap view: ROADMAP.md as published, with the recorded status of every
// decision it names. The client code is injected into CLIENT_APP_JS, like
// progress.js. String.raw keeps regular expressions intact across the
// dashboard's HTML/template-literal boundary. Inside String.raw: no backtick
// (written as \x60 in regular expressions), no dollar-brace, no HTML comment
// opener and no closing script tag, because the result is inlined in a
// <script> element of the SPA shell.
//
// Markdown is rendered by the dashboard's existing renderMd/inlineMd (the
// renderer the journals use, defined in client-app.js); this file adds only
// sectioning, decision badges and ordered-list numbering around it.
export const ROADMAP_CSS = String.raw`
.pp-roadmap { max-width:920px; margin:0 auto; padding:32px 4px 80px; color:var(--text); font-size:14px; line-height:1.65; }
.pp-roadmap * { box-sizing:border-box; min-width:0; }
.pp-roadmap h1,.pp-roadmap h2,.pp-roadmap h3 { color:var(--heading-color); line-height:1.3; margin:0; font-weight:600; }
.pp-roadmap h1 { font-size:clamp(28px,4.2vw,40px); letter-spacing:-.03em; }
.pp-roadmap h2 { font-size:22px; letter-spacing:-.02em; margin-bottom:10px; }
.pp-roadmap h3 { font-size:16px; margin:22px 0 8px; }
.pp-roadmap a { color:var(--cyan); text-underline-offset:4px; overflow-wrap:anywhere; }
.pp-roadmap a:focus-visible,.pp-roadmap button:focus-visible,.pp-roadmap summary:focus-visible { outline:2px solid var(--cyan); outline-offset:4px; border-radius:3px; }
.pp-roadmap button { font:inherit; color:var(--text-bright); background:var(--bg2); border:1px solid var(--border3); border-radius:6px; min-height:44px; padding:8px 14px; cursor:pointer; }
.pp-roadmap button:disabled { cursor:wait; color:var(--text2); }
.pp-roadmap code { font-size:12px; overflow-wrap:anywhere; }
.pp-roadmap .rm-eyebrow { color:var(--cyan); font-size:12px; text-transform:uppercase; letter-spacing:.12em; margin:0 0 12px; }
.pp-roadmap .rm-hero { display:flex; justify-content:space-between; gap:24px; align-items:flex-start; margin-bottom:20px; }
.pp-roadmap .rm-intro { color:var(--text2); max-width:680px; font-size:15px; margin:10px 0 0; }
.pp-roadmap .rm-receipts { display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); border:1px solid var(--border3); border-radius:8px; background:var(--bg1); margin:18px 0 14px; }
.pp-roadmap .rm-receipt { padding:14px 16px; border-left:1px solid var(--border3); }
.pp-roadmap .rm-receipt:first-child { border-left:0; }
.pp-roadmap .rm-receipt h2 { font-size:13px; margin:0 0 6px; letter-spacing:0; }
.pp-roadmap .rm-receipt p { font-size:13px; margin:4px 0 0; color:var(--text2); overflow-wrap:anywhere; }
.pp-roadmap .rm-tally { display:flex; flex-wrap:wrap; gap:8px; margin:6px 0 4px; padding:0; list-style:none; font-size:13px; color:var(--text2); }
.pp-roadmap .rm-alert { padding:14px 18px; border-left:3px solid var(--amber); background:var(--bg2); margin:15px 0; color:var(--text); }
.pp-roadmap .rm-empty { padding:18px 20px; border:1px dashed var(--border3); border-radius:6px; color:var(--text2); font-size:13px; }
.pp-roadmap .rm-jumps { display:flex; flex-wrap:wrap; gap:4px 18px; border-top:1px solid var(--border3); border-bottom:1px solid var(--border3); padding:10px 0; margin:20px 0 6px; font-size:13px; }
.pp-roadmap .rm-jumps a { display:inline-flex; align-items:center; min-height:36px; text-decoration:none; }
.pp-roadmap .rm-jumps a.rm-jump-open { font-weight:600; }
.pp-roadmap .rm-section { padding:26px 0; border-bottom:1px solid var(--border3); scroll-margin-top:20px; }
.pp-roadmap .rm-section.rm-open { border-left:3px solid var(--amber); padding-left:16px; margin-left:-19px; }
.pp-roadmap .rm-body { overflow-wrap:break-word; }
.pp-roadmap .rm-body p { font-size:14px!important; line-height:1.65!important; color:var(--text)!important; margin:8px 0!important; }
.pp-roadmap .rm-body ul,.pp-roadmap .rm-body ol { font-size:14px; color:var(--text)!important; margin:8px 0 8px 22px!important; padding:0; }
.pp-roadmap .rm-body li { margin:0 0 10px; padding-left:2px; }
.pp-roadmap .rm-body li li { margin-bottom:4px; }
.pp-roadmap .rm-body table { font-size:13px!important; display:block; overflow-x:auto; max-width:100%; }
.pp-roadmap .rm-body pre { max-width:100%; }
.pp-roadmap .rm-badge { display:inline-flex; align-items:center; gap:5px; font-size:11px; line-height:1.4; font-weight:600; letter-spacing:.02em; text-transform:uppercase; border:1px solid currentColor; border-radius:99px; padding:1px 8px; margin:0 3px; vertical-align:1px; white-space:nowrap; color:var(--text2); }
.pp-roadmap .rm-badge::before { content:''; width:6px; height:6px; border:1px solid currentColor; border-radius:50%; flex-shrink:0; }
.pp-roadmap .rm-badge-open { color:var(--amber); }
.pp-roadmap .rm-badge-revised { color:var(--purple); }
.pp-roadmap .rm-badge-answered,.pp-roadmap .rm-badge-resolved,.pp-roadmap .rm-badge-verified { color:var(--green); }
.pp-roadmap .rm-badge-answered::before,.pp-roadmap .rm-badge-resolved::before,.pp-roadmap .rm-badge-verified::before { background:currentColor; }
.pp-roadmap .rm-badge-conflict { color:var(--red); }
.pp-roadmap .rm-badge-none { color:var(--red); border-style:dashed; }
.pp-roadmap .rm-badge-unknown { color:var(--text2); border-style:dotted; }
.pp-roadmap .rm-badge-unverified { color:var(--amber); border-style:dashed; }
.pp-roadmap details { margin-top:18px; }
.pp-roadmap summary { min-height:44px; padding:10px 0; cursor:pointer; color:var(--text-bright); font-size:13px; }
.pp-roadmap .rm-unnamed { list-style:none; margin:0; padding:0; }
.pp-roadmap .rm-unnamed li { padding:10px 0; border-top:1px solid var(--border); font-size:13px; }
.pp-roadmap .rm-muted { color:var(--text2); font-size:13px; }
.pp-summary-links { display:flex; flex-wrap:wrap; align-items:center; column-gap:10px; }
@media(max-width:599px) { .pp-roadmap { padding:20px 12px 70px; } .pp-roadmap .rm-hero { display:block; } .pp-roadmap .rm-hero button { margin-top:12px; } .pp-roadmap .rm-receipts { grid-template-columns:1fr; } .pp-roadmap .rm-receipt { border-left:0; } .pp-roadmap .rm-receipt+.rm-receipt { border-top:1px solid var(--border3); } .pp-roadmap h2 { font-size:20px; } .pp-roadmap .rm-section.rm-open { padding-left:11px; margin-left:-14px; } .pp-roadmap .rm-body ul,.pp-roadmap .rm-body ol { margin-left:18px!important; } .pp-roadmap .rm-jumps a { min-height:44px; } }
@media(prefers-reduced-motion:reduce) { .pp-roadmap,.pp-roadmap * { scroll-behavior:auto!important; animation:none!important; transition:none!important; } }
`;

// Two conventions the client code below relies on (comments stay outside the
// String.raw body; see the dashboard rules on comments and esbuild):
//   - A decision id is written in a list item of ROADMAP.md (its first line or
//     an indented continuation line) as an opening parenthesis followed by a
//     code span, "(`s917-example-id` ...)". It must contain a hyphen and must
//     not look like a file name, so "(`scripts/x.sh`" is never a badge; prose
//     paragraphs that mention the convention carry no badge.
//   - renderMd numbers every ordered list from 1. rmListStarts recovers each
//     list's first number by replaying renderMd's list state machine over the
//     same lines, and rmRenderBody sets <ol start>.
// s920 (header freshness, C7):
//   - The page fetches its two reports once, and the SPA poll re-renders it on
//     every new sync. initRoadmapView therefore compares the sync the copy was
//     fetched under (PP_ROADMAP.loadedSync, captured when the fetch STARTS)
//     with appData.lastSync and soft-reloads when they differ. A soft reload
//     keeps the previous copies on failure and says the refresh failed; only
//     the Refresh button's explicit reload clears records it cannot re-read.
//   - "unverified" (claimed outcome, evidence not verified on the publishing
//     seat) has its own badge instead of reading "records are not available".
//   - The text receipt also names the tree the latest data sync published
//     (appData.state), and says "the same sync" only when the stamps match.
export const ROADMAP_JS = String.raw`
var PP_ROADMAP = { roadmap:null, continuity:null, phase:'idle', error:null, continuityError:null, promise:null, events:false, loadedSync:null };
var PP_ROADMAP_CSS = ${JSON.stringify(ROADMAP_CSS)};
var RM_REPO = 'https://git.sr.ht/~thisness-us/PhysProof-alpha';
var RM_AFFIRMATIVE = ['answered','resolved','verified'];
function rmText(value) { return typeof value==='string' || typeof value==='number' ? String(value) : ''; }
function rmEsc(value) { return rmText(value).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;').replace(/'/g,'&#39;'); }
function rmArray(value) { return Array.isArray(value) ? value : []; }
function rmRevision(value) { var s=rmText(value); return /^[a-f0-9]{7,64}$/i.test(s) ? s : null; }
function rmDate(value) { var s=rmText(value), d=new Date(s); return s && Number.isFinite(d.getTime()) ? d.toISOString().slice(0,16).replace('T',' ')+' UTC' : null; }
function rmCommitLink(value) { var rev=rmRevision(value); return rev ? '<a href="'+RM_REPO+'/commit/'+encodeURIComponent(rev)+'" target="_blank" rel="noopener noreferrer" title="'+rmEsc(rev)+'"><code>'+rmEsc(rev.slice(0,12))+'</code></a>' : 'an unrecorded revision'; }
function rmFileLink(value) { var rev=rmRevision(value); return rev ? '<a href="'+RM_REPO+'/tree/'+encodeURIComponent(rev)+'/item/ROADMAP.md" target="_blank" rel="noopener noreferrer"><code>ROADMAP.md</code></a>' : '<code>ROADMAP.md</code>'; }
function rmIsDecisionId(id) { return /^[A-Za-z0-9][A-Za-z0-9._-]{0,127}$/.test(id) && id.indexOf('-')>0 && !/\.(sh|py|md|json|jsonl|lean|js|mjs|html|txt)$/i.test(id); }
function rmStripComments(md) { return rmText(md).replace(/\r\n?/g,'\n').replace(/<!\-\-[\s\S]*?\-\->/g,''); }
function rmMarkDecisions(md) {
  var ids=[], fence=false, item=false;
  var lines=md.split('\n').map(function(line){
    if(/^\x60\x60\x60/.test(line)) { fence=!fence; item=false; return line; }
    if(fence || !line.trim()) return line;
    item=/^\s*(?:\d+[.)]|[-*+])\s/.test(line) || (item && /^\s{2,}\S/.test(line));
    if(!item) return line;
    return line.replace(/\(\x60([^\x60\s]+)\x60/g,function(all,id){
      if(!rmIsDecisionId(id)) return all;
      ids.push(id); return all+' @@RMB'+(ids.length-1)+'@@';
    });
  });
  return { markdown:lines.join('\n'), ids:ids };
}
function rmListStarts(md) {
  var lines=md.split('\n'), starts=[], inCode=false, inList=false, tag='';
  for(var i=0;i<lines.length;i++) {
    var L=lines[i];
    if(/^\x60\x60\x60/.test(L)) { if(!inCode) inList=false; inCode=!inCode; continue; }
    if(inCode) continue;
    if(!L.trim() || /^#{1,6}\s+/.test(L)) { inList=false; continue; }
    if(/^\s*[-*+]\s/.test(L)) { inList=true; tag='ul'; continue; }
    var m=L.match(/^\s*(\d+)[.)]\s/);
    if(m) { if(!inList || tag!=='ol') starts.push(parseInt(m[1],10)); inList=true; tag='ol'; continue; }
    if(/^>/.test(L) || /^[-*_]{3,}\s*$/.test(L)) { inList=false; continue; }
    if(/^\s*\|/.test(L) && /\|\s*$/.test(L.trim())) {
      inList=false;
      while(i+1<lines.length && /^\s*\|/.test(lines[i+1]) && /\|\s*$/.test(lines[i+1].trim())) i++;
      continue;
    }
    if(inList && /^\s{2,}/.test(L)) continue;
    inList=false;
  }
  return starts;
}
function rmRenderBody(md) {
  if(!md.trim()) return '';
  var starts=rmListStarts(md), k=0;
  var html=typeof renderMd==='function' ? renderMd(md) : '<p>'+rmEsc(md)+'</p>';
  return html.replace(/<ol(?=[\s>])/g,function(tag){ var n=starts[k++]; return typeof n==='number' && n!==1 ? tag+' start="'+n+'"' : tag; });
}
function rmInline(text) { return typeof inlineMd==='function' ? inlineMd(text) : rmEsc(text); }
function rmSlug(text,used) {
  var base='roadmap-'+(rmText(text).toLowerCase().replace(/[^a-z0-9]+/g,'-').replace(/^-+|-+$/g,'').slice(0,60)||'section'), slug=base, n=2;
  while(used[slug]) slug=base+'-'+(n++);
  used[slug]=true; return slug;
}
function rmSplit(md) {
  var lines=md.split('\n'), title=null, preface=[], sections=[], current=null, fence=false;
  lines.forEach(function(line){
    if(/^\x60\x60\x60/.test(line)) fence=!fence;
    var m=!fence && line.match(/^(#{1,3})\s+(.*)$/);
    if(m && m[1].length===1 && title===null && !sections.length) { title=m[2].trim(); return; }
    if(m && m[1].length>1) { current={ level:m[1].length, heading:m[2].trim(), lines:[] }; sections.push(current); return; }
    (current ? current.lines : preface).push(line);
  });
  return { title:title, preface:preface.join('\n'), sections:sections };
}
function rmDecisionIndex(report) {
  var index={};
  rmArray(report && report.decisions).forEach(function(d){
    if(!d || typeof d.decision_id!=='string') return;
    var status=d.conflict ? 'conflict' : rmText(d.effective_status||d.status)||'unknown';
    var prior=index[d.decision_id];
    if(prior && prior.status!==status) status='conflict';
    index[d.decision_id]={ status:status, text:rmText(d.text), session:rmText(d.session_id), recorded:rmText(d.recorded_at), followups:rmArray(d.followup_ids).length+(prior?prior.followups:0) };
  });
  return index;
}
var RM_LABELS = { open:'open', answered:'answered', resolved:'resolved', revised:'revised', verified:'verified', unverified:'unverified', conflict:'conflicting records', none:'no record', unknown:'status unknown' };
function rmBadgeStatus(id,index,available) {
  if(!available) return 'unknown';
  var d=index[id]; if(!d) return 'none';
  return RM_LABELS[d.status] ? d.status : 'unknown';
}
function rmBadge(id,index,available) {
  var status=rmBadgeStatus(id,index,available), d=index[id];
  var title=status==='unknown' ? (available ? 'The published records give '+id+' a status this page does not recognise ('+rmText(d && d.status)+').' : 'Decision records are not available, so the status of '+id+' is unknown.')
    : status==='none' ? 'No decision record named '+id+' is in the published session records.'
    : status==='unverified' ? 'Decision '+id+' · the records claim an outcome, but its evidence could not be verified on the publishing seat (missing evidence file, or no valid follow-up).'+(d && d.text ? ' · '+d.text : '')
    : 'Decision '+id+' · current recorded status: '+RM_LABELS[status]+(d && d.followups ? ' · '+d.followups+' follow-up'+(d.followups===1?'':'s') : '')+(d && d.text ? ' · '+d.text : '');
  return '<span class="rm-badge rm-badge-'+status+'" data-roadmap-decision="'+rmEsc(id)+'" data-roadmap-status="'+status+'" title="'+rmEsc(title)+'">'+rmEsc(RM_LABELS[status])+'</span>';
}
function rmReceipts(r,c,cErr) {
  var source;
  if(!r) source='<p>'+(PP_ROADMAP.phase==='loading'?'Loading…':'Not available.')+'</p>';
  else if(r.source==='bundled') source='<p data-roadmap-source="bundled"><strong>Not yet synced from the repository.</strong> This is the copy bundled with the deployed code: '+rmFileLink(r.revision)+' as of commit '+rmCommitLink(r.revision)+(r.uncommitted===true?', with edits not yet committed when the code was built':'')+'.</p>';
  else source='<p data-roadmap-source="sync">Synced '+rmEsc(rmDate(r.synced_at)||'at an unrecorded time')+'. '+rmFileLink(r.revision)+' as of commit '+rmCommitLink(r.revision)+(r.uncommitted===true?', with edits not yet committed at sync time':'')+'.'+rmPublishedTree(r)+'</p>';
  var records;
  if(c) records='<p data-roadmap-records="available">Connected session records, report generated '+rmEsc(rmDate(c.generated_at)||'at an unrecorded time')+' from commit '+rmCommitLink(c.source_revision)+'.'+(cErr?' <span data-roadmap-records-refresh="failed">The latest refresh of these records failed ('+rmEsc(cErr)+'); this is the previous report.</span>':'')+'</p>';
  else if(cErr) records='<p data-roadmap-records="unavailable">Unavailable ('+rmEsc(cErr)+'). Decision statuses are shown as unknown, not as missing.</p>';
  else records='<p>'+(PP_ROADMAP.phase==='loading'?'Loading…':'Not loaded.')+'</p>';
  return '<div class="rm-receipts"><article class="rm-receipt"><h2>Roadmap text</h2>'+source+'</article><article class="rm-receipt"><h2>Decision statuses</h2>'+records+'</article></div>';
}
function rmTally(ids,index,available) {
  if(!ids.length) return '';
  var seen={}, counts={}, order=['open','revised','answered','resolved','verified','unverified','conflict','none','unknown'];
  ids.forEach(function(id){ if(seen[id]) return; seen[id]=true; var s=rmBadgeStatus(id,index,available); counts[s]=(counts[s]||0)+1; });
  var total=Object.keys(seen).length;
  var curFilter=PP_ROADMAP.filter||'all';
  var filterBar='<div class="rm-filter-bar" role="group" aria-label="Filter roadmap items by decision status" style="display:flex;gap:6px;flex-wrap:wrap;align-items:center;margin:10px 0 6px">'
    +'<span class="rm-muted" style="font-size:12px;margin-right:4px">Filter items:</span>'
    +[['all','All items'],['open','Open / revised decisions'],['resolved','Answered / verified']].map(function(pair){
      var on=curFilter===pair[0];
      return '<button type="button" data-roadmap-filter="'+pair[0]+'" aria-pressed="'+on+'" style="min-height:30px;padding:3px 10px;font-size:12px;border-radius:99px;border:1px solid '+(on?'var(--cyan)':'var(--border3)')+';background:'+(on?'color-mix(in srgb,var(--cyan) 14%,var(--bg2))':'var(--bg1)')+';color:'+(on?'var(--cyan)':'var(--text2)')+'">'+pair[1]+'</button>';
    }).join('')
    +'</div>';
  return '<p class="rm-muted">'+total+' decision'+(total===1?'':'s')+' named in this roadmap:</p><ul class="rm-tally">'+order.filter(function(s){return counts[s];}).map(function(s){return '<li><span class="rm-badge rm-badge-'+s+'">'+rmEsc(RM_LABELS[s])+'</span> '+counts[s]+'</li>';}).join('')+'</ul>'+filterBar;
}
function rmUnnamed(ids,report) {
  if(!report) return '';
  var named={}; ids.forEach(function(id){named[id]=true;});
  var rows=rmArray(report.decisions).filter(function(d){ return d && typeof d.decision_id==='string' && !named[d.decision_id] && (d.conflict || RM_AFFIRMATIVE.indexOf(d.effective_status||d.status)<0); });
  if(!rows.length) return '';
  var index=rmDecisionIndex(report);
  return '<details data-roadmap-detail="unnamed"><summary>Recorded decisions still open that this roadmap does not name · '+rows.length+'</summary><ul class="rm-unnamed">'+rows.map(function(d){return '<li><code>'+rmEsc(d.decision_id)+'</code> '+rmBadge(d.decision_id,index,true)+' <a href="/live?session='+encodeURIComponent(rmText(d.session_id))+'" class="rm-muted">session '+rmEsc(d.session_id)+' ↗</a><br>'+rmEsc(d.text)+'</li>';}).join('')+'</ul></details>';
}
function renderRoadmap(roadmap,continuity,continuityError) {
  if(arguments.length===0) { roadmap=PP_ROADMAP.roadmap; continuity=PP_ROADMAP.continuity; continuityError=PP_ROADMAP.continuityError; }
  var busy=PP_ROADMAP.phase==='loading';
  var head='<header class="rm-hero"><div><p class="rm-eyebrow">Open work and its records</p><h1>';
  var tail='</div><button type="button" data-roadmap-refresh="true"'+(busy?' disabled':'')+'>'+(busy?'Loading…':PP_ROADMAP.error?'Retry':'Refresh')+'</button></header>';
  var intro='<p class="rm-intro">The repository’s roadmap as published. Beside each decision id it names, a badge gives that decision’s current status in the connected session records.</p>';
  var banner=PP_ROADMAP.error?'<div class="rm-alert" role="alert">The roadmap could not be refreshed. '+(roadmap?'The previous copy remains below.':'Nothing is shown.')+' <span>'+rmEsc(PP_ROADMAP.error)+'</span></div>':'';
  if(!roadmap || typeof roadmap.markdown!=='string') {
    var empty=busy?'Loading the roadmap…':PP_ROADMAP.error?'The roadmap is not available.':'The roadmap has not been loaded.';
    return '<div class="pp-roadmap" id="roadmap-view" aria-busy="'+busy+'">'+head+'Roadmap</h1>'+intro+tail+banner+rmReceipts(null,continuity,continuityError)+'<p class="rm-empty" role="status">'+rmEsc(empty)+'</p></div>';
  }
  var marked=rmMarkDecisions(rmStripComments(roadmap.markdown));
  var doc=rmSplit(marked.markdown), index=rmDecisionIndex(continuity), available=!!continuity, used={};
  var badges=function(html){ return html.replace(/@@RMB(\d+)@@/g,function(all,n){ var id=marked.ids[parseInt(n,10)]; return id ? rmBadge(id,index,available) : ''; }); };
  var openParent=false, inSection=false, jumps=[], sections='';
  doc.sections.forEach(function(s){
    var open=/^open items/i.test(s.heading);
    if(s.level===2) openParent=open;
    var isOpen=open || (s.level===3 && openParent);
    var id=rmSlug(s.heading,used), tag=s.level===2?'h2':'h3';
    if(s.level===2 || !inSection) {
      if(inSection) sections+='</section>';
      sections+='<section class="rm-section'+(isOpen?' rm-open':'')+'" aria-labelledby="'+id+'">'; inSection=true;
    }
    if(s.level===2) jumps.push('<a href="#'+id+'" data-roadmap-jump="'+id+'"'+(isOpen?' class="rm-jump-open"':'')+'>'+rmEsc(s.heading.replace(/@@RMB\d+@@/g,'').replace(/[\x60*]/g,''))+'</a>');
    sections+='<'+tag+' id="'+id+'">'+badges(rmInline(s.heading))+'</'+tag+'><div class="rm-body">'+badges(rmRenderBody(s.lines.join('\n')))+'</div>';
  });
  if(inSection) sections+='</section>';
  var preface=doc.preface.trim()?'<div class="rm-body rm-preface">'+badges(rmRenderBody(doc.preface))+'</div>':'';
  return '<div class="pp-roadmap" id="roadmap-view" aria-busy="'+busy+'">'+head+rmInline(doc.title||'Roadmap')+'</h1>'+intro+tail+banner+rmReceipts(roadmap,continuity,continuityError)+rmTally(marked.ids,index,available)+preface+(jumps.length?'<nav class="rm-jumps" aria-label="Roadmap sections">'+jumps.join('')+'</nav>':'')+sections+rmUnnamed(marked.ids,continuity)+'</div>';
}
function renderRoadmapSummary() {
  return '<a class="pp-observatory-summary" href="/roadmap" data-roadmap-route="true"><strong>Roadmap</strong><span>· open items and their decisions</span></a>';
}
function rmInstallStyles() {
  if(typeof document==='undefined' || document.getElementById('roadmap-view-style')) return;
  var style=document.createElement('style'); style.id='roadmap-view-style'; style.textContent=PP_ROADMAP_CSS; var contract=document.getElementById('pp-design-system'); if(contract) document.head.insertBefore(style,contract); else document.head.appendChild(style);
}
function rmApplyDecisionFilter() {
  var root=document.getElementById('roadmap-view');
  if(!root) return;
  var mode=PP_ROADMAP.filter||'all';
  root.querySelectorAll('.rm-section li').forEach(function(li){
    if(mode==='all') { li.hidden=false; return; }
    var badges=li.querySelectorAll('[data-roadmap-status]');
    if(!badges.length) { li.hidden=true; return; }
    var match=Array.prototype.some.call(badges,function(b){
      var st=b.getAttribute('data-roadmap-status');
      if(mode==='open') return st==='open'||st==='revised'||st==='conflict'||st==='unverified';
      if(mode==='resolved') return st==='answered'||st==='resolved'||st==='verified';
      return true;
    });
    li.hidden=!match;
  });
}
function rmUpdateMounted() {
  var root=document.getElementById('roadmap-view');
  if(!root) return;
  var opened=Array.prototype.map.call(root.querySelectorAll('details[open][data-roadmap-detail]'),function(el){return el.getAttribute('data-roadmap-detail');});
  root.outerHTML=renderRoadmap(); root=document.getElementById('roadmap-view');
  if(root) {
    root.querySelectorAll('details[data-roadmap-detail]').forEach(function(el){ if(opened.indexOf(el.getAttribute('data-roadmap-detail'))>=0) el.open=true; });
    rmApplyDecisionFilter();
  }
}
function rmBindEvents() {
  if(PP_ROADMAP.events) return;
  PP_ROADMAP.events=true;
  document.addEventListener('click',function(event){
    if(event.defaultPrevented || event.button>0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    var target=event.target && event.target.closest ? event.target.closest('[data-roadmap-refresh],[data-roadmap-route],[data-roadmap-jump],[data-roadmap-filter]') : null;
    if(!target) return;
    if(target.hasAttribute('data-roadmap-filter')) {
      event.preventDefault();
      PP_ROADMAP.filter=target.getAttribute('data-roadmap-filter')||'all';
      rmUpdateMounted();
      return;
    }
    if(target.hasAttribute('data-roadmap-refresh')) { event.preventDefault(); rmLoad(true); return; }
    if(target.hasAttribute('data-roadmap-route') && typeof navigateTo==='function') { event.preventDefault(); navigateTo('roadmap'); return; }
    if(target.hasAttribute('data-roadmap-jump')) {
      var el=document.getElementById(target.getAttribute('data-roadmap-jump'));
      if(el && el.scrollIntoView) { event.preventDefault(); el.scrollIntoView({block:'start'}); }
    }
  });
}
async function rmFetchJson(url) {
  var controller=typeof AbortController!=='undefined'?new AbortController():null;
  var timer=setTimeout(function(){if(controller) controller.abort();},15000);
  try {
    var response=await fetch(url,{cache:'no-store',signal:controller?controller.signal:undefined});
    if(response.status===503) { var body=null; try { body=await response.json(); } catch(e) {} throw new Error(body && body.error ? rmText(body.error) : 'HTTP 503'); }
    if(!response.ok) throw new Error('HTTP '+response.status);
    return await response.json();
  } catch(error) {
    throw new Error(error && error.name==='AbortError' ? 'The request timed out.' : rmText(error && error.message)||'Request failed.');
  } finally { clearTimeout(timer); }
}
function rmCurrentSync() { return typeof appData!=='undefined' && appData && appData.lastSync ? appData.lastSync : null; }
function rmPublishedTree(r) {
  var st=typeof appData!=='undefined' && appData && appData.state ? appData.state : null;
  if(!st) return '';
  var pub=st.sorry_db && typeof st.sorry_db==='object' ? st.sorry_db.publish : null;
  var head=rmRevision(pub && pub.git_hash_full) || rmRevision(st.git_hash);
  if(!head) return '';
  var same=r && r.synced_at && st.synced_at && r.synced_at===st.synced_at;
  // source_dirty (PhysProof/ and PhysProof.lean) when the publish carries it; older
  // publishes measured tree_dirty over PhysProof/ only and are worded so.
  var src=pub && typeof pub.source_dirty==='boolean';
  var dirty=src ? (pub.source_dirty ? ', with uncommitted changes under PhysProof/ or to PhysProof.lean' : '')
    : (pub && pub.tree_dirty===true ? ', with uncommitted changes under PhysProof/' : '');
  return ' '+(same ? 'The same sync published the tree at commit ' : 'The latest data sync ('+rmEsc(rmDate(st.synced_at)||'at an unrecorded time')+') published the tree at commit ')+rmCommitLink(head)+dirty+'.';
}
function rmLoad(force,soft) {
  if(PP_ROADMAP.promise) return PP_ROADMAP.promise;
  if(!force && !soft && PP_ROADMAP.phase!=='idle') return Promise.resolve(PP_ROADMAP.roadmap);
  var startSync=rmCurrentSync();
  PP_ROADMAP.phase='loading'; PP_ROADMAP.error=null; rmUpdateMounted();
  PP_ROADMAP.promise=(async function(){
    var results=await Promise.allSettled([rmFetchJson('/api/roadmap'),rmFetchJson('/api/session-continuity')]);
    var r=results[0], c=results[1];
    if(r.status==='fulfilled' && r.value && r.value.schema_version===1 && typeof r.value.markdown==='string') PP_ROADMAP.roadmap=r.value;
    else PP_ROADMAP.error=r.status==='rejected' ? r.reason.message : 'Unsupported roadmap format.';
    if(c.status==='fulfilled' && c.value && c.value.schema_version===1 && Array.isArray(c.value.decisions)) { PP_ROADMAP.continuity=c.value; PP_ROADMAP.continuityError=null; }
    else { PP_ROADMAP.continuityError=c.status==='rejected' ? c.reason.message : 'Unsupported continuity report.'; if(force && !soft) PP_ROADMAP.continuity=null; }
    PP_ROADMAP.loadedSync=startSync;
    PP_ROADMAP.phase=PP_ROADMAP.error?'failed':'ready';
    PP_ROADMAP.promise=null; rmUpdateMounted();
    return PP_ROADMAP.roadmap;
  })();
  return PP_ROADMAP.promise;
}
function initRoadmapView() {
  rmInstallStyles(); rmBindEvents();
  var now=rmCurrentSync();
  if(PP_ROADMAP.phase!=='idle' && !PP_ROADMAP.promise && now && now!==PP_ROADMAP.loadedSync) return rmLoad(false,true);
  return rmLoad(false);
}
`;
