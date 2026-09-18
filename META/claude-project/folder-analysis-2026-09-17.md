# PhysProof folder analysis — 2026-09-17

Snapshot of `~/projects/PhysProof` on legion-cachy, taken the evening session 904's briefing was composed (17:12 MDT). Read-only survey; nothing in the folder was changed.

## What it is

A Lean 4 + Mathlib formalization library (`lakefile.toml`, toolchain `leanprover/lean4:v4.30.0-rc1`, Mathlib pinned to the same tag) whose thesis is "physics is computation, computation is physics." Three anchors: the Yang-Mills mass gap (Clay problem, statement typechecks, content carried by named axioms), Wheeler's It-from-Bit (a Brainfuck gap detector plus a zero-sorry, zero-axiom equivalence capstone), and AWARENESS (a four-condition structural predicate the library proves about itself). Around those sit a five-pillar attack strategy (Yang-Mills, GUP, Bootstrap, Riemann, AWARENESS) and a "compiled paper" line: eleven live companion papers served from the dashboard at physproof.thisness.us.

The repo is equally a large autonomous-development harness. 904 numbered Claude Code sessions have run against it, with a per-session briefing composer, an honesty/integrity detector suite, a proposal queue, a governance-state aggregator, live daemons, and a Cloudflare Worker dashboard.

## Layout and scale

Lean source: `PhysProof/` holds 429 `.lean` files (~14.8 MB, ~295k lines per the auto-state counters), rooted by `PhysProof.lean` (49 KB import hub). By subtree: Foundations 125 files (AlgorithmicInfo, Awareness, Cognition, ComputableAnalysis, ConstructorTheory, Holography, InformationTheory, InformationThermodynamics, Interpretability, ItFromBit, Metatheory, Pregeometry, Probability, ProofEconomy, QuantumDarwinism), Validation 84 (experiment benchmarks across 5 domain folders), Physics 78 (Classical, CondensedMatter, Cosmology/CyclicUniverse, GUT, QFT with Axioms/Constructive/FreeField/Renormalization/TwoDimensional, Quantum), Analysis 62 (UnboundedOperator, SpectralTheory, Distribution, FunctionalIntegral, Hermitian, Matrix, Measure, SpectralGap), Geometry 32, Targets 16 (the capstone theorem statements), Algebra 6, Mathlib 7 (local shims), Wheeler 8, Axioms 1 (`MathLibDebt.lean`, the in-house debt-axiom register), plus small Util/CategoryTheory/Combinatorics/Interactive/Bridge/Computable.

Automation: `scripts/` has ~290 files — roughly 180 Python, 60 shell, 25 JS — including ~30 `detect-*.py` honesty detectors, the 130 KB `compose-briefing.py`, `start-session.sh` (63 KB), `end-session.sh` (106 KB), `session-loop.sh` (57 KB), `meta-orchestrator.py`, `parallel-prove.sh`, `push-dashboard.sh` (64 KB), `deploy-dashboard.sh`. The `Makefile` is 85 KB and is the canonical entry point (`make session`, `make end`, `make integrity` with 47 checks, `make parallel`, `make ots-start`).

Documentation: ~40 markdown files under `docs/` (ARCHITECTURE, SESSION-PROTOCOL, AUDIT-PROTOCOL, BRIEFING-SYSTEM, YANG-MILLS-CONSTRUCTION charter, STRATEGY, LAND-CRITERIA, EFFORT-PROTOCOL, WITNESS-DEPTH, RIGOR-DETECTORS, DASHBOARD-GUIDE/GLOSSARY, …) plus top-level CLAUDE.md, AUTONOMY.md, DIRECTIVES.md, PROTOCOLS.md, OPERATIONS.md, ROADMAP.md, CONTRIBUTING.md, SECURITY-AUDIT.md. CLAUDE.md declares the whole docs set mandatory-load for every session and sub-agent.

History: `JOURNAL/` has 1,875 entries — a session-NNN.md for sessions 001–903 plus session SVGs (desktop and mobile variants; 1,036 SVGs total, ~20 MB). `heartbeats.md` (2.4 MB, 654 hourly reflections) and `heartbeats.json` (2.6 MB) are the "prior voice" surfaces. `META/` (~110 files) holds audits, proposals, handoff prompts, and the current `audit-2026-09-03/` integration work. `reports/` has dated file-confidence and papers-coverage reports.

Papers: `Papers/` has 17 paper directories (awareness, aware-sun, in-verse-elephant, chiang-reply, compression-intelligence, proof-indigestion, language-of-thought, common-model, objectivity-geometry, quantum-cyclic-universe, validation-as-proof, yang-mills, bootstrap, gup, riemann, einselection-coarse-grained, theorem-shorts) with a README status ledger. Several are TeX-built, several HTML-first.

Dashboard: `dashboard/` is a Cloudflare Worker (wrangler 4.94, esbuild 0.25) with a KV namespace binding, deployed via `make deploy` using a global API key from 1Password rather than wrangler OAuth. `tests/` holds Playwright-style smoke/mobile-audit scripts, render audits, and screenshots (gitignored).

State files: the repo root carries ~200 dot-files: JSON reports from every detector (`.axiom-stratification.json`, `.conditional-form-report.json`, `.witness-depth-report.json`, …), databases (`.sorry-db` 3.1 MB with `.bak` and `.prev-briefing` twins, `.audit-db`, `.papers-db` 4.6 MB, `.references-db` 2.2 MB, `.signature-registry` 4.8 MB, `.lei-audit.json` 5.6 MB, `.strategy-index.json` 1.7 MB), governance (`.proposals.json`, `.governance-state.json`, `.regime.json`, `.pillar-progress.json`), daemon PIDs/locks, and the composed `.session-briefing.md` (138 KB, 58 sections).

## Current state (session 904)

Honest-count ledger: 860 tracked declarations; headline done 645 = 549 genuine + 21 specified (conditional-form) + 75 axiom-discharged, excluding 3 vacuous, 12 warrant-empty, 7 inhabitation-only, 8 sorry-transitive. Open attackable sorrys 11; permanent-by-design admissions 29 (these are published-paper admissions, do-not-discharge by policy). Axioms 154 at trust levels L2 59 / L3 22 / L4 72 / L5 1, average 2.22 against a ≥2.20 target. Validation: 321 experiments across 77 files, 316 pass / 5 fail. Build clean; environment replay via lean4checker CLEAN over 430 modules as of 17:24 MDT today.

Pillars (`.pillar-progress.json`, 2026-09-09): AWARENESS SHAPED 100%, Bootstrap SHAPED 100%, Yang-Mills BLOCKED 89.7% (4 blockers), GUP BLOCKED 85.7% (1), Riemann BLOCKED 60% (2), Quantum Cyclic Universe companion BLOCKED (1).

Regime: PROOF, active pillar riemann. Session 904's briefing objective is `adjointFieldMap_vec` (`Analysis/Distribution/OperatorValuedDistribution.lean:346`, never genuinely attempted), with the two bisection sorrys reopened in s903 as fallbacks and `Wightman_massGap_implies_OS_massGap` (25 prior attempts) held as the visible wall.

Session 903 (2026-09-08) resumed a run cut off by a power loss and worked Batch 1 (soundness) of `META/audit-2026-09-03/INTEGRATION-PROMPT.md`: two bisection axioms refuted and deleted, an unsatisfiable register-machine binder and an uninhabited Schwinger-family structure fixed, an S8 free-field axiom refuted with a constructed escaper. It filed three level-3 decisions that are still open and are Mischa's to make: `prop-2026-09-09-002` (S8 refutation contradicts a published paper's claim; recommended option is narrowing to the finite-particle domain), `prop-2026-09-09-003` (`@[implemented_by]` soundness, ~15 min build cost), `prop-2026-09-09-001` (`schwingerDysonCondition` inside the Clay axiom's conclusion — if unsatisfiable, the axiom entails False). Batches 2–11 of the integration prompt have not started.

Governance: 26 open proposals (oldest from 2026-08-12), 53 directives in force, meta-review due session 911. Seventeen process-experiment metrics are flagged overdue for manual measurement. Daemons `sysmetrics` and `inverter` were alive at snapshot time; `.session-loop-state.json` shows loop iteration 7, last clean build, zero-commit streak 0.

Git: branch `main`, origin is a LAN Forgejo (`git@forgejo:mischa/PhysProof.git`), public mirror at SourceHut `~thisness-us/PhysProof-alpha`, hooks in `.githooks`, worktreeConfig enabled (parallel agents use worktrees; `.physproof-wt` and `.physproof-recovery` sit beside the repo). `.gitleaks.toml` present; `.env` present and gitignored.

## Observations worth acting on

Documentation drift in README.md. Three places disagree with the live state files. The "Published papers" table lists six papers while `Papers/README.md` shows eleven LIVE and CLAUDE.md says twelve. The Feasibility paragraph says "All five pillars + L5 audit SHAPED" while `.pillar-progress.json` marks three pillars BLOCKED and the regime string calls it an "all-pillars-shaped *campaign*" (i.e. not yet achieved). The Building section still says to clone Timeroot/Lean-QuantumInfo as a sibling path dependency, but `lakefile.toml` (pinned 2026-07-29) now takes `quantumInfo` as a git dependency on the Forgejo fork at an exact rev, and its own comment states plainly that off-network clones cannot build that module. The AUTO-STATE markers keep the numbers honest, but these prose sections are hand-written and have gone stale.

Reproducibility for outsiders is gated on one decision. The lakefile comment names it: the Lean-4.30 fork of Lean-QuantumInfo exists only on the LAN Forgejo. Pushing that fork to a public remote and repointing the require is the single step that would let a SourceHut clone build. The README's "Reproducing the audit verdicts" path (stdlib Python over four JSONs) already works without it.

Root-directory weight. Roughly 250 MB of build logs sit at the repo root: six `.build-76x.log` at ~15 MB each and about 37 `.s8xx-*build*.log` at ~4.25 MB each, plus `.last-build-output` (4.7 MB). `.gitignore` covers `.build-*.log`, `.loop-resume-*.log`, and `.deploy-*.log` but I did not see a pattern matching `.s8xx-fullbuild*.log` or `.s8xx-resume.log`; worth a `git status --ignored` check to confirm they are not untracked noise. The 30-odd `.loop-resume-7xx.log` files are ignored but also all from early August. There is also a stray `.emit-queue.flushing.290242.r301332…` file (213 KB) with a very long PID-chain name in the root, likely a leftover from a flush that never completed.

Three s903 decisions are waiting on a human. `prop-2026-09-09-002` in particular is a soundness-versus-publication conflict (9 carriers including `free_scalar_has_mass_gap` are warrant-empty until it is answered). Nothing in the autonomous loop can resolve these; they are level-3 by the AUTONOMY.md taxonomy.

Briefing growth. `.composer-crash.log` shows the composed briefing climbing from ~108 KB to 138–140 KB over the last ~70 compositions. The s308 byte-budget trim brought it down once; it is drifting back up, and the "mandated_docs_bytes" process experiment is already tagged REGRESSED (814 KB → 816 KB of always-load docs).

Overdue measurements. Seventeen `pexp-*` process-experiment metrics are flagged for manual recording in the briefing. That queue only clears if a session actually runs the `process-experiment.py record` commands.

Secrets hygiene looks right: `.env` is gitignored with an `.env.example` template, gitleaks config is present, and `wrangler.toml` documents that the OAuth token deliberately lacks production access.

## Sources

Files read: README.md, CLAUDE.md, ROADMAP.md, lakefile.toml, lake-manifest.json, lean-toolchain, .gitignore, .git/config, .session-briefing.md (headers + BRIEF tier), .governance-state.json, .regime.json, .pillar-progress.json, .session-loop-state.json, .daemon-registry.json, .envcheck-result, .composer-crash.log (tail), JOURNAL/session-903.md, Papers/README.md, docs/STRATEGY.md (headers), dashboard/package.json, dashboard/wrangler.toml. Directory listings: root, PhysProof/ (recursive), scripts/, docs/, dashboard/, Papers/, tests/, META/, JOURNAL/ (recursive), research/, reports/, data/.
