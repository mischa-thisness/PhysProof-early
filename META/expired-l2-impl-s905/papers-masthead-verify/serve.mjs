// Serve a scratch-built Worker bundle over node:http, calling its fetch()
// directly (the working-tree withChrome + withLeanRefs + fonts + figures).
// The Worker's CSP is replaced with a same-origin-only policy so the browser
// never fetches MathJax / analytics / fonts from a remote host.
//
// usage: node serve.mjs <bundle.mjs> <port>
import http from 'node:http';
import { pathToFileURL } from 'node:url';
const [, , bundle, port] = process.argv;
const worker = (await import(pathToFileURL(bundle).href)).default;
const kv = {
  get: async () => null, put: async () => {}, delete: async () => {},
  list: async () => ({ keys: [], list_complete: true }), getWithMetadata: async () => ({ value: null, metadata: null }),
};
const env = { PHYSPROOF: kv };
const LOCAL_CSP = "default-src 'self' 'unsafe-inline' data: blob:; img-src 'self' data: blob:; frame-ancestors 'none'";
const server = http.createServer(async (req, res) => {
  try {
    const url = 'http://127.0.0.1:' + port + req.url;
    const resp = await worker.fetch(new Request(url, { method: req.method, headers: req.headers }), env, { waitUntil() {}, passThroughOnException() {} });
    const headers = {};
    resp.headers.forEach((v, k) => { headers[k] = v; });
    headers['content-security-policy'] = LOCAL_CSP;
    delete headers['content-length'];
    const buf = Buffer.from(await resp.arrayBuffer());
    res.writeHead(resp.status, headers);
    res.end(buf);
  } catch (e) {
    res.writeHead(500, { 'content-type': 'text/plain' });
    res.end('serve.mjs error: ' + (e && e.stack || e));
  }
});
server.listen(Number(port), '127.0.0.1', () => console.log('serving', bundle, 'on', port));
