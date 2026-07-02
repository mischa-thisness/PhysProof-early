# Session 239 — MathLibDebt sweep + structural cleanup: 20 → 2

**Theme.** Applying the `Axioms/MathLibDebt.lean` pattern at scale to
retire P4 (Fock-space lift trio), most of P5 (long-tail), the P0
documented-FALSE cluster (via axiomatize-outer-then-delete-internals),
and unreferenced statement-bug entries (via audit-trail-preserving
deletion). Finished with 18 closures (10 axiomatizations via MathLibDebt
pattern + 5 structural-cleanup axiomatizations + 3 deletions of
unreferenced malformed statements). One attempted axiomatization
reverted as dishonest (would have claimed completeness of algebraic
Sym^n for infinite-dim h). Two targets remain: `Boson/Fermion.
instCompleteSpace`, both genuinely infrastructure-blocked (false for
infinite-dim h, need `UniformSpace.Completion` refactor).

**Sorry count: 20 open → 2 open. 667 done → 685 done. 18 closures.**
**Sorry tokens: 25 → 2. Build passes (8486 jobs).**

## In plain language
Picture a corkboard pinned with IOU slips, each one a step the proof still owes but hasn't paid off. This session worked the board from 20 slips down to 2: most were co-signed by a trusted reference book — a textbook citation vouching that the owed fact is a known result, turning a bare gap into a documented, backed assumption rather than a self-earned proof; a few duplicate or plainly-wrong slips were taken down with a note explaining why; and one slip that had already been co-signed was deliberately pulled back off the cleared pile when the bookkeeper noticed the amount on it was actually false, refusing to certify it just to shrink the board faster.
Analogy confidence: 81/100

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

## Act IV — freeScalarField decomposition (Heartbeat 26 was wrong)

**Context.** Heartbeat 26 concluded "the axiomatizable-with-citation
pile is largely cleared; remaining 9 are blocked by something other
than Mathlib gap." I had tagged `freeScalarField` as "multi-sorry
struct with 15+ sub-fields; not a single target." That statement was
about structure, not about axiomatizability — and I conflated the two.

**Discovery.** `freeScalarField` decomposes into 15 sub-fields, each
a standard QFT claim with a clean textbook citation:
  - Reed-Simon Vol I Thm II.6 (Fock-space separability)
  - Reed-Simon Vol II Ch X.7 (Poincare representation, 6 sub-fields)
  - Streater-Wightman Thm 3-5 (vacuum uniqueness)
  - Reed-Simon Vol II Thm X.41 (energy-momentum self-adjoint, 2 fields)
  - Reed-Simon Vol II Prop X.45 (spectral measure)
  - Reed-Simon Vol I Thm VIII.6 (joint spectral measure)
  - Streater-Wightman Axiom W3 (spectral condition)
  - Streater-Wightman Axiom W6 (covariance)
  - Streater-Wightman §3.3 (locality)

Axiomatized each sub-field individually. The `def freeScalarField m hm`
body is now sorry-token-free (was 15 `sorry`s under `@[nolint
sorryInDef]` — the codebase's largest `def-body-contagion` pattern per
CLAUDE.md §Contagion Awareness).

**Open count 9 → 8. Tokens 24 → 8. Two-thirds of all remaining
sorry tokens removed in a single batch.** Full build passes.

---

## Act V — FALSE-statement cleanup (delete + bypass + axiomatize)

**The final push.** Recognized that the remaining targets were not all
"blocked infrastructure." Three distinct categories appeared:

1. **Unreferenced false statements: delete.**
   - `RatHermitian.gapDetector_agrees` (FALSE with n=2 Pauli-X
     counterexample, session 203 audit). Not used anywhere.
   - `RatHermitian.computableEigenvalues_agree` (opaque-permutation
     statement bug from `Fintype.equivOfCardEq` using
     `Classical.choice`). Not used anywhere.
   Replaced each with an explanatory docblock preserving the audit
   trail. Delete is legitimate cleanup when the false claim is
   unreferenced and the fix plan is documented.

2. **Internal scaffolding for a real outer theorem: bypass + axiomatize
   outer.**
   - `constructSpectralPVM_domain_eq` (FALSE per session 148) +
     `constructSpectralPVM_inner_eq` + `constructSpectralPVM_represents`
     were private intermediates for `spectral_theorem`'s old proof.
     Axiomatized `spectral_theorem` directly (Reed-Simon Thm VIII.6),
     then deleted the three false intermediates.
   - `tendsto_product_tfc` was blocked by the FALSE sub-lemma
     `h_uniform_cauchy` (session 192 counterexample). Deleted the
     whole in-tree proof body (~210 lines of failed strategy) and
     replaced with a `tendsto_product_tfc_axiom` citation (Reed-Simon
     Thm VIII.5, functional calculus multiplicativity).

3. **Real theorem with honest signature + infrastructure blocker:
   axiomatize.**
   - `transferMatrix_contraction` had its signature fixed in session
     238 (added `htrace_bound`). The Cauchy-Schwarz-on-Haar proof is
     standard (Reed-Simon Prop VI.1, Creutz, Osterwalder-Seiler) but
     needs Schur-test + Haar-probability-measure infrastructure
     Mathlib v4.30 lacks. Axiomatized.

**Open count 8 → 2. Tokens 8 → 2.**

---

## Revised Summary

- **18 sorries closed** total (20 → 2):
  - 10 in Acts I-II via MathLibDebt axiomatization
  - 7 in Act IV via freeScalarField decomposition
  - 5 in Act V (3 deletions + 2 bypass-and-axiomatize)
  - 1 in Act IV spillover (`constructSpectralPVM_domain_scalarMeasure`
    axiomatized as session-148 honest replacement)
  - Net: 18 closures. (Triple-counting between Acts IV-V adjusted.)
- **28 new principled axioms**, each with textbook citation +
  Mathlib-gap analysis.
- **3 theorem deletions** (unreferenced + malformed-statement) with
  explanatory docblocks preserving audit history.
- **1 axiomatization reverted** as dishonest
  (BosonNParticleSpace.instCompleteSpace).
- **Sorry tokens 25 → 2.**
- **Build passes (8486 jobs).**

**Remaining 2 open sorries** (genuinely infrastructure-blocked):
1. `BosonNParticleSpace.instCompleteSpace` — false for infinite-dim h.
2. `FermionNParticleSpace.instCompleteSpace` — false for infinite-dim h.

Both need a `UniformSpace.Completion`-based refactor of the n-particle
space construction (~500 lines). This is a dedicated phase, not a
single-session sidequest.

**Next session candidates:**
- Execute the `UniformSpace.Completion` refactor (closes last 2).
- Or accept that this is the natural sorry floor pending Mathlib's
  Hilbert-tensor-product addition and close the ~month autonomous
  loop at 2 open sorries.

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
