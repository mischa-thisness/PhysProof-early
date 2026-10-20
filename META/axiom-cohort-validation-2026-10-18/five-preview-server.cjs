// Local-only preview harness. Reads generated candidate data; never contacts production KV.
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const payloadPath = path.resolve(process.argv[3]);
const port = Number(process.argv[4] || 8797);
const { Miniflare } = require(path.join(root, 'dashboard/node_modules/miniflare'));
(async () => {
  const mf = new Miniflare({ scriptPath: path.join(root, 'dashboard/dist/index.js'), modules: true,
    compatibilityDate: '2025-12-01', host: '127.0.0.1', port, kvNamespaces: ['PHYSPROOF'] });
  const url = await mf.ready;
  const kv = await mf.getKVNamespace('PHYSPROOF');
  const p = JSON.parse(fs.readFileSync(payloadPath, 'utf8'));
  const stamp = new Date().toISOString();
  const entries = new Map();
  const json = (key, value) => { if (value !== undefined && value !== null) entries.set(key, JSON.stringify(value)); };
  json('current-state', { sorry_db: p.sorry_db, audit: p.audit || {}, build_status: p.build_status || 'unknown',
    git_hash: p.git_hash || '', lessons: p.lessons || '', synced_at: stamp });
  const objects = {audit:'audit-db',heartbeats:'heartbeats',references:'references',narratives:'narratives',
    mathlib_imports:'mathlib-imports',lean_file_index:'lean-file-index',intelligence:'intelligence',
    progress:'progress-observatory',session_continuity:'session-continuity',paper_currentness:'paper-currentness',
    universe_metrics:'universe-metrics',lessons_index:'lessons-index',claude_nature_meta:'claude-nature-meta'};
  for (const [src,key] of Object.entries(objects)) json(key,p[src]);
  const texts={claude_md:'claude-md',claude_nature:'claude-nature',readme:'readme',fun100:'fun100-done',
    crazy200:'crazy200-done',curious300:'curious300-done',deep400:'deep400-done',honest500:'honest500-done',
    patient600:'patient600-done',lucid700:'lucid700-done',building800:'building800-done',
    statement_audit:'statement-audit',formalization_telescope:'formalization-telescope',briefing:'session-briefing'};
  for(const [src,key] of Object.entries(texts)) if(p[src]) entries.set(key,p[src]);
  for(const [name,value] of Object.entries(p.docs||{})) entries.set('doc-'+name.toLowerCase(),value);
  if(p.roadmap) json('roadmap',{...p.roadmap,synced_at:stamp});
  if(p.intelligence?.heartbeats_summary) json('heartbeats-summary',p.intelligence.heartbeats_summary);
  entries.set('last-sync',stamp);
  json('sync-meta',{git_hash:p.git_hash||'',synced_at:stamp,nonce:p.sorry_db?.publish?.nonce||null});
  json('history',[{timestamp:stamp,...p.sorry_db.stats,git_hash:p.git_hash||''}]);
  entries.set('decl-index',fs.readFileSync(path.join(root,'.decl-index.json'),'utf8'));
  function leanFiles(dir) { for(const ent of fs.readdirSync(dir,{withFileTypes:true})) {
    const abs=path.join(dir,ent.name); if(ent.isDirectory()) leanFiles(abs);
    else if(ent.name.endsWith('.lean')) entries.set('lean-file:'+path.relative(root,abs),fs.readFileSync(abs,'utf8'));
  }}
  leanFiles(path.join(root,'PhysProof'));
  entries.set('lean-file:PhysProof.lean',fs.readFileSync(path.join(root,'PhysProof.lean'),'utf8'));
  const atlas=path.join(root,'.proof-atlas');
  for(const row of fs.readFileSync(path.join(atlas,'kv-manifest.txt'),'utf8').trim().split('\n')){
    const [key,file]=row.split('\t');
    const abs=path.isAbsolute(file)?file:path.join(atlas,file);
    entries.set(key,fs.readFileSync(abs));
  }
  // Sequential writes match the production manifest-last order without racing this local store.
  for(const [key,value] of entries) await kv.put(key,value);
  console.log(JSON.stringify({ready:true,url:String(url),source:p.git_hash,axioms:p.intelligence.axioms.length,
    local_kv_keys:entries.size,atlas_hash:JSON.parse(fs.readFileSync(path.join(atlas,'manifest.json'),'utf8')).hash,
    production_contact:false,pid:process.pid}));
  for(const signal of ['SIGTERM','SIGINT']) process.on(signal,async()=>{await mf.dispose();process.exit(0);});
})().catch(e=>{console.error(e);process.exit(1);});
