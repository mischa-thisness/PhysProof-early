#!/usr/bin/env node
// Worker shim for scripts/check-dashboard-freshness.py (s920 design §3.1, §4.1).
//
// Runs the REAL request handler, handleApiRequest from dashboard/src/api/routes.js,
// over an in-memory KV, so the "shipped" column is what the Worker would store and
// serve for a given payload. The Worker's transform (routes.js /api/sync) is
// reused, never reimplemented here. Same technique as tests/sync-universe-metrics.mjs.
//
//   materialize --routes R --payload P[.gz] --out O --endpoint E [--endpoint E ...]
//       POST P to /api/sync, then GET each endpoint E. Writes
//       {"sync": {status, body}, "responses": {E: {status, body}}} to O.
//   serve --routes R --port-file F
//       HTTP server on 127.0.0.1 (fixtures only). Every request goes through
//       handleApiRequest except POST /__ctl, which plants fixture conditions:
//         {"op":"stage","key":K,"value":V,"count":N}  next N KV reads of K return V (lag)
//         {"op":"put","key":K,"value":V}              overwrite KV K (an older publisher)
//         {"op":"patch","key":K,"set":{"a.b":V}}      edit fields of a JSON KV value
//         {"op":"fail","path":P,"status":S}           answer P with HTTP S (0 clears)
//         {"op":"get","key":K}                        read KV K back
//
// No network beyond 127.0.0.1, no credentials: the sync key is a fixture constant.
import fs from 'node:fs';
import http from 'node:http';
import zlib from 'node:zlib';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const SHIM_KEY = 'freshness-shim-only';

function parseArgs(argv) {
  const out = { _: [], endpoint: [] };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a.startsWith('--')) {
      const k = a.slice(2);
      const v = argv[i + 1];
      i++;
      if (k === 'endpoint') out.endpoint.push(v); else out[k] = v;
    } else out._.push(a);
  }
  return out;
}

function makeKv() {
  const store = new Map();
  const stage = new Map();
  const kv = {
    async get(key, type) {
      let v = store.has(key) ? store.get(key) : null;
      const st = stage.get(key);
      if (st && st.remaining > 0) { st.remaining -= 1; v = st.value; }
      if (v === null || v === undefined) return null;
      if (type === 'json') return JSON.parse(v);
      return v;
    },
    async put(key, value) { store.set(key, typeof value === 'string' ? value : String(value)); },
    async delete(key) { store.delete(key); },
    async list() { return { keys: [...store.keys()].map(name => ({ name })), list_complete: true }; },
  };
  let revision = 0;
  const liveEvents = {
    idFromName(name) { return String(name); },
    get() {
      return {
        async fetch(input, init) {
          const url = new URL(typeof input === 'string' ? input : input.url);
          if (url.pathname === '/snapshot') {
            const raw = await kv.get('events', 'json');
            const events = Array.isArray(raw) ? raw.slice(-1000) : [];
            const lastActivity = (await kv.get('last_activity'))
              || (events.length && typeof events[events.length - 1]?.timestamp === 'string'
                ? events[events.length - 1].timestamp : null);
            return Response.json({ events, revision, lastActivity });
          }
          if (url.pathname === '/append' && (init?.method || 'POST') === 'POST') {
            const ev = JSON.parse(typeof init?.body === 'string' ? init.body : '{}');
            const raw = await kv.get('events', 'json');
            const events = Array.isArray(raw) ? raw.slice() : [];
            events.push(ev);
            const trimmed = events.slice(-1000);
            await kv.put('events', JSON.stringify(trimmed));
            if (typeof ev.timestamp === 'string') await kv.put('last_activity', ev.timestamp);
            revision += 1;
            return Response.json({
              ok: true,
              duplicate: false,
              count: trimmed.length,
              revision,
              lastActivity: typeof ev.timestamp === 'string' ? ev.timestamp : null,
            });
          }
          return new Response('not found', { status: 404 });
        },
      };
    },
  };
  return { store, stage, kv, liveEvents };
}

async function loadHandler(routes) {
  const mod = await import(pathToFileURL(path.resolve(routes)).href);
  if (typeof mod.handleApiRequest !== 'function') throw new Error('routes module has no handleApiRequest: ' + routes);
  return mod.handleApiRequest;
}

async function call(handle, env, method, target, body, headers) {
  const url = new URL(target, 'https://freshness-shim.invalid');
  const init = { method, headers: headers || {} };
  if (body !== undefined && method !== 'GET' && method !== 'HEAD') init.body = body;
  const response = await handle(new Request(url, init), env, url.pathname, url);
  if (!response) return { status: 404, text: '' };
  return { status: response.status, text: await response.text(), headers: Object.fromEntries(response.headers) };
}

function parseBody(text) {
  try { return JSON.parse(text); } catch { return null; }
}

async function materialize(args) {
  const handle = await loadHandler(args.routes);
  const { kv, liveEvents } = makeKv();
  const env = { SYNC_KEY: SHIM_KEY, PHYSPROOF: kv, LIVE_EVENTS: liveEvents };
  let raw = fs.readFileSync(args.payload);
  if (args.payload.endsWith('.gz')) raw = zlib.gunzipSync(raw);
  const sync = await call(handle, env, 'POST', '/api/sync', raw.toString('utf8'),
    { 'X-Sync-Key': SHIM_KEY, 'Content-Type': 'application/json' });
  const responses = {};
  for (const ep of args.endpoint) {
    const r = await call(handle, env, 'GET', ep);
    responses[ep] = { status: r.status, body: parseBody(r.text) };
  }
  const out = JSON.stringify({ sync: { status: sync.status, body: parseBody(sync.text) }, responses });
  fs.writeFileSync(args.out, out);
}

function setPath(obj, dotted, value) {
  const parts = dotted.split('.');
  let cur = obj;
  for (let i = 0; i < parts.length - 1; i++) {
    if (cur[parts[i]] === null || typeof cur[parts[i]] !== 'object') cur[parts[i]] = {};
    cur = cur[parts[i]];
  }
  cur[parts[parts.length - 1]] = value;
}

async function serve(args) {
  const handle = await loadHandler(args.routes);
  const { store, stage, kv, liveEvents } = makeKv();
  const fail = new Map();
  const env = { SYNC_KEY: args['sync-key'] || SHIM_KEY, PHYSPROOF: kv, LIVE_EVENTS: liveEvents };
  const server = http.createServer(async (req, res) => {
    try {
      const chunks = [];
      for await (const c of req) chunks.push(c);
      const body = Buffer.concat(chunks).toString('utf8');
      const url = new URL(req.url, 'http://127.0.0.1');
      if (url.pathname === '/__ctl' && req.method === 'POST') {
        const op = JSON.parse(body);
        let result = { ok: true };
        const asText = v => (typeof v === 'string' ? v : JSON.stringify(v));
        if (op.op === 'stage') stage.set(op.key, { value: asText(op.value), remaining: op.count || 1 });
        else if (op.op === 'put') store.set(op.key, asText(op.value));
        else if (op.op === 'patch') {
          const cur = JSON.parse(store.get(op.key) || '{}');
          for (const [k, v] of Object.entries(op.set || {})) setPath(cur, k, v);
          store.set(op.key, JSON.stringify(cur));
        } else if (op.op === 'fail') { if (op.status) fail.set(op.path, op.status); else fail.delete(op.path); }
        else if (op.op === 'get') result = { ok: true, value: store.has(op.key) ? parseBody(store.get(op.key)) : null };
        else result = { ok: false, error: 'unknown op' };
        res.writeHead(200, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify(result));
        return;
      }
      if (fail.has(url.pathname)) {
        res.writeHead(fail.get(url.pathname), { 'Content-Type': 'text/plain' });
        res.end('fixture failure');
        return;
      }
      const headers = {};
      for (const [k, v] of Object.entries(req.headers)) if (typeof v === 'string') headers[k] = v;
      const r = await call(handle, env, req.method, url.pathname + url.search, body, headers);
      res.writeHead(r.status, { 'Content-Type': 'application/json' });
      res.end(r.text);
    } catch (error) {
      res.writeHead(500, { 'Content-Type': 'text/plain' });
      res.end('shim error: ' + (error && error.message));
    }
  });
  server.listen(0, '127.0.0.1', () => {
    fs.writeFileSync(args['port-file'], String(server.address().port));
  });
  const stop = () => server.close(() => process.exit(0));
  process.on('SIGTERM', stop);
  process.on('SIGINT', stop);
}

const args = parseArgs(process.argv.slice(2));
const mode = args._[0];
if (mode === 'materialize') await materialize(args);
else if (mode === 'serve') await serve(args);
else { console.error('usage: worker_shim.mjs materialize|serve ...'); process.exit(2); }
