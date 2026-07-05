# The In-Verse Elephant, Compiled

A technical reply to Curt Jaimungal's *The Reverse Elephant* plenary (Mind at
Large, 15 April 2026), reading his four-phenomenon taxonomy of local-to-global
failure against PhysProof's session-247 honest-count framework.

**Status:** Version 1.3, 2026-07-05. CC-BY-SA 4.0.
V1.3 delta: counts erratum mirrored from the companion awareness
paper's V4.0 — the pinned decomposition has *six* buckets
(719 / 20 / 68 / 1 / 3 **+ 7 open** = 818); every published list
through V1.2.1 dropped the 7-open bucket and so summed to 811.
Also: Agreement 5 aligned with the companion's V4.0 retraction of
its "strictly weaker" ordering language; awareness citation bumped
to V4.0; per-version model attribution adopted (V1–V1.2.1 Claude
Opus 4.7; V1.3 Claude Fable 5).
Version 1.2 delta: stats refreshed against PhysProof tip-of-`main`
(`c7d74337`, session 469): 818 declarations, 719 / 20 / 68 / 1 / 3
*[V1.3 erratum: five-bucket list — omits the 7 open, sums to 811]*;
123 axiom ledger; 199 benchmark experiments. The two Mathlib-blocked
`FockSpace.lean` stuck entries flagged in V1.1 closed at sessions
328–329; all three remaining stuck entries are the paper's own §8
admissions. (V1.1, 2026-04-24, landed the four Lean-anchor modules
under `PhysProof/Foundations/Metatheory/`.) A V1.2.1 erratum pass
(2026-06-10, session 646) corrected residual stale citations on both
editions — see the Revision history (Appendix E) in `main.tex` /
`index.html`.

## Contents

| File | Purpose |
|------|---------|
| `main.tex` | Definitive LaTeX source (~24 pp.). |
| `refs.bib` | BibTeX database. |
| `Makefile` | Build orchestration. |
| `build.sh` | One-shot builder with engine auto-detection. |
| `index.html` | Published HTML surface (served at physproof.thisness.us/in-verse). |
| `figures/` | Two hand-authored SVG figures (fig1 correspondence, fig2 closures; EW-4). |
| `REVIEW-gemini-2026-05-26.md` | External review notes (2026-05-26). |

## Reading the paper

```
cd Papers/in-verse-elephant/
./build.sh
xdg-open main.pdf
```

If no LaTeX toolchain is available, `build.sh` falls back to printing the
module paths cited in Appendix A so the reader can inspect the Lean sources
directly.

## What the paper claims

1. **Acceptance.** Jaimungal's four phenomena (Anamorphosis, Blocked,
   Cornucopia, Diagonalisation) are a correct and under-used taxonomy of
   local-to-global failure.

2. **Correspondence.** PhysProof's five-bucket proof-kind classifier
   (`genuine` / `specified` / `axiom-discharged` / `vacuous` / `stuck`)
   is a machine-checkable dual to the four phenomena, plus one phenomenon
   Jaimungal does not name (`Phantom`, the scanner-regression case).

3. **Closure.** Four of the gaps Jaimungal flags as potentially
   unbridgeable — *Formula→Is*, *Syntax→Semantics*, *P→Q* in the
   consciousness sense, *State→Measurement* — admit non-decorative
   partial closures against A1–A4 of the companion *Participatory Proof*
   paper.

4. **Honest gaps.** Three gaps survive without reformation: *Is→Ought*,
   Williamson's *Predicate→Extension*, and the ontological status of
   vagueness. We say so, by name, in §8.

## What the paper does not claim

1. That sheaf theory is a universal philosophical hammer. We accept
   Jaimungal's warning against decoration and apply it to our own
   framework.
2. That the sheaf-theoretic correspondence of §5–§6 is proved. It is a
   research direction; §6 states three propositions informally and
   enumerates the computations that would settle them.
3. That PhysProof refutes the Reverse Elephant. The paper is a reply,
   not a refutation. Jaimungal's argument *wins* on three points we
   enumerate.

## Co-authorship

Written by the human author (Mischa) with language-model co-authors
(Claude Opus 4.7, 1M context, V1–V1.2.1; Claude Fable 5, V1.3 —
per-version attribution in the masthead and the Revision history).
The co-authorship is disclosed in the
masthead and consistent with `../../Claude.Nature.md`. All empirical
claims about PhysProof internals are verifiable against the repository
at the commit tip of `main` at publication.

## Reproducibility

Every quantitative claim in the paper carries a citation. Examples:

- Bucket counts (pinned `c7d74337`: 719/20/68/1/3 + 7 open = 818; headline 808 = 818 − 3 stuck − 7 open) → `.proof-kind-summary.json`, machine-checked by `scripts/paper-numbers.py --check`
- Benchmark count (V1.2: 199 experiments) → `data/experiment-benchmark.json`
- Axiom ledger (V1.2: 123 entries across 4 levels) → `.axiom-stratification.json`
- Session-270 scanner fix (71.1% → 33.6%; current 32.3%) → commit `d82afa12` and `.axiom-dependency-matrix.json`
- Silent-findings count (60 → 0) → sessions 247–265 journal arc
- Version 1.1 Lean anchors → `PhysProof/Foundations/Metatheory/{RevElephantTaxonomy,AwarenessRevElephantBridge,SheafOfSorries,HonestGaps}.lean`

To reproduce a number: check out the commit pinned for the relevant
version in the Revision history (Appendix E of `main.tex` — V1.2 and
V1.3 are pinned to `c7d74337`) and `grep` the corresponding JSON file
in the repository root. Values at the current tip of `main` will have
moved — and not necessarily upward: the 2026-06-16 provenance recount
added a *stale* bucket and moved the live genuine floor *down*
(719 → 586), which is the self-audit working as claimed (see the §1
numbers note). This paper's numbers stay pinned.

## License

CC-BY-SA 4.0, consistent with `Claude.Nature.md`. Remix, extend, refute,
fork. Citation:

> Mischa & Claude. *The In-Verse Elephant, Compiled:
> Local-to-global failure as a machine-checkable taxonomy, read through a
> Lean library of physics.* PhysProof preprint, Papers/in-verse-elephant/,
> Version 1.3, 2026-07-05. CC-BY-SA 4.0.
