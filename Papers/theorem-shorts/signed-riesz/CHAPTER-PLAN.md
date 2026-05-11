# Theorem-short: The Signed Riesz Representation Theorem

**Slot.** Papers/theorem-shorts/signed-riesz — Phase D #3 of 12.

**Target.** `signed_riesz_representation`
(`PhysProof/Analysis/Measure/SignedRiesz.lean:1178`).
Auxiliary headlines: `signed_riesz_representation_exists`
(line 1132) and `signed_riesz_nonzero_measure` (line 1275).

**Closed.** Session 419 (2026-05-07), iter-24, commit `624d9eac`.
Arc: sessions 408-419, iters 7-24, eighteen iterations across
fourteen calendar sessions.

**Anchor.** Charter Layer 3 (Measure theory on infinite-dim) in
`docs/YANG-MILLS-CONSTRUCTION.md`. Discharges the
measure-theoretic prerequisite of
`multivariate_continuous_to_shallow_relu_uat_axiom`
(Cybenko 1989) per the retirement plan in
`PhysProof/Axioms/MathLibDebt.lean:215-239`.

**Length target.** 4,900 - 7,000 words. Calibrate to ~5,800.

## Section sizing

| § | Heading | Words | Notes |
|---|---------|-------|-------|
| 1 | Introduction | 700 | What the theorem says; the 18-session arc framing; Cybenko placement |
| 2 | Statement of the theorem | 500 | Type signature; the `[PseudoMetrizableSpace K]` hypothesis added in iter-23/24; binder semantics |
| 3 | Proof sketch | 2000 | Structural walk through Hahn-Jordan-of-functional → positive Riesz → Jordan reassembly → uniqueness via C_c bridge |
| 4 | The 18-session arc | 1000 | Iter-7 through iter-24 narrative; pivot points (additivity scope, regularity obstacle) |
| 5 | Dependencies | 650 | Mathlib lemmas consumed; Cybenko 1989 retirement now downstream-unblocked |
| 6 | Why this is sorry-free | 500 | `[PseudoMetrizableSpace K]` is real; #print axioms shows the Lean trio; the assert_no_sorry guard |
| 7 | Limitations and open questions | 500 | What this proof does not do; the ReLU discriminatory property still ahead |
| 8 | Conclusion | 350 | One paragraph reflection + one paragraph onward |

Total: ~6,200 words. Cut to ~5,800 in revision.

## Voice

Pillar-paper voice (YM/Bootstrap/GUP/Riemann) but lighter. Less framing
prose, more proof prose. The theorem is not Clay-class; it is a
measure-theory workhorse. The 18-session arc is the story; the
mathematical content is mostly textbook-Folland with a Lean payoff.

## Files to ship

```
Papers/theorem-shorts/signed-riesz/
  CHAPTER-PLAN.md     # this file
  draft.tex           # single LaTeX body (~5800 words)
  main.tex            # composition shell: preamble + \input{draft}
  refs.bib            # ~20 APA-7 entries, reusing YM keys where shared
  build.sh            # adapted from Papers/yang-mills/build.sh
  Makefile            # adapted from Papers/yang-mills/Makefile
  index.html          # single-file static HTML (~100 KB target)
```

No subdirectories, no figures (small textual DAG inset or no figure).
Template for future theorem-shorts in Phase D.

## Citation pool

Reusing YM bib keys: `glimm_jaffe_1987`, `reed_simon_1975`,
`mathlib_community_2024`, `moura_ullrich_2021`, `physproof_repo`,
`carneiro_lean4lean_2024`.

New entries needed:
- `folland_1999` — Folland, *Real Analysis*, 2nd ed.
- `rudin_1991` — Rudin, *Functional Analysis*, 2nd ed.
- `riesz_1909` — F. Riesz original paper, Sur les opérations fonctionnelles linéaires
- `markov_1938` — A. A. Markov extension (in Russian; cited via Halmos/Bourbaki)
- `kakutani_1941` — Kakutani's general compact form
- `cybenko_1989` — Approximation by superpositions of a sigmoidal function
- `hornik_1991` — Approximation capabilities of multilayer feedforward networks
- `leshno_lin_pinkus_1993` — Multilayer feedforward networks with a nonpolynomial activation function
- `halmos_1950` — Halmos, *Measure Theory*, for the Jordan decomposition language
- `bogachev_2007` — Bogachev, *Measure Theory*, modern reference
- `hahn_1921` — Hahn decomposition origin
- `jordan_1881` — Jordan's bounded variation paper
- `mischa_yangmills_2026` — companion paper

Total: ~18 entries.

## Lean references to pin at HEAD (verify before drafting)

- `PhysProof/Analysis/Measure/SignedRiesz.lean:1132` — `signed_riesz_representation_exists`
- `PhysProof/Analysis/Measure/SignedRiesz.lean:1178` — `signed_riesz_representation`
- `PhysProof/Analysis/Measure/SignedRiesz.lean:1275` — `signed_riesz_nonzero_measure`
- `PhysProof/Analysis/Measure/SignedRiesz.lean:106` — `bddPosPartSet` (iter-7 starting point)
- `PhysProof/Analysis/Measure/SignedRiesz.lean:159` — `bddPosPart` (sSup of the candidate set)
- `PhysProof/Analysis/Measure/SignedRiesz.lean:1007` — `signedRieszPosMeasure`
- `PhysProof/Analysis/Measure/SignedRiesz.lean:1013` — `signedRieszNegMeasure`
- `PhysProof/Analysis/Measure/SignedRiesz.lean:1038` — `signedRieszMeasure`
- `PhysProof/Analysis/Measure/SignedRiesz.lean:1295-1296` — `assert_no_sorry` guards
- `PhysProof/Axioms/MathLibDebt.lean:215-239` — Cybenko retirement plan

Mathlib references (verified live in `.lake/packages/mathlib`):
- `Mathlib.MeasureTheory.Integral.RieszMarkovKakutani.Real:411` — `Measure.ext_of_integral_eq_on_compactlySupported`
- `Mathlib.MeasureTheory.Measure.Regular:1161` — `Regular.of_sigmaCompactSpace_of_isLocallyFiniteMeasure`
- `Mathlib.Topology.ContinuousMap.CompactlySupported:123` — `CompactlySupportedContinuousMap.continuousMapEquiv`

## Section labels

`\label{sec:intro}`, `\label{sec:statement}`, `\label{sec:proof}`,
`\label{sec:arc}`, `\label{sec:deps}`, `\label{sec:honesty}`,
`\label{sec:limits}`, `\label{sec:conclusion}`.

## HTML conversion

Mirror the YM pillar template (Crimson Pro / Inter / JetBrains Mono;
MathJax CDN; serif body / sans-serif metadata) with a "theorem-short"
subtitle banner replacing the "pillar paper" eyebrow. No 19-node
Figure 1; the structural-DAG inset is a small ASCII / Unicode pipe
diagram in the proof-sketch §3.

Target HTML size: 80-150 KB. Tighter than YM (~300 KB) because no
heavy SVG figure.

## What this paper is not

- Not a Clay-class result. Signed Riesz is a measure-theory workhorse.
- Not a contribution to Mathlib: the proof is in-house, building over
  Mathlib's positive case rather than replacing it. (The §5 deps
  section makes this explicit.)
- Not the full Cybenko retirement: that needs the ReLU discriminatory
  property (`CybenkoLemma1`, in build) on top of signed Riesz. This
  theorem-short discharges the prerequisite, not the headline.

## Pre-drafting verification commands

```bash
grep -rn "signed_riesz_representation\|signed_riesz_nonzero_measure" \
  PhysProof/ | head -20

git log --pretty=format:"%h | %ad | %s" --date=format:"%Y-%m-%d" \
  -- PhysProof/Analysis/Measure/SignedRiesz.lean

ls JOURNAL/session-{408..421}.md
```

All commands run before writing draft.tex.
