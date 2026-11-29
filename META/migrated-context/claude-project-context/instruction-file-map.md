<!-- Converted from 'PhysProof — Instruction-File Map.docx' (2026-09-19) on F:\PhysProof — Claude Project Context -->

# Instruction-file map — what governs what

PhysProof's rules live in the repo, not in this project's knowledge. This page says which file governs which question so a chat can go read the right one. All paths are relative to the connected folder PhysProof-alpha.

Precedence when two files conflict: DIRECTIVES.md > CLAUDE.md defaults. AUTONOMY.md is level-3 gated and governs what may be done at all.

## The session contract — the always-load set

CLAUDE.md calls these mandatory at session start, "part of the session contract, not on demand." The briefing composer injects a hard "read all docs/*.md" directive into every briefing, and meta-orchestrator.py injects the same into every generated proof-agent prompt. Summaries are explicitly not a substitute for the real files.

| File | Governs |
| --- | --- |
| CLAUDE.md | Project identity, the five Core Principles, statement-verification protocol, AWARENESS + In-Verse Elephant capstones, auto-generated current state |
| DIRECTIVES.md | Mischa's standing operational directives. Takes precedence over CLAUDE.md defaults. Format - [YYYY-MM-DD sNNN]; preserve-don't-delete — mark superseded |
| AUTONOMY.md | The collaboration contract: five-level initiative taxonomy + eleven invariants. Consult before any level-2 or level-3 action |
| PROTOCOLS.md | Honest-count framework, PLG discipline, blocker classification, effort protocol, contagion awareness, coding standards, parallel-session scaling, file-confidence rating, parallel-agent protocol |
| OPERATIONS.md | Session lifecycle and externalia: dashboard/JS/HTML editing, dashboard sync, SVG art, emission protocol, intelligence layer, session regimes, autonomous proof loop, innovation tooling, cross-surface linting, papers coverage audit, empirical grounding, lifecycle wiring, briefing audit |

PROTOCOLS.md and OPERATIONS.md were carved out of CLAUDE.md in session 498 (EW-13) to keep the top-level file readable. They are equally binding.

## docs/ — always-load

| File | Governs |
| --- | --- |
| docs/YANG-MILLS-CONSTRUCTION.md | The s397 charter: build all constructive 4-D QFT mathematics in-house. 15-layer stack, ~100k LOC, build-queue priority. Read before classifying any sorry as Mathlib-blocked |
| docs/AUTONOMOUS-GOVERNANCE.md | Proposal queue, temporal awareness, governance-state aggregator, meta-review loop, drift detection |
| docs/ARCHITECTURE.md | Directory tree, 3 layers + bootstrap, 8 parallel build tracks, phases 0–9. Consult before adding cross-module imports |
| docs/SESSION-PROTOCOL.md | Session lifecycle, close-out, journal requirements (3 acts + reference), workflow commands, hooks, autonomous loop |
| docs/BRIEFING-SYSTEM.md | Briefing composer v2, attention-economics ordering, section fingerprints, prev-briefing diff |
| docs/LAND-CRITERIA.md | The three session regimes (PROOF / HOUSEKEEPING / LAND) and the size-floor rule |
| docs/EFFORT-PROTOCOL.md | Per-target effort minimums, attempt ladder, vocabulary ban, post-mortem format |
| docs/PARALLEL-SESSIONS.md | Sub-agent template, journal format, post-parallel checklist, constraints |
| docs/AUDIT-PROTOCOL.md | The integrity system — 22 documented dimensions, make integrity check suite, build-gated linters, known findings |
| docs/DASHBOARD-GUIDE.md | Dashboard operations, smoke test, deploy pipeline, live-feed emit protocol |
| docs/GOTCHAS.md | Lean4/Mathlib pitfalls, PhysProof traps, physics-formalization gotchas |
| docs/STRATEGY.md | "The Living Proof" — 5-pillar attack strategy, ecosystem positioning, attack order |
| docs/AXIOM-DISCHARGE-PROTOCOL.md | How to retire axioms honestly vs. discharging against themselves |
| docs/WITNESS-DEPTH.md | The fifth honest-count dimension; the _unconditional companion convention |
| docs/VALIDATION-AS-PROOF.md | Why Validation/ benchmarks are theorems, not tests; the TestablePrediction scaffold |
| docs/PLAIN-LANGUAGE-PROTOCOL.md | The Plain-Language Gloss: every journal, heartbeat, emission and node-inspect detail carries an analogical explanation + self-rated confidence 0–100. Single source: scripts/plg_lib.py |
| docs/NEXT-LOOP-INSTRUCTIONS.md | Carry-forward mechanism for autonomous-loop iterations |

## docs/ — reference-only, load when topical

FRONTIER-RESEARCH.md, MATHLIB-BLOCKERS-REPORT.md (read now as the in-house build queue), QUICKSTART.md, PROOF-PATTERNS.md, TRIANGLE-PATTERN.md, COERCION-DISPLAY-PATTERNS.md, SVG-PROTOCOL.md, WORKFLOW-MAP.md, QUANTUM-GRAVITY-ROADMAP.md, RESEARCH-EXPERIMENTAL-BENCHMARKS.md, PILLAR-COMPLETION-CRITERIA.md, UPSTREAM-STRATEGY.md, PITCHES.md, POST-PUBLICATION-PLAN.md, DASHBOARD-GLOSSARY.md (non-authoritative companion to the live dashboard glossary), ARC-289-299-RETROSPECTIVE.md (historical, not maintained), plus docs/archive/.

## Repo-local skills

| Skill | When |
| --- | --- |
| .claude/skills/papers-index/SKILL.md | Before working on, citing, or revising anything under Papers/. Indexes all fourteen companion papers |
| .claude/skills/proof-session-end/SKILL.md | Session close-out |

## Other durable surfaces

- Claude.Nature.md — freely editable reflection layer; keeps a pointer to the heartbeats
- heartbeats.md — monotonically numbered, prepend new entries, past entries immutable
- JOURNAL/ — one file per session; never delete (Level 4, Mischa personally)
- META/ — retrospectives, roadmaps, meta-review output (META/review-YYYY-MM-DD.md)
- .proposals.json — the governance queue
- memory/ — Claude's private rationale notes, distinct from DIRECTIVES.md
## A caveat about this project's chats

A Cowork chat is not a make session. The .claude/ hooks — including enforce-briefing-ingestion.js, sorry-db-guard.sh and ensure-daemons.sh — do not fire here, and no briefing is composed. Nothing is auto-loaded. If a chat is doing repo work rather than answering a question, read the contract files explicitly first, and do not represent the chat as a numbered session.
