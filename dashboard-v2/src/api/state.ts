import type { Env, SorryDBState } from '../types';

/**
 * Default empty state returned when no state has been written yet.
 */
const DEFAULT_STATE: SorryDBState = {
  sorry_db: {
    stats: {
      open: 0,
      done: 0,
    },
    sorrys: [],
    edges: [],
  },
};

/**
 * Handle GET /api/state -- read the sorry-db state from KV.
 *
 * Returns the full sorry-db JSON blob, or a default empty state
 * if nothing has been written yet.
 */
export async function handleStateGet(env: Env): Promise<Response> {
  const state = await env.PHYSPROOF_GSD.get('state', 'json');
  return Response.json(state || DEFAULT_STATE);
}

/**
 * Handle POST /api/state -- write sorry-db state to KV.
 *
 * Accepts a JSON body and writes it to the "state" key.
 * Used by the sorry scanner to upload the full sorry-db snapshot.
 */
export async function handleStatePost(
  request: Request,
  env: Env
): Promise<Response> {
  const body = await request.json();
  await env.PHYSPROOF_GSD.put('state', JSON.stringify(body));
  return Response.json({ ok: true });
}
