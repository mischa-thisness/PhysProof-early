import type { WebSocketRoom } from './durable-objects/websocket-room';

/**
 * Worker environment bindings.
 *
 * PHYSPROOF_GSD: KV namespace for sorry-db state, events, and solver queue.
 * WEBSOCKET_ROOM: Durable Object namespace for WebSocket broadcast room.
 * SYNC_KEY: API token for authenticated write endpoints (set via wrangler secret).
 */
export interface Env {
  PHYSPROOF_GSD: KVNamespace;
  WEBSOCKET_ROOM: DurableObjectNamespace<WebSocketRoom>;
  SYNC_KEY: string;
  AI: Ai;
}

/**
 * A text chunk from a Lean source file, used for search indexing.
 */
export interface SearchChunk {
  text: string;
  file: string;
  lineStart: number;
  lineEnd: number;
  name?: string;
}

/**
 * A search chunk with its embedding vector.
 */
export interface SearchIndexEntry extends SearchChunk {
  embedding: number[];
}

/**
 * The full search index stored in KV under the "search-index" key.
 */
export interface SearchIndex {
  chunks: SearchIndexEntry[];
  built_at: string;
}

/**
 * Full event taxonomy for the PhysProof dashboard.
 *
 * Core proof events: sorry_start, tactic_attempt, tactic_fail, sorry_resolved, insight
 * Session lifecycle: session_start, session_end, session_narrative, build_start, build_complete
 * Solver control: queue_updated, target_assigned, priority_changed
 */
export type EventType =
  // Core proof events
  | 'sorry_start'
  | 'tactic_attempt'
  | 'tactic_fail'
  | 'sorry_resolved'
  | 'insight'
  // Session lifecycle
  | 'session_start'
  | 'session_end'
  | 'session_narrative'
  | 'build_start'
  | 'build_complete'
  // Solver control
  | 'queue_updated'
  | 'target_assigned'
  | 'priority_changed';

/**
 * A dashboard event emitted by Claude sessions or the sorry scanner.
 */
export interface DashboardEvent {
  type: EventType;
  target?: string;
  message: string;
  timestamp: string;
  received_at?: string;
  git_hash?: string;
  branch?: string;
  session_id?: string;
  metadata?: Record<string, unknown>;
}

/**
 * A single sorry entry in the sorry-db.
 */
export interface SorryEntry {
  name: string;
  file: string;
  line: number;
  kind: string;
  sorry_count: number;
  description?: string;
  strategy?: string;
  difficulty?: string;
  status: string;
  // Architectural state fields
  dummy_model_candidate?: string | null;
  is_axiom_candidate?: boolean;
  downgrade_strategy?: string;
  universe_polymorphism?: string[];
  missing_typeclasses?: string[];
  known_elaborator_errors?: string;
  required_mathlib_imports?: string[];
  external_tracker_url?: string;
  statement_typechecks?: boolean;
}

/**
 * A dependency edge between two Lean modules.
 */
export interface Edge {
  source: string;
  target: string;
}

/**
 * Per-phase statistics from the sorry scanner.
 * Tracks open/proved counts and file count for each proof domain
 * (Analysis, Geometry, Algebra, Foundations, Physics/*, Targets).
 */
export interface PhaseStats {
  open: number;
  proved: number;
  files: number;
}

/**
 * The full sorry-db state blob stored in KV under the "state" key.
 *
 * Extended with optional fields that the scanner may provide:
 * - stats.total, stats.files_scanned: aggregate counts
 * - stats.by_file: per-file open/proved breakdown
 * - stats.by_phase: per-phase open/proved/files breakdown
 * - proofs: array of proved theorem bodies for display
 */
export interface SorryDBState {
  sorry_db: {
    stats: {
      open: number;
      done: number;
      total?: number;
      files_scanned?: number;
      by_file?: Record<string, { open: number; proved: number }>;
      by_phase?: Record<string, PhaseStats>;
    };
    sorrys: SorryEntry[];
    edges: Edge[];
    proofs?: Array<{ name: string; file: string; body: string }>;
  };
}
