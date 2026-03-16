import type { Env, SearchChunk, SearchIndex, SearchIndexEntry } from '../types';

/**
 * Cosine similarity between two vectors.
 */
function cosineSimilarity(a: number[], b: number[]): number {
  let dot = 0, normA = 0, normB = 0;
  for (let i = 0; i < a.length; i++) {
    dot += a[i] * b[i];
    normA += a[i] * a[i];
    normB += b[i] * b[i];
  }
  const denom = Math.sqrt(normA) * Math.sqrt(normB);
  return denom > 0 ? dot / denom : 0;
}

/**
 * Handle POST /api/search-index -- rebuild the semantic search index.
 *
 * Accepts { chunks: SearchChunk[] }, embeds each chunk via Workers AI,
 * and stores the full index (text + embeddings) in KV.
 */
export async function handleSearchIndexPost(
  request: Request,
  env: Env
): Promise<Response> {
  const body = (await request.json()) as { chunks: SearchChunk[] };
  if (!body.chunks || !Array.isArray(body.chunks)) {
    return Response.json(
      { error: 'Expected { chunks: [...] }' },
      { status: 400 }
    );
  }

  const chunks = body.chunks;
  const entries: SearchIndexEntry[] = [];

  // Embed in batches of 100 (Workers AI limit)
  const BATCH_SIZE = 100;
  for (let i = 0; i < chunks.length; i += BATCH_SIZE) {
    const batch = chunks.slice(i, i + BATCH_SIZE);
    const texts = batch.map((c) => c.text);

    const result = (await env.AI.run('@cf/baai/bge-base-en-v1.5', {
      text: texts,
    })) as { data: number[][] };

    for (let j = 0; j < batch.length; j++) {
      entries.push({
        ...batch[j],
        embedding: result.data[j],
      });
    }
  }

  const index: SearchIndex = {
    chunks: entries,
    built_at: new Date().toISOString(),
  };

  await env.PHYSPROOF_GSD.put('search-index', JSON.stringify(index));
  return Response.json({ ok: true, indexed: entries.length });
}

/**
 * Handle GET /api/search -- semantic search over the Lean codebase.
 *
 * Query params:
 *   q     - the search query (required)
 *   limit - max results to return (default 10)
 *
 * Embeds the query via Workers AI, computes cosine similarity against
 * all indexed chunks, and returns the top-k results.
 */
export async function handleSearchGet(
  request: Request,
  env: Env
): Promise<Response> {
  const url = new URL(request.url);
  const query = url.searchParams.get('q');
  if (!query) {
    return Response.json(
      { error: 'Missing ?q= parameter' },
      { status: 400 }
    );
  }

  const limit = Math.min(
    parseInt(url.searchParams.get('limit') || '10', 10),
    50
  );

  // Load index from KV
  const indexData = (await env.PHYSPROOF_GSD.get(
    'search-index',
    'json'
  )) as SearchIndex | null;

  if (!indexData || !indexData.chunks.length) {
    return Response.json({
      results: [],
      message: 'No search index built yet. Run: python3 scripts/build-search-index.py',
    });
  }

  // Embed query
  const queryResult = (await env.AI.run('@cf/baai/bge-base-en-v1.5', {
    text: [query],
  })) as { data: number[][] };
  const queryEmbedding = queryResult.data[0];

  // Score all chunks
  const scored = indexData.chunks.map((chunk) => ({
    score: cosineSimilarity(queryEmbedding, chunk.embedding),
    text: chunk.text,
    file: chunk.file,
    lineStart: chunk.lineStart,
    lineEnd: chunk.lineEnd,
    name: chunk.name,
  }));

  // Sort by score descending, return top-k
  scored.sort((a, b) => b.score - a.score);
  const results = scored.slice(0, limit);

  return Response.json({ results, indexed_at: indexData.built_at });
}
