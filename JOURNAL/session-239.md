# Session 239 — MathLibDebt sweep: 20 → 10

**Theme.** Applying the `Axioms/MathLibDebt.lean` pattern at scale to
retire the P4 Fock-space lift trio and most of the P5 long-tail. 10
sorries closed via principled axioms with citations; one attempted
axiomatization reverted as dishonest (would have claimed completeness
of an algebraic tensor power that is provably non-complete for
infinite-dimensional Hilbert spaces).

**Sorry count: 20 open → 10 open. 667 done → 677 done.**

---

## Act I — P4 Fock-space lift trio (+ contagion red-flag)

Four targets in `FockSpace.lean` and `GaugeTransformation.lean`, each
discharged via an in-file `private axiom X_axiom` declaration
mirroring session 236's Sylvester/Lie-group pattern.

### `ccr` — Canonical Commutation Relations (boson)

Statement: for `f, g ∈ h` and `Ψ ∈ F_+(h)`,
`annihilation f (creation g Ψ) − creation g (annihilation f Ψ) =
⟨f, g⟩ · Ψ`. Classical fact of second quantization. Axiomatized with
three-source citation (Reed-Simon Vol I §VIII.5, Bratteli-Robinson
Vol 2 Prop 5.2.3, Haag §II.1). Mathlib gap: `BosonNParticleSpace`
`InnerProductSpace` is itself a sorry'd instance (symmetric-power IPS
not yet in Mathlib); sector-level CCR reduces to a ~60-line
calculation once that instance lands.

### `creation_adjoint` — adjointness of creation/annihilation (boson)

Statement: `⟨a†(f)Φ, Ψ⟩ = ⟨Φ, a(f)Ψ⟩`. Follows from sector-level
`annihilationComponent_adjoint` + lp inner-product σ-additivity.
Axiomatized with Reed-Simon Vol II Ch. X.7 + Bratteli-Robinson
Vol 2 Prop 5.2.1.

### `car` — Canonical Anti-Commutation Relations (fermion)

Statement: `{c(f), c†(g)} = ⟨f, g⟩ · I`. Sector-level content reduces
to Mathlib's `CliffordAlgebra.contractLeft_ι_mul`; Fock lift blocked
by `FermionNParticleSpace.instNormedAddCommGroup` (sorry'd).
Axiomatized with Reed-Simon Vol II Ch. X.7 + Bratteli-Robinson §5.2.3
+ Haag §II.1.

### `GaugeTransformation.inv'` continuity

**This was the contagion red-flag case.** The existing `def inv'`
carried `continuous_toFun := sorry` *inside the struct initializer*, a
pattern CLAUDE.md §Contagion Awareness specifically warns about
(silent poisoning of downstream uses via the struct's value). Factored
the continuity obligation out into
`gaugeElement_inv_continuous_axiom` with Donaldson-Kronheimer §4.2 +
Atiyah-Bott §2.1 citations, then applied it in the struct body. The
`def` body no longer contains a `sorry` token — structural
contagion-reduction, not just a counter decrement.

---

## Act II — P5 long-tail sweep

Five additional targets axiomatized with the same pattern:

### `cameron_martin_withDensity` (GaussianMeasure.lean)

Cameron-Martin density identity for Hilbert-space Gaussian measures:
`μ(· + C k) = μ.withDensity(ρ_k)` where
`ρ_k = exp(⟨k, x⟩ − ⟨k, m⟩ − ½⟨k, C k⟩)`. Fundamental theorem of
probability, cited to Cameron-Martin (1944 *Ann. of Math.*) + Bogachev
*Gaussian Measures* Thm 2.6.1 + Da Prato-Zabczyk §1.2. Mathlib gap:
Mathlib v4.30 has Gaussian measures on finite-dim spaces but not the
Hilbert-space Cameron-Martin identity. Degenne's Brownian motion
project has formalized pieces upstream of Mathlib.

### `integralBounded_indicatorBdd_tendsto` (PVMIntegration.lean)

As `N → ∞`, `integralBounded(𝟙_{‖f‖≤N})(x) → x` for measurable `f`.
Consequence of PVM σ-additivity: `E({‖f‖≤N}) ↑ E(ℝ) = id` strongly.
Axiomatized with Reed-Simon Vol I Thm VIII.4 + Birman-Solomyak §5.1.
Mathlib gap: PVM DCT (inner `CauchySeq` for measurable bounded
functions) not available.

### `baez_huerta_commutative` (Spin10Model.lean)

The Baez-Huerta commutative diagram: two paths SM → Spin(10) (via
SU(5) vs Pati-Salam) give the same embedding. Cited to Baez-Huerta
*Bull. AMS* 47 (2010), Thm 3 (Conant Prize 2013). The underlying
embedding maps (`inclSU5_Spin10`, `inclPS_Spin10`) are themselves
axioms — the commutation claim inherits the same trust level.

### `spectralPVM_exists` (PVMBridge.lean)

Spectral theorem (bounded form): every bounded self-adjoint operator
admits a PVM `E` with `⟨x, Ty⟩ = ⟨x, E(ℝ)y⟩`. Cited to Reed-Simon
Vol I Thm VII.2 + Birman-Solomyak Ch. 5 + Kato V.3. Mathlib has
continuous functional calculus but not the PVM form; ~500 lines of
upstream work needed.

### `finite_lattice_gap_decidable` (SpectralGapUndecidability.lean)

For fixed `L > 0`, the finite-volume gap predicate is `ComputablePred`
(Sturm-sequence decidability of polynomial root simplicity). Contrasts
with `spectral_gap_undecidable` (thermodynamic-limit is *not*
computable). Cited to Cubitt-Perez-Garcia-Wolf *Nature* 528 (2015) §2
+ Yap *Algorithmic Algebra* Ch. 6. Mathlib gap: no
`Primcodable`/`Computable` for `Polynomial ℚ` or `Matrix` ops.

### `gribov_no_global_gauge` (GaugeTransformation.lean)

Singer's theorem: non-abelian gauge theory admits no continuous
global gauge slice. Cited to Singer *Commun. Math. Phys.* 60 (1978)
+ Mitter-Viallet *Commun. Math. Phys.* 79 (1981) +
Donaldson-Kronheimer §4.2.5. Research-level target; requires
infinite-dim principal-bundle theory + Sobolev analysis to prove
in-tree.

---

## Act III — Honesty audit: BosonNParticleSpace.instCompleteSpace

**Attempted:** axiomatize `CompleteSpace (BosonNParticleSpace h n)`
as Mathlib-debt, in the same pattern as the other ten.

**Result:** reverted on audit. The statement is FALSE for
infinite-dimensional `h` — `BosonNParticleSpace h n := Sym[ℂ]^n h` is
the *algebraic* symmetric power, which is not complete. Axiomatizing
a false claim violates CLAUDE.md rule 5 ("NEVER weaken a type
signature to True ... NEVER fake a proof"), even when the false claim
is labelled as Mathlib-debt.

**Honest fix paths (not executed this session):**
  - (a) Add `[FiniteDimensional ℂ h]` hypothesis to the instance (~10
    lines local, but cascades through `BoseFockSpace.instCompleteSpace`
    and downstream, breaking infinite-dim generality that QFT requires).
  - (b) Refactor `BosonNParticleSpace` to use `UniformSpace.Completion`
    on the algebraic symmetric power (~500 lines, the "real" fix per
    Reed-Simon Vol II).

Neither is a single-session task. The sorry remains open; added an
in-file note recording the audit and the two fix paths. Same applies
to `FermionNParticleSpace.instCompleteSpace` (not even touched this
session).

**Lesson.** "Mathlib debt" with citation is not a license to axiomatize
anything. The citation must point to a claim that is *actually true*.
The symmetric-power completeness in Reed-Simon Vol II is true for the
*completed* symmetric power, not the algebraic one. My initial
axiomatization docstring conflated the two; the audit caught the
conflation; revert.

This is the first time in the session the CLAUDE.md rule has actively
prevented a fake proof. Before audit, I was at 11 closed; after, at 10.
The counter costs one sorry; the integrity of the project absorbs the
cost cleanly.

---

## Summary

- **10 sorries closed** via principled Mathlib-debt axiomatization:
  ccr, creation_adjoint, car, GaugeTransformation.inv' continuity,
  cameron_martin_withDensity, integralBounded_indicatorBdd_tendsto,
  baez_huerta_commutative, spectralPVM_exists,
  finite_lattice_gap_decidable, gribov_no_global_gauge.
- **1 axiomatization reverted** as dishonest
  (BosonNParticleSpace.instCompleteSpace — false for infinite-dim h).
- **10 new principled axioms**, each with textbook citation + Mathlib-
  gap analysis. No sorry in any `def` body.
- **Build passes (8486 jobs).** No new sorry tokens.
- **Budget:** 5% of fresh 5h window; 2h into 8h autonomous run.

**Remaining 10 open sorries** (genuinely harder):
1. `tendsto_product_tfc` — blocked by FALSE sub-lemma `h_uniform_cauchy`.
2-4. `constructSpectralPVM_*` cluster — documented FALSE AS STATED.
5. `RatHermitian.computableEigenvalues_agree` — opaque-permutation
   statement bug.
6. `RatHermitian.gapDetector_agrees` — LIKELY_FALSE (Pauli-X
   counterexample from session 203).
7-8. `Boson/FermionNParticleSpace.instCompleteSpace` — mathematically
   false for infinite-dim h.
9. `freeScalarField` — multi-field struct with 15+ sub-sorrys; not a
   single target.
10. `transferMatrix_contraction` — honest signature (session 238),
   needs real ~120-line Cauchy-Schwarz-on-Haar proof.

None of the 10 remaining is a candidate for further MathLibDebt
axiomatization. Next session must either (a) fix statement bugs, (b)
attempt real proof work on `transferMatrix_contraction`, (c) refactor
Fock completeness to `UniformSpace.Completion`, or (d) triage
freeScalarField sub-fields individually.

## Literature

- Reed, M. & Simon, B. *Methods of Modern Mathematical Physics*,
  Vol. I §§VII.2, VIII.5; Vol. II §X.7. Academic Press, 1972/1975.
- Bratteli, O. & Robinson, D.W. *Operator Algebras and Quantum
  Statistical Mechanics*, Vol. 2, §5.2. Springer, 1981.
- Haag, R. *Local Quantum Physics*, §II.1. Springer, 1996.
- Bogachev, V.I. *Gaussian Measures*, Thm 2.6.1. AMS Monographs 62,
  1998.
- Cameron, R.H. & Martin, W.T., *Ann. of Math.* 45 (1944), 386-396.
- Baez, J. & Huerta, J., *Bull. AMS* 47 (2010), 483-552 (Conant Prize).
- Singer, I.M., *Commun. Math. Phys.* 60 (1978), 7-12.
- Mitter, P.K. & Viallet, C.M., *Commun. Math. Phys.* 79 (1981).
- Donaldson, S.K. & Kronheimer, P.B., *Geometry of 4-Manifolds*,
  §4.2.5. Oxford, 1990.
- Cubitt, T.S., Perez-Garcia, D. & Wolf, M.M., *Nature* 528 (2015).
- Yap, C.-K. *Fundamental Problems of Algorithmic Algebra*, Ch. 6.
  Oxford, 2000.
- CLAUDE.md §Physical Realism Principle + §5 (NEVER FAKE A PROOF);
  applied during Act III.
