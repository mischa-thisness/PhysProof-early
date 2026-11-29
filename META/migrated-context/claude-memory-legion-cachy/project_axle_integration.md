---
name: project_axle_integration
description: "AXLE (Axiom Lean Engine) integration research + approved phased plan — what AXLE can/can't do for PhysProof and the two-track strategy"
metadata: 
  node_type: memory
  type: project
  originSessionId: ed5cf332-f193-4412-bfec-d6db56ce37a0
---

**s643 RE-VERIFY (2026-06-08, branch s614-emission-feed-overhaul)** — 8-agent workflow
re-grounded every s614 claim against LIVE docs (`GET /v1/environments`) + the 6 repo
integration files. **All s614 baseline claims HELD.** Full proposal:
`META/axle-integration-proposal-2026-06-08.md` (answers the 5 questions; supersedes the plan).
Additive deltas only: `permitted_sorries` now GLOBS (v1.1.1); `verify_proof` permits
`partial def`/`opaque` (v1.3.0); hosted MCP `https://mcp.axiommath.ai/mcp` + separate repo
`AxiomMath/axle-mcp-server`; `disprove` is `terminal_tactics`-driven (default `['grind']`),
"partially Plausible"; `extract_theorems` DEPRECATED→`extract_decls` (live, gives `type_hash`
alpha-invariant int + `is_sorry` + `tactic_counts` + 6 dep lists); `_executor_*` provenance
fields on every response. Stock still tops at **lean-4.29.0** (NO 4.30/rc) → custom env still
the only unlock. **"Weekly availability window" NOT in current docs — drop it** (real limits:
900s server cap, 20/10 concurrency, OOM="all executors failed"). **"AXLE→AXRE Lean→Rocq
migration" = SATIRE, DEBUNKED** (not in changelog; v1.3.0 still ships Lean; tell = "translated
via GPT-2"). Vendor healthy ($200M Series A). **3 zero-client-change dashboard mappings
confirmed by file:line:** live feed reuse `counterexample`/`proved`/`calibration` + `target=axle:<verb>/<decl>`;
journal `## AXLE this session` md subsection (ships verbatim, lint-safe, keep heading ≠ "Sorry
status changes"); node-inspect `axle-verify` finding in `.audit-db findings[]` (MUST set `severity`
— render gate `shell.js:9639`; bonus: backfills the 14 axiom-trace findings that currently don't
render) + `intelligence['axle']` per-decl map (+1-line `_intelAxle`). Live PERMANENT set is **5**
(was 3): the 3 §8 + 2 Chiang (`first_person_voice_tension`,`structural_weightiness_gap`); do NOT
whitelist the 6 `honest-unconditional` companions (real TODOs).

**s643 FOUNDATION BUILT (key-independent pieces, all fail-soft + verified):**
`scripts/axle.py` (stdlib-urllib client, on-disk `.axle-cache/`, `permitted_sorries_for()`
sources the 5 permanent sorrys from `_sorry_classify`; `selftest`/`environments` verified
LIVE no-key); `scripts/axle-smoke.sh` (Phase-0 harness); `scripts/axle-audit.py` (extract_decls
→ `.axle-audit.json` + `axle-sorry-mismatch`/`axle-dup-type` findings folded into `.audit-db`
w/ severity via `--apply` + `.axle-intel.json`); Makefile `axle`/`axle-env`/`axle-smoke`/
`axle-audit`; `.env.example` + `.gitignore` (.axle-cache/) updated; Track-A request doc
`META/axle-custom-env-request-2026-06-08.md`. **`.mcp.json` NOT created** — auto-mode classifier
blocks agent self-registering an MCP server; Mischa adds it (the `claude mcp add axle …` one-liner
is in the summary). REMAINING manual: (1) create free AXLE_API_KEY at /app/console → `.env`;
(2) add `.mcp.json` or `claude mcp add`; (3) submit Track-A form. Then `make axle-smoke TARGET=…`
runs the real measurement.

**s643 LIVE-VERIFIED (key provisioned, MCP `axle` ✓ Connected via `claude mcp add`):**
Phase-0 smoke PASSED end-to-end. control `check` okay=True; `disprove` flags a known-false
stmt (`disproved_theorems=['axle_smoke_false']`) + inconclusive on a true one (`[]`);
`extract_decls`+`sorry2lemma` work on a Mathlib-only file (3 docs w/ kind+is_sorry+type_hash;
lifted 2 sorries to `*.sorried`). `extract_decls` on a PhysProof module under stock 4.29 →
`ok=True, documents=0` (CONFIRMS Track-A custom env needed empirically). Two smoke-harness bugs
fixed: argparse common flags go AFTER the subcommand (`extract-decls FILE --json`; parent-on-both
resets a pre-subcommand `--json`); inline parser must be `python3 -c` (a `python3 - <<EOF` heredoc
hijacks stdin so the pipe never arrives). Key lives in `.env` (gitignored line 39).

**s644 LOOP + LIVE-FEED WIRING (committed 47be897f7 was foundation; this batch wires it IN):**
AXLE now participates in active sessions and shows on `/live`. `scripts/axle.py` gained
`axle_emit(verb,decl,etype,message)` + a `--emit` CLI flag — disprove→`counterexample`,
sorry2lemma→`strategy`, verify_proof→`calibration`, check-fail→`stuck`, all with
`target="axle:<verb>/<decl>"`. **`axle:` prefix = feed-visible but COMPLIANCE-NEUTRAL**:
added `AXLE_TARGET_PREFIX='axle:'` + `is_axle` exclusion to emission-compliance.py `is_manual()`,
and `'axle:'` to `_cognitive_silence.py WATCHDOG_PREFIXES` (so AXLE machine-activity doesn't
inflate Claude's manual-cognition score nor reset the nudge timer — mirrors `retro:`). Loop:
session-loop.sh emits an `axle:loop` readiness pulse + AXLE pre-flight bullet (Step 3) + atomize
bullet (Step 4) + `axle:` in the attempt-ladder vocab; meta-orchestrator.py Stage 0 (disprove
pre-flight) + Stage 3 (sorry2lemma) prompt bullets; start-session.sh emits `axle:session/N`
readiness pipeline_step when key present. `make axle-disprove FILE= [NAMES=]`. **Reuses existing
cognitive event types → NO dashboard deploy needed** (verified LIVE: a disprove --emit landed a
`counterexample` in the production cognition feed at /api/events?channel=cognition). All fail-soft
(PHYSPROOF_AXLE_EMIT=0 to silence). 7 files modified this batch — NOT yet committed.

**s614 (2026-06-08)** — Researched integrating **AXLE** (Axiom Lean Engine,
axle.axiommath.ai — hosted Lean4 proof-manipulation tools: verify_proof, check,
disprove, sorry2lemma, extract_decls, repair_proofs, merge, normalize, …) into
PhysProof. Approved plan: `~/.claude/plans/make-session-rosy-hamster.md`.

**Three decisive findings:**
1. **No self-host.** The MIT repo `AxiomMath/axiom-lean-engine` is CLIENT-ONLY
   (`axle/client.py` HTTP client + CLI wrappers; no server/Lean-runner/Dockerfile).
   The engine is closed + cloud-only. Cloning AXLE locally is not possible.
2. **Mismatch blocks naive use.** Every call needs an `environment` = a server-side
   Lean+Mathlib build; newest stock is **lean-4.29.0**. PhysProof is on
   **v4.30.0-rc1** + its own ~266-file library + a **local path-dep quantumInfo**
   (`../Lean-QuantumInfo` in `lakefile.toml`) — none in stock envs. So stock AXLE
   can only touch **Mathlib-only** content, on a **different toolchain** → its
   verdict is NOT authoritative for the real build.
3. **The unlock = custom environment.** AXLE's `pnt-4.26.0` env exposes
   `repo_url`/`revision`/`subdir` → AXLE bakes a custom git Lean library into an env.
   Requestable via forms.gle/CdLKu45tEsRXtFQ29 + axle@axiommath.ai. Path to a
   `physproof-4.30` env (needs: public cloneable repo_url; quantumInfo as a git dep
   not a path dep; Axiom building a 4.30.0-rc1 base).

**Strategy (approved):** local `lake build` + `assert_no_sorry`/`assert_pure_kernel`
+ `axiom-audit.sh`/`envcheck.sh` stays THE authoritative gate; AXLE is **additive +
fail-soft**, never the gate. **Track A** = pursue the custom hosted env (real-library
verification, an independent second oracle). **Track B (now)** = `sorry2lemma`/
`extract_decls` atomize blockers into Mathlib-only leaves AXLE can `check`/`disprove`
today. Access layers: **MCP** (`uvx --from axiom-axle-mcp axle-mcp-server`) for
interactive Claude Code; **raw HTTP via stdlib urllib** for scripts/CI (NOT the
SDK — `import axle` would break bare-`python3` Makefile/hook call-sites); CLI for
ad-hoc. Highest-value tools: `disprove` (statement pre-flight — attacks the #1
time-sink, the Statement-Verification Protocol), `sorry2lemma` (atomize), `extract_decls`
(audit + Node-Inspection edges + build queue). Dashboard: AXLE output maps onto
existing `.audit-db findings[]` / `.sorry-db nodes[].blocks` / `sorrys[]` schemas
with NO Worker change (see [[project_emission_feed_overhaul]] for the feed seams).

**Honesty hazard:** `verify_proof` rejects ALL sorry, but PhysProof keeps permanent
sorrys (paper-§8 admissions, `_unconditional` companions) — any gate must pass
`permitted_sorries` from `scripts/_sorry_classify.py` PERMANENT_TAGS.

**Stale-premise correction:** `gramSqrt_maps_to_domain` is **done/sorry-free since
s82** (guarded by `assert_no_sorry`), NOT an open blocker. Real open targets:
`haagKastler_is_lcqft_on_minkowski_unconditional` (LCQFT.lean:393),
`horizontalLift_exists_unconditional` (Connection.lean:1471, FATIGUED — see
[[project_briefing_fatigued_as_attackable]]).

## Former index line (preserved verbatim at the s646 trim)

- [project_axle_integration.md](project_axle_integration.md) — **s614** — AXLE (Axiom Lean Engine) integration plan: engine is client-only/NO self-host; stock envs are Mathlib-only @4.29 vs PhysProof's 4.30-rc1+own-lib+quantumInfo → custom-env (repo_url/revision/subdir, pnt-4.26 precedent) is the unlock; local lake build stays THE gate, AXLE additive/fail-soft; MCP interactive + stdlib-urllib scripts; disprove/sorry2lemma/extract_decls highest value. Plan: ~/.claude/plans/make-session-rosy-hamster.md
