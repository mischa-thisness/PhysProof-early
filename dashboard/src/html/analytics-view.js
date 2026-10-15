export const ANALYTICS_VIEW_JS = String.raw`
var analyticsCache = {}, analyticsDays = 30, analyticsView = 'reach', analyticsIncludeBots = false, analyticsRequest = 0;
function showAnalytics() { openModal('analytics-modal', document.activeElement); loadAnalytics(analyticsDays); }
function setAnalyticsView(view,trigger) { analyticsView=view; document.querySelectorAll('[data-analytics-view]').forEach(function(b){b.setAttribute('aria-pressed',String(b.dataset.analyticsView===view));}); loadAnalytics(analyticsDays); }
function loadAnalytics(days) {
  analyticsDays=days;
  document.querySelectorAll('.analytics-periods button[data-days]').forEach(function(b){b.classList.toggle('active',Number(b.dataset.days)===days);b.setAttribute('aria-pressed',String(Number(b.dataset.days)===days));});
  var el=document.getElementById('analytics-content'); if(!el)return;
  document.querySelector('.analytics-periods').hidden=analyticsView!=='reach';
  document.getElementById('analytics-bot-option').hidden=analyticsView!=='reach';
  var key=analyticsView+':'+days+':'+analyticsIncludeBots, request=++analyticsRequest;
  if(analyticsCache[key]&&Date.now()-analyticsCache[key]._ts<300000){renderAnalytics(analyticsCache[key],days);return;}
  el.innerHTML='<p role="status">Loading '+surfaceEsc(analyticsView==='reach'?'reach':analyticsView==='experience'?'reading experience':'service health')+'…</p>';
  fetch('/api/analytics?days='+days+'&view='+analyticsView+'&bots='+(analyticsIncludeBots?'1':'0')).then(function(r){return r.json().then(function(d){if(!r.ok)throw new Error(d.error||'Request failed');return d;});}).then(function(data){
    data._ts=Date.now();analyticsCache[key]=data;if(request===analyticsRequest)renderAnalytics(data,days);
  }).catch(function(error){if(request===analyticsRequest)el.innerHTML='<p role="status">Analytics unavailable. '+surfaceEsc(error.message)+'</p><button onclick="loadAnalytics(analyticsDays)">Retry</button>';});
}
function analyticsDelta(current,previous) {
  if(typeof previous!=='number')return 'Prior period unavailable';
  if(previous===0)return current===0?'No change from 0':'Previous period: 0; percentage change undefined';
  var delta=(current-previous)/previous*100;return (delta>0?'+':'')+delta.toFixed(1)+'% vs prior period';
}
function analyticsRows(title,rows,dimension,total,visits,limit) {
  var shown=rows.slice(0,limit||10), listed=shown.reduce(function(n,r){return n+r.count;},0);
  var html='<section class="analytics-table"><h3>'+surfaceEsc(title)+'</h3><table><thead><tr><th scope="col">'+surfaceEsc(dimension==='requestPath'?'Page':'Group')+'</th><th scope="col">Views'+(visits?' / visits':' / share of all views')+'</th></tr></thead><tbody>';
  shown.forEach(function(r){var label=r.dimensions[dimension]||'Direct / unknown';html+='<tr><th scope="row">'+surfaceEsc(label)+'</th><td>'+Number(r.count).toLocaleString()+(visits?' / '+Number(r.sum&&r.sum.visits||0).toLocaleString():total?' / '+(r.count/total*100).toFixed(1)+'%':'')+'</td></tr>';});
  if(!rows.length)html+='<tr><td colspan="2">No groups returned</td></tr>';
  if(typeof total==='number'&&listed<total)html+='<tr><th scope="row">Other / unlisted</th><td>'+Math.max(0,total-listed).toLocaleString()+'</td></tr>';
  return html+'</tbody></table></section>';
}
function vitalsBreakdown(title,rows,key) {
  return '<details><summary>'+title+'</summary><div class="analytics-table-scroll"><table><thead><tr><th>Group</th><th>LCP p75</th><th>INP p75</th><th>CLS p75</th></tr></thead><tbody>'+rows.map(function(r){return '<tr><th scope="row">'+surfaceEsc(r.dimensions[key]||'Unknown')+'</th>'+r.metrics.map(function(m){return '<td>'+metricValue(m.value,m.unit,2)+'<br><small>'+surfaceEsc(m.eligible==null?'Unknown':m.eligible)+' eligible</small></td>';}).join('')+'</tr>';}).join('')+'</tbody></table></div></details>';
}
function workerBreakdown(title,rows,key) {
  return '<details><summary>'+title+'</summary><table><thead><tr><th>Group</th><th>Requests</th></tr></thead><tbody>'+rows.map(function(r){return '<tr><th scope="row">'+surfaceEsc(r.dimensions[key]||'Unknown')+'</th><td>'+surfaceEsc(r.sum.requests)+'</td></tr>';}).join('')+'</tbody></table></details>';
}
function renderAnalytics(data,days) {
  var el=document.getElementById('analytics-content');if(!el)return;
  var html='',r=data.range;
  if(r)html+='<p class="surface-note">'+surfaceEsc(r.start)+' → '+surfaceEsc(r.end_exclusive)+' (end exclusive) · '+(r.kind==='complete_days'?days+' complete UTC days':'rolling measurement window')+'</p>';
  if(data.view!=='reach'){
    if(data.status==='available'){
      html+='<p>'+surfaceEsc(data.scope||'')+'</p><div class="analytics-summary">';
      if(data.view==='experience') (data.metrics||[]).forEach(function(m){html+='<div class="analytics-stat"><div class="analytics-stat-val">'+metricValue(m.value,m.unit,2)+'</div><div class="analytics-stat-label">'+surfaceEsc(m.name)+' p75</div><small>'+surfaceEsc(m.eligible == null ? 'Eligible samples unknown' : m.eligible+' eligible events')+'</small></div>';});
      else {var row=data.rows[0],sum=row.sum||{},q=row.quantiles||{};[['Requests',sum.requests,''],['Errors',sum.errors,''],['CPU p50',typeof q.cpuTimeP50 === 'number' ? q.cpuTimeP50/1000 : null,'ms'],['CPU p99',typeof q.cpuTimeP99 === 'number' ? q.cpuTimeP99/1000 : null,'ms'],['Response bytes',sum.responseBodySize,'bytes']].forEach(function(m){html+='<div class="analytics-stat"><div class="analytics-stat-val">'+metricValue(m[1],m[2],m[2]==='ms'?2:0)+'</div><div class="analytics-stat-label">'+m[0]+'</div></div>';});}
      html+='</div>';
      if(data.view==='experience') html+=vitalsBreakdown('By device',data.devices||[],'deviceType')+vitalsBreakdown('By path',data.paths||[],'requestPath');
      if(data.view==='service') html+=workerBreakdown('Invocation outcomes',data.outcomes||[],'status')+workerBreakdown('Worker cache status',data.cache||[],'cacheStatus');
      if(data.sample_count!=null)html+='<p>Returned performance events: '+surfaceEsc(data.sample_count)+'. This is not an eligible sample count for every metric.</p>';
    }else html+='<p class="surface-card" role="status">'+(data.status==='no_samples'?'No eligible samples returned for this range.':surfaceEsc(data.reason||'This dataset is unavailable.'))+'</p>';
    html+=data.view==='experience'?'<dl class="surface-definitions"><dt>LCP · content appears</dt><dd>Time until the largest visible content loads.</dd><dt>INP · interactions respond</dt><dd>Delay between interaction and the next paint.</dd><dt>CLS · layout stays put</dt><dd>Unexpected layout movement, measured as a score.</dd></dl><p>p75 means 75% of eligible observations fall at or below that value. Missing browser measurements remain unavailable. Device and path rows show up to ten returned groups, each with its eligible event count. Sparse samples are descriptive, not a stable site-wide verdict.</p><a href="https://developers.cloudflare.com/web-analytics/data-metrics/core-web-vitals/" target="_blank" rel="noopener">Cloudflare measurement definitions ↗</a>':'<p>Worker metrics cover server requests, including background API calls. They cannot be compared directly with browser visits. The existing token returned no accessible zone for this site. Zone HTTP status, bandwidth and cache breakdowns remain unavailable.</p><a href="https://developers.cloudflare.com/analytics/graphql-api/tutorials/querying-workers-metrics/" target="_blank" rel="noopener">Cloudflare Workers metrics ↗</a>';
    el.innerHTML=html+'<p class="surface-note">Checked '+surfaceEsc(data.fetched_at||'unknown')+'. Existing token permissions only.</p>';return;
  }
  var total=data.totals||{},prior=data.previous||{};
  html+='<div class="analytics-summary">';
  [['Page views',total.views,prior.views],['Visits',total.visits,prior.visits],['Average views / day',total.avg_per_day,null]].forEach(function(m){html+='<div class="analytics-stat"><div class="analytics-stat-val">'+metricValue(m[1],'',m[0].indexOf('Average')===0?1:0)+'</div><div class="analytics-stat-label">'+m[0]+'</div>'+(m[2]!=null?'<small>'+analyticsDelta(m[1],m[2])+'</small>':'')+'</div>';});html+='</div>';
  html+='<p class="surface-note">Visits count arrivals under Cloudflare’s referrer rule, not unique people. '+(data.include_bots?'Bot filter off.':'Known bots excluded by the applied filter.')+' '+surfaceEsc(data.coverage&&data.coverage.sampling||'Sampling unknown.')+'</p>';
  if(prior.range)html+='<p class="surface-note">Comparison: '+surfaceEsc(prior.range.start.slice(0,10))+' → '+surfaceEsc(prior.range.end_exclusive.slice(0,10))+' UTC. '+(prior.status!=='available'?'Prior period unavailable.':'')+'</p>';
  html+='<div class="analytics-chart"><canvas id="analytics-canvas" height="120" role="img" aria-label="Daily page views and visits. The same values are in the daily data table below."></canvas></div>';
  html+='<details><summary>Daily data table and CSV</summary><button onclick="downloadAnalyticsCSV()">Download daily CSV</button><table class="analytics-data-table"><thead><tr><th>Date (UTC)</th><th>Page views</th><th>Visits</th></tr></thead><tbody>'+(data.series||[]).map(function(s){return '<tr><th scope="row">'+surfaceEsc(s.dimensions.date)+'</th><td>'+s.count+'</td><td>'+s.sum.visits+'</td></tr>';}).join('')+'</tbody></table></details>';
  html+='<div class="analytics-grid">'+analyticsRows('Top content',data.topPaths||[],'requestPath',total.views,true)+analyticsRows('External referrals',data.referrals&&data.referrals.external||[],'refererHost',null,true)+'</div>';
  html+='<details><summary>Content groups and arrival context</summary><p class="surface-note">Groups summarize up to '+surfaceEsc(data.limits&&data.limits.paths||100)+' returned paths. Other pages may include individual companion essays.</p><table class="analytics-data-table"><tbody>'+Object.keys(data.content_groups||{}).map(function(k){return '<tr><th scope="row">'+surfaceEsc(k)+'</th><td>'+data.content_groups[k]+'</td></tr>';}).join('')+'<tr><th>Unlisted paths</th><td>'+surfaceEsc(data.unlisted_path_views||0)+'</td></tr></tbody></table>'+analyticsRows('Internal navigation',data.referrals&&data.referrals.internal||[],'refererHost',null,true)+analyticsRows('Direct / unknown',data.referrals&&data.referrals.direct||[],'refererHost',null,true)+'</details>';
  html+='<details><summary>Countries, devices and browsers</summary><p class="surface-note">Shares use all page views, not the sum of top groups. Listed countries: '+surfaceEsc(total.countries_listed)+' (query limit '+surfaceEsc(data.limits&&data.limits.countries)+').</p>'+analyticsRows('Countries',data.topCountries||[],'countryName',total.views,false)+analyticsRows('Devices',data.topDevices||[],'deviceType',total.views,false)+analyticsRows('Browsers',data.topBrowsers||[],'userAgentBrowser',total.views,false)+'</details>';
  html+='<p class="surface-note">'+surfaceEsc(data.coverage&&data.coverage.collection||'Collection coverage unknown.')+' Fetched '+surfaceEsc(data.fetched_at)+'.</p><p class="surface-note">This beacon does not measure reading completion, custom clicks or UTM campaigns. <a href="https://developers.cloudflare.com/web-analytics/faq/" target="_blank" rel="noopener">Collection limits ↗</a></p>';
  el.innerHTML=html;drawAnalyticsChart(data.series||[]);
}
function downloadAnalyticsCSV() {
  var d=analyticsCache['reach:'+analyticsDays+':'+analyticsIncludeBots];if(!d)return;
  var lines=['date_utc,page_views,visits'];d.series.forEach(function(r){lines.push([r.dimensions.date,r.count,r.sum.visits].join(','));});
  var a=document.createElement('a'),url=URL.createObjectURL(new Blob([lines.join('\n')+'\n'],{type:'text/csv;charset=utf-8'}));a.href=url;a.download='physproof-reach-'+d.range.start.slice(0,10)+'.csv';a.click();setTimeout(function(){URL.revokeObjectURL(url);},1000);
}
`;
export const ANALYTICS_VIEW_CSS = String.raw`
.analytics-table-scroll{overflow-x:auto}.analytics-periods[hidden],#analytics-bot-option[hidden]{display:none!important}
#analytics-modal-inner{width:min(960px,calc(100vw - 24px));max-width:960px;font-size:14px}
#analytics-body{font-size:14px!important}.analytics-tabs{display:flex;gap:8px;flex-wrap:wrap;margin:16px 0}.analytics-tabs button{padding:8px 12px;border:1px solid var(--border);border-radius:6px;background:var(--bg2);color:var(--text);font:inherit;cursor:pointer}.analytics-tabs button[aria-pressed=true]{border-color:var(--cyan);color:var(--cyan)}
#analytics-content{font-size:14px;line-height:1.6}#analytics-content details{margin:16px 0}#analytics-content summary{cursor:pointer;min-height:32px}#analytics-content table{width:100%;border-collapse:collapse}#analytics-content th{text-align:left;font-weight:500;overflow-wrap:anywhere}#analytics-content td{text-align:right;white-space:nowrap}#analytics-content td,#analytics-content th{padding:7px;border-bottom:1px solid var(--border)}#analytics-content h3{font-size:16px}.analytics-stat small{display:block;font-size:11px;color:var(--text3);margin-top:5px}#analytics-content .analytics-table{font-size:13px;min-width:0}#analytics-content .analytics-stat-label{font-size:11px}.analytics-summary{display:grid!important;grid-template-columns:repeat(3,minmax(0,1fr))!important}.analytics-summary .analytics-stat{min-width:0}
@media(max-width:599px){#analytics-modal-inner{padding:18px!important}.analytics-grid{grid-template-columns:1fr!important}.analytics-summary{grid-template-columns:1fr!important}.analytics-stat{padding:10px!important}.analytics-stat-val{font-size:22px!important}}
`;
