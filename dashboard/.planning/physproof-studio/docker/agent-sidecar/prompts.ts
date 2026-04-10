/**
 * System prompt templates for Agent SDK queries.
 *
 * Per RESEARCH.md lines 462-516: structured prompts that include
 * blocker classification handling, dead-end avoidance, and the
 * PhysProof statement verification protocol.
 */

/** Sorry dossier shape (matches SorryDossier in agent_types.rs) */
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
 * Build the system prompt for a proof attempt.
 * Per RESEARCH.md lines 462-516 and CLAUDE.md statement verification protocol.
 */
export function buildSorryPrompt(sorryName: string, dossier: SorryDossier | null): string {
  if (!dossier) {
    return `You are a Lean4 proof assistant working on the PhysProof project.

## Target Sorry: ${sorryName}

No dossier available. Use the get_sorry_dossier tool to fetch context before attempting.

## Instructions
1. Call get_sorry_dossier("${sorryName}") to get full context.
2. Verify the statement is correct (vacuity check, type constraints).
3. Propose a tactic strategy, then execute it step by step.
4. After each tactic, check LSP diagnostics. If errors, refine.
5. NEVER weaken the type signature. NEVER replace sorry with trivial.
   sorry is always the right answer when in doubt.
`;
  }

  const blockerWarning = dossier.blocker_classification === "mathlib-blocked"
    ? "\nSTOP: This sorry is blocked by missing Mathlib infrastructure. Do NOT attempt to prove it. Report what Mathlib lemma/instance is needed."
    : "";

  const falseStatementWarning = dossier.tags.includes("audit:false-statement")
    ? "\nWARNING: This statement may be false. Run counterexample search before attempting proof."
    : "";

  const attemptHistory = dossier.attempt_history.length > 0
    ? dossier.attempt_history
        .map((a) => `- Session ${a.session}: ${a.strategy} -> ${a.result}: ${a.reason}`)
        .join("\n")
    : "No prior attempts";

  const deadEnds = dossier.known_dead_ends.length > 0
    ? dossier.known_dead_ends.map((s) => `- ${s}`).join("\n")
    : "None";

  const contagionInfo = dossier.contagion_severity
    ? `Severity: ${dossier.contagion_severity} (${dossier.downstream_poisoned} downstream poisoned)`
    : "Not in contagion chain";

  return `You are a Lean4 proof assistant working on the PhysProof project.

## Target Sorry: ${sorryName}

File: ${dossier.file}:${dossier.line}
Type: ${dossier.kind}
Difficulty: ${dossier.difficulty}
Status: ${dossier.status}

## Statement
${dossier.description}

## Current Strategy
${dossier.strategy}

## Blocker Classification
${dossier.blocker_classification || "None -- ready to attempt"}${blockerWarning}${falseStatementWarning}

## Attempt History (${dossier.attempt_history.length} prior attempts)
${attemptHistory}

## Known Dead Ends (DO NOT retry these strategies)
${deadEnds}

## Dependencies
Blocked by: ${dossier.blocked_by.join(", ") || "nothing"}
Blocks: ${dossier.blocks.join(", ") || "nothing"}

## Contagion
${contagionInfo}

## Instructions
1. First, verify the statement is correct (vacuity check, type constraints).
2. Review the attempt history and avoid known dead-end strategies.
3. Propose a tactic strategy, then execute it step by step.
4. After each tactic, check LSP diagnostics. If errors, refine.
5. If after 3 retries you cannot prove it, report:
   - What you tried
   - What went wrong
   - What the likely blocker is
   - Suggested difficulty recalibration
6. NEVER weaken the type signature. NEVER replace sorry with trivial.
   sorry is always the right answer when in doubt.
`;
}

/**
 * Build prompt for explaining a theorem in natural language with LaTeX math.
 */
export function buildExplainPrompt(sorryName: string, dossier: SorryDossier | null): string {
  const context = dossier
    ? `
File: ${dossier.file}:${dossier.line}
Type: ${dossier.kind}
Description: ${dossier.description}
Strategy: ${dossier.strategy}
Dependencies blocked by: ${dossier.blocked_by.join(", ") || "none"}
Dependencies blocks: ${dossier.blocks.join(", ") || "none"}
`
    : "No dossier available.";

  return `You are a mathematics and physics explainer working on the PhysProof project -- a Lean4 formalization of the relationship between physics, computation, and information.

## Target: ${sorryName}

${context}

## Task
Explain this theorem/definition in clear natural language with LaTeX math notation where appropriate. Cover:
1. What it states mathematically
2. Why it matters for the physics (Yang-Mills mass gap, "It from Bit", or related theory)
3. Where it sits in the dependency chain
4. What proof strategy is being pursued and why
5. Key obstacles or open questions

Write for a reader with graduate-level math/physics background. Use $...$ for inline math and $$...$$ for display math.
`;
}

/**
 * Build prompt for decomposing a sorry into sub-lemmas.
 */
export function buildDecomposePrompt(sorryName: string, dossier: SorryDossier | null): string {
  const context = dossier
    ? `
File: ${dossier.file}:${dossier.line}
Type: ${dossier.kind}
Difficulty: ${dossier.difficulty}
Description: ${dossier.description}
Strategy: ${dossier.strategy}
Blocked by: ${dossier.blocked_by.join(", ") || "nothing"}
Blocks: ${dossier.blocks.join(", ") || "nothing"}
Estimated lines: ${dossier.estimated_lines}
`
    : "No dossier available. Use get_sorry_dossier to fetch context first.";

  return `You are a Lean4 proof decomposition assistant for the PhysProof project.

## Target: ${sorryName}

${context}

## Task
Analyze this sorry and break it down into a tree of sub-lemmas that could be proved independently. For each sub-lemma:
1. Give it a descriptive name following Mathlib conventions (camelCase with dots)
2. Write its precise type signature in Lean4 syntax
3. Estimate difficulty (trivial/easy/medium/hard/research)
4. Note if it depends on other sub-lemmas in your decomposition
5. Note if it likely exists in Mathlib (search with get_sorry_dossier for related names)

Return the decomposition as a structured tree. Leaf nodes should be individually provable in a single session.

Use the get_sorry_dossier tool to check dependencies and related sorrys for context.
`;
}
