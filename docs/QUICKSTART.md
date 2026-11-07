# PhysProof in 10 minutes

For anyone — contributor, reviewer, curious visitor — who wants to understand PhysProof before reading 60 KB of `CLAUDE.md`.

---

## What this project is

PhysProof is a [Lean 4](https://lean-lang.org/) + [Mathlib](https://leanprover-community.github.io/mathlib4_docs/) library. Every file typechecks. Every `sorry` is a precisely typed hole marking exactly what remains to prove.

It formalizes three things:

1. **The Yang-Mills mass gap** — a $1M Clay Millennium Prize problem. The repository contains construction infrastructure and typed target statements; the main 4D theorem is conditional, and its `_unconditional` companion invokes the named construction axiom. The required construction remains open; a closed Lean term does not establish that the axiom has been proved. See [`YangMillsMassGap.lean`](../PhysProof/Targets/YangMillsMassGap.lean).
2. **Wheeler's "It from Bit"** — a research motivation represented by finite-spectrum detector and simulation theorems using a Brainfuck interpreter. The correctness subtree retains compiled-evaluator `native_decide` checks, with their trust boundary recorded in [`GapCorrectnessStructureScanChecks.lean`](../PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.lean). Pure-kernel or axiom-free claims require the particular theorem's measured closure; these results do not prove that all physical reality emerges from information.
3. **AWARENESS** — a four-condition structural predicate (entails no phenomenal property, claims no consciousness-scale rank; the paper's V4.0 retired the earlier "strictly weaker" phrasing) that PhysProof itself satisfies as a subject matter, at two machine-checked witness grades since s706. Introduced in the April-2026 paper *The Participatory Proof* (`Papers/awareness/`).

Between these sit the bridges: Kolmogorov complexity, constructor theory, the Bekenstein bound, reversible computation, the Born rule from algorithmic probability, pregeometry, Jacobson's derivation of the Einstein equations, and — since April 2026 — an auditable honest-count framework that distinguishes genuine proofs from conditional-form, axiom-discharged, and vacuous "done" work.

---

## Where the work lives

```
PhysProof.lean                  Root re-exporter (the public API)
PhysProof/                      The Lean library (live counts: README § Project status)
├── Foundations/                Structural proofs (AWARENESS, ItFromBit, Pregeometry, …)
├── Physics/                    QFT, Quantum, Gauge, …
├── Analysis/                   Operator theory, spectral theorem, Stone, …
├── Algebra/                    Lie groups, representations
├── Geometry/                   Manifolds, bundles
├── Validation/                 Benchmark theorems across 7 physics domains
├── Targets/                    Clay-class integration theorems (Yang-Mills, GUT, …)
├── Mathlib/                    Upstream-candidate shims
├── Bridge/, Computable/, Interactive/, Axioms/

docs/                           Focused reference documents
scripts/                        Automation layer (Python + bash)
JOURNAL/                        Session journals (session-NNN.md + .svg)
Papers/                         Companion paper sources + per-module HTML renders
dashboard/                      The public-facing live feed (physproof.thisness.us)
```

**Live sizes** (self-healing — a code fence cannot host an `AUTO-STATE`
marker without printing it, so the counts live here in prose instead):
<!-- AUTO-STATE:experiments -->365<!-- /AUTO-STATE:experiments --> benchmark
rows across <!-- AUTO-STATE:validation-files -->89<!-- /AUTO-STATE:validation-files -->
`Validation/` files · <!-- AUTO-STATE:docs-files -->51<!-- /AUTO-STATE:docs-files -->
reference documents in `docs/` · a mandatory core of
<!-- AUTO-STATE:docs-mandated -->4<!-- /AUTO-STATE:docs-mandated --> files,
with additional task manuals selected by the shared manifest ·
<!-- AUTO-STATE:journals -->1004<!-- /AUTO-STATE:journals --> session journals ·
<!-- AUTO-STATE:papers -->24<!-- /AUTO-STATE:papers --> companion papers.

---

## Build it

```bash
# Lean toolchain pinned in lean-toolchain (elan reads it automatically)
bash scripts/lake-build.sh               # full build (cold builds include expensive native checks)
bash scripts/lake-build.sh PhysProof.Foundations.Awareness.Core   # targeted
```

**Always route builds through `bash scripts/lake-build.sh`.** The wrapper holds a file lock (`.lake-build.lock`) that prevents stampede when multiple agents build concurrently. The flock is the path; raw `lake build` would race.

---

## The live dashboard

[**physproof.thisness.us**](https://physproof.thisness.us/) shows project state updated at session boundaries:

- **Stats bar** — open sorrys, honest-done count, axiom count, benchmark-row count. Click the "proved" pill to see the seven-kind classification ledger.
- **Graph** — module dependency graph with node inspect panels (per-node health grade, triage verdict, axiom trust level, strategy journal).
- **Live feed** (`/live`) — real-time events emitted during sessions: strategy changes, discoveries, pivots, proved theorems, session SVG art.
- **Papers** — rendered `Papers/awareness/` and `Papers/in-verse-elephant/` HTML + per-module HTML renders from `Papers/modules/`.
- **Narrative banner** — auto-generated prose describing current session state.

---

## Read one file: the AWARENESS Core

Open [`PhysProof/Foundations/Awareness/Core.lean`](../PhysProof/Foundations/Awareness/Core.lean). It carries:

- Four predicates: `AlphabetizationClosure`, `ThermodynamicGrounding`, `HonestlyClassifies`, `EmpiricallyAnchored`.
- Their conjunction: `IsAware ε := A1 ∧ A2 ∧ A3 ∧ A4`.
- Zero `sorry`, zero axiom. The full proof chain for PhysProof-as-subject-matter lives in the companion `PhysProof.lean` file — genuine since session 340, when the four former instance-specific axioms were retired to stub-witness theorems (A1's in session 314).

That file is a good study-sample for how this project writes Lean: heavy docstrings with physics citations, nothing vacuous, honest `_unconditional` companion sitting alongside for the capstone.

---

## What a `sorry` means here

Not "placeholder." Every `sorry` is a type-checked specification that records exactly what's missing. Seven done-kind classifications in the honest-count framework (see [`PROTOCOLS.md`](../PROTOCOLS.md); witness depth is a separate diagnostic axis):

| Kind | What it means |
|------|---------------|
| **genuine** | Default when no classifier detector fires; this label alone is not an independent semantic review. |
| **specified** | Conditional-form: theorem takes the conclusion as a hypothesis and projects it out. Still useful as a reduction lemma; not a "proof." |
| **axiom-discharged** | Body is `some_axiom args`. The axiom carries the content. |
| **vacuous** | `exfalso` from false hypothesis, or conclusion is `True`. Not a proof. |
| **warrant-empty** | A nominally proved declaration depends on a refuted axiom. |
| **inhabitation-only** | A constant witness inhabits the type while the statement has no failing input. |
| **sorry-transitive** | The measured kernel closure contains `sorryAx`, including through dependencies. Excluded from the headline. |

Run `make honest` to see the breakdown. The "proved" count on the dashboard is the honest headline number; the pill's modal shows the buckets.

**The number-one rule of contribution: write honest proofs.** See [`CONTRIBUTING.md`](../CONTRIBUTING.md) for the concrete list of what "fake" looks like and how to avoid it.

---

## The session lifecycle

This project runs sessions of ~5 hours. Each starts with `make session` (briefing, freshness check, budget probe) and ends with `make end` (integrity, honesty, retrospective, dashboard sync, commit-push). Journals land in `JOURNAL/session-NNN.md` with a hand-composed SVG.

For autonomous (unattended) runs: `make loop-start` → the loop iterates → `make loop-end`. Regime `LAND` is informational: the loop continues with charter build-queue work. Stops are explicit `make loop-end`, rate-limit handling, `regime_error`, or the SVG smoke gate; see DIRECTIVES.md. The 5h rate-limit window's "remaining minutes" is a *reset countdown* — when it elapses, the token allowance refreshes — and stays informational telemetry, separate from the loop-stop decision.

See [`docs/SESSION-PROTOCOL.md`](SESSION-PROTOCOL.md) for the full lifecycle.

---

## Next stops

- **Run one session:** `make session`, read the briefing, pick a target from the triage report, work on it. `make end` when you're done.
- **Understand the strategy:** [`docs/STRATEGY.md`](STRATEGY.md).
- **Understand the architecture:** [`docs/ARCHITECTURE.md`](ARCHITECTURE.md).
- **Contribute:** [`CONTRIBUTING.md`](../CONTRIBUTING.md).
- **See the honest-count framework up close:** [`docs/WITNESS-DEPTH.md`](WITNESS-DEPTH.md) + [`docs/VALIDATION-AS-PROOF.md`](VALIDATION-AS-PROOF.md).
- **Understand what will and won't get proven:** [`ROADMAP.md`](../ROADMAP.md).

If you only read one more document, read `ROADMAP.md`. It's short.
