---
name: project_vacuity_a1_gap_closed
description: s581 — the recurring reflexive/trivial-witness vacuity A1-gap is now closed in both honesty surfaces (assert_not_vacuous + detect-vacuous.py)
metadata: 
  node_type: memory
  type: project
  originSessionId: 7f63be09-41d2-4be3-ba96-ba42311ff170
---

**s581** — closed the A1-gap recommended in s573/s574/s579 (reflexive-relation /
`∃x,x=c` vacuities the detectors missed). It was **~80% already built**:
`PhysProof/Util/AssertNotVacuous.lean` already had the compile-time
`assert_not_vacuous` command (`isVacuous` checker) for `True`/`∃_,True`/`∧`, deployed
over 4 capstones in `PhysProof/Targets/CapstoneVacuityAudit.lean`. The honest move was
**extend, not duplicate**.

What was added:
- **`isVacuous` (Lean)**: `reflexiveArgs?` flags `a R a` (`=`/`≤`/`≥`/`↔`/`HEq`/`∣`/`⊆`)
  on *syntactically*-identical sides (NOT `isDefEq` — so `1+1=2` stays safe), plus
  trivial-witness `∃x,x=c`. **GOTCHA: run the reflexive check BEFORE `whnf`** — whnf
  unfolds the `LE.le`/`Dvd.dvd`/`⊆` CLASS PROJECTIONS to concrete impls (`n≤n` →
  `Nat.le n n`), dodging the generic pattern. `Eq`/`Iff`/`HEq` aren't projections so
  survive whnf. Fire-verified (temp `assert_not_vacuous _anv_refl_le` etc. → build
  error); positive controls + the 4 capstone locks still pass.
- **`detect-vacuous.py` (offline census)**: conservative `reflexive_relation` pattern
  (whole conclusion `X R X` only, backref). **Respects `@[nolint synTaut]`** — that tag
  is the author's build-enforced acknowledgment to Mathlib's compile-time tautology
  linter, so the census-twin shouldn't re-flag it; it catches the *un*-acknowledged
  cases. `< / ≠ / ⊂` excluded (those are FALSE on identical sides, not vacuous).

**The detector earned its keep immediately:** the pre-nolint-respect dry-run found a
real masked bug — `clebschGordan_dim_check` (SU2Irreps.lean) stated a vacuous
`(j1+1)(j2+1)=(j1+1)(j2+1)` `@[nolint synTaut]` while its docstring promised the CG
dimension identity. Hardened (s579 vacuous→genuine pattern) to `Σ k∈clebschGordanRange,
spinDim k = spinDim j1 * spinDim j2`, proved via the already-existing
`clebschGordanDecomp`. (`CA_deterministic` is a documented, `_ext`-companioned,
acknowledged tautology — left as-is.)

**Honest scope (don't overclaim):** catches the SYNTACTIC vacuity forms only. The harder
semantic class — floor-witness satisfiability `∃R E, 0<R ∧ 0<E ∧ ∃ΔS, 0≤ΔS ∧ ΔS≤2RE`
(the 4 live HolographicEntropy companions, pending `prop-2026-05-31-001`), and
reflexivity-after-hypothesis-substitution (bousso) — needs semantic reasoning, stays the
job of `detect-conditional-form.py` / manual audit. Also: Mathlib's `synTaut` linter
already covers reflexive `X=X` at compile time; the new value is the `assert_not_vacuous`
capstone-LOCK (can't be nolinted away on a chosen capstone) + census aggregation + the
trivial-witness `∃` form. See [[project_companion_refusal_boundary]],
[[project_vacuous_existential_sorry_trap]], [[project_statement_bugs]].

## Former index line (preserved verbatim at the s646 trim)

- [project_vacuity_a1_gap_closed.md](project_vacuity_a1_gap_closed.md) — **s581** — reflexive/trivial-witness vacuity A1-gap CLOSED in assert_not_vacuous (isVacuous, run reflexive check pre-whnf) + detect-vacuous.py (respects @[nolint synTaut]); found+fixed clebschGordan_dim_check masked vacuity
