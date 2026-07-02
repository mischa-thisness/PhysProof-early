# Session 406 — 2026-05-04

## Goal

Iter-5 of the autonomous loop. Continuing the L2 charter-compliance
audit. Iter-4 carry-forward planned: kernel metatheory + Hilbert
sym/ext power placeholders. On inspection, the kernel metatheory
axioms (5 IsDefEq* + typeCheck_sound) are NOT in `mathlibDebtItems`
— they're classified L2 by name-pattern in `axiom-stratification.py`
and live in `Foundations/Metatheory/Soundness.lean` with their own
documented retirement path via `Lean4LeanAdapter.lean`. They're
already charter-aligned in their own file context (preserve as
external-library bridge); no `mathlibDebtItems` update needed.

Pivoted iter-5 to the remaining attackable L2 entries:
SymPower/ExtPower pair + `clebschGordan` + `margolus_levitin` +
`courant_fischer`.

## What we proved

No new theorems. Documentation-only iteration (5th of the audit).

## What we updated

Four L2 retirement plans (covering 5 axioms because SymPower/ExtPower
share a comment block):

1. **`SymmetricPower_normedAddCommGroup_innerProductSpace` +
   `ExteriorPower_normedAddCommGroup_innerProductSpace`** — Layer 8:
   - `Physics/Quantum/HilbertSymmetricPower.lean` +
     `HilbertExteriorPower.lean` (BOTH EXTEND, +~150 LOC each):
     wrapper types in place (s328-329); residual is moving the
     inner-product instance proof from "axiom" to "instance via
     inferInstance" once Gram-determinant identity is exposed at
     wrapper-type level.

2. **`clebschGordan_equivariant_iso_inhabited_axiom`** — Layer 6:
   - `Algebra/LieGroup/WignerDMatrices.lean` (NEW, ~600 LOC):
     SU(2) Wigner D-matrices + Schur orthogonality.
   - `Algebra/LieGroup/ClebschGordan.lean` (NEW, ~400 LOC):
     3j-symbol-based CG coefficient construction.

3. **`margolus_levitin_action_lower_bound_axiom`** — Layer 1 + 4:
   - `Foundations/InformationThermodynamics/MargolusLevitin.lean`
     (EXTEND, +~80 LOC): 50-80 line proof following Margolus-Levitin §2.
     Depends on `stones_theorem_bijection_nontrivial` discharge from L1.

4. **`courant_fischer_intermediate_k_axiom`** — Layer 1:
   - `Analysis/Hermitian/CourantFischerMinMax.lean` (NEW, ~200 LOC,
     collision with `hermitian_eigenvalues₀_continuous` from iter-2):
     induction on k via eigenvectorBasis + orthogonal-complement.

Total iter-5 LOC commitment: ~1,330 LOC across 2 new files + 3
extensions (CourantFischerMinMax counts once due to the collision).

## Cumulative audit progress

| Iter | Axioms updated | New files | Extensions | LOC |
|------|---------------:|----------:|-----------:|----:|
| 2    | 5              | 4         | 2          | ~1,650 |
| 3    | 6              | 5         | 2          | ~6,750 |
| 4    | 6              | 4         | 0          | ~2,400 |
| 5    | 5              | 2         | 3          | ~1,330 |
| **Σ** | **22**        | **15** unique | **7** | **~12,130** |

22/30 = 73% coverage (the 5 IsDefEq* and typeCheck_sound entries
are out-of-scope for this list because they're file-level Soundness
axioms, not in `mathlibDebtItems`). 9/15 charter layers covered
(L1·L2·L3·L6·L7·L8·L9·L11·L12·L15).

## Discoveries

- **Second file collision**: `Analysis/Hermitian/CourantFischerMinMax.lean`
  (NEW, ~200 LOC) is the in-house build target for both
  `hermitian_eigenvalues₀_continuous` (iter-2) AND
  `courant_fischer_intermediate_k_axiom` (iter-5). Building one
  ~200-LOC file retires both axioms. This mirrors iter-4's
  TangentData hub finding: shared infrastructure surfaces as
  collision-on-named-file in the audit data.
- **Kernel metatheory axioms are out-of-scope for mathlibDebtItems.**
  They live in `Soundness.lean` with retirement-via-Lean4Lean
  documented in `Lean4LeanAdapter.lean`. The s397 charter framing
  ("build in-house") doesn't apply because they're not
  PhysProof-internal mathematics — they're Lean kernel metatheorems
  proved upstream in Lean4Lean v4.29. The honest framing is
  "external-library bridge", which the existing Lean4LeanAdapter.lean
  docstring already provides.

## Calibration

Iter-5 took ~22 minutes (back up from iter-4's 18 — the kernel-
metatheory-out-of-scope re-scoping cost ~5 min). The audit pattern
itself remains in muscle memory.

## Session audit

- `lake build PhysProof.Axioms.MathLibDebt`: clean (2546 jobs)
- No code changes, no axiom retirements
- Honest count unchanged

## Literature

- Hall, B.C. *Lie Groups, Lie Algebras, and Representations*, 2nd ed.
  Springer, 2015. Theorem 4.18 (Clebsch-Gordan decomposition for SU(2)).
- Wigner, E.P. *Group Theory and its Application to the Quantum
  Mechanics of Atomic Spectra*. Academic Press, 1959. The Wigner
  3j-symbol construction.
- Racah, G. (1942). Theory of complex spectra II. *Physical Review*,
  62(9-10), 438-462. Racah's formula for 3j-symbols.
- Margolus, N., Levitin, L.B. (1998). The maximum speed of dynamical
  evolution. *Physica D*, 120(1-2), 188-195. arXiv:quant-ph/9710043.
- Bhatia, R. *Matrix Analysis*. Springer, 1997. Theorem III.1.2
  (Courant-Fischer min-max).
- Reed-Simon Vol IV, *Analysis of Operators*. Academic Press, 1978.
  Theorem XIII.1 (min-max for self-adjoint operators).

## In plain language
Picture a workshop that currently runs on a handful of tools borrowed from a neighbor rather than built in-house (the axioms it hasn't yet proved). This session was a planning day, not a building day: no tool was actually forged. Instead, for each borrowed tool the worker pinned up a detailed build order — which raw stock to cut and roughly how many board-feet it would take to make an in-house replacement — and noticed that one planned workbench would let them hand back two borrowed tools at once. By day's end 22 of the 30 borrowed tools had a written build plan on the wall.
Analogy confidence: 84/100

## Open questions

- 8 entries remain in `mathlibDebtItems` after iter-5 (excluding the
  many `Holds.placeholder` frontier-research entries). Those 8 are
  TBD — likely a mix of small ad-hoc Lean engineering items not yet
  surfaced in this audit. Worth a focused iter-6 sweep to enumerate.
- The frontier-research items (`BarrettCraneAmplitudeHolds.placeholder`
  etc., 58 entries) need a separate framing pass: each gets a
  "preserve as research-frontier · literature: arXiv:NNNN.NNNNN"
  marker rather than an in-house build target. Iter-6 or 7
  candidate.
- Two file-collision dependency bonuses observed so far. Worth
  building the aggregator script to surface ALL collisions: the
  audit data is now rich enough that a small JSON-extracting tool
  would produce a useful build-queue topology.

## Strategic carry-forward

1. **Iter-6: enumerate remaining 8 mathlibDebtItems entries.**
   These are likely small or already-retired items hiding in the
   list. Quick scan + audit.

2. **Iter-7+: frontierResearchItems sweep.** 58 L4 placeholders
   need explicit "preserve as research-frontier" markers per
   charter compliance. Pattern-driven (each gets a uniform
   short marker), so could batch 15-20/iteration.

3. **Build the aggregator script.** Now that 22 entries have
   structured `Charter (s397, in-house) retirement plan:` blocks,
   parsing them is tractable. Output: collision report + total
   LOC commitment + per-layer LOC distribution.

## Loop status

Iter-5 closes with 4 audit entries committed. Build clean. 73%
audit coverage achieved. Loop continues per s397 charter.

## Reference

- Commits this session:
  - `b1b47b82` — mathlibDebtItems: charter-aligned plans for 4
    more axioms (iter-5)
- Honest-count delta: 0
- Sorry-db delta: 0
- Build state: clean
