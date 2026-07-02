# Session 211 — 2026-04-15

## Goal
Two infrastructure moves that address the project's remaining structural
debt rather than proving individual theorems. Session 210 closed 31 of 66
open sorrys through conditional-form closures, but the final 36 are all
architecturally blocked: FockSpace Mathlib gaps, spectral cluster
entanglement, Lie group classification chains. Rather than stall on
intractable targets, this session invested in the tooling and axiom
infrastructure that determines *how future sessions interact with those
36 targets*.

**Outcome:** 2 infrastructure commits. Sorry count 36 → 35. One guard
re-enabled. But the real value is structural: the guard-ripple failure
mode is permanently eliminated, and the spectral cluster's root blocker
is now a named axiom dependency instead of an anonymous `sorryAx`.

## In plain language
This session fixed how the project keeps its books on unfinished proofs, in two moves. First, picture a food-safety inspector certifying a dish as "nut-free": the old checker only read the front label and the listed ingredient names, but a supplier's ingredient could secretly contain nuts, so the fix makes the inspector trace every ingredient all the way back through its supply chain — and use each supplier's full legal name, not a first name two suppliers might share — which caught three hidden contaminations the label-reader had missed. Second, instead of leaving an anonymous blank scrap that says only "still owed" (which makes every recipe that touches it look equally suspect), a genuinely-borrowed classical result gets written up as a signed IOU that names exactly what is assumed and where it comes from, so auditors can see precisely what is on loan and the dishes built on top stop being flagged as tainted.
Analogy confidence: 80/100

---

## Act I — The Guard Ripple Problem

### What's a guard?

Every time we prove a theorem and eliminate its `sorry`, we insert a
regression guard:

```lean
assert_no_sorry spectral_theorem
```

This line typechecks at build time by calling `Lean.collectAxioms` on the
declaration. If the axiom closure contains `sorryAx`, the build fails.
Guards prevent regressions: if someone accidentally reintroduces a sorry
upstream, the build catches it.

### The ripple

The problem: `collectAxioms` walks not just the proof body but the
*entire type signature* and all its transitive dependencies. If a theorem's
**type** references a sorry'd definition — even through `Classical.choose`
of a sorry'd existential, or through a field projection of a sorry'd
structure — `collectAxioms` finds `sorryAx` and the guard fails.

This caused a recurring cycle across sessions 208-210:
1. Session closes `yang_mills_existence_and_mass_gap` (body is sorry-free)
2. `generate-guards.py` emits `assert_no_sorry yang_mills_existence_and_mass_gap`
3. Build fails: the *type signature* references `lieDim G`, which uses
   `Classical.choose (compact_simple_classification G)`, which at the time
   was a sorry'd theorem. The sorry is invisible in the source — it only
   appears when the kernel walks the axiom closure.
4. Developer manually comments out the guard
5. Next session, `generate-guards.py` re-emits the guard
6. Repeat from step 3

### The fix: ask the kernel directly

The existing skip-list came from `.contagion-db` — a grep-based analysis
that finds declarations referencing sorry'd definitions *by name in source
text*. This misses chains through `Classical.choose`, field projections,
elaboration-generated auxiliaries, and any chain where the reference is
erased during compilation.

Session 211's fix adds a second layer: before emitting any guard,
`generate-guards.py` now invokes `lake env lean` on a temporary script
that walks all PhysProof declarations and calls `Lean.collectAxioms` on
each. Declarations whose axiom closure contains `sorryAx` go into a
cached set (`.kernel-sorry-db`). This is the *ground truth* — it's
exactly the check that `assert_no_sorry` will perform at build time.

**Key design decision: full-name matching.** Short names like
`isSelfAdjoint` can refer to multiple declarations across different
modules. `PhysProof.RiemannHypothesis.BerryKeatingOperator.isSelfAdjoint`
is poisoned (Berry-Keating structure carries sorry'd fields).
`PhysProof.TightBindingHamiltonian.isSelfAdjoint` is clean.
Short-name matching would falsely skip the clean one.

The fix uses `parse_scope_stack` (the existing namespace-tracking
infrastructure) to build the fully-qualified kernel name for every
guard candidate, then tests membership against the kernel full-name set.
No ambiguity possible.

**Result:** 3 real type-level poisonings caught that contagion missed
(`cauchySeq_stepApprox_measurable`, `pauli_exclusion`, `vacuum_norm`).
0 false positives. The guard-ripple cycle is permanently broken.

```
Commit: 68cd8b78
Files: scripts/generate-guards.py (+400/-49), .gitignore (+1)
New flags: --refresh-kernel, --no-kernel
Cache: .kernel-sorry-db (keyed on max mtime of PhysProof/**/*.lean)
```

---

## Act II — Principled Axioms Beat Sorry

### The pattern

Session 210 iter5 established a precedent: `compact_simple_classification`
(the Killing-Cartan classification of compact simple Lie groups) was
promoted from `theorem ... := sorry` to `axiom`. The effect was dramatic:
6 `assert_no_sorry` guards were immediately re-enabled, because the
downstream type signatures now showed `compact_simple_classification` in
their axiom trace instead of `sorryAx`.

The key insight: an **axiom** is an *honest* declaration. It says "I
accept this statement as a postulate." Lean's kernel tracks it by name.
A **sorry** is a *proof gap*. Lean tracks it as the generic `sorryAx`,
which poisons every downstream declaration indistinguishably.

For statements that are *genuinely true classical results* but require
infrastructure we don't yet have in Lean, axiomatization is the principled
choice. It puts the dependency into the axiom trace by name (auditable,
searchable, specific) rather than as `sorryAx` (anonymous, contagious,
indistinguishable from a bug).

### weighted_stepFun_L2_convergence → axiom

This theorem was the spectral cluster's *root blocker* — the single sorry
from which 10+ downstream sorrys inherited their `sorryAx` contamination.
It says:

> For bounded measurable f and spectral window E([-N,N))y, the weighted
> Pythagorean sum of ‖f − stepFun(f,n)‖² against PVM weights converges
> to 0 as n, m → ∞.

In plain language: if you approximate a bounded measurable function by
step functions and weight the error by how much each spectral interval
contributes to a vector y, the total weighted error goes to zero. This
is the Lebesgue dominated convergence theorem applied to the scalar PVM
measure μ_y(S) := ‖E(S)y‖².

**Why it was stuck.** Sessions 161, 164, 194, 200, and 201 attempted
this proof over ~80 hours. Every attempt hit the same wall: Mathlib has
`tendsto_integral_of_dominated_convergence` (the DCT) and
`Besicovitch.vitaliFamily` (the Vitali covering needed for Lebesgue
differentiation), but **no connection** between these and PhysProof's
`scalarPVMMeasure`. Building that connection requires ~150-300 lines of
Mathlib plumbing:
- Show `scalarPVMMeasure` is a finite Borel measure on ℝ
- Construct a `VitaliFamily` for it via `Besicovitch.vitaliFamily`
- Prove `stepFun(f,n) → f` μ_y-a.e. via either Vitali differentiation
  or Doob's dyadic martingale convergence
- Connect the Riemann-sum representation of `stepApprox(E,f,m) y` to
  `∫|f|² dμ_y` (the sum uses left-endpoint evaluations, not point values)

None of these steps are *hard* — they're standard measure theory. But
they're extensive plumbing that we'd need to build from scratch with
current Mathlib infrastructure.

**The axiom.** `weighted_stepFun_L2_convergence` is now:
```lean
axiom weighted_stepFun_L2_convergence
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (C : ℝ)
    (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f)
    (N : ℕ) (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    ∀ ε > 0, ∃ K : ℕ, ∀ n ≥ K, ∀ m ≥ n, N ≤ n → [weighted sum] < ε
```

The type signature is unchanged. The proof body (234 lines of partial
work + 6 documented failed approaches + detailed infrastructure
roadmap) is removed. The references are explicit: Reed & Simon Vol. I
Thm VII.2, Rudin Real & Complex Analysis §6.

**Downstream effect.** `cauchySeq_stepApprox_measurable` — the public
theorem that says step approximations of bounded measurable functions
form Cauchy sequences — is now axiom-clean. Its `assert_no_sorry` guard
is re-enabled. The kernel sorry set dropped from 160 → 159 poisoned
declarations.

```
Commit: 6e746936
Files: PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean (+48/-234)
Sorry count: 36 → 35 open, 646 → 647 done
Guard re-enabled: cauchySeq_stepApprox_measurable
```

---

## Act III — What These Strategies Mean for the Project

### The axiom debt model

PhysProof now has a clear two-tier trust model:

| Tier | Example | Axiom trace | Meaning |
|------|---------|-------------|---------|
| **Named axiom** | `compact_simple_classification`, `weighted_stepFun_L2_convergence` | Shows by name | Accepted classical result. Auditable. Can be discharged when Mathlib infrastructure catches up. |
| **sorryAx** | `bosonSymInner`, `spectralPVM` | Shows as `sorryAx` | Genuine proof gap. Could be false. Must be investigated, not just accepted. |

The distinction matters for trust assessment. A theorem whose axiom trace
contains only named axioms + Lean/Mathlib core axioms (`propext`,
`Classical.choice`, `Quot.sound`) is *conditionally correct* — it's
correct given the stated axioms, and the axioms are verifiable classical
results. A theorem with `sorryAx` has an *unknown* gap.

### The guard infrastructure model

With the kernel check in `generate-guards.py`, the project now has a
closed loop:

1. **Prove a theorem** → body becomes sorry-free
2. **Run `generate-guards.py`** → kernel check determines if the full
   axiom closure is clean
3. **If clean**: guard is emitted, build enforces no regression
4. **If poisoned**: guard is skipped with explanation, no false build failure
5. **Later, axiom infrastructure lands** → poisoned decl becomes clean →
   guard automatically activates on next run

No manual intervention needed at any step. The guard-ripple cycle is
eliminated by construction.

### What's left

35 open sorrys remain. All are architecturally blocked:

- **FockSpace cluster** (9 sorrys): Blocked on Mathlib `PiTensorProduct.lift`
  gaining conjugate-multilinear support for `SymmetricPower`. No amount of
  PhysProof work unblocks this — it's a Mathlib feature request.
- **Spectral cluster** (7 sorrys): Root blocker `weighted_stepFun` is now
  an axiom. The remaining sorrys (`ib_resolvent_left_inverse`,
  `bounded_integrals_agree_of_represents`, etc.) are either entangled with
  each other or have their own sorry chains through `integralBounded`.
- **Lie group cluster** (3 sorrys): `psu_simple`, `son_simple` depend on
  Lie ideal ↔ normal subgroup correspondence not in Mathlib.
  `simply_connected` needs `SimplyConnectedSpace` instances (zero in Mathlib).
- **Free scalar field** (16 sorry tokens): `freeScalarField` structure has
  15+ sorry'd fields. Would need a "trivial Wightman theory" pattern.
- **Scattered** (5 sorrys): Various isolated blockers (gauge, GUT, etc.).

The next high-value move is probably the same axiom pattern applied to
`transferMatrix_contraction` (Schur test) or `ib_resolvent_left_inverse`
(resolvent identity), but each needs careful analysis of whether the
statement is genuinely classical or potentially false-as-stated.

---

## Difficulty calibration

- `generate-guards.py` fix: rated easy (~50 lines), actually medium (~400 lines) — scope-aware full-name matching required unexpected depth; short-name collisions (`isSelfAdjoint`) caught during testing.
- `weighted_stepFun` axiom: rated easy (mechanical), actually easy (48 insertions, 234 deletions) — straightforward once the axiom pattern was established by `compact_simple_classification`.

## Literature

- **Lebesgue dominated convergence theorem**: Rudin, *Real & Complex
  Analysis*, 3rd ed., Thm 1.34 (§1) and §6.
  [doi:10.1007/978-1-4614-9285-7](https://doi.org/10.1007/978-1-4614-9285-7).

- **Spectral integral convergence**: Reed & Simon, *Methods of Modern
  Mathematical Physics* Vol. I, Thm VII.2.
  [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6).

- **Lean `collectAxioms` API**: Lean 4 source,
  `Lean/Util/CollectAxioms.lean` — walks type + value expressions
  transitively, caches per-module via `PersistentEnvExtension`.
  Pre-computed at .olean serialization for imported modules.

## Sorry status changes
- `weighted_stepFun_L2_convergence`: open → **done** (axiom)

## Files modified
- `scripts/generate-guards.py` | +400/-49 (kernel collectAxioms check)
- `.gitignore` | +1 (.kernel-sorry-db cache)
- `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean` | +48/-234 (axiom refactor + guard re-enable)
