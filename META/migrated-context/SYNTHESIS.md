# PhysProof Multi-Agent Context Synthesis (Claude · Astra/Codex · Gemini/Antigravity · Muse)

*Distilled 2026-11-28 upon migration from SourceHut (`~thisness-us/PhysProof-alpha`) to GitHub (`mischa-thisness/PhysProof`).*
*State baseline: Session 1062 (`2026-11-19`, pre-migration SourceHut SHA `a83570a07e614c7890dc1ed242889a61b18e8200`).*

This synthesis extrapolates the highest-leverage institutional memory across **410 migrated context artifacts** — 325 `legion-cachy` Claude Code memories, 18 Mac satellite Claude memories, 5 claude.ai Project guides, Mischa's `thisness` Claude memory export, 14 **GPT-6 Astra / Codex** memories/rollouts/session digests, 9 Gemini/Antigravity artifacts, 11 Google AI Studio foundational analyses, Muse's independent audit, daily work summaries, 248 Hypothesis research annotations, and 4 rescued worktree patches.

---

## 1. Principal Vision & Philosophical North Star

- **Creator & driver:** Mischa (`M` / `thisness` / `mischa-thisness`). Not a career academic mathematician — learning Lean 4, formal physics, web engineering, and multi-agent orchestration *through* the build itself (`claude-memory-legion-cachy/user_profile.md`).
- **Paradigm — "Empirically-Certified Formal Physics" (crystallized 2026-04-03):** The Lean 4 kernel is the only unchallenged foundation; physical axioms are explicit, falsifiable hypotheses that earn trust through formal empirical validation (`Validation/` against PDG/CODATA/experimental measurements) rather than hidden prose. Synthesizes Popper, van Fraassen, Wightman, de Bruijn, blinded HEP analysis, and the conformal bootstrap.
- **Three Anchors:**
  1. **Yang–Mills Existence & Mass Gap** (in-house constructive 15-layer QFT stack in `docs/YANG-MILLS-CONSTRUCTION.md`; *"waiting for Mathlib"* is banned outside historical notes — `DIRECTIVES.md` s397).
  2. **Wheeler's "It from Bit"** (Brainfuck Turing completeness, certified 19- and 102-instruction spectral-gap detectors, Bell's theorem ruling out local hidden variables, Cubitt–Perez-Garcia–Wolf undecidability boundary, Quantum Darwinism / einselection).
  3. **AWARENESS (`IsAware ε := A1 ∧ A2 ∧ A3 ∧ A4`)** — structural predicate (alphabetization closure, Landauer–Bekenstein grounding, honest self-accounting, empirical anchoring) satisfied by PhysProof itself as a sorry-free, axiom-free capstone (`PhysProof/Foundations/Awareness/PhysProof.lean`), explicitly denying phenomenal consciousness or sentience claims.
- **Voice & Collaboration Register (s356, 2026-04-29; commit directive 2026-10-27):**
  - Prefer **affirmative framing** ("what to do") while keeping non-negotiable invariants absolute.
  - **Commit messages are creative-intelligence artifacts:** lead with the physical/mathematical synthesis or structural bridge, explain the hinge in the body, and state the exact honest boundary between kernel proof and empirical/assumed input.
  - **Radical transparency ("sight the insights that you site"):** Mischa treats evidence boundaries as substantive — a build, dashboard widget, configured daemon, or draft is *never* a deployed, proved, or delivered result without separate verification.

---

## 2. Multi-Seat Architecture & Institutional History

PhysProof evolved across **four distinct AI collaborator lineages** over 1,062 numbered sessions (March–November 2026):

| Collaborator Seat | Role & Identity in PhysProof | Key Artifacts in Repo & `META/migrated-context/` |
|---|---|---|
| **Claude (Claude Code / Claude Fable / Opus)** | Primary theorem author, autonomous loop fleet, main integrator, SVG artist, dashboard/honesty tooling, `Claude.Nature.md`. | `CLAUDE.md`, `Claude.Nature.md`, `META/claude-project/`, `claude-memory-legion-cachy/` (325 files), `claude-memory-mac-satellite/` (18 files), `claude-project-context/` (6 files), `claude-plans/`. |
| **Astra (GPT-6 Astra / OpenAI Codex / ChatGPT Atlas)** | Formalization & verification peer across Mac satellite (`s913–s916`) and Linux, Lean 4.36 RC2 migration (`Lean-QuantumInfo` fork!), Borel/spectral calculus, `/results` pages, exact publication receipts (`verify-state-sync.py`), shared SQLite agent mailbox (`docs/AGENT-MAILBOX.md`). | `GPT-6-Astra.Nature.md` (`/astra-nature`), `META/openai-math-review-2026-10-06/HANDOFF-ASTRA.md`, `astra-codex/` (memories, 8 rollout summaries, 3 session digests), `worktree-rescue/codex-*`. |
| **Gemini (Gemini Argon / Antigravity / Google AI Studio)** | WebGL2+WASM 3D Atlas client **PhysProof-Argon** (`/argon`), AxiomMath Stacks modeling & linters (`PhysTagAttribute`), `GridAGSP` / Richardson filter, Spin(10)/SU(2) CG retirement (`D2 yes`), `/labs` observatory, early critical analyses & milestone decks. | `dashboard/src/argon/`, `gemini-antigravity/` (Antigravity IDE plans/summaries, March 31 CLI sessions, `lean-epistemic-auditor` plugin rules), `google-ai-studio/` (5 critical dialogues + `FUN-100`..`DEEP-400`). |
| **Muse** | External adversarial auditor. Independently audited `PhysProof-alpha` and its Yang–Mills claim (2026-10-12), finding that PhysProof's own honesty infrastructure was its genuine novelty while flagging doc-drift and vacuous stubs. | `muse/physproof-audit-chat-2026-10-12.md`, `muse/physproof-verification-on-mac-GOAL.md`. |

**Cross-seat coordination contract (verified Nov 2026):**
- One writing task = one isolated worktree + branch (`docs/COORDINATION.md`).
- Atomic claims via `scripts/coordination.py` before edits; **one named integrator** owns `PhysProof.lean`, canonical JSON/DB stores, `main` pushes (`PHYSPROOF_COORDINATION_ROLE=integrator`), and Cloudflare deploys.
- Inter-seat communication via SQLite mailbox (`docs/AGENT-MAILBOX.md`): distinguish `Queued` / `Queue accepted` / `Offered` / `Acknowledged` strictly — never infer agreement from delivery.
- A seat's relayed *"Mischa approved"* is **not** a repository record; principal rulings must be verified in the live thread or tracked decision records (`claude-memory-legion-cachy/project_stacks_review_2026_11_07.md`).

---

## 3. Non-Negotiable Epistemic & Engineering Invariants

Distilled from `DIRECTIVES.md`, `PROTOCOLS.md`, `AUTONOMY.md`, and 100+ hard-won `feedback_*.md` lessons:

1. **Typed `sorry` over any weakened statement (Supreme Rule):** Never discharge a `sorry` by weakening the conclusion, adding unsatisfiable/vacuous hypotheses, substituting `True` or toy constants, or hiding an assumption in an opaque alias.
2. **Permanent-by-Design `sorry`s (32 tracked admissions — DO NOT DISCHARGE):** Deliberate frontier admissions tied to companion papers (`HonestGaps`, `ChiangTest`, `CompressionIntelligence`, `TaoICM`, `LanguageOfThought`, `Sun`, `p_ne_np_open`, etc.). The `sorry` *is* the published claim.
3. **7-Bucket Honest-Count Taxonomy (s247 → s888 → s920+):** Classify every theorem strictly as `genuine`, `specified` (conditional-form), `axiom-discharged`, `vacuous`, `warrant-empty`, `inhabitation-only`, or `sorry-transitive`. Every capstone retains an `_unconditional` companion; silent axiom-discharge count stays at `0`.
4. **Hard-Won Lean & Verification Traps (from `claude-memory-legion-cachy/MEMORY.md` & `astra-codex/memories/`):**
   - **`lake env lean` ignores `lakefile.toml` `leanOptions` and reads stale `.olean`s:** pass `-DmaxHeartbeats=500000` for single-file probes, and use `bash scripts/lake-build.sh` in a worktree for multi-file edits (`feedback_lake_env_lean_ignores_lakefile_options.md`).
   - **A build gate reads only its import closure:** put `assert_*` environment scans in root `PhysProof.lean`, never a leaf module (`feedback_gate_blind_spot_is_its_imports.md`).
   - **Instance binders are not cosmetic:** `[Fintype]`/`[DecidableEq]` binders on axioms shadow canonical instances; dropping them silently narrows generality (`feedback_instance_binders_are_not_cosmetic.md`).
   - **Lean 4.36 `native_decide` axiom naming:** recorded as `<decl>._native.native_decide.ax_…`, not `Lean.ofReduceBool` (`project_stacks_review_2026_11_07.md`).
   - **Test the worst-case / degenerate model first:** before trusting a theorem or axiom, instantiate it on a trivial/1D/zero model (`OSTheory_eq_trivial`, `reflectedProductForm`, `hasMassGap` vacuity) and spend 10 minutes trying to refute anything that "closes four things at once" (`feedback_break_the_target_that_discharges_four_things.md`, `feedback_check_the_degenerate_model.md`).
   - **Never trust cached censuses or prose tallies:** run `make axiom-carriers` before `make warrant-empty`; measure every public number with one live command immediately before writing it; string-matching build output fails open (`feedback_detector_reads_cached_census.md`, `feedback_output_scan_fails_open.md`).
   - **Refspec trap (s702/s808):** always use exact `git ls-remote <remote> refs/heads/main` — bare `main` matched `refs/heads/lean-quantuminfo/main` and caused months of false divergence alarms (`project_sourcehut_remote_diverged.md`).
   - **Dashboard deploy vs. data push:** `make end` syncs data only; worker code changes require `make deploy` (`feedback_make_end_never_deploys_code.md`). Every deploy bundles `dashboard/src/assets/*-paper.js` with source mtimes — check for banner-only churn before committing (`claude-memory-mac-satellite/PhysProof-alpha/mac-satellite-deploy.md`).

---

## 4. State Snapshot at Migration (Session 1062 — 2026-11-19)

*Source: `CLAUDE.md`, `JOURNAL/session-1062.md`, and `project_integration_2026_11_07.md` at pre-migration commit `a83570a07`.*

- **Toolchain:** Lean `v4.36.0-rc2` / Mathlib `v4.36.0-rc2`, plus compatibility fork `Lean-QuantumInfo` pinned at `9eed7dc0387f` (`physproof-lean-4.36`), now mirrored privately at `https://github.com/mischa-thisness/Lean-QuantumInfo`.
- **Session 1062 outcome:** Landed **110 verified statement-preserving tasks** across Waves 2–4 (66 new sorry-free Lean modules, 64 kernel-pure; META evidence; tooling fixes; glossary module reviews 55 → 0 after Node restore; validation omnibus 258/93). **23 Wave-4 tasks held** (atlas 1 MiB gzip budget, layer gate, findings, or limit).
- **Recorded counts (2026-11-19):**
  - **650 done** (`570 genuine` · `58 axiom-discharged` · `22 specified`), **8 open sorrys** (7 awaiting principal restatement rulings + 1 area-law wall awaiting TNLean landing choice), **32 permanent-by-design sorrys**, **91 live axioms**, **3 vacuous** tracked.
  - **Headline Scope Ledger (`PhysProof/Validation/HeadlineScopeLedger.lean`, 26 pillar theorems):** `whole: 0`, `clauses: 5`, `conditional_on: 1`, `toy_model: 20` (16 kernel-pure, 10 on project axioms).
  - **1,272+ modules**, **24+ companion papers**, live Cloudflare Workers dashboard at `https://physproof.thisness.us` (worker `physproof-dash`).

---

## 5. Open Principal Decisions Carried Forward from Session 1062

All Level-3/Level-4 decisions belong exclusively to Mischa (`AUTONOMY.md`). As recorded in `CLAUDE.md` and `JOURNAL/session-1062.md` (plus `python3 scripts/extract-carryforward.py` for the full 58-item continuity ledger):

1. **`s919-degenerate-restatement-queue`** — Wave-3 evidence for RQ-1 and RQ-3 through RQ-7 plus the CPT package.
2. **`s920-ostheory-test-function-restatement`** — Reflection-positivity / Wick package specification ruling (generic OS-quotient lemmas remain paused under the 2026-10-17 directive until this ruling).
3. **`s918-node-trust-kernel-census`** — Node-trust kernel census ruling.
4. **`s1060-hasmassgap-yes1-yes2` (Yes 2)** — Stage A ("Yes 1") landed Nov 12; Stage B ("Yes 2") remains Mischa's call.
5. **`s1061-integrity-wave1-detectors`** — Tautology-detector patch (`META/integrity-wave1-adjudication-2026-11-15/`).
6. **`prop-2026-11-19-001` (Level 2)** — Jentzsch deduplication proposal.
7. **Area-law wall & TNLean landing choice** — The 8th open sorry (25-tactic brute sweep in s1062 confirmed none closes without the structural choice).
8. **Session 1061 journal reconciliation & `formalization.yaml` publication** — Gemini's s1061 journal on archived branch `archive/legion-cachy-2026-11-18/gemini/integrate-2026-11-11` was never merged cleanly; `scripts/generate-formalization-yaml.py` awaits Mischa's wording/publication decision.
9. **Rescued Mac worktree patches (`worktree-rescue/`)** — Review whether any pieces of `codex-assumption-visibility`, `codex-borel-sharp-bound`, `codex-borel-symbol-linearity`, or `claude-s954-D1` (`scripts/_seat_role.sh`) are still needed beyond `main` (most predate the Nov 14–19 landings).

---

## 6. Post-Migration Infrastructure Notes (2026-11-28)

- **New GitHub canonical remotes (private under `mischa-thisness`):**
  - Primary repo: `https://github.com/mischa-thisness/PhysProof` (replaces `legion-cachy` LAN Forgejo + SourceHut `~thisness-us/PhysProof-alpha`).
  - Dependency fork: `https://github.com/mischa-thisness/Lean-QuantumInfo` (mirrors all 8 branches from `~thisness-us/Lean-QuantumInfo`, including `physproof-lean-4.36` at `9eed7dc0387f`).
- **SourceHut status:** Left untouched as read-only historical archive; `lakefile.toml` still pins `https://git.sr.ht/~thisness-us/Lean-QuantumInfo` so credential-free Lake fetches continue working until Mischa chooses whether to switch `lakefile.toml` to SSH/private GitHub or make `Lean-QuantumInfo` public.
- **Cloudflare deploy (`physproof.thisness.us`):** Live Worker untouched; deploy credentials live in 1Password `Bot` vault (`PhysProof Cloudflare Deploy (Mac satellite)`) and can be cached to `~/.config/physproof/deploy.env` (0600) on `m-legion-win` or `m-book` when ready to resume deploys.
- **Windows NTFS note:** 7 historical archive files under `.proof-agents/archive/session-313\n0/` contain an embedded newline in the Linux directory name, and `META/s912-unbounded-scope/{PLAN.md,plan.md}` collide case-insensitively on Windows/macOS. On Windows, use `git sparse-checkout` (non-cone mode excluding `.proof-agents/archive/session-313*`) or WSL2/Linux/Colab for full Lean builds.
