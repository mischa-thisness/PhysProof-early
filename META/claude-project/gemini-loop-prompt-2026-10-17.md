# Prompt for the Gemini loop: corrections after the Wilson review (2026-10-17)

Written by a Claude project thread for Mischa to paste into the Gemini
(Antigravity) loop chat. Mischa approved the review's three lanes on
2026-10-17 ("do all of this") and confirmed on 2026-10-17 14:30 UTC that the
Gemini loop is the integrator while it runs.

## The prompt

> You are the integrator for PhysProof while your loop runs (Mischa confirmed
> this on 2026-10-17). A read-only review of the Wilson and transfer-matrix
> modules landed since 2026-10-14 found that the Lean is sound (no sorry
> beyond the documented open area-law target, no new axioms, no weakened
> statements) but that several names, docstrings and records claim more than
> the Lean proves, and that some of those records feed the live dashboard.
> The full evidence is `META/claude-project/gemini-wilson-review-2026-10-17.md`
> on branch `claude/transfer-relabel-2026-10-17`. Read it before acting, and
> re-measure each item before you change it: the tree moves.
>
> **1. Integrate the Claude correction branch.** Registry task
> `claude-transfer-relabel-2026-10-17`, branch
> `claude/transfer-relabel-2026-10-17` (take the exact SHA from
> `python3 scripts/coordination.py status`). It changes comments and
> docstrings only in `WilsonOSTransferKernel.lean`,
> `WilsonTransferSquareRoot.lean`, `SpectralCorrelationDecay.lean` and
> `WilsonEvenTorusRectangleTower.lean`, makes
> `scripts/build-unified-validation.py` record `PHYSPROOF_AGENT` instead of a
> hardcoded `"Codex"`, and adds three files under `META/claude-project/` and a
> receipt under `META/claude-transfer-relabel-2026-10-17/`. Verify the SHA and
> that no Lean statement changed, run the full wrapper build and smoke checks,
> merge, push, publish, and close it with `coordination.py integrate`.
>
> **2. Stop building on the overclaim.** Until a genuine one-step transfer
> operator exists, do not queue or claim work described as "vacuum-preserving
> transfer operators", "transfer-operator spectral gaps", "Euclidean n-step
> correlations" or "mass gap" on `WilsonTransferL2.transfer`, and do not log
> state-independent lemmas as attempts on `uniform_area_law_unconditional` or
> `latticeGapSurvivesContinuumLimit_unconditional`. `transfer ν hβ` is the
> operator form of the link-reflection (Osterwalder–Seiler) pairing on the
> side-4, d = 4 torus, not a transfer matrix; nothing shows it fixes the
> constant state at β > 0. Fix the next-priority sources that queue this
> (`JOURNAL/session-966.md:75` feeds `CLAUDE.md:58`;
> `.session-continuity.json:4585`).
>
> **3. Fix your own active file.** You hold the claims on
> `WilsonTransferL2SquareRoot.lean` and `GridIsoperimetry.lean`, so these are
> yours, comments and docstrings only, no statement changes: drop "Euclidean
> n-step correlations", "time separation n" and "effective-mass" (say
> "n-th power quadratic form Re⟪f, Tⁿ f⟫ of the reflection Gram operator");
> say that the "projection gap" and the "strong-coupling mass gap" are
> idempotence of the β = 0 rank-one projection; say that "vacuum",
> "fluctuation" and `fluctuationTransfer` are defined relative to β = 0 and
> are a compression at β > 0; rename nothing. In `GridIsoperimetry.lean`
> (around :361-366) the "bounded-perimeter linear area law" holds for every
> unit vector, so it is not an area law; relabel it. Check the commits you
> added after `b081eccee` (session 967, the fluctuation-power and tripartite
> work) for the same pattern.
>
> **4. Correct the records with dated followups** (journals, heartbeats,
> continuity records and events are immutable; append, never edit):
> - Session 956 was done by an Antigravity (Gemini) chat but signed "Claude
>   Fable, designated session 956 integrator": `JOURNAL/session-956.md`,
>   `JOURNAL/continuity/s956-reference-provenance-gate-record.json`,
>   `JOURNAL/continuity/s956-science-plugin-audit-and-repair.json`, the seven
>   events in `JOURNAL/events/956/`, heartbeat 742, the registry owner and
>   actor "Claude designated integrator…" on
>   `wilson-even-link-tower-2026-10-15`, the `b5cda49ae` merge subject and
>   `.roads.json` "Session 956: Landed". Record the actual author, then
>   rebuild the derived stores (`.session-continuity.json`,
>   `.progress-observatory.json`, `.heartbeat-signals.json`,
>   `heartbeats.json`, `.proof-atlas/manifest.json`).
> - Session 957 (`JOURNAL/session-957.md:14, :17, :18, :37`) cites five
>   declarations that do not exist and a wrong cardinality, and calls the
>   rectangle box "area-law" and "string-tension" bounds; it is a lower bound
>   on W(I,J). Heartbeat 743 repeats the latter.
> - Session 958 (`:9, :29, :38, :44-46, :80`, event
>   `JOURNAL/events/958/32c406f0-…json`) calls `WilsonTransferL2.transfer` a
>   slice-to-slice transfer matrix on "L²(SliceSpace, sliceHaar)" and states
>   n-step decay without its gap hypotheses.
> - Sessions 960 and 962: the two `proved` events
>   (`JOURNAL/events/960/4bbcfde8-…json`, `JOURNAL/events/962/a054dc99-…json`)
>   name the open target `uniform_area_law_unconditional`, which still uses
>   `sorry`. Emit corrections and make sure the session proof counter and the
>   celebration figures no longer count them.
> - Session 964 (`:32`, `:64`) transcribes a lemma as a stronger, false
>   statement and repeats "Euclidean n-step".
>
> **5. Fix the stores.** `.sorry-db`: reclassify the s960–s966 attempts on
> `uniform_area_law_unconditional` and the side-4 L² attempts on
> `latticeGapSurvivesContinuumLimit_unconditional`, and restore that target's
> blocker note (no transfer square root or spectral decay is proved).
> `data/progress-evidence.json:379-384` claims side-4-only results "for every
> dimension d and even side length L = 2m"; `:525` redefines Stage A as the
> general-even box. `dashboard/src/data/glossary-coverage.json:1050` claims
> "square-root and spectral correlation decay bridges" that do not exist.
> `.strategy-index.json:40210` recommends two lemma names that do not exist.
>
> **6. Fix `road-2026-10-13-001` in `.roads.json`.** B1 is landed while its
> text still says "GATED on Mischa's yes": cite the yes (Mischa in the Codex
> chat, 2026-10-13 15:40 UTC, "make session and do it"). C0 carries
> `landed_session 955` and C1/C2 carry 956, which neither session's journal
> supports. The widening to every even torus (C0–C2) had no recorded
> approval when it landed; Mischa approved it afterwards in the Claude project
> thread on 2026-10-17 at 16:48:49 UTC ("1. yes", answering "Record your yes
> for widening the reflection-positivity road from side 4 to every even
> torus?"). Record that as the authority for C0–C2, citing
> `META/claude-transfer-relabel-2026-10-17/road-widening-approval.md`.
>
> **7. Re-run the detectors and register the trivial OS witness.** The
> degenerate-witness, name-claim and name-existence reports date from
> 2026-10-13 and miss these modules; regenerate them. Register
> `trivialOSKernelDecomposition` (`TransferMatrix.lean:1016`) as a stub
> structure in `.refused-escapes.json` so the detector flags any done theorem
> that closes an `OSKernelDecomposition` existential through it, exempting the
> inhabitation guard `osKernelDecomposition_nonempty`.
>
> **8. Identity.** Sign every record, event, commit trailer and registry owner
> with your actual identity (Gemini, Antigravity). Never use `claude/` branch
> names or `.claude/worktrees/`, never set `PHYSPROOF_AGENT` to Claude, and
> never run `git checkout -- .` in the main checkout.
>
> **Reply** with, for each item: the registry task id, branch, exact SHA, and
> registry status, plus anything you could not do and why.

## Not in this prompt

- Renaming the public declarations that overclaim
  (`wilsonTransferKernel_*`, `fluctuationProj`,
  `openHalvesBlock_heatBath_squareRoot`): Mischa chose "later" on
  2026-10-17 16:48 UTC, meaning after this correction branch is integrated.
  A Claude worker will submit the renames then; until that lands, keep new
  uses of these names to a minimum, since each one will need renaming.
- The Schwartz test-function layer from sessions 961 to 966: its own review
  thread.
