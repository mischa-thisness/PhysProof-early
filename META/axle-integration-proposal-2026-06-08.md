# AXLE → PhysProof: Full-Integration Proposal

**Date:** 2026-06-08 · **Branch:** `s614-emission-feed-overhaul` (HEAD ≈ s643)
**Status:** Proposal. Nothing here is executed. Every command/branch/request is a recommendation.
**Supersedes:** `~/.claude/plans/make-session-rosy-hamster.md` (the s614 plan) — this re-grounds every
claim against the **live docs + repo as of 2026-06-08** and answers the five questions directly.

> **Verification pass.** An 8-agent workflow re-fetched the live AXLE docs (incl. a live
> `GET /v1/environments`) and re-read the six PhysProof integration files. **Every s614 baseline
> claim held**; the only deltas are additive (see §1). One web-sourced scare — an "AXLE→AXRE,
> migrating Lean→Rocq" rumor — was **debunked**: it appears nowhere in the official changelog,
> and v1.3.0 (2026-06-03) is still shipping Lean features. Treat it as satire, not roadmap.

---

## 0. The one-paragraph answer

Wire AXLE in as a **second, advisory oracle and a refactoring/atomization assistant — never as a
gate.** The local `lake build` + `assert_no_sorry`/`assert_pure_kernel` + `axiom-audit.sh` stays
**the** authoritative verifier, because three independent facts forbid AXLE being authoritative: its
newest stock toolchain is **lean-4.29.0** (we're on **v4.30.0-rc1** + our own library + a path-dep
`quantumInfo`), its `okay` "trusts the environment" and is not a kernel axiom-audit, and its
`verify_proof` rejects *all* sorry while we deliberately keep 5 permanent ones. Within that
boundary AXLE is high-value: `disprove` pre-flights statements (attacks our documented #1 time-sink,
the 12% false/circular-statement rate), `sorry2lemma` atomizes stuck blockers into checkable leaves,
and `extract_decls` gives a per-declaration audit graph. All three dashboard surfaces (live feed,
journals, node inspection) can show AXLE provenance with **zero worker/client code change** by riding
existing schemas. Run a repo-wide `extract_decls` **audit** (read-only, safe); gate any
`normalize`/`merge`/`repair_proofs` **refactor** behind a git **worktree** + local re-verify (those
tools guarantee only "it compiles," and can silently drop source). The real unlock for the *real*
library is a **custom hosted environment** baked from our repo (the `pnt-4.26.0` precedent) — start
that request now; it's off the critical path of code we control.

---

## 1. Verified API facts (live, 2026-06-08)

| Area | Fact | Source |
|---|---|---|
| Base / auth | `https://axle.axiommath.ai`; tools `POST /api/v1/<tool>`; envs `GET /v1/environments`; header `Authorization: Bearer $AXLE_API_KEY`; free key at `/app/console` | quickstart/, configuration/ |
| **Stock environments** | **9**, all Mathlib-only (`imports:"import Mathlib"`, `repo_url/revision/subdir = null`): `lean-4.29.0` … `lean-4.21.0`. **Newest = 4.29.0. No 4.30.0, no rc, no nightly.** | live `GET /v1/environments` |
| **Custom env** | Baked from git via `repo_url` + `revision` (commit) + `subdir` (+ `lean_toolchain`, `imports`, `description`). Precedent: **`pnt-4.26.0`** (Tao PNT project). Requested via Google Form `forms.gle/CdLKu45tEsRXtFQ29` (docs show a **form**, not an email path). | configuration/, troubleshooting/ |
| Tool count | **15**. `extract_theorems` is **DEPRECATED → use `extract_decls`**. | tools/ index, changelog v1.2.1 |
| `verify_proof` | Rejects **all** `sorry` by default. `permitted_sorries` (list[str]) allowlists names; **glob patterns supported** (v1.1.1). Now permits `partial def`/`opaque` (v1.3.0). `okay` = "matches statement, no disallowed sorry." **Trust caveat: "trusts the Lean environment … a creative adversary can exploit via metaprogramming"** → NOT a substitute for `#print axioms`. | tools/verify_proof/ |
| `disprove` | Plausible + `terminal_tactics` (default `['grind']`), `theorems_only` default true. **Non-empty `disproved_theorems` ⇒ statement is FALSE + counterexample.** Empty ⇒ **inconclusive** (never "proven true"). | tools/disprove/ |
| `sorry2lemma` | Lifts in-file `sorry`/error-goals into standalone top-level lemmas; `merge_duplicates` (v1.3.0); returns `lemma_names`. Parses regardless of environment. | tools/sorry2lemma/ |
| `extract_decls` | Per-decl: `kind`, **`type_hash`** (int, alpha-invariant), **`is_sorry`**, `proof_length`, `tactic_counts`, six dependency lists (`local/external` × type/value/syntactic), `signature`, `line_pos`. Use `declaration_messages` (not deprecated `theorem_messages`). | tools/extract_decls/ |
| Write-tools | `repair_proofs`/`normalize`/`merge`/`simplify_theorems`/`rename`/`theorem2*`/`have2sorry`: **`okay` (where present) = compiles only, NO semantic/round-trip guarantee.** `normalize` can strip globals like `+`; `merge` can drop side-effecting commands; **Lean's parser silently discards source it can't parse**. | each tools/ page |
| Limits | per-call `timeout_seconds` default **120 s**, server cap **900 s** (15 min); concurrency **20 keyed / 10 anon**; `"all executors failed after N attempts"` = **OOM** → split inputs. **No documented pricing; no documented weekly window** (the s614 "weekly window" is unverified — drop it). | configuration/, troubleshooting/ |
| **Self-host** | **Not possible.** `AxiomMath/axiom-lean-engine` is **client-only** (MIT): client + CLI, no server/Lean-runner/Dockerfile. Engine is closed + cloud-only. | GitHub README, installation/ |
| Access layers | **MCP** `uvx --from axiom-axle-mcp axle-mcp-server` (or hosted connector `https://mcp.axiommath.ai/mcp`); **CLI** `axle`; **SDK** `axiom-axle` (`from axle import AxleClient`, async-only, py≥3.11, httpx-class dep). | quickstart/, python-api/, PyPI |
| Vendor health | $200M Series A; AXLE public since 2026-03; **v1.3.0 (2026-06-03) actively adding Lean features**. The "Lean→Rocq/AXRE" claim is **satire, not in the changelog**. | web, changelog/ |

**New since the s614 baseline (all additive, none contradict it):** `permitted_sorries` now globs;
`verify_proof` accepts `partial def`/`opaque`; hosted MCP endpoint + standalone `axle-mcp-server`
repo; `disprove` is `terminal_tactics`-driven (default `grind`), "partially Plausible"; executor
provenance fields `_executor_commit_sha`/`_executor_artifact_sha256` on every response (pin these if
an AXLE verdict is ever cited in `.audit-db`); `extract_decls` is live and replaces `extract_theorems`.

---

## 2. The invariant + the two tracks

**Invariant — local stays the gate.** Authoritative = `bash scripts/lake-build.sh` +
`AssertPureKernel.lean` (`assert_pure_kernel`/`assert_no_sorry`, the `elab` runs `Lean.collectAxioms`
in-kernel at build time, `AssertPureKernel.lean:45-53`) + `scripts/axiom-audit.sh` + `envcheck.sh`.
"Maximally robust" = AXLE is **additive and fail-soft**, never a single point of failure. Three
grounded reasons it can never be the gate:

1. **Latency × flock.** AXLE caps at 900 s/call; `lake-build.sh:51-61` holds an exclusive `flock`
   with a 600 s wait budget. A synchronous AXLE call *inside* the build wrapper would serialize every
   concurrent agent build behind it. → AXLE runs **beside** the build, never inside it.
2. **Environment-mismatch authority.** Stock is 4.29.0/Mathlib-only; we're 4.30.0-rc1 + own lib +
   path-dep `quantumInfo`. AXLE cannot run `collectAxioms`/`assert_pure_kernel` on the real toolchain,
   so its `okay` is not authoritative for the real build.
3. **Honesty discipline.** We keep 5 permanent-by-design sorrys; `verify_proof` rejects all sorry by
   default. A gate would either fail on honest gaps or force weakening the allowlist — both violate
   Core Principle 5.

**Track A (the unlock — needs Axiom).** A custom hosted `physproof-4.30` env baked from our repo, so
`check`/`verify_proof`/`extract_decls`/`disprove` run on **real** PhysProof declarations at the
matching toolchain — a genuine independent second oracle. Prereqs: (a) a **publicly cloneable
repo_url** (sourcehut mirror or a public GitHub mirror); (b) **`quantumInfo` made git-resolvable** —
today it's `path = "../Lean-QuantumInfo"` in `lakefile.toml:20-21`, which a cloud build can't see, so
publish it as a git rev or vendor it; (c) Axiom building a **`v4.30.0-rc1` base** (rc-toolchain
acceptance is the single biggest unknown — ask first). Off the critical path; start the request now.

**Track B (immediate — no Axiom dep).** `sorry2lemma`/`extract_decls` atomize a stuck blocker into
**Mathlib-only leaf lemmas**, which the **stock** 4.29 env can `check`/`verify_proof`/`disprove`
today. Delivers value with zero Axiom dependency while Track A is pending.

---

## 3. Q2 — Showing "we use Axiom Math" on the three surfaces

All three have a **zero-code-change** path because each surface stores its payload opaquely and
renders by existing schema. (File:line refs are current working-tree.)

### 3a. Live Activity feed (`/live`)
`emit.sh` accepts **any** event type — unknown types fall through to `CHANNEL="activity"`
(`emit.sh:366-372`) and render with a dot icon + raw label. **Reuse existing cognitive types** so
AXLE runs appear in the default **Cognition** lens with **no client edit**:

| AXLE outcome | Emit as | Why |
|---|---|---|
| `disprove` found a counterexample | `counterexample` | already cognitive (icon ⊘); feeds the statement-bug story |
| AXLE closed/atomized a lemma | `proved` | auto-enriches from `.sorry-db` (difficulty + attempt chips, `ppProvedMeta`) + celebration SVG |
| AXLE vs local disagree | `calibration` | the cross-oracle signal |
| AXLE result ≠ predicted | `surprise` / `deadend` | the s614 cognition types |
| AXLE verify failed | `stuck` (cognition) or `error` (build lens) | |
| AXLE CI/verify scaffolding | `pipeline_step` / `build` | correctly lands in the **Build** lens, out of cognition |

**Provenance without a new type:** namespace the `target` as **`axle:<verb>/<decl>`** (the
`subagent:<role>/<target>` convention at `emit.sh:342-347` is the precedent). Two cautions:
the server dedups on `type|target|message` vs the last 500 events (`routes.js:250-252`) — give repeat
verifies a distinguishing token; and high-volume AXLE auto-emits would inflate the volume term in
`emission-compliance.py` — prefix the `target` with `retro:` (the existing watchdog-exempt convention)
so they count for the feed but not for manual-compliance scoring.

*If you want a literally-labelled `axle` type* (own icon/color, "AXLE" label): additive edits in **5
places** — `emission-schema.py` `EVENT_SCHEMAS`, `emit.sh:366-372`, `routes.js:37-42`
(`COGNITIVE_API_TYPES`), `shell.js:12343-12348` (`FEED_COGNITIVE_TYPES`), `shell.js:12285-12336`
(ICONS/LABELS/COLORS). *An `axle_verify` realtime gauge* (a live status widget like
context/limits/sysmetrics) is heavier (gauge-intercept branch + KV key + `/api/state` + a render
widget) and is **not** warranted for discrete tool-runs — only if AXLE ever emits continuous telemetry.

> **Deploy reality check:** the s614 emission overhaul is committed in-tree but its live-worker
> deployment is uncertain. Probe `GET https://physproof.thisness.us/api/events?channel=cognition&limit=5`
> before relying on the type-based lens behaving identically in production.

### 3b. Journals
**Option A (recommended — zero schema/worker change).** Add a `## AXLE this session` subsection to
`JOURNAL/session-NNN.md`. `push-dashboard.sh:996` ships the **entire file** as `markdown`; the worker
stores it opaquely (`routes.js:476`); `shell.js:2100` renders it via `renderMd()`, which handles any
heading + markdown tables. **Lint-safe:** it's not a `REQUIRED_SLOT` (`journal-quality.py:66-78`), so
coverage is unaffected, and a concrete table (backticked decl names, real counts) *earns* density +
specificity points. One rule: **keep the heading distinct** from `## Sorry status changes` / `## What
I proved` so the proved-counter regex (`push-dashboard.sh:943-960`) doesn't miscount it.

Suggested block:
```markdown
## AXLE this session
| AXLE call | target | verdict |
|---|---|---|
| `disprove` | `foo_bound` | inconclusive (negation not found) |
| `sorry2lemma` | `bar_lemma` | atomized → 3 Mathlib-only leaves |
| `verify_proof` | `baz_unconditional` | `okay=true` — agrees with local build |
- Calls: 7 · disproved: 0 · atomized: 3 · agree/disagree vs local: 4 / 0
```
**Option B (additive `axle_stats` field)** is justified only for cross-session machine aggregation
(a header pill/trend). It is **not** zero-cost: the worker reconstructs the session entry field-by-field
(`routes.js:471-486`), so an unknown top-level key is **silently dropped** — needs edits in
`push-dashboard.sh` + `routes.js` (+ optional `shell.js`/`compose-briefing.py`). Defer unless you want
the trend.

### 3c. Node Inspection frame (richest fit)
The `/api/sync` → KV `current-state` → `/api/state` round-trip has **no field-level whitelist** —
any new field on a sorry record, finding, or intelligence map survives end-to-end. Mappings, best
first:

1. **`axle-verify` finding → `.audit-db.findings[]`.** Emit `{file, severity, type:'axle-verify',
   reason, line}`. **`severity` is the render gate** (`shell.js:9639`) — map verdict → severity
   (`sorry_present`/`error` → `high`; `axiom_introduced`/`disproved` → `critical`; a clean pass is
   "good news" and belongs in #2, not here). Renders verbatim in the node drawer's "Audit findings"
   section with **zero client change**; fold per-node counts via the `file_to_node_id` path
   (`push-dashboard.sh:184-212`). **Bonus:** the 14 existing `axiom-trace` findings currently *don't*
   render because they lack `severity` — the AXLE injector can backfill it in passing.
2. **Per-decl verdict → `intelligence['axle'] = {decl_name: {verdict, type_hash, axioms, …}}`.** Rides
   the exact lane as `triage`/`sketch` badges; round-trips through `/api/sync` → KV `intelligence` →
   `intelData.axle` with zero worker change; a one-line `_intelAxle(name)` helper (mirroring
   `_intelTriage`, `shell.js:8957`) surfaces it in the per-sorry slot. **Richest** mapping. (Mind
   `name` vs `decl_name` — normalize to the clean Lean name the intelligence maps key on.)
3. **`extract_decls` dependency edges → union into `intelData.module_graph.edges`** (the "Lean imports
   (real)" renderer, `shell.js:9688-9723`). Decl-level edges are finer than module edges; map decl→module
   to reuse the renderer, or add a new section for true decl-level edges (net-new client work).
4. **`verify_proof` failure detail → append `attempt_history` entry** `{session, strategy:'axle-verify',
   result, reason}` — renders as a ✓/✗ chip on the per-sorry attempt timeline (`shell.js:9783-9797`),
   zero change. Extracted tactics map onto `proof_trace.proof_tactics[]`.
5. **`type_hash` dedup** — no native slot; ride it inside #2; a visible "dedup group" badge is net-new.

---

## 4. Q3 — Tool → use-case map (which features, where)

"MO" = needs Mathlib-only content under the **stock** env (Track B); a custom env (Track A) lifts the
restriction to any real decl.

| Tool | Best PhysProof use | Surface it feeds | MO under stock? |
|---|---|---|---|
| **`disprove`** ★ | **Statement pre-flight** — Stage-0/Step-3 counterexample gate; attacks the 12% false/circular rate | `counterexample` event; `.statement-validation.json` `LIKELY_BUG` | yes |
| **`sorry2lemma`** ★ | **Atomize a stuck blocker** into named leaf lemmas (Track B core) | new `.sorry-db` entries w/ `blocks`/`blockedBy` | parses regardless |
| **`extract_decls`** ★ | **Repo audit + node edges + build queue** (`type_hash` dedup, `is_sorry` cross-check, dep graph, `tactic_counts`) | `.audit-db` findings, `intelligence.axle`, node edges | best on Track A; partial now |
| `check` | Fast elaboration / `#check` on leaves (B) or real decls (A) | `error`/`build` events | yes |
| `verify_proof` | **Advisory second oracle** with `permitted_sorries` from `_sorry_classify` | `axle-verify` finding; `calibration` on mismatch | yes |
| `merge` | Consolidate parallel-agent worktree outputs (dedups, prefers sorry-free) | proof-builder workflow | yes |
| `theorem2sorry`/`have2sorry` | Author `_unconditional` companions / problem templates | sorry-discipline workflow | partial |
| `normalize`/`simplify_theorems`/`repair_proofs` | **Advisory** hygiene / post-`lake update` fixups — re-verify locally | refactor spike only | yes |
| `have2lemma` | Inline-`have` atomization — `include_have_body` "NOT robust", re-verify | decomposition | partial |
| `rename`/`theorem2lemma` | Low-priority hygiene; repo has conventions | — | n/a |

**Highest-leverage trio: `disprove` + `sorry2lemma` + `extract_decls`.**

---

## 5. Q4 — "Use these tools every time we attack/build a proof?"

**Partly — gated, async, advisory.** `disprove` pre-flight and `extract_decls` inventory are ~universal;
`check`/`verify_proof` are meaningful only on **env-elaborable** content (a Mathlib-only leaf now, any
decl after Track A). The loop must gate AXLE calls on an elaborability test. The seams already exist:

- **Autonomous loop** (`session-loop.sh:241-378`) Step 3 already has a statement-sanity step
  (`:299`) — the seam for `disprove` pre-flight.
- **Parallel ladder** (`meta-orchestrator.py:594-646`): **Stage 0** reads `.statement-validation.json`
  and skips `LIKELY_BUG` (`:596-602`, `filter_targetable:307-308`) — `disprove` is a strictly stronger
  *semantic* producer behind the *static* `validate-statements.py` (`:12`, regex-only). **Stage 3**
  ("break into sub-lemmas via `have`") is the `sorry2lemma` seam. **Stage 5** ("prove the negation") is
  the `disprove` seam.

**The concrete loop with AXLE inserted:**
1. **Select target** — unchanged.
2. **Pre-flight `disprove`** *(NEW, if env-elaborable)* — counterexample ⇒ write `LIKELY_BUG` to
   `.statement-validation.json`, emit `counterexample`; the existing skip machinery does the rest.
   *Highest-value insertion.*
3. **Attempt** ladder Stages 1–4 — unchanged.
4. **On stuck → `sorry2lemma`** *(NEW, Stage 3)* — atomize into Mathlib-only leaves; register each as
   a `.sorry-db` entry; each leaf is `check`/`disprove`-able under the stock env today.
5. **Verify — local is the gate.** Authoritative: `lake build` + `assert_no_sorry`/`assert_pure_kernel`.
   **In parallel (NOT inside `lake-build.sh`):** `check`/`verify_proof` with `permitted_sorries`. **AXLE
   vs local disagreement ⇒ emit `calibration`.**
6. **Record** — every AXLE action logs `attempt-log.py <name> --session N --strategy "axle:<verb>:…"
   --result <fail|partial|success>`, which satisfies the ≥3 effort gate (`effort-session-audit.py:140-153`
   counts any `attempt_history` entry with the matching session). On success: `update-sorry.py --status
   done` + `emit.sh proved`.

**`permitted_sorries` wiring (exact, honesty-critical):** `from _sorry_classify import is_permanent,
PERMANENT_TAGS`. The live `PERMANENT_TAGS = {permanent-by-design, honest-open-gap, paper-admission,
in-verse-elephant-§8}` match **5** sorrys today: `first_person_voice_tension`,
`structural_weightiness_gap`, `is_implies_ought_gap`, `predicate_extension_gap`,
`vagueness_ontological_gap`. **Do NOT** whitelist the 6 `honest-unconditional` `_unconditional`
companions — they're status `open` (real TODOs), so AXLE *should* flag their sorry. (Open probe: whether
`permitted_sorries` keys by in-statement placeholder or by decl-name determines whether the Chiang/§8
modules can be `verify_proof`'d at all.)

It does **not** go inside `scripts/lake-build.sh`. AXLE lives in a new `scripts/axle.py` (stdlib
`urllib`, fail-soft, bounded backoff, on-disk result cache) callable from the orchestrator/loop/Make,
plus MCP for interactive use.

---

## 6. Q5 — Audit & refactor the whole codebase? (and: branch?)

**Audit: YES (low risk). Refactor: YES but human-in-loop. Branch: YES — an isolated worktree.**

- **Audit (read-only, safe).** Repo-wide `extract_decls` → `.axle-audit.json`: declaration inventory,
  `type_hash` duplicate detection, `is_sorry` cross-check vs `.sorry-db`/`.kernel-sorry-db`, dependency
  edges (cross-check the 454-edge import DAG, `make graph-audit`), `tactic_counts`/`proof_length`
  distribution. Mirrors the existing detector-report pattern; feeds node edges + the build queue
  (`mathlib-gaps.py`). Operate **per-module** (a whole-repo single request will OOM →
  `"all executors failed"`). Best after Track A (real toolchain); partial value now on Mathlib-only files.
- **Refactor (gated).** `normalize`/`simplify_theorems`/`merge`/`repair_proofs` are **best-effort,
  compile-only** — `okay` never means "semantically equivalent," `normalize` can strip global notation
  like `+`, `merge` can drop side-effecting commands, and **Lean's parser silently discards source it
  can't parse**. **Never autonomous over `main`.**
- **Branch = isolated `axle-audit` git worktree.** Required because of two repo hazards in memory: the
  **shared git index** (a concurrent loop can sweep staged work into a commit —
  `project_concurrent_committer_main`) and **worktree-merge code loss**
  (`feedback_worktree_merge_code_loss`). So: branch from `main`; the audit is read-only (safe to feed
  `main` immediately — it's data, not code); refactor experiments are verified by local `lake build` +
  `make integrity`, and only **locally-verified** diffs come back via **diff-and-cp**
  (`feedback_worktree_apply_via_diff`), **never `git merge`**. Discard if net-negative.

---

## 7. Access layers (per consumer)

| Consumer | Layer | Why |
|---|---|---|
| Interactive Claude Code (this session) | **MCP** `claude mcp add axle -e AXLE_API_KEY=… -- uvx --from axiom-axle-mcp axle-mcp-server` (or hosted `https://mcp.axiommath.ai/mcp`) | native tool surface, no venv friction |
| Scripts / dashboard / CI | **Raw HTTP via stdlib `urllib`** → `POST /api/v1/<tool>`, `Authorization: Bearer` | matches the repo's bare-`python3` egress convention (`sync-annotations.py`); keeps Makefile/hooks working |
| Ad-hoc | **CLI** `axle … --environment …` | optional; needs the pip package on PATH |
| `axiom-axle` SDK (`AxleClient`) | **Avoid in repo scripts** | async-only, py≥3.11, httpx-class dep — first hard third-party runtime dep on bare-`python3` scripts |

Provision `AXLE_API_KEY` from env / 1Password (`op`), **never inline**; add `AXLE_API_KEY`/`AXLE_API_URL`
to `.env.example`. Commit `.mcp.json` and enable via `enabledMcpjsonServers`.

---

## 8. Phased rollout

**Phase 0 — Spike branch + smoke test on a REAL target + kick off Track A.**
Worktree `axle-audit`. Wire MCP locally. Pick a real open target (e.g.
`haagKastler_is_lcqft_on_minkowski_unconditional`, `LCQFT.lean:393`; **check
`attempt-log.py … --show` first** — `horizontalLift_exists_unconditional` is FATIGUED, see
`project_briefing_fatigued_as_attackable`). Smoke steps designed to **measure**, not assume:
(A) `extract_decls`+`sorry2lemma` on the target file → which leaves are Mathlib-only → `check`/
`disprove` those under stock 4.29; (B) control: `check` a trivial `import Mathlib` theorem ⇒ `okay`;
(C) `disprove` a known-false stmt ⇒ counterexample, a true one ⇒ inconclusive; (D) `GET
/v1/environments` ⇒ confirm 4.30 absent; (E) **submit the custom-env request** (repo_url, toolchain
`v4.30.0-rc1`, quantumInfo plan, capacity). **Exit:** a one-pager of what works on which content class
today + the Track-A request status.

**Phase 1 — Interactive + advisory verify + real CI gate.** Land `.mcp.json`; add `scripts/axle.py`
(fail-soft urllib + cache: `disprove`, `check`, `verify_proof`, `extract_decls`); wire `disprove`
pre-flight into `validate-statements.py` / loop step-2. **Build the first real CI** (none exists):
`.github/workflows` (+ sr.ht `.build.yml`) running `lake exe cache get` + full `lake build` + `make
integrity` + `assert_no_sorry`/`envcheck` as the **authoritative** gate, with an **AXLE advisory job**
that cross-checks changed decls and annotates — never blocks on AXLE alone.

**Phase 2 — Dashboard wiring.** Merge AXLE verdicts/deps/provenance into `.audit-db`/`.sorry-db`/
`intelligence` (§3c); add the `## AXLE this session` journal block (§3b); emit AXLE events on the live
feed (§3a). All zero-worker-change by design; smoke-test + `make deploy` under the standing
auto-deploy-on-smoke directive.

**Phase 3 — Audit + (gated) refactor.** Repo-wide `extract_decls` → `.axle-audit.json` (§6); a
`make axle-audit` target; refactor experiments only in the worktree, local-re-verified, diff-and-cp back.

---

## 9. Risks & open questions (resolve with Axiom via the form)

- **rc-toolchain acceptance** — does the bake pipeline accept `v4.30.0-rc1` (vs released tags)? *The
  single most important unknown for the unlock.*
- **Custom-env provisioning path** — does the capacity form provision custom envs, or is direct contact
  needed? Private-repo support? SLA / revision-refresh cadence?
- **Pricing / quotas** — undocumented beyond concurrency (20/10). No per-call cost published.
- **`permitted_sorries` granularity** — in-statement placeholder vs decl-name allowlist (gates whether
  Chiang/§8 modules are `verify_proof`-able).
- **`type_hash` cross-version stability** — does the alpha-invariant hash change across toolchains?
  (matters for dedup across env upgrades).
- **Vendor lock** — closed cloud engine, no self-host, no pricing. Mitigated structurally: local gate
  is authoritative, AXLE fail-soft + cached + pinned (`_executor_*` provenance). The "Lean→Rocq"
  rumor is **debunked** (not in changelog; v1.3.0 still ships Lean).
- **OOM** — whole-repo requests fail; operate per-module/per-decl.

---

## 10. Recommendation

**Go, in this order, with the local gate inviolate:**
1. **Now (no Axiom dep):** Phase 0 spike + the Track-A custom-env request. The spike *measures* Track-B
   reach; the request starts the long-lead unlock.
2. **High day-one value:** MCP for interactive proving — `disprove` pre-flight + `sorry2lemma`
   atomization on the next real blocker.
3. **Then:** `scripts/axle.py` + dashboard wiring (all zero-worker-change) + real CI.
4. **Audit yes, refactor in a worktree only.**

AXLE earns its place as a **second oracle and an atomizer**, not a verifier. That is exactly the shape
the project's honesty discipline requires.
