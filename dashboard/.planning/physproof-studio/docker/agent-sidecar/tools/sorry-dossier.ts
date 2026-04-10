/**
 * MCP Tool: get_sorry_dossier
 *
 * Fetches complete sorry context by merging data from sorry-db and contagion-db
 * via the Axum server API. Returns a SorryDossier with all D-08 fields:
 * attempt history, failed strategies, dependency chain, contagion, blocker
 * classification, and tags.
 *
 * Per RESEARCH.md Pitfall 2: MUST include blocker_classification and tags fields.
 */

/** Attempt record from sorry-db */
interface AttemptRecord {
  session: number;
  strategy: string;
  result: string;
  reason: string;
  timestamp?: string;
  source?: string;
}

/** Sorry entry from the sorry-db */
interface SorryEntry {
  name: string;
  file: string;
  line: number;
  kind: string;
  status: string;
  difficulty: string;
  description: string;
  strategy: string;
  sorry_count: number;
  estimated_lines: string | number;
  blocked_by: string[];
  blocks: string[];
  tags: string[];
  attempt_history: AttemptRecord[];
  [key: string]: unknown;
}

/** Contagion chain entry from contagion-db */
interface ContagionChain {
  name: string;
  severity: string;
  downstream_poisoned: number;
}

/** Assembled dossier returned to the agent */
export interface SorryDossier {
  name: string;
  file: string;
  line: number;
  kind: string;
  status: string;
  difficulty: string;
  blocker_classification: string | null;
  description: string;
  strategy: string;
  sorry_count: number;
  estimated_lines: string;
  blocked_by: string[];
  blocks: string[];
  contagion_severity: string | null;
  downstream_poisoned: number;
  attempt_history: Array<{
    session: number;
    strategy: string;
    result: string;
    reason: string;
  }>;
  known_dead_ends: string[];
  tags: string[];
}

/**
 * Derive blocker_classification from tags.
 * Tags like "mathlib-blocker", "audit:false-statement", "architectural-blocker",
 * "circular" map to classification strings.
 */
function deriveBlockerClassification(tags: string[]): string | null {
  if (tags.includes("mathlib-blocker")) return "mathlib-blocked";
  if (tags.includes("audit:false-statement")) return "false";
  if (tags.includes("architectural-blocker")) return "architectural";
  if (tags.includes("circular")) return "circular";
  return null;
}

/**
 * Extract known dead-end strategies from attempt history.
 * A dead end is a strategy that has failed 2+ times.
 */
function extractDeadEnds(attempts: AttemptRecord[]): string[] {
  const strategyCounts = new Map<string, number>();
  for (const a of attempts) {
    if (a.result === "fail") {
      const count = strategyCounts.get(a.strategy) || 0;
      strategyCounts.set(a.strategy, count + 1);
    }
  }
  const deadEnds: string[] = [];
  for (const [strategy, count] of strategyCounts) {
    if (count >= 2) {
      deadEnds.push(strategy);
    }
  }
  return deadEnds;
}

/**
 * Fetch and assemble a complete SorryDossier for a given sorry name.
 */
export async function handleSorryDossier(
  sorryName: string,
  axumUrl: string,
): Promise<SorryDossier> {
  // Fetch sorry-db data from Axum
  const dataResp = await fetch(`${axumUrl}/api/data`);
  if (!dataResp.ok) {
    throw new Error(`Failed to fetch data from Axum: ${dataResp.status} ${dataResp.statusText}`);
  }
  const data = (await dataResp.json()) as {
    sorry_db?: { sorrys: SorryEntry[] };
    contagion_db?: { chains: ContagionChain[] };
  };

  // Find the sorry entry
  const sorryEntry = data.sorry_db?.sorrys?.find(
    (s: SorryEntry) => s.name === sorryName,
  );
  if (!sorryEntry) {
    throw new Error(`Sorry not found: ${sorryName}`);
  }

  // Find contagion data if available
  const contagionEntry = data.contagion_db?.chains?.find(
    (c: ContagionChain) => c.name === sorryName,
  );

  // Assemble the dossier
  const dossier: SorryDossier = {
    name: sorryEntry.name,
    file: sorryEntry.file,
    line: sorryEntry.line,
    kind: sorryEntry.kind,
    status: sorryEntry.status,
    difficulty: sorryEntry.difficulty,
    blocker_classification: deriveBlockerClassification(sorryEntry.tags || []),
    description: sorryEntry.description,
    strategy: sorryEntry.strategy,
    sorry_count: sorryEntry.sorry_count,
    estimated_lines: String(sorryEntry.estimated_lines),
    blocked_by: sorryEntry.blocked_by || [],
    blocks: sorryEntry.blocks || [],
    contagion_severity: contagionEntry?.severity || null,
    downstream_poisoned: contagionEntry?.downstream_poisoned || 0,
    attempt_history: (sorryEntry.attempt_history || []).map((a) => ({
      session: a.session,
      strategy: a.strategy,
      result: a.result,
      reason: a.reason,
    })),
    known_dead_ends: extractDeadEnds(sorryEntry.attempt_history || []),
    tags: sorryEntry.tags || [],
  };

  return dossier;
}
