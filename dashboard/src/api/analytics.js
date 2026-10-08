// Server-side Cloudflare analytics. Every dataset owns its availability and range.
const DAY = 86400000;
export function analyticsRange(days, now = Date.now()) {
  const end = Math.floor(now / DAY) * DAY;
  return {start:new Date(end-days*DAY).toISOString(), end_exclusive:new Date(end).toISOString(), days, timezone:'UTC', kind:'complete_days'};
}
async function query(env, text, variables) {
  const response = await fetch('https://api.cloudflare.com/client/v4/graphql', {method:'POST',headers:{Authorization:'Bearer '+env.CF_ANALYTICS_TOKEN,'Content-Type':'application/json'},body:JSON.stringify({query:text,variables}),signal:AbortSignal.timeout(15000)});
  if (!response.ok) throw new Error('Cloudflare upstream HTTP '+response.status);
  let result; try {result=await response.json();} catch {throw new Error('Cloudflare returned an unreadable response');}
  // Raw upstream errors can contain account identifiers. Keep those server-side.
  if (result.errors?.length) throw new Error('Dataset query not available with the current token, fields or range');
  const account=result.data?.viewer?.accounts?.[0];
  if (!account) throw new Error('Cloudflare returned no account data');
  return account;
}
function filter(range, site, bots) {
  const AND=[{datetime_geq:range.start,datetime_lt:range.end_exclusive},{siteTag:site}];
  if (!bots) AND.push({bot:0});
  return {AND};
}
export function summarizeReach(account, range, includeBots, hostname) {
  for(const key of ['series','topPaths','topReferrers','topCountries','topBrowsers','topDevices']) {
    if(!Array.isArray(account[key])) throw new Error('Incomplete analytics response: '+key);
  }
  const rows=new Map(account.series.map(r=>[r.dimensions.date,r]));
  const series=Array.from({length:range.days},(_,i)=>{
    const date=new Date(Date.parse(range.start)+i*DAY).toISOString().slice(0,10);
    return rows.get(date)||{count:0,sum:{visits:0},dimensions:{date},no_rows_returned:true};
  });
  const views=series.reduce((n,r)=>n+r.count,0), visits=series.reduce((n,r)=>n+(r.sum?.visits||0),0);
  const groups={};
  for(const row of account.topPaths) {
    const p=row.dimensions.requestPath||'/';
    const group=p==='/live'?'Live':p.startsWith('/glossary')?'Glossary':p.startsWith('/openai-math')?'Workshop':p.startsWith('/paper')?'Papers':p.startsWith('/atlas')||p.startsWith('/sorry')||p==='/progress'||p==='/'?'Proofs and progress':'Other pages';
    groups[group]=(groups[group]||0)+row.count;
  }
  const listed=Object.values(groups).reduce((a,b)=>a+b,0);
  const refs={external:[],internal:[],direct:[]};
  for(const row of account.topReferrers) {
    const host=row.dimensions.refererHost||'';
    refs[!host?'direct':host===hostname?'internal':'external'].push(row);
  }
  return {...account,series,range,days:range.days,include_bots:includeBots,referrals:refs,content_groups:groups,unlisted_path_views:Math.max(0,views-listed),limits:{paths:100,referrers:100,countries:250,browsers:30,devices:20},totals:{views,visits,avg_per_day:views/range.days,countries_listed:account.topCountries.length,peak_day:series.reduce((a,b)=>!a||b.count>a.count?b:a,null)},coverage:{query:'successful',collection:'Beacon coverage is unknown. Blocked or unsupported browser measurements are absent; an empty query bucket does not prove zero readers.',sampling:'Adaptive sampling; interval unavailable'}};
}
async function reach(env, days, bots, hostname) {
  const range=analyticsRange(days);
  const selection=`series: rumPageloadEventsAdaptiveGroups(limit: 100, filter: $filter, orderBy: [date_ASC]) {count sum {visits} dimensions {date}}
    topPaths: rumPageloadEventsAdaptiveGroups(limit: 100, filter: $filter, orderBy: [count_DESC]) {count sum {visits} dimensions {requestPath}}
    topReferrers: rumPageloadEventsAdaptiveGroups(limit: 100, filter: $filter, orderBy: [count_DESC]) {count sum {visits} dimensions {refererHost}}
    topCountries: rumPageloadEventsAdaptiveGroups(limit: 250, filter: $filter, orderBy: [count_DESC]) {count dimensions {countryName}}
    topBrowsers: rumPageloadEventsAdaptiveGroups(limit: 30, filter: $filter, orderBy: [count_DESC]) {count dimensions {userAgentBrowser}}
    topDevices: rumPageloadEventsAdaptiveGroups(limit: 20, filter: $filter, orderBy: [count_DESC]) {count dimensions {deviceType}}`;
  const wrap=fields=>`query ($accountTag: string!, $filter: AccountRumPageloadEventsAdaptiveGroupsFilter_InputObject!) {viewer {accounts(filter: {accountTag: $accountTag}) {${fields}}}}`;
  const account=await query(env,wrap(selection),{accountTag:env.CF_ACCOUNT_TAG,filter:filter(range,env.CF_SITE_TAG,bots)});
  const result=summarizeReach(account,range,bots,hostname);
  const previous=analyticsRange(days,Date.parse(range.start));
  const [prior,sampling]=await Promise.allSettled([
    query(env,wrap('series: rumPageloadEventsAdaptiveGroups(limit: 100, filter: $filter, orderBy: [date_ASC]) {count sum {visits} dimensions {date}}'),{accountTag:env.CF_ACCOUNT_TAG,filter:filter(previous,env.CF_SITE_TAG,bots)}),
    query(env,wrap('sampling: rumPageloadEventsAdaptiveGroups(limit: 1, filter: $filter) {avg {sampleInterval}}'),{accountTag:env.CF_ACCOUNT_TAG,filter:filter(range,env.CF_SITE_TAG,bots)})
  ]);
  result.previous=prior.status==='fulfilled'&&Array.isArray(prior.value.series)?{status:'available',range:previous,views:prior.value.series.reduce((n,r)=>n+r.count,0),visits:prior.value.series.reduce((n,r)=>n+(r.sum?.visits||0),0)}:{status:'unavailable',range:previous};
  const interval=sampling.status==='fulfilled'?sampling.value.sampling?.[0]?.avg?.sampleInterval:null;
  if(typeof interval==='number') result.coverage.sampling='Adaptive sampling; reported average sample interval '+interval.toFixed(2)+'. Counts are Cloudflare estimates.';
  result.sample_interval=typeof interval==='number'?interval:null;
  return result;
}
function normalizeVitals(rows,candidates) {
  return rows.map(row=>({dimensions:row.dimensions,metrics:candidates.map(([name,field,unit,total])=>({name,unit,value:row.sum?.[total]>0 && typeof row.quantiles?.[field]==='number' && row.quantiles[field]>=0 ? row.quantiles[field]/(unit==='ms'?1000:1):null,eligible:row.sum?.[total]??null}))}));
}
async function optionalDataset(env, view) {
  const dataset=view==='experience'?'rumWebVitalsEventsAdaptiveGroups':'workersInvocationsAdaptive';
  const info=await query(env,`query($accountTag:string!) {viewer {accounts(filter:{accountTag:$accountTag}) {settings {${dataset} {enabled availableFields maxDuration notOlderThan}}}}}`,{accountTag:env.CF_ACCOUNT_TAG});
  const settings=info.settings?.[dataset];
  if(!settings?.enabled) return {status:'unavailable',reason:'This dataset is not enabled for the existing analytics token.',dataset};
  const fields=settings.availableFields||[];
  const span=Math.min(DAY,settings.maxDuration*1000||DAY,settings.notOlderThan*1000||DAY);
  const range={start:new Date(Date.now()-span).toISOString(),end_exclusive:new Date().toISOString(),kind:'rolling',timezone:'UTC'};
  if(view==='service') {
    const wanted=['sum_requests','sum_errors','quantiles_cpuTimeP50','quantiles_cpuTimeP99'];
    if(!wanted.every(f=>fields.includes(f))) return {status:'unavailable',reason:'The existing token does not expose all request, error and CPU percentile fields.',dataset};
    const data=await query(env,`query($accountTag:string!, $filter:AccountWorkersInvocationsAdaptiveFilter_InputObject!) {viewer {accounts(filter:{accountTag:$accountTag}) {rows:workersInvocationsAdaptive(limit:1,filter:$filter) {sum {requests errors responseBodySize} quantiles {cpuTimeP50 cpuTimeP99}} outcomes:workersInvocationsAdaptive(limit:20,filter:$filter) {sum {requests errors} dimensions {status}} cache:workersInvocationsAdaptive(limit:20,filter:$filter) {sum {requests} dimensions {cacheStatus}}}}}`,{accountTag:env.CF_ACCOUNT_TAG,filter:{scriptName:env.CF_WORKER_NAME||'physproof-dash',datetime_geq:range.start,datetime_lt:range.end_exclusive}});
    return {status:data.rows?.length?'available':'no_samples',dataset,range,rows:data.rows||[],outcomes:data.outcomes||[],cache:data.cache||[],scope:'Worker invocations, including API and bot traffic. Different denominator from browser page views.',zone:{status:'unavailable',reason:'No accessible zone was returned for this site with the existing analytics token; HTTP status and zone cache data are unavailable.'}};
  }
  const candidates=[['LCP','largestContentfulPaintP75','ms','lcpTotal'],['INP','interactionToNextPaintP75','ms','inpTotal'],['CLS','cumulativeLayoutShiftP75','score','clsTotal']];
  const available=candidates.filter(([,field])=>fields.includes('quantiles_'+field));
  if(!available.length) return {status:'unavailable',dataset,reason:'The current dataset does not expose supported p75 Core Web Vitals fields to this token. No zero values are inferred.'};
  const selections=available.map(([,f])=>f).join(' ');
  const totals=available.map(([,f,u,total])=>total).filter(f=>fields.includes('sum_'+f)).join(' ');
  const selection='count quantiles {'+selections+'}'+(totals?' sum {'+totals+'}':'');
  const queryText=`query($accountTag:string!, $filter:AccountRumWebVitalsEventsAdaptiveGroupsFilter_InputObject!) {viewer {accounts(filter:{accountTag:$accountTag}) {rows:rumWebVitalsEventsAdaptiveGroups(limit:1,filter:$filter) {${selection}} devices:rumWebVitalsEventsAdaptiveGroups(limit:10,filter:$filter,orderBy:[count_DESC]) {${selection} dimensions {deviceType}} paths:rumWebVitalsEventsAdaptiveGroups(limit:10,filter:$filter,orderBy:[count_DESC]) {${selection} dimensions {requestPath}}}}}`;
  const data=await query(env,queryText,{accountTag:env.CF_ACCOUNT_TAG,filter:{AND:[{siteTag:env.CF_SITE_TAG},{datetime_geq:range.start,datetime_lt:range.end_exclusive}]}});
  const row=data.rows?.[0];
  return {status:row?'available':'no_samples',dataset,range,metrics:candidates.map(([name,field,unit,total])=>({name,unit,value:row?.sum?.[total]>0 && typeof row?.quantiles?.[field]==='number' && row.quantiles[field]>=0 ? row.quantiles[field]/(unit==='ms'?1000:1) : null,eligible:row?.sum?.[total]??null})),devices:normalizeVitals(data.devices||[],candidates),paths:normalizeVitals(data.paths||[],candidates),sample_count:row?.count??null,scope:'Eligible performance events. Missing browser APIs and blocked beacons are absent; per-metric eligible counts are reported separately.'};
}
export async function analyticsResponse(url, env, headers) {
  const requested=parseInt(url.searchParams.get('days'),10);
  const days=Math.max(1,Math.min(90,Number.isFinite(requested)?requested:7));
  const bots=url.searchParams.get('bots')==='1';
  const view=['experience','service'].includes(url.searchParams.get('view'))?url.searchParams.get('view'):'reach';
  const cacheKey=`analytics-v2-${view}-${days}-${bots}`;
  const cached=await env.PHYSPROOF.get(cacheKey,'json');
  if(cached&&Date.now()-Date.parse(cached.fetched_at)<300000) return Response.json(cached,{headers});
  if(!env.CF_ANALYTICS_TOKEN||!env.CF_ACCOUNT_TAG||!env.CF_SITE_TAG) return Response.json({error:'Analytics not configured',status:'unavailable'},{status:503,headers});
  try {
    let result;
    try {result=view==='reach'?await reach(env,days,bots,url.hostname):await optionalDataset(env,view);} catch(error) {
      if(view==='reach') throw error;
      result={status:'unavailable',reason:error.message};
    }
    result.view=view; result.fetched_at=new Date().toISOString();
    await env.PHYSPROOF.put(cacheKey,JSON.stringify(result),{expirationTtl:600});
    return Response.json(result,{headers});
  } catch(error) {return Response.json({status:'unavailable',error:error.message},{status:502,headers});}
}
