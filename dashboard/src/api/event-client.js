// The live ring has one authoritative owner across the dashboard Workers.
// Keep this module runtime-neutral for the public routes and API tests.
export const LIVE_EVENT_OBJECT_NAME = 'physproof-live-events-v1';
export const LIVE_EVENT_MAX_BYTES = 16 * 1024;
// Includes room for 1000 maximum-sized records plus array punctuation.
export const LIVE_EVENT_RING_MAX_BYTES = 16 * 1024 * 1024;

export function eventIdentityValue(event) {
  const object = value => value && typeof value === 'object' && !Array.isArray(value);
  const canonical = value => Array.isArray(value) ? value.map(canonical) : object(value)
    ? Object.fromEntries(Object.keys(value).sort().map(k => [k, canonical(value[k])])) : value;
  const original = Object.fromEntries(Object.entries(event)
    .filter(([key]) => !['received_at', '_identity_sha256'].includes(key)));
  return JSON.stringify(canonical(original));
}

export async function eventIdentityFingerprint(event) {
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(eventIdentityValue(event)));
  return Array.from(new Uint8Array(digest), b => b.toString(16).padStart(2, '0')).join('');
}

function eventStore(env) {
  const namespace = env.LIVE_EVENTS;
  if (!namespace || typeof namespace.idFromName !== 'function' || typeof namespace.get !== 'function') {
    throw new Error('Live event store binding is unavailable');
  }
  return namespace.get(namespace.idFromName(LIVE_EVENT_OBJECT_NAME));
}

export async function readLiveEventSnapshot(env) {
  const response = await eventStore(env).fetch('https://live-events.internal/snapshot');
  if (!response.ok) throw new Error('Live event snapshot is unavailable');
  const snapshot = await response.json();
  if (!snapshot || !Array.isArray(snapshot.events) || snapshot.events.length > 1000
      || !Number.isSafeInteger(snapshot.revision) || snapshot.revision < 0
      || !(snapshot.lastActivity === null || typeof snapshot.lastActivity === 'string')) {
    throw new Error('Invalid live event snapshot');
  }
  return snapshot;
}

export async function appendLiveEvent(env, event) {
  const response = await eventStore(env).fetch('https://live-events.internal/append', {
    method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(event),
  });
  if (![200, 409, 413].includes(response.status)) throw new Error('Live event append is unavailable');
  const body = await response.json();
  if (response.status === 200 && body?.ok !== true) throw new Error('Invalid live event acknowledgement');
  return { status: response.status, body };
}

export function liveEventsUnavailable(headers) {
  return Response.json({ error: 'Live event storage is unavailable; retry this request.' },
    { status: 503, headers });
}
