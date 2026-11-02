import { eventIdentityFingerprint, LIVE_EVENT_MAX_BYTES, LIVE_EVENT_RING_MAX_BYTES } from './event-client.js';

const RETAINED_EVENTS = 1000;
const LEGACY_DEDUP_WINDOW = 500;
const legacyKey = event => (event.session_id || '') + '|' + event.type + '|' + event.target + '|' + event.message;

// One SQLite row per event avoids the per-value size limit of DO's KV API.
// All appends, identity checks, pruning and revision changes commit together.
// HTTP-only DO class: a plain export keeps the Worker importable by existing
// Node API fixtures. This class exposes fetch, not Durable Object RPC methods.
export class PhysProofEventStore {
  constructor(ctx, env) {
    this.ctx = ctx;
    this.sql = ctx.storage.sql;
    ctx.blockConcurrencyWhile(async () => {
      this.sql.exec(`CREATE TABLE IF NOT EXISTS live_events (
        sequence INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id TEXT UNIQUE,
        legacy_key TEXT NOT NULL,
        fingerprint TEXT,
        payload TEXT NOT NULL
      )`);
      this.sql.exec(`CREATE TABLE IF NOT EXISTS live_event_state (
        singleton INTEGER PRIMARY KEY CHECK (singleton = 1),
        revision INTEGER NOT NULL,
        last_activity TEXT,
        initialized INTEGER NOT NULL
      )`);
      this.sql.exec('INSERT OR IGNORE INTO live_event_state VALUES (1, 0, NULL, 0)');
      const state = this.sql.exec('SELECT initialized FROM live_event_state WHERE singleton = 1').one();
      if (state.initialized) return;

      // Import the available legacy snapshot once. Leave KV untouched for
      // recovery; this cannot recover earlier lost updates or in-flight writes
      // from the old deployment. Cutover reconciliation uses authored archives.
      const legacyText = await env.PHYSPROOF.get('events', 'text');
      // Bound allocation before parsing the old ring. An oversized snapshot
      // needs explicit cutover reconciliation, never silent event deletion.
      if (legacyText !== null && new TextEncoder().encode(legacyText).byteLength > LIVE_EVENT_RING_MAX_BYTES) {
        throw new Error('Legacy live event ring exceeds the 16 MiB capacity');
      }
      const legacy = legacyText === null ? null : JSON.parse(legacyText);
      if (legacy !== null && !Array.isArray(legacy)) throw new Error('Invalid legacy event ring');
      const imported = [];
      for (const event of (legacy || []).slice(-RETAINED_EVENTS)) {
        if (!event || typeof event !== 'object' || Array.isArray(event)) throw new Error('Invalid legacy event');
        imported.push({ event, fingerprint: event.event_id
          ? event._identity_sha256 || await eventIdentityFingerprint(event) : null });
      }
      ctx.storage.transactionSync(() => {
        let count = 0, ringBytes = 2, lastActivity = null;
        for (const { event, fingerprint } of imported) {
          if (event.event_id) {
            const existing = this.sql.exec('SELECT fingerprint FROM live_events WHERE event_id = ?', event.event_id).toArray()[0];
            if (existing) {
              if (existing.fingerprint !== fingerprint) throw new Error('Conflicting legacy event identities');
              continue;
            }
          }
          const payload = JSON.stringify(event);
          const payloadBytes = new TextEncoder().encode(payload).byteLength;
          if (payloadBytes > LIVE_EVENT_MAX_BYTES) throw new Error('Legacy live event exceeds the 16 KiB stored event limit');
          ringBytes += payloadBytes + (count ? 1 : 0);
          if (ringBytes > LIVE_EVENT_RING_MAX_BYTES) throw new Error('Imported live event ring exceeds the 16 MiB capacity');
          this.insert(event, fingerprint, payload);
          count++;
          const stamp = event.received_at || event.timestamp;
          if (typeof stamp === 'string' && Number.isFinite(Date.parse(stamp))
              && (lastActivity === null || Date.parse(stamp) > Date.parse(lastActivity))) lastActivity = stamp;
        }
        this.sql.exec('UPDATE live_event_state SET revision = ?, last_activity = ?, initialized = 1 WHERE singleton = 1',
          count, lastActivity);
      });
    });
  }

  insert(event, fingerprint, payload = JSON.stringify(event)) {
    this.sql.exec('INSERT INTO live_events (event_id, legacy_key, fingerprint, payload) VALUES (?, ?, ?, ?)',
      event.event_id || null, legacyKey(event), fingerprint, payload);
  }

  snapshot() {
    return this.ctx.storage.transactionSync(() => {
      const state = this.sql.exec('SELECT revision, last_activity FROM live_event_state WHERE singleton = 1').one();
      const events = this.sql.exec('SELECT payload FROM live_events ORDER BY sequence').toArray().map(row => JSON.parse(row.payload));
      return { events, revision: state.revision, lastActivity: state.last_activity };
    });
  }

  append(event) {
    return this.ctx.storage.transactionSync(() => {
      if (event.event_id) {
        const existing = this.sql.exec('SELECT fingerprint FROM live_events WHERE event_id = ?', event.event_id).toArray()[0];
        if (existing) return existing.fingerprint === event._identity_sha256
          ? { status: 200, body: { ok: true, duplicate: true } }
          : { status: 409, body: { error: 'event_id already identifies different content' } };
      }
      const duplicateLegacy = !event.event_id && this.sql.exec(
        'SELECT event_id, legacy_key FROM live_events ORDER BY sequence DESC LIMIT ?', LEGACY_DEDUP_WINDOW,
      ).toArray().some(row => row.event_id === null && row.legacy_key === legacyKey(event));
      if (!duplicateLegacy) {
        const payload = JSON.stringify(event);
        const payloadBytes = new TextEncoder().encode(payload).byteLength;
        if (payloadBytes > LIVE_EVENT_MAX_BYTES) {
          return { status: 413, body: { error: 'Prepared live event exceeds the 16 KiB stored event limit; event was not stored.' } };
        }
        // Include UTF-8 bytes, commas and brackets of the projected retained
        // ring. Keep the old 1000-row retention rule; reject capacity overflow
        // before changing any event or revision instead of dropping evidence.
        const retained = this.sql.exec(`SELECT COALESCE(SUM(length(CAST(payload AS BLOB))), 0) AS bytes, COUNT(*) AS count
          FROM (SELECT payload FROM live_events ORDER BY sequence DESC LIMIT ?)`, RETAINED_EVENTS - 1).one();
        if (retained.bytes + payloadBytes + retained.count + 2 > LIVE_EVENT_RING_MAX_BYTES) {
          return { status: 413, body: { error: 'Live event ring would exceed its 16 MiB capacity; event was not stored.' } };
        }
        this.insert(event, event._identity_sha256 || null, payload);
      }
      this.sql.exec('DELETE FROM live_events WHERE sequence NOT IN (SELECT sequence FROM live_events ORDER BY sequence DESC LIMIT ?)', RETAINED_EVENTS);
      this.sql.exec('UPDATE live_event_state SET revision = revision + 1, last_activity = ? WHERE singleton = 1', event.received_at);
      return { status: 200, body: { ok: true } };
    });
  }

  async fetch(request) {
    const path = new URL(request.url).pathname;
    if (path === '/snapshot' && request.method === 'GET') return Response.json(this.snapshot());
    if (path !== '/append' || request.method !== 'POST') return new Response('Not found', { status: 404 });
    let event;
    try { event = await request.json(); } catch { return Response.json({ error: 'Invalid event' }, { status: 400 }); }
    // The public route validates, fingerprints and transforms the payload.
    // Refuse malformed internal calls rather than committing an unusable row.
    if (!event || typeof event !== 'object' || Array.isArray(event) || typeof event.type !== 'string'
        || typeof event.received_at !== 'string' || !Number.isFinite(Date.parse(event.received_at))
        || (event.event_id && (typeof event.event_id !== 'string' || !/^[0-9a-f]{64}$/.test(event._identity_sha256)))) {
      return Response.json({ error: 'Invalid prepared event' }, { status: 400 });
    }
    const result = this.append(event);
    return Response.json(result.body, { status: result.status });
  }
}
