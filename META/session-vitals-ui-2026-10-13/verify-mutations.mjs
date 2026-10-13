import assert from 'node:assert/strict';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import {fileURLToPath, pathToFileURL} from 'node:url';
import {spawnSync} from 'node:child_process';
import {CLIENT_APP_JS} from '../../dashboard/src/html/client-app.js';
const root=fileURLToPath(new URL('../../',import.meta.url));
const controls=[
 ['completed-keeps-ticking', "(v.session_state === 'active' ? now : end) - start", 'now - start', /7m/],
 ['queued-receipt-renews-measurement', 'now - measured > 1800000', 'false', /Elapsed unavailable/],
 ['ignore-session-mismatch', 'sid !== ppVitalsCurrentSession()', 'false', /Elapsed unavailable/],
 ['historical-feed-inherits-current', 'state.visible = false;', 'state.visible = true;', /Session 955/],
 ['unknown-proofs-become-zero', 'v.session_proofs >= 0 ? v.session_proofs : null', 'v.session_proofs >= 0 ? v.session_proofs : 0', /0 recorded proof events/],
 ['ticker-no-refresh', "if (typeof refreshSessionElapsedVitals === 'function') refreshSessionElapsedVitals();", '', /11m/],
];
const temp=fs.mkdtempSync(path.join(os.tmpdir(),'vitals-ui-controls-')),results=[];
try {
 for(const [name,from,to,expected] of controls){
  assert.equal(CLIENT_APP_JS.split(from).length,2,'one mutation site for '+name);
  const file=path.join(temp,name+'.mjs');fs.writeFileSync(file,'export const CLIENT_APP_JS = '+JSON.stringify(CLIENT_APP_JS.replace(from,to))+';\n');
  const r=spawnSync(process.execPath,['tests/session-vitals-ui.mjs'],{cwd:root,encoding:'utf8',env:{...process.env,NODE_NO_WARNINGS:'1',PHYSPROOF_CLIENT_MODULE:pathToFileURL(file).href}});
  const assertionFailure=r.status===1&&r.stderr.includes('AssertionError')&&expected.test(r.stderr);
  assert.ok(assertionFailure,name+' must fail the intended rendering assertion: '+r.stdout+r.stderr);
  results.push({control:name,expected_failure_observed:true,exit:r.status});console.log('PASS negative control '+name);
 }
 fs.writeFileSync(new URL('mutation-results.json',import.meta.url),JSON.stringify(results,null,2)+'\n');
} finally {fs.rmSync(temp,{recursive:true,force:true});}
