/- @dashboard
id: borel_grade_unbounded
label: Unbounded Borel spectral calculus
phase: 1
difficulty: hard
blocks:
blockedBy: borel_grade_calculus, spectral_measure_uniqueness
desc: The unbounded functional calculus f ↦ ∫ f dE for every Borel PVM and every measurable symbol, on the genuine domain {x | ∫ ‖f‖² dμ_x < ∞}. Proves the defining property ⟪y, T_f x⟫ = ∫ f dμ_{y,x} on the domain, self-adjointness for real symbols and every Borel PVM, the operator-form spectral theorem (T = ∫ λ dE with E unique, nontrivial H), the bijection between Borel PVMs and self-adjoint operators (nontrivial H), and both halves of the support equation at Borel grade: a real point is in the spectrum of ∫ λ dE iff every band around it carries spectral mass (the §10 support lemma and its §12 converse, whose product rules T_g T_f ⊆ T_{gf} are exports). Born identified: the all-sets truncation calculus, the clamp calculus, the diagonal models, the Mathlib CFC spelling, the resolvent and the bounded transform are proved to be this same calculus.
relevance: Charter Layer 1's last open unit (s912 PLAN.md Units 0-4). The spectral theorem at Borel grade was an exists-unique statement about a weak tie; this file makes it an operator equation, closes the s902 open item (self-adjointness of pvmUnbOperator) by transfer, and turns the two all-sets tie predicates into one. Its support lemma retires the axiom mathlib_debt_spectralMeasure_vanishes_off_spectrum, discharged at its own statement in ItFromBitBridge.lean (s913).
ref: META/s912-unbounded-scope/PLAN.md, BorelGradeCalculus.lean, SpectralUniqueness.lean
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, §VIII.3 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Ch. 4-5 | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# The unbounded spectral calculus at Borel grade

`∫ f dE` for unbounded measurable `f`, on `{x | ∫ ‖f‖² dμ_x < ∞}`, identified with the
other spellings of `∫ f dE` enumerated in §7–§9 and §11 (the full ledger of spellings,
with what is and is not yet identified, is `META/s913-verify/identify/table.md`).
-/
/- NARRATIVE
The bounded Borel calculus at BorelPVM grade was complete by session 911: an operator for
every bounded measurable symbol, with the sharp bound, the adjoint law and
multiplicativity. What was missing was the unbounded case — the one quantum mechanics
needs, because energy has no ceiling. This file truncates an unbounded symbol to
|f| ≤ n, shows the truncated operators converge on every state whose spectral measure
gives ∫ |f|² a finite value, and takes the limit as the operator. The truncation argument
is the all-sets one of session 902, ported unchanged: its symbol helpers never mention
the PVM. Four identifications do the rest. The limit operator is self-adjoint for every
real symbol and every Borel PVM; the identity symbol recovers every self-adjoint operator
from its unique spectral measure; and the all-sets truncation calculus, the clamp
calculus that the legacy SpectralMeasure structure carries, and the concrete diagonal
models are all proved to be this one operator. One more step closes a gap the library had
carried as an axiom since session 258: if a real number r is not in the spectrum, the
spectral measure puts no mass in a small band around r. On that band the operator moves
every vector by less than a fixed fraction of its length, while the bounded inverse at r
forbids exactly that, so the band is empty. Covering an interval free of spectrum by such
bands shows the spectral measure vanishes there, which is the half of σ(T) = supp(E) the
library had assumed.
-/
/- REFERENCES
[1] Reed, M., Simon, B., "Methods of Modern Mathematical Physics I: Functional
    Analysis", Academic Press (1972), §VIII.3 — the spectral theorem for unbounded
    self-adjoint operators in functional-calculus and projection-valued-measure form.
    doi:10.1016/B978-0-12-585001-8.X5001-6
[2] Schmüdgen, K., "Unbounded Self-adjoint Operators on Hilbert Space",
    Springer GTM 265 (2012), Ch. 4 (spectral integrals of unbounded measurable
    functions, the domain {x | ∫ |f|² d⟨E x, x⟩ < ∞}) and Ch. 5 (the spectral
    theorem). doi:10.1007/978-94-007-4753-1
-/
/-
# The unbounded spectral calculus, at BorelPVM grade

**What this is.** For a `BorelPVM` `E` and a measurable symbol `f : ℝ → ℂ`, bounded or not,
the operator

  `unbOperatorB E f hf : UnboundedOperator H`,  domain `{x | ∫ ‖f‖² dμ_x < ∞}`,

with value the limit of the bounded calculi `offDiagOpB E (symTrunc f n)` of the
truncations `f·1_{|f| ≤ n}`. The domain is the genuine `Integrable ‖f‖² μ_x` — never an
integer-grid second moment (the retired `SpectralTheorem.lean` domain axiom was refuted,
`domain_secondMoment_characterisation_yields_false`).

**What is proved, in order.**

1. *Construction* (§1–§2). The domain is a dense submodule; the truncations are Cauchy
   on it (`norm_offDiagOpB_apply_sq` on the difference plus a tail estimate that holds
   for any measure); the limit is linear and extends the bounded calculus
   (`unbOpB_eq_offDiagOpB`: for bounded `f` the truncation sequence is eventually
   constant).
2. *Defining property* (§3). `⟪y, (∫ f dE) x⟫ = ∫ f dμ_{y,x}` for `x, y ∈ D_f`
   (`inner_unbOpB`), by dominated convergence on each of the four polarisation terms.
   **Both slots must lie in the domain.** With `y ∉ D_f` the four Bochner integrals can
   all be junk `0` while `⟪y, T_f x⟫ ≠ 0`. This design point is kernel-checked: §9b
   exhibits it on `ℓ²` with eigenvalues `2^k`, `f = t²`, `x = e₀`, `y = (2^{-k})_k`
   (`inner_unbOpB_y_offdomain_witness`, `inner_unbOpB_y_arbitrary_false`).
   `RepresentsBW`'s tie quantifies over `D × D` for the same reason.
3. *Spectral theorem, operator form* (§4). `RepresentsBW T hsa E → T = ∫ λ dE`
   (`eq_unbOperatorB_of_representsBW`), hence `∃! E, RepresentsBW T hsa E ∧ T = ∫ λ dE`
   (`spectral_theoremB_operator`, `[Nontrivial H]`, a binder inherited from
   `spectral_theoremB`: on a subsingleton `H` both sides are singletons and the statement
   holds without it). The identification uses less than it takes: only the domain clause
   and the first-moment tie of `RepresentsBW`, never its energy clause or `hsa`
   (`eq_unbOperatorB_of_dom_tie`); consequently `RepresentsBW` is equivalent to those two
   clauses and they force self-adjointness (`representsBW_iff_dom_tie`,
   `isSelfAdjoint_of_dom_tie`, §6).
4. *Self-adjointness* (§5). For a real measurable symbol and **every** Borel PVM,
   `unbOperatorB E f hf` is self-adjoint in the unbounded sense (`D(T) = D(T*)` as sets
   plus value agreement, `UnboundedOperator.IsSelfAdjoint`), not merely symmetric. The
   adjoint-domain half is Fatou: on the band `{|f| ≤ n}` the calculus IS the truncated
   bounded one (`unbOpB_proj_symBddSet`), so `∫ ‖f_n‖² dμ_y ≤ ‖z‖²` uniformly. The
   reality hypothesis is load-bearing for the TRUTH of the statement, not only for its
   proof: at the symbol `t ↦ i t` the calculus is not self-adjoint although its adjoint
   domain is everything (`unbOperatorB_dirac_iIdℂ_not_selfAdjoint`,
   `adjointDomain_dirac_iIdℂ_eq_top`) — the value clause fails, not the domain clause.
5. *Converse and correspondence* (§6). Every Borel PVM is the spectral measure of its own
   `∫ λ dE` (`representsBW_unbOperatorB`), so `E ↦ ∫ λ dE` is a bijection from Borel
   PVMs onto self-adjoint operators (`spectral_correspondenceB`, `[Nontrivial H]`).
6. *Grade bridge* (§7). The all-sets truncation calculus `pvmUnbOperator` of s902 IS
   the Borel calculus of the restriction (`pvmUnbOperator_eq_unbOperatorB`), which closes
   the s902 open item — self-adjointness of `pvmUnbOperator` — by transfer
   (`pvmUnbOperator_isSelfAdjoint`). Transfer runs Borel → all-sets for results; it
   does not run back for PVMs.
7. *Clamp bridge* (§8). The clamp calculus `clampedIntegralUnbounded`, the one the
   legacy all-sets `SpectralMeasure` structure carries through its `represents` field,
   IS `pvmUnbOperator _ idℂ` (`clampedIntegralUnbounded_eq_pvmUnbOperator`). Corollaries:
   the two all-sets tie predicates `PVMRepresentsC` and `PVMRepresentsBorel` are one
   predicate; every legacy `SpectralMeasure T hsa` restricts to THE Borel spectral
   measure of `spectral_theoremB`; the `RepresentsBorel` binder of the Stone `_borel`
   twins is a theorem of the structure; a `SpectralMeasure`-level model exists
   (`SpectralMeasure.ofBorelCalculus`); and the legacy `pvmUnbFunctionalCalculus` does
   not depend on which legacy `SpectralMeasure` is chosen.
8. *Concrete models* (§9). The maximal diagonal operator on ℓ² is the Borel calculus of
   its diagonal PVM (`diagOpMax_eq_unbOperatorB`), with no Nelson and no
   diagonal-specific analysis; so is the bounded diagonal operator on an arbitrary
   Hilbert basis that carries the tree's first `HasMassGap` witness
   (`diagGapOperator_eq_unbOperatorB`), and the bounded diagonal calculus agrees with
   `offDiagOpB` of the diagonal PVM (`diagOnBasis_eq_offDiagOpB`). Every operator carrying
   a legacy `SpectralMeasure` is the Borel calculus of that measure's restriction
   (`eq_unbOperatorB_of_spectralMeasure`, §8), of which both diagonal models are instances.
9. *The support lemma* (§10). A real point `r` of the resolvent set of `∫ λ dE` has a
   band `(r − δ, r + δ)` of spectral projection zero
   (`exists_band_proj_zero_of_mem_resolventSet`): on that band `‖(∫ λ dE − r) x‖ ≤ δ ‖x‖`
   (`norm_unbOpB_idℂ_sub_smul_le_of_band`), while the bounded inverse gives
   `‖x‖ ≤ C ‖(∫ λ dE − r) x‖` (`UnboundedOperator.norm_le_of_mem_resolventSet`), and
   `C δ < 1` forces `x = 0`. A countable subcover (second countability of `ℝ`) then
   empties any interval of resolvent points (`proj_Ioo_eq_zero_of_forall_mem_resolventSet`).
   This is the `supp E ⊆ σ(∫ λ dE)` half of the spectral theorem, and it retires
   `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (ItFromBitBridge), which is
   discharged at its own statement there.
10. *The CFC spelling* (§11). For a bounded self-adjoint `T`, Mathlib's continuous
   functional calculus `g(T)` (`BoundedSelfAdjoint.cfcApply`) is the Borel calculus of the
   RMK spectral PVM of `T` for every bounded continuous real symbol
   (`cfcApply_eq_offDiagOpB_spectralBorelPVM`).
11. *The resolvent and the bounded transform* (§11b). `T.resolvent z` is `∫ (λ − z)⁻¹ dE`
   as an operator equality for every representing PVM and non-real `z`
   (`BoundedTransformLift.resolvent_eq_offDiagOpB_of_representsBW`), and the bounded
   transform `T(1 + T²)^{-1/2}` is `∫ λ/√(1+λ²) dE_T`
   (`BoundedTransformLift.boundedTransformClm_eq_offDiagOpB`).
12. *The converse support lemma* (§12). If a band `(l − ε, l + ε)` has spectral projection
   zero, `l` is in the resolvent set of `∫ λ dE`, inverted by `∫ g dE` with
   `g = (t − l)⁻¹` off the band (`mem_resolventSet_of_proj_Ioo_eq_zero`); with §10 this is
   `σ(∫ λ dE) ∩ ℝ = supp E` (`mem_spectrum_unbOperatorB_idℂ_iff`). The product rules it rests
   on — `T_g (T_f x) = T_{g f} x` and `T_f (T_g y) = T_{f g} y` for bounded `g` and bounded
   products — are exports (`offDiagOpB_unbOpB`, `unbOpB_offDiagOpB`).

**Why "born identified".** Session 906 found `pvmBorelOp` and `offDiagOp` were one
operator built twice on lines that never met; s907, s911 and s912 each found another
unidentified parallel construction. A new spelling of `∫ λ dE` that lands without its
identifications is the fifth. So this file does not introduce `unbOperatorB` without,
in the same module, proving it equal to `pvmUnbOperator`, to `clampedIntegralUnbounded`
(through `pvmUnbOperator`) and to `diagOpMax`. The bounded pair `integralBoundedB` /
`offDiagOpB` is identified in `BorelGradeCalculus.lean` (`integralBoundedB_eq_offDiagOpB`),
as are the Borel-grade sampling operators (`stepApprox_eq_offDiagOpB`). The s913
identification sweep then found one live `UnboundedOperator`-valued spelling the first
landing had missed, `diagGapOperator`, and three bounded-grade packaging gaps (the
operator-level lift at a bounded symbol, the sampling operators, the Mathlib CFC); all
four are now identified here or in `BorelGradeCalculus.lean`. The sweep's two residual
pairs, the resolvent as an operator equality (B19) and the bounded transform (B20), were
closed by the s913 landing-verify identify lens and are §11b here. Outside the table's
scan, whose method keys on signatures that mention spectral data, the resolvent/Gram
family of `PVMBridge.lean` (`resolventAtI`, `gramResolvent`, `gramSqrt`,
`T_comp_gramResolvent_clm`) and `diagResolvent` are not yet identified with `offDiagOpB`;
they follow from §11b and the `offDiagOpB` algebra and are left to a later commit. Two
rows remain chains of rewrites rather than single theorems (A6, the closure of `diagOp`;
B16, `specProj`).

**Placement.** This module's mathematical PhysProof imports are `BorelGradeCalculus`,
`SpectralUniqueness`, `SpectralTheorem`, `ClampedIntegral` and `DiagonalRepresents` (plus
the `Util.AssertPureKernel` guard), none of whose closures reach `StonesTheorem`
(kernel-checked in the s913 verify sweep: the Stones-only names do not resolve here), so
`StonesTheorem.lean` can import it for the Borel-grade Stone port. The Fatou half of the clamp domain (`integrable_sq_of_mem_clampDomain`) is
therefore proved here from below-Stones lemmas rather than borrowed from
`StonesTheorem`'s `integrable_sq_of_bddAbove_clampIntegrals`, which states the same fact
at the restricted measure.

**Honest scope.** This file retires no axiom by itself. Its support lemma (§10) is what the
discharge of `mathlib_debt_spectralMeasure_vanishes_off_spectrum` in `ItFromBitBridge`
consumes, and its converse (§12) is what makes the support predicates there theorems. The
retirement of `stones_theorem_bijection_nontrivial_axiom` (s913) happens in
`StonesTheorem.lean`, which imports this file for the calculus and adds the Borel-grade
Stone port and group-from-generator uniqueness. `spectralPVM_exists_axiom` concludes an
all-sets existential and is out of reach at any grade. Charter Layer 1. Zero sorrys; every
declaration's closure is `propext`, `Classical.choice`, `Quot.sound` (the headline
declarations are pinned below and again in `PhysProof.lean`).
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import PhysProof.Analysis.SpectralTheory.SpectralUniqueness
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import PhysProof.Analysis.UnboundedOperator.DiagonalRepresents
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

open MeasureTheory Filter

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symTrunc_tendsto norm_symTrunc_sub_le_of_ge norm_symTrunc_le symTrunc_conj
  symBddSet symBddSet_measurable symBddSet_monotone symBddSet_iUnion)

/-! ## §1 The domain -/

/-- `μ_{x+y} ≤ 2(μ_x + μ_y)` at Borel grade: the parallelogram law with the `μ_{x−y}`
term dropped, legitimate because these are positive measures. It makes the domain a
submodule. -/
theorem scalarPVMMeasureB_add_le (E : BorelPVM H) (x y : H) :
    scalarPVMMeasureB E (x + y)
      ≤ (2 : ENNReal) • (scalarPVMMeasureB E x + scalarPVMMeasureB E y) := by
  rw [← scalarPVMMeasureB_parallelogram_measure E x y]
  exact Measure.le_add_right le_rfl

/-- The zero state has the zero scalar spectral measure. -/
theorem scalarPVMMeasureB_zero_state (E : BorelPVM H) :
    scalarPVMMeasureB E (0 : H) = 0 := by
  have h := scalarPVMMeasureB_smul_measure E 0 (0 : H)
  simpa using h

/-- **The domain of `∫ f dE`**: the states whose scalar spectral measure gives `‖f‖²` a
finite integral. -/
noncomputable def unbDomainB (E : BorelPVM H) (f : ℝ → ℂ) : Submodule ℂ H where
  carrier := {x : H | Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)}
  zero_mem' := by
    show Integrable _ (scalarPVMMeasureB E 0)
    rw [scalarPVMMeasureB_zero_state]
    exact integrable_zero_measure
  add_mem' := by
    intro x y hx hy
    show Integrable _ (scalarPVMMeasureB E (x + y))
    refine Integrable.mono_measure ?_ (scalarPVMMeasureB_add_le E x y)
    exact (hx.add_measure hy).smul_measure (by simp)
  smul_mem' := by
    intro c x hx
    show Integrable _ (scalarPVMMeasureB E (c • x))
    rw [scalarPVMMeasureB_smul_measure]
    exact hx.smul_measure ENNReal.ofReal_ne_top

theorem mem_unbDomainB (E : BorelPVM H) (f : ℝ → ℂ) (x : H) :
    x ∈ unbDomainB E f ↔ Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=
  Iff.rfl

/-! ## §2 The truncations are Cauchy, and the operator -/

/-- Grade-free: the tail `∫_{|f| > N} ‖f‖²` of an integrable `‖f‖²` vanishes, for any
measure. -/
theorem tendsto_tail_integral_measure (μ : Measure ℝ) (f : ℝ → ℂ)
    (hf : Measurable f) (hint : Integrable (fun t => ‖f t‖ ^ 2) μ) :
    Tendsto
      (fun N : ℕ => ∫ t, ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t ∂μ)
      atTop (nhds 0) := by
  have hmeasN : ∀ N : ℕ, MeasurableSet {s : ℝ | (N : ℝ) < ‖f s‖} := fun N =>
    measurableSet_lt measurable_const hf.norm
  have hAE : ∀ N : ℕ, AEStronglyMeasurable
      (fun t => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t) μ := fun N =>
    ((hf.norm.pow_const 2).indicator (hmeasN N)).aestronglyMeasurable
  have hdom : ∀ N : ℕ, ∀ᵐ t ∂μ,
      ‖({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t‖ ≤ ‖f t‖ ^ 2 := by
    intro N
    refine Eventually.of_forall (fun t => ?_)
    by_cases h : t ∈ {s : ℝ | (N : ℝ) < ‖f s‖}
    · rw [Set.indicator_of_mem h]
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
    · rw [Set.indicator_of_notMem h, norm_zero]
      positivity
  have hlim : ∀ᵐ t ∂μ, Tendsto
      (fun N : ℕ => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
      atTop (nhds 0) := by
    refine Eventually.of_forall (fun t => ?_)
    obtain ⟨N₀, hN₀⟩ := exists_nat_ge ‖f t‖
    refine tendsto_atTop_of_eventually_const (i₀ := N₀) (fun N hN => ?_)
    have : t ∉ {s : ℝ | (N : ℝ) < ‖f s‖} := by
      simp only [Set.mem_setOf_eq, not_lt]
      exact le_trans hN₀ (Nat.cast_le.mpr hN)
    rw [Set.indicator_of_notMem this]
  have := tendsto_integral_of_dominated_convergence (fun t => ‖f t‖ ^ 2) hAE hint hdom hlim
  simpa using this

/-- **The truncations are Cauchy at every state of finite `∫ ‖f‖² dμ_x`.** The isometry
`norm_offDiagOpB_apply_sq` on the difference of two truncations, bounded by the tail.
Uses only `‖symTrunc f n‖ ≤ n` and `∫ ‖f‖² < ∞`; `f` itself may be unbounded. -/
theorem cauchySeq_offDiagOpB_symTrunc (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H)
    (hint : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x)) :
    CauchySeq (fun n : ℕ => (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
      (symTrunc_norm_le f n)) x) := by
  have hmeasN : ∀ N : ℕ, MeasurableSet {s : ℝ | (N : ℝ) < ‖f s‖} := fun N =>
    measurableSet_lt measurable_const hf.norm
  set tail : ℕ → ℝ := fun N =>
    ∫ t, ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t
      ∂(scalarPVMMeasureB E x) with htail
  have htail0 : Tendsto tail atTop (nhds 0) :=
    tendsto_tail_integral_measure _ f hf hint
  refine cauchySeq_of_le_tendsto_0 (fun N => Real.sqrt (tail N)) (fun n m N hn hm => ?_) ?_
  · set Tn := offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)
    set Tm := offDiagOpB E (symTrunc f m) (symTrunc_measurable hf m) (symTrunc_norm_le f m)
    have hmd : Measurable (fun t => symTrunc f n t - symTrunc f m t) :=
      (symTrunc_measurable hf n).sub (symTrunc_measurable hf m)
    have hbd : ∀ t, ‖symTrunc f n t - symTrunc f m t‖ ≤ (n : ℝ) + (m : ℝ) := by
      intro t
      calc ‖symTrunc f n t - symTrunc f m t‖
          ≤ ‖symTrunc f n t‖ + ‖symTrunc f m t‖ := norm_sub_le _ _
        _ ≤ (n : ℝ) + (m : ℝ) := by
            gcongr
            · exact symTrunc_norm_le f n t
            · exact symTrunc_norm_le f m t
    have hsub := offDiagOpB_sub E (symTrunc f n) (symTrunc f m)
      (symTrunc_measurable hf n) (symTrunc_norm_le f n)
      (symTrunc_measurable hf m) (symTrunc_norm_le f m) hmd hbd
    have hsq : ‖Tn x - Tm x‖ ^ 2
        = ∫ t, ‖symTrunc f n t - symTrunc f m t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
      have := norm_offDiagOpB_apply_sq E (fun t => symTrunc f n t - symTrunc f m t) hmd hbd x
      rw [← this, hsub]
      rfl
    have hptwise : ∀ t, ‖symTrunc f n t - symTrunc f m t‖ ^ 2
        ≤ ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t := by
      intro t
      have h := norm_symTrunc_sub_le_of_ge f hn hm t
      by_cases hmem : t ∈ {s : ℝ | (N : ℝ) < ‖f s‖}
      · rw [Set.indicator_of_mem hmem] at h ⊢
        exact pow_le_pow_left₀ (norm_nonneg _) h 2
      · rw [Set.indicator_of_notMem hmem] at h ⊢
        have : ‖symTrunc f n t - symTrunc f m t‖ = 0 := le_antisymm h (norm_nonneg _)
        rw [this]; norm_num
    have hint1 : Integrable (fun t => ‖symTrunc f n t - symTrunc f m t‖ ^ 2)
        (scalarPVMMeasureB E x) := by
      refine (integrable_const (((n : ℝ) + m) ^ 2)).mono'
        ((hmd.norm.pow_const 2).aestronglyMeasurable)
        (Eventually.of_forall (fun t => ?_))
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hbd t) 2
    have hint2 : Integrable
        (fun t => ({s : ℝ | (N : ℝ) < ‖f s‖}.indicator (fun s => ‖f s‖ ^ 2)) t)
        (scalarPVMMeasureB E x) := hint.indicator (hmeasN N)
    have hle : ‖Tn x - Tm x‖ ^ 2 ≤ tail N := by
      rw [hsq, htail]
      exact integral_mono hint1 hint2 hptwise
    rw [dist_eq_norm]
    calc ‖Tn x - Tm x‖ = Real.sqrt (‖Tn x - Tm x‖ ^ 2) := (Real.sqrt_sq (norm_nonneg _)).symm
      _ ≤ Real.sqrt (tail N) := Real.sqrt_le_sqrt hle
  · have : Tendsto (fun N => Real.sqrt (tail N)) atTop (nhds (Real.sqrt 0)) :=
      (Real.continuous_sqrt.tendsto 0).comp htail0
    simpa using this

/-- The value of `∫ f dE` at `x`: the limit of the truncated bounded calculi. Meaningful
on `unbDomainB E f` (`tendsto_unbOpB`); off the domain it is a junk `limUnder`. -/
noncomputable def unbOpB (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (x : H) : H :=
  limUnder atTop (fun n : ℕ => (offDiagOpB E (symTrunc f n)
    (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x)

theorem tendsto_unbOpB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    Tendsto (fun n : ℕ => (offDiagOpB E (symTrunc f n)
      (symTrunc_measurable hf n) (symTrunc_norm_le f n)) x) atTop
      (nhds (unbOpB E f hf x)) := by
  obtain ⟨l, hl⟩ := cauchySeq_tendsto_of_complete (cauchySeq_offDiagOpB_symTrunc E f hf x hx)
  rw [unbOpB, hl.limUnder_eq]
  exact hl

theorem unbOpB_add (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    unbOpB E f hf (x + y) = unbOpB E f hf x + unbOpB E f hf y := by
  have hxy : x + y ∈ unbDomainB E f := (unbDomainB E f).add_mem hx hy
  refine tendsto_nhds_unique (tendsto_unbOpB E f hf hxy) ?_
  have := (tendsto_unbOpB E f hf hx).add (tendsto_unbOpB E f hf hy)
  simpa using this

theorem unbOpB_smul (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (c : ℂ) {x : H} (hx : x ∈ unbDomainB E f) :
    unbOpB E f hf (c • x) = c • unbOpB E f hf x := by
  have hcx : c • x ∈ unbDomainB E f := (unbDomainB E f).smul_mem c hx
  refine tendsto_nhds_unique (tendsto_unbOpB E f hf hcx) ?_
  have := (tendsto_unbOpB E f hf hx).const_smul c
  simpa using this

/-- A bounded symbol has the whole space as domain. -/
theorem mem_unbDomainB_of_bounded (E : BorelPVM H) {f : ℝ → ℂ} {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) : x ∈ unbDomainB E f := by
  refine (integrable_const (C ^ 2)).mono'
    (hf.norm.pow_const 2).aestronglyMeasurable
    (Eventually.of_forall (fun t => ?_))
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) (hb t) 2

/-- **The unbounded calculus extends the bounded one.** For a bounded symbol the
truncation sequence is eventually constant: past `n ≥ C` the truncation IS the symbol. -/
theorem unbOpB_eq_offDiagOpB (E : BorelPVM H) (f : ℝ → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) (x : H) :
    unbOpB E f hf x = (offDiagOpB E f hf hb) x := by
  obtain ⟨N, hN⟩ := exists_nat_ge C
  refine tendsto_nhds_unique
    (tendsto_unbOpB E f hf (mem_unbDomainB_of_bounded E hf hb x)) ?_
  refine tendsto_atTop_of_eventually_const (i₀ := N) (fun n hn => ?_)
  have heq : symTrunc f n = f := by
    funext t
    exact symTrunc_eq_of_le (le_trans (hb t) (le_trans hN (Nat.cast_le.mpr hn)))
  rw [offDiagOpB_congr E heq (symTrunc_measurable hf n) (symTrunc_norm_le f n) hf hb]

/-! ## §3 The defining property -/

/-- On the domain, `f` itself is `μ_x`-integrable (`|f| ≤ 1 + |f|²`). -/
theorem integrable_of_mem_unbDomainB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    Integrable f (scalarPVMMeasureB E x) := by
  have hsq : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) := hx
  have hdom : Integrable (fun t => 1 + ‖f t‖ ^ 2) (scalarPVMMeasureB E x) :=
    (integrable_const (1 : ℝ)).add hsq
  have hnorm : Integrable (fun t => ‖f t‖) (scalarPVMMeasureB E x) := by
    refine hdom.mono' hf.norm.aestronglyMeasurable
      (Eventually.of_forall (fun t => ?_))
    rw [Real.norm_eq_abs, abs_of_nonneg (norm_nonneg _)]
    nlinarith [norm_nonneg (f t), sq_nonneg (‖f t‖ - 1)]
  exact (integrable_norm_iff hf.aestronglyMeasurable).mp hnorm

/-- Truncated diagonal integrals converge on the domain (dominated by `‖f‖`). -/
theorem tendsto_integral_symTruncB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {v : H} (hv : v ∈ unbDomainB E f) :
    Tendsto (fun n : ℕ => ∫ t, symTrunc f n t ∂(scalarPVMMeasureB E v)) atTop
      (nhds (∫ t, f t ∂(scalarPVMMeasureB E v))) := by
  have hint := integrable_of_mem_unbDomainB E f hf hv
  exact tendsto_integral_of_dominated_convergence (fun t => ‖f t‖)
    (fun n => (symTrunc_measurable hf n).aestronglyMeasurable)
    ((integrable_norm_iff hf.aestronglyMeasurable).mpr hint)
    (fun n => Eventually.of_forall (fun t => norm_symTrunc_le f n t))
    (Eventually.of_forall (fun t => symTrunc_tendsto f t))

/-- Truncated off-diagonal integrals converge when BOTH states are in the domain: each of
the four polarisation states `y ± x`, `y ± i x` is in the domain, so each diagonal term
converges by dominated convergence. -/
theorem tendsto_offDiagIntegralB_symTrunc (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    Tendsto (fun n : ℕ => offDiagIntegralB E (symTrunc f n) y x) atTop
      (nhds (offDiagIntegralB E f y x)) := by
  set D := unbDomainB E f
  have h1 := tendsto_integral_symTruncB E f hf (D.add_mem hy hx)
  have h2 := tendsto_integral_symTruncB E f hf (D.sub_mem hy hx)
  have h3 := tendsto_integral_symTruncB E f hf (D.sub_mem hy (D.smul_mem Complex.I hx))
  have h4 := tendsto_integral_symTruncB E f hf (D.add_mem hy (D.smul_mem Complex.I hx))
  simp only [offDiagIntegralB]
  exact (((h1.sub h2).add ((h3.sub h4).mul_const Complex.I)).div_const 4)

/-- **The defining property of the unbounded calculus at Borel grade**:
`⟪y, (∫ f dE) x⟫ = ∫ f dμ_{y,x}` for `x, y ∈ D_f`. Both slots in the domain is
load-bearing; see the module header. -/
theorem inner_unbOpB (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    @inner ℂ H _ y (unbOpB E f hf x) = offDiagIntegralB E f y x := by
  have hL : Tendsto (fun n : ℕ => @inner ℂ H _ y
      ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x)) atTop
      (nhds (@inner ℂ H _ y (unbOpB E f hf x))) :=
    tendsto_const_nhds.inner (tendsto_unbOpB E f hf hx)
  refine tendsto_nhds_unique hL ?_
  simpa only [offDiagOpB_inner] using tendsto_offDiagIntegralB_symTrunc E f hf hx hy

/-- The Born rule for the unbounded calculus: `⟪x, (∫ f dE) x⟫ = ∫ f dμ_x`. -/
theorem inner_unbOpB_self (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {x : H} (hx : x ∈ unbDomainB E f) :
    @inner ℂ H _ x (unbOpB E f hf x) = ∫ t, f t ∂(scalarPVMMeasureB E x) := by
  rw [inner_unbOpB E f hf hx hx, offDiagIntegralB_self]

/-- Symmetry on a real symbol, as a limit of the self-adjoint truncations. -/
theorem unbOpB_symmetric (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t)
    {x y : H} (hx : x ∈ unbDomainB E f) (hy : y ∈ unbDomainB E f) :
    @inner ℂ H _ (unbOpB E f hf x) y = @inner ℂ H _ x (unbOpB E f hf y) := by
  have hstep : ∀ n : ℕ,
      @inner ℂ H _ ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y
      = @inner ℂ H _ x ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) y) := by
    intro n
    have hsa : IsSelfAdjoint (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) :=
      offDiagOpB_isSelfAdjoint E _ (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (symTrunc_conj hreal n)
    have := ContinuousLinearMap.adjoint_inner_left
      (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)) y x
    rw [ContinuousLinearMap.isSelfAdjoint_iff'.mp hsa] at this
    exact this
  have hA : Tendsto (fun n : ℕ => @inner ℂ H _
      ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y) atTop
      (nhds (@inner ℂ H _ (unbOpB E f hf x) y)) :=
    (tendsto_unbOpB E f hf hx).inner tendsto_const_nhds
  have hB : Tendsto (fun n : ℕ => @inner ℂ H _
      ((offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
        (symTrunc_norm_le f n)) x) y) atTop
      (nhds (@inner ℂ H _ x (unbOpB E f hf y))) := by
    simpa only [hstep] using tendsto_const_nhds.inner (tendsto_unbOpB E f hf hy)
  exact tendsto_nhds_unique hA hB

/-! ## Density and packaging -/

/-- The band projections `E({|f| ≤ n})` land in the domain. -/
theorem proj_mem_unbDomainB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) (n : ℕ) (x : H) :
    (E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm x ∈ unbDomainB E f := by
  show Integrable _ (scalarPVMMeasureB E
    ((E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm x))
  rw [scalarPVMMeasureB_proj E x (symBddSet_measurable hf n)]
  refine (integrable_const ((n : ℝ) ^ 2)).mono'
    (hf.norm.pow_const 2).aestronglyMeasurable ?_
  refine (ae_restrict_iff' (symBddSet_measurable hf n)).mpr ?_
  refine Eventually.of_forall (fun t ht => ?_)
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) ht 2

/-- Continuity from below at Borel grade, by the measure route
`‖x − E(A)x‖² = μ_x(Aᶜ)`. -/
theorem tendsto_proj_of_monotone_univB (E : BorelPVM H) {A : ℕ → Set ℝ}
    (hA : ∀ n, MeasurableSet (A n)) (hmono : Monotone A) (hU : (⋃ n, A n) = Set.univ)
    (x : H) :
    Tendsto (fun n => (E.proj (A n) (hA n)).toClm x) atTop (nhds x) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have key : ∀ n, ‖(E.proj (A n) (hA n)).toClm x - x‖
      = Real.sqrt ((scalarPVMMeasureB E x (A n)ᶜ).toReal) := by
    intro n
    rw [scalarPVMMeasureB_apply E x _ (hA n).compl, proj_compl E (hA n) x,
      ENNReal.toReal_ofReal (mul_self_nonneg _), Real.sqrt_mul_self (norm_nonneg _),
      norm_sub_rev]
  simp only [key]
  have hanti : Antitone (fun n => (A n)ᶜ) := fun a b h => Set.compl_subset_compl.mpr (hmono h)
  have hlim := tendsto_measure_iInter_atTop (μ := scalarPVMMeasureB E x)
    (fun n => (hA n).compl.nullMeasurableSet) hanti ⟨0, measure_ne_top _ _⟩
  have hI : (⋂ n, (A n)ᶜ) = ∅ := by
    rw [← Set.compl_iUnion, hU, Set.compl_univ]
  rw [hI, measure_empty] at hlim
  have h2 := (ENNReal.tendsto_toReal ENNReal.zero_ne_top).comp hlim
  have h3 := (Real.continuous_sqrt.tendsto _).comp h2
  simpa [Function.comp_def] using h3

/-- The domain is dense. -/
theorem unbDomainB_dense (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) :
    Dense ((unbDomainB E f : Submodule ℂ H) : Set H) := by
  intro x
  have hlim := tendsto_proj_of_monotone_univB E (symBddSet_measurable hf)
    (symBddSet_monotone f) (symBddSet_iUnion f) x
  exact mem_closure_of_tendsto hlim
    (Eventually.of_forall (fun n => proj_mem_unbDomainB E f hf n x))

/-- **`∫ f dE` as an unbounded operator**, for every Borel PVM and every measurable
symbol. -/
noncomputable def unbOperatorB (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) : UnboundedOperator H where
  domain := unbDomainB E f
  domain_dense := unbDomainB_dense E f hf
  toFun :=
    { toFun := fun x => unbOpB E f hf (x : H)
      map_add' := fun x y => unbOpB_add E f hf x.2 y.2
      map_smul' := fun c x => unbOpB_smul E f hf c x.2 }

#check @unbOperatorB
#check @inner_unbOpB

/-- A bounded symbol's domain is the whole space, as a submodule. -/
theorem unbDomainB_eq_top_of_bounded (E : BorelPVM H) {f : ℝ → ℂ} {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) : unbDomainB E f = ⊤ :=
  Submodule.eq_top_iff'.mpr (mem_unbDomainB_of_bounded E hf hb)

/-- **At a bounded symbol the unbounded calculus IS the bounded one, as operators**: the
`UnboundedOperator` `∫ f dE` is the lift of `offDiagOpB E f` along
`ofContinuousLinearMap`. `unbOpB_eq_offDiagOpB` is the value-level statement; this is
the graph-level one, which the s913 identification sweep found missing at both grades
(the all-sets twin is `pvmUnbOperator_eq_ofContinuousLinearMap`, §7). -/
theorem unbOperatorB_eq_ofContinuousLinearMap (E : BorelPVM H) (f : ℝ → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    unbOperatorB E f hf = UnboundedOperator.ofContinuousLinearMap (offDiagOpB E f hf hb) := by
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, Submodule.mem_top⟩, ?_⟩
    rw [← hxy]
    show (x, offDiagOpB E f hf hb x) = (x, unbOpB E f hf x)
    rw [unbOpB_eq_offDiagOpB E f hf hb x]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, mem_unbDomainB_of_bounded E hf hb x⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E f hf x) = (x, offDiagOpB E f hf hb x)
    rw [unbOpB_eq_offDiagOpB E f hf hb x]

/-! ## §4 The spectral theorem, operator form -/

theorem norm_idℂ_sq (t : ℝ) : ‖idℂ t‖ ^ 2 = t ^ 2 := by
  simp [idℂ, Complex.norm_real, Real.norm_eq_abs, sq_abs]

theorem idℂ_real (t : ℝ) : (starRingEnd ℂ) (idℂ t) = idℂ t := by
  simp [idℂ]

/-- **The domain clause and the first-moment tie pin the operator.** If `D(T)` is exactly
`{x | ∫ λ² dμ_x < ∞}` and `⟪T x, y⟫ = ∫ λ dμ_{x,y}` on `D(T) × D(T)`, then `T = ∫ λ dE`
as unbounded operators (graph equality): the domains agree by `norm_idℂ_sq`, and the
values by density and the defining property. No energy identity and no self-adjointness
hypothesis is used; `eq_unbOperatorB_of_representsBW` is the `RepresentsBW` form, and
`representsBW_iff_dom_tie` (§6) shows the two clauses are all `RepresentsBW` says. -/
theorem eq_unbOperatorB_of_dom_tie (T : UnboundedOperator H) (E : BorelPVM H)
    (hdom : ∀ x : H, x ∈ (T.domain : Set H)
      ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x))
    (htie : ∀ (x y : T.domain),
      @inner ℂ H _ (T.toFun x) (↑y : H)
        = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) :
    T = unbOperatorB E idℂ idℂ_measurable := by
  have hmem : ∀ x : H, x ∈ T.domain ↔ x ∈ unbDomainB E idℂ := by
    intro x
    rw [mem_unbDomainB]
    simp only [norm_idℂ_sq]
    exact hdom x
  have hval : ∀ (x : H) (hx : x ∈ T.domain),
      T.toFun ⟨x, hx⟩ = unbOpB E idℂ idℂ_measurable x := by
    intro x hx
    refine T.domain_dense.eq_of_inner_left ℂ (fun y hy => ?_)
    -- ⟪T x, y⟫ = ∫ λ dμ_{x,y} = ⟪x, T_id y⟫ = ⟪T_id x, y⟫
    have h1 := htie ⟨x, hx⟩ ⟨y, hy⟩
    have h2 := inner_unbOpB E idℂ idℂ_measurable ((hmem y).mp hy) ((hmem x).mp hx)
    have h3 := unbOpB_symmetric E idℂ idℂ_measurable idℂ_real ((hmem x).mp hx) ((hmem y).mp hy)
    rw [h3, h2]
    exact h1
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, (hmem x).mp hx⟩, ?_⟩
    rw [← hxy]
    show (x, unbOpB E idℂ idℂ_measurable x) = (x, T.toFun ⟨x, hx⟩)
    rw [hval x hx]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    refine ⟨⟨x, (hmem x).mpr hx⟩, ?_⟩
    rw [← hxy]
    show (x, T.toFun ⟨x, (hmem x).mpr hx⟩) = (x, unbOpB E idℂ idℂ_measurable x)
    rw [hval x]

/-- **A weak tie pins the operator**: if `E` represents `T` in the `RepresentsBW` sense,
then `T = ∫ λ dE` as unbounded operators (graph equality). The domain clause of the tie
is `∫ λ² dμ_x < ∞`, which is exactly `unbDomainB E idℂ`; values agree by density and the
defining property.

The proof discards the `RepresentsB` energy clause `∫ λ² dμ_x = ‖T x‖²` and never uses
`hsa`, which appears only in the type of `RepresentsBW`: the theorem has more content
than its statement advertises, not less (`eq_unbOperatorB_of_dom_tie` is the form with
only what is used). -/
theorem eq_unbOperatorB_of_representsBW (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (hE : BoundedTransformLift.RepresentsBW T hsa E) :
    T = unbOperatorB E idℂ idℂ_measurable := by
  obtain ⟨⟨hdom, -⟩, htie⟩ := hE
  exact eq_unbOperatorB_of_dom_tie T E hdom htie

/-- **The unbounded spectral theorem in operator form, at Borel grade**: every
self-adjoint `T` is `∫ λ dE(λ)` for a unique Borel PVM `E`. The `[Nontrivial H]` binder
is inherited from `spectral_theoremB`; on a subsingleton `H` every `BorelPVM` and every
operator is unique, so the statement also holds there (the s913 honesty sweep proved the
binder-free form, `META/s913-verify/honesty/lensA_02_nontrivial_inherited.lean`). -/
theorem spectral_theoremB_operator (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    ∃! E : BorelPVM H, BoundedTransformLift.RepresentsBW T hsa E ∧
      T = unbOperatorB E idℂ idℂ_measurable := by
  obtain ⟨E, hE, huniq⟩ := BoundedTransformLift.spectral_theoremB T hsa
  exact ⟨E, ⟨hE, eq_unbOperatorB_of_representsBW T hsa E hE⟩,
    fun E' hE' => huniq E' hE'.1⟩

/-! ### Controls for §4

A positive instance (the hypothesis of the identification is inhabited on every `H`) and
a negative control (the calculus reads the sign that `λ²` erases, so the identification
does not hold for a degenerate reason). -/

/-- POSITIVE INSTANCE: the identity operator IS `∫ λ dδ₁(λ)`, on every `H`. -/
theorem idOp_eq_unbOperatorB_dirac_one :
    UnboundedOperator.idOp (H := H) = unbOperatorB (dirac 1) idℂ idℂ_measurable :=
  eq_unbOperatorB_of_representsBW _ _ _ BoundedTransformLift.representsBW_dirac_one_idOp

/-- NEGATIVE CONTROL: at the mirror Dirac PVM `δ₋₁` the calculus at `idℂ` is NOT the
identity. The two Dirac PVMs at `±1` share every scalar clause that sees only `λ²`
(the s781 finding that broke uniqueness at scalar grade); the unbounded calculus sees the
sign. -/
theorem idOp_ne_unbOperatorB_dirac_neg [Nontrivial H] :
    UnboundedOperator.idOp (H := H) ≠ unbOperatorB (dirac (-1)) idℂ idℂ_measurable := by
  intro h
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  have hxI : x ∈ (UnboundedOperator.idOp (H := H)).domain := by
    simp [UnboundedOperator.idOp, UnboundedOperator.ofContinuousLinearMap]
  have hg : ((x, x) : H × H) ∈ (UnboundedOperator.idOp (H := H)).graph := by
    exact ⟨⟨x, hxI⟩, rfl⟩
  rw [h] at hg
  obtain ⟨⟨z, hz⟩, hzx⟩ := hg
  have hz1 : z = x := congrArg Prod.fst hzx
  have hval : unbOpB (dirac (-1)) idℂ idℂ_measurable z = x := congrArg Prod.snd hzx
  have hin := inner_unbOpB (dirac (-1)) idℂ idℂ_measurable hz hz
  rw [hval, offDiagIntegralB_dirac, hz1] at hin
  have h0 : @inner ℂ H _ x x = 0 := by
    have hm : idℂ (-1) = -1 := by simp [idℂ]
    rw [hm] at hin
    linear_combination hin / 2
  exact hx0 (inner_self_eq_zero.mp h0)

/-- The defining property at the Dirac model, where `D_f = H`: the textbook
`f(a)⟪y, x⟫`. -/
example (a : ℝ) (x y : H) :
    @inner ℂ H _ y (unbOpB (dirac a) idℂ idℂ_measurable x) = (a : ℂ) * @inner ℂ H _ y x := by
  have hD : ∀ v : H, v ∈ unbDomainB (dirac a) idℂ := by
    intro v
    rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
    exact (integrable_dirac (by simp) ).smul_measure ENNReal.ofReal_ne_top
  rw [inner_unbOpB _ _ _ (hD x) (hD y), offDiagIntegralB_dirac]
  rfl

/-! ## §5 Self-adjointness for a real symbol, every Borel PVM -/

/-- On the band `{|f| ≤ n}` the unbounded calculus IS the truncated bounded one. -/
theorem unbOpB_proj_symBddSet (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (n : ℕ)
    (w : H) :
    unbOpB E f hf ((E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm w)
      = offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) w := by
  refine tendsto_nhds_unique (tendsto_unbOpB E f hf (proj_mem_unbDomainB E f hf n w)) ?_
  refine tendsto_atTop_of_eventually_const (i₀ := n) (fun m hm => ?_)
  have hS := symBddSet_measurable hf n
  have hms : Measurable (fun t => (symBddSet f n).indicator (fun _ => (1 : ℂ)) t
      * symTrunc f m t) :=
    (measurable_const.indicator hS).mul (symTrunc_measurable hf m)
  have hbs : ∀ t, ‖(symBddSet f n).indicator (fun _ => (1 : ℂ)) t * symTrunc f m t‖
      ≤ (m : ℝ) := by
    intro t
    by_cases ht : t ∈ symBddSet f n
    · rw [Set.indicator_of_mem ht, one_mul]; exact symTrunc_norm_le f m t
    · rw [Set.indicator_of_notMem ht, zero_mul, norm_zero]; positivity
  have hcomp := offDiagOpB_proj_right_of E (symTrunc f m) (symTrunc_measurable hf m)
    (symTrunc_norm_le f m) hS hms hbs
  have happ := congrArg (fun L : H →L[ℂ] H => L w) hcomp
  simp only [ContinuousLinearMap.comp_apply] at happ
  rw [happ]
  have heq : (fun t => (symBddSet f n).indicator (fun _ => (1 : ℂ)) t * symTrunc f m t)
      = symTrunc f n := by
    funext t
    by_cases ht : t ∈ symBddSet f n
    · have ht' : ‖f t‖ ≤ (n : ℝ) := ht
      rw [Set.indicator_of_mem ht, one_mul,
        symTrunc_eq_of_le (le_trans ht' (Nat.cast_le.mpr hm)), symTrunc_eq_of_le ht']
    · have ht' : ¬ ‖f t‖ ≤ (n : ℝ) := ht
      rw [Set.indicator_of_notMem ht, zero_mul]
      simp [symTrunc, ht']
  rw [offDiagOpB_congr E heq hms hbs (symTrunc_measurable hf n) (symTrunc_norm_le f n)]

/-- **The adjoint domain is contained in the domain**, for a real symbol. If
`⟪y, T_f x⟫ = ⟪z, x⟫` on the domain, then `T_n y = E(A_n) z` on every band, so
`∫ ‖f_n‖² dμ_y ≤ ‖z‖²` uniformly in `n`, and Fatou (`integrable_of_tendsto`) puts
`‖f‖²` in `L¹(μ_y)`. -/
theorem mem_unbDomainB_of_adjoint (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) {y z : H}
    (hz : ∀ x : H, x ∈ unbDomainB E f →
      @inner ℂ H _ y (unbOpB E f hf x) = @inner ℂ H _ z x) :
    y ∈ unbDomainB E f := by
  -- T_n y = E(A_n) z
  have hTn : ∀ n : ℕ, offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
      (symTrunc_norm_le f n) y
      = (E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm z := by
    intro n
    set Tn := offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)
    set P := E.proj (symBddSet f n) (symBddSet_measurable hf n)
    have hsa : IsSelfAdjoint Tn :=
      offDiagOpB_isSelfAdjoint E _ (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (symTrunc_conj hreal n)
    refine ext_inner_right ℂ (fun w => ?_)
    have h1 : @inner ℂ H _ (Tn y) w = @inner ℂ H _ y (Tn w) := by
      have := ContinuousLinearMap.adjoint_inner_left Tn w y
      rw [ContinuousLinearMap.isSelfAdjoint_iff'.mp hsa] at this
      exact this
    rw [h1, ← unbOpB_proj_symBddSet E f hf n w,
      hz _ (proj_mem_unbDomainB E f hf n w), P.self_adjoint]
  have hbound : ∀ n : ℕ, ∫ t, ‖symTrunc f n t‖ ^ 2 ∂(scalarPVMMeasureB E y) ≤ ‖z‖ ^ 2 := by
    intro n
    rw [← norm_offDiagOpB_apply_sq E _ (symTrunc_measurable hf n) (symTrunc_norm_le f n) y,
      hTn n]
    exact pow_le_pow_left₀ (norm_nonneg _)
      (OrthogonalProjection.norm_apply_le _ z) 2
  have hGint : ∀ n : ℕ, Integrable (fun t => ‖symTrunc f n t‖ ^ 2) (scalarPVMMeasureB E y) :=
    fun n => (integrable_const ((n : ℝ) ^ 2)).mono'
      ((symTrunc_measurable hf n).norm.pow_const 2).aestronglyMeasurable
      (Eventually.of_forall fun t => by
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (symTrunc_norm_le f n t) 2)
  refine integrable_of_tendsto (G := fun n t => ‖symTrunc f n t‖ ^ 2) ?_
    (fun n => (hGint n).aestronglyMeasurable) ?_
  · exact Eventually.of_forall fun t =>
      ((continuous_norm.tendsto _).comp (symTrunc_tendsto f t)).pow 2
  · have hle : ∀ n : ℕ, ∫⁻ t, ‖‖symTrunc f n t‖ ^ 2‖ₑ ∂(scalarPVMMeasureB E y)
        ≤ ENNReal.ofReal (‖z‖ ^ 2) := by
      intro n
      rw [← ofReal_integral_norm_eq_lintegral_enorm (hGint n)]
      refine ENNReal.ofReal_le_ofReal ?_
      have : (fun t => ‖‖symTrunc f n t‖ ^ 2‖) = fun t => ‖symTrunc f n t‖ ^ 2 := by
        funext t; rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      rw [this]
      exact hbound n
    exact ne_top_of_le_ne_top ENNReal.ofReal_ne_top
      (Filter.liminf_le_of_frequently_le' (Frequently.of_forall hle))

/-- **The unbounded calculus of a real symbol is self-adjoint**, for every Borel PVM:
`D(T) = D(T*)` as sets and the values agree (`UnboundedOperator.IsSelfAdjoint`), not
merely symmetry. -/
theorem unbOperatorB_isSelfAdjoint (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    (unbOperatorB E f hf).IsSelfAdjoint := by
  set T := unbOperatorB E f hf
  have hsymm : ∀ {x y : H}, x ∈ unbDomainB E f → y ∈ unbDomainB E f →
      @inner ℂ H _ (unbOpB E f hf x) y = @inner ℂ H _ x (unbOpB E f hf y) :=
    fun hx hy => unbOpB_symmetric E f hf hreal hx hy
  refine ⟨?_, ?_⟩
  · ext y
    constructor
    · intro hy
      refine ⟨unbOpB E f hf y, fun x => ?_⟩
      exact (hsymm hy x.2).symm
    · rintro ⟨z, hz⟩
      exact mem_unbDomainB_of_adjoint E f hf hreal (fun x hx => hz ⟨x, hx⟩)
  · intro x hmem
    have hspec := (⟨↑x, hmem⟩ : T.adjointDomain).property.choose_spec
    refine (unbDomainB_dense E f hf).eq_of_inner_left ℂ (fun v hv => ?_)
    rw [← hspec ⟨v, hv⟩]
    exact (hsymm x.2 hv).symm

/-! ### Negative control for §5: the reality hypothesis is load-bearing

At the non-real symbol `t ↦ i t` and the point mass `δ₁`, the calculus is `i · id` on the
whole space. Its adjoint `−i · id` also exists everywhere, so the DOMAIN clause of
self-adjointness holds and it is the VALUE clause that fails. The control therefore shows
`hreal` is needed for the truth of `unbOperatorB_isSelfAdjoint`, not only by its proof
(which uses it through the self-adjointness of the truncations). -/

/-- The non-real symbol `t ↦ i t`. -/
noncomputable def iIdℂ : ℝ → ℂ := fun t => Complex.I * (t : ℂ)

theorem iIdℂ_measurable : Measurable iIdℂ :=
  measurable_const.mul Complex.continuous_ofReal.measurable

/-- `iIdℂ` is not real: the `hreal` hypothesis of `unbOperatorB_isSelfAdjoint` fails. -/
theorem iIdℂ_not_real : ¬ ∀ t, (starRingEnd ℂ) (iIdℂ t) = iIdℂ t := by
  intro h
  have h1 := h 1
  simp [iIdℂ] at h1
  have : (Complex.I : ℂ) = 0 := by
    have h2 : (-Complex.I : ℂ) = Complex.I := by simpa using h1
    linear_combination (-1/2 : ℂ) * h2
  exact Complex.I_ne_zero this

/-- Every state is in the domain at a point mass. -/
theorem mem_unbDomainB_dirac_iIdℂ (a : ℝ) (v : H) : v ∈ unbDomainB (dirac a) iIdℂ := by
  rw [mem_unbDomainB, scalarPVMMeasureB_dirac]
  exact (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top

/-- At `δ₁` the calculus of `iIdℂ` acts as `i · id` in matrix elements. -/
theorem inner_unbOpB_dirac_iIdℂ (v w : H) :
    @inner ℂ H _ w (unbOpB (dirac 1) iIdℂ iIdℂ_measurable v)
      = Complex.I * @inner ℂ H _ w v := by
  rw [inner_unbOpB _ _ _ (mem_unbDomainB_dirac_iIdℂ 1 v) (mem_unbDomainB_dirac_iIdℂ 1 w),
    offDiagIntegralB_dirac]
  simp [iIdℂ]

/-- NEGATIVE CONTROL: with a non-real symbol the Borel calculus is NOT self-adjoint, on
any nontrivial `H`. -/
theorem unbOperatorB_dirac_iIdℂ_not_selfAdjoint [Nontrivial H] :
    ¬ (unbOperatorB (dirac (H := H) 1) iIdℂ iIdℂ_measurable).IsSelfAdjoint := by
  intro hsa
  obtain ⟨x, hx0⟩ := exists_ne (0 : H)
  set T := unbOperatorB (dirac (H := H) 1) iIdℂ iIdℂ_measurable with hT
  have hxdom : x ∈ T.domain := mem_unbDomainB_dirac_iIdℂ 1 x
  have hmem : x ∈ T.adjointDomain := by
    have h := hsa.1
    rw [← SetLike.mem_coe, ← h]
    exact hxdom
  have hval := hsa.2 ⟨x, hxdom⟩ hmem
  have hspec := (⟨x, hmem⟩ : T.adjointDomain).property.choose_spec ⟨x, hxdom⟩
  rw [hval] at hspec
  have hTx : T.toFun ⟨x, hxdom⟩ = unbOpB (dirac 1) iIdℂ iIdℂ_measurable x := rfl
  rw [hTx] at hspec
  have h1 : @inner ℂ H _ x (unbOpB (dirac 1) iIdℂ iIdℂ_measurable x)
      = Complex.I * @inner ℂ H _ x x := inner_unbOpB_dirac_iIdℂ x x
  have h2 : @inner ℂ H _ (unbOpB (dirac 1) iIdℂ iIdℂ_measurable x) x
      = -Complex.I * @inner ℂ H _ x x := by
    rw [← inner_conj_symm, h1, map_mul, Complex.conj_I, inner_conj_symm]
  rw [h1, h2] at hspec
  have h0 : @inner ℂ H _ x x = 0 := by
    have h2I : (2 * Complex.I) * @inner ℂ H _ x x = 0 := by linear_combination hspec
    exact (mul_eq_zero.mp h2I).resolve_left (mul_ne_zero two_ne_zero Complex.I_ne_zero)
  exact hx0 (inner_self_eq_zero.mp h0)

/-- The failure above is the value clause alone: the adjoint domain of the `iIdℂ`
calculus at `δ₁` is all of `H` (`T* = −i · id`). -/
theorem adjointDomain_dirac_iIdℂ_eq_top :
    ((unbOperatorB (dirac (H := H) 1) iIdℂ iIdℂ_measurable).adjointDomain : Set H)
      = Set.univ := by
  ext y
  refine ⟨fun _ => trivial, fun _ => ?_⟩
  refine ⟨(-Complex.I) • y, fun v => ?_⟩
  show @inner ℂ H _ y (unbOpB (dirac 1) iIdℂ iIdℂ_measurable (v : H)) = _
  rw [inner_unbOpB_dirac_iIdℂ, inner_smul_left, map_neg, Complex.conj_I]
  ring

/-! ## §6 The converse, and the spectral correspondence -/

/-- The unbounded isometry `‖T_f x‖² = ∫ ‖f‖² dμ_x` on the domain. -/
theorem norm_unbOpB_sq (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    {x : H} (hx : x ∈ unbDomainB E f) :
    ‖unbOpB E f hf x‖ ^ 2 = ∫ t, ‖f t‖ ^ 2 ∂(scalarPVMMeasureB E x) := by
  have hL : Tendsto (fun n : ℕ => ‖(offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n)
      (symTrunc_norm_le f n)) x‖ ^ 2) atTop (nhds (‖unbOpB E f hf x‖ ^ 2)) :=
    ((continuous_norm.tendsto _).comp (tendsto_unbOpB E f hf hx)).pow 2
  refine tendsto_nhds_unique hL ?_
  simp only [norm_offDiagOpB_apply_sq]
  have hint : Integrable (fun t => ‖f t‖ ^ 2) (scalarPVMMeasureB E x) := hx
  refine tendsto_integral_of_dominated_convergence (fun t => ‖f t‖ ^ 2)
    (fun n => ((symTrunc_measurable hf n).norm.pow_const 2).aestronglyMeasurable) hint
    (fun n => Eventually.of_forall fun t => ?_)
    (Eventually.of_forall fun t => ((continuous_norm.tendsto _).comp (symTrunc_tendsto f t)).pow 2)
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) (norm_symTrunc_le f n t) 2

/-- **Every Borel PVM is the spectral measure of its own `∫ λ dE`.** -/
theorem representsBW_unbOperatorB (E : BorelPVM H) :
    BoundedTransformLift.RepresentsBW (unbOperatorB E idℂ idℂ_measurable)
      (unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real) E := by
  refine ⟨⟨fun x => ?_, fun x => ?_⟩, fun x y => ?_⟩
  · show x ∈ unbDomainB E idℂ ↔ _
    rw [mem_unbDomainB]
    simp only [norm_idℂ_sq]
  · show _ = ‖unbOpB E idℂ idℂ_measurable (x : H)‖ ^ 2
    rw [norm_unbOpB_sq E idℂ idℂ_measurable x.2]
    simp only [norm_idℂ_sq]
  · show @inner ℂ H _ (unbOpB E idℂ idℂ_measurable (x : H)) (y : H) = _
    rw [unbOpB_symmetric E idℂ idℂ_measurable idℂ_real x.2 y.2,
      inner_unbOpB E idℂ idℂ_measurable y.2 x.2]
    rfl

theorem representsBW_of_eq_unbOperatorB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) (h : T = unbOperatorB E idℂ idℂ_measurable) :
    BoundedTransformLift.RepresentsBW T hsa E := by
  subst h
  exact representsBW_unbOperatorB E

/-- **The energy clause of `RepresentsBW` is redundant**: `RepresentsBW T hsa E` holds iff
the domain clause and the first-moment tie do. The energy identity
`∫ λ² dμ_x = ‖T x‖²` is a consequence of the other two (through
`eq_unbOperatorB_of_dom_tie` and the unbounded isometry). The published predicate is
unchanged; this only characterises what it says. -/
theorem representsBW_iff_dom_tie (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : BorelPVM H) :
    BoundedTransformLift.RepresentsBW T hsa E ↔
      ((∀ x : H, x ∈ (T.domain : Set H)
          ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x)) ∧
       ∀ (x y : T.domain),
         @inner ℂ H _ (T.toFun x) (↑y : H)
           = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) := by
  constructor
  · rintro ⟨⟨hdom, -⟩, htie⟩
    exact ⟨hdom, htie⟩
  · rintro ⟨hdom, htie⟩
    exact representsBW_of_eq_unbOperatorB T hsa E (eq_unbOperatorB_of_dom_tie T E hdom htie)

/-- Even `hsa` is a consequence: the domain clause and the tie force self-adjointness. -/
theorem isSelfAdjoint_of_dom_tie (T : UnboundedOperator H) (E : BorelPVM H)
    (hdom : ∀ x : H, x ∈ (T.domain : Set H)
      ↔ Integrable (fun lam : ℝ => lam ^ 2) (scalarPVMMeasureB E x))
    (htie : ∀ (x y : T.domain),
      @inner ℂ H _ (T.toFun x) (↑y : H)
        = offDiagIntegralB E (fun lam => (lam : ℂ)) (↑x : H) (↑y : H)) :
    T.IsSelfAdjoint := by
  rw [eq_unbOperatorB_of_dom_tie T E hdom htie]
  exact unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real

/-- **The spectral correspondence at Borel grade**: `E ↦ ∫ λ dE(λ)` is a bijection from
Borel PVMs onto self-adjoint operators. -/
theorem spectral_correspondenceB [Nontrivial H] :
    Function.Bijective (fun E : BorelPVM H =>
      (⟨unbOperatorB E idℂ idℂ_measurable,
        unbOperatorB_isSelfAdjoint E idℂ idℂ_measurable idℂ_real⟩ :
        {T : UnboundedOperator H // T.IsSelfAdjoint})) := by
  refine ⟨fun E₁ E₂ h => ?_, fun ⟨T, hsa⟩ => ?_⟩
  · have hT := congrArg Subtype.val h
    simp only at hT
    have r₁ := representsBW_unbOperatorB E₁
    have r₂ := representsBW_of_eq_unbOperatorB _
      (unbOperatorB_isSelfAdjoint E₁ idℂ idℂ_measurable idℂ_real) E₂ hT
    exact (BoundedTransformLift.spectral_theoremB _ _).unique r₁ r₂
  · obtain ⟨E, hE, -⟩ := BoundedTransformLift.spectral_theoremB T hsa
    exact ⟨E, Subtype.ext (eq_unbOperatorB_of_representsBW T hsa E hE).symm⟩

#check @spectral_theoremB_operator
#check @spectral_correspondenceB

end BorelPVM

/-! ## §7 Grade bridge: the all-sets truncation calculus is the Borel one -/

namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem scalarPVMMeasure_eq_toBorelPVM (E : ProjectionValuedMeasure H) (x : H) :
    scalarPVMMeasure E x = BorelPVM.scalarPVMMeasureB E.toBorelPVM x := by
  refine Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasure_apply E x S hS, BorelPVM.scalarPVMMeasureB_apply _ x S hS]
  rfl

theorem offDiagIntegral_eq_toBorelPVM (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (x y : H) :
    offDiagIntegral E f x y = BorelPVM.offDiagIntegralB E.toBorelPVM f x y := by
  simp only [offDiagIntegral, BorelPVM.offDiagIntegralB, scalarPVMMeasure_eq_toBorelPVM]

/-- The two bounded Borel calculi agree on restrictions. -/
theorem pvmBorelOp_eq_offDiagOpB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    pvmBorelOp E f hm hb = BorelPVM.offDiagOpB E.toBorelPVM f hm hb :=
  BorelPVM.eq_offDiagOpB_of_inner _ f hm hb _ (fun x y => by
    rw [inner_pvmBorelOp, offDiagIntegral_eq_toBorelPVM])

theorem pvmUnbDomain_eq_unbDomainB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) :
    pvmUnbDomain E f = BorelPVM.unbDomainB E.toBorelPVM f := by
  ext x
  show Integrable _ (scalarPVMMeasure E x) ↔ Integrable _ (BorelPVM.scalarPVMMeasureB _ x)
  rw [scalarPVMMeasure_eq_toBorelPVM]

theorem pvmUnbOp_eq_unbOpB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (x : H) :
    pvmUnbOp E f hf x = BorelPVM.unbOpB E.toBorelPVM f hf x := by
  unfold pvmUnbOp BorelPVM.unbOpB
  simp only [pvmBorelOp_eq_offDiagOpB]

/-- **The all-sets unbounded calculus IS the Borel one of the restriction.** -/
theorem pvmUnbOperator_eq_unbOperatorB (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) :
    pvmUnbOperator E f hf = BorelPVM.unbOperatorB E.toBorelPVM f hf := by
  have hD := pvmUnbDomain_eq_unbDomainB E f
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    have hx' : x ∈ BorelPVM.unbDomainB E.toBorelPVM f := by
      rw [← hD]; exact hx
    refine ⟨⟨x, hx'⟩, ?_⟩
    rw [← hxy]
    show (x, BorelPVM.unbOpB E.toBorelPVM f hf x) = (x, pvmUnbOp E f hf x)
    rw [pvmUnbOp_eq_unbOpB]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    have hx' : x ∈ pvmUnbDomain E f := by
      rw [hD]; exact hx
    refine ⟨⟨x, hx'⟩, ?_⟩
    rw [← hxy]
    show (x, pvmUnbOp E f hf x) = (x, BorelPVM.unbOpB E.toBorelPVM f hf x)
    rw [pvmUnbOp_eq_unbOpB]

/-- **The s902 open item, closed by transfer**: the all-sets truncation calculus of a
real symbol is self-adjoint. -/
theorem pvmUnbOperator_isSelfAdjoint (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf : Measurable f) (hreal : ∀ t, (starRingEnd ℂ) (f t) = f t) :
    (pvmUnbOperator E f hf).IsSelfAdjoint := by
  rw [pvmUnbOperator_eq_unbOperatorB]
  exact BorelPVM.unbOperatorB_isSelfAdjoint _ f hf hreal

/-- The all-sets twin of `BorelPVM.unbOperatorB_eq_ofContinuousLinearMap`: at a bounded
symbol the truncation calculus is the lift of `pvmBorelOp`, by transfer through §7. -/
theorem pvmUnbOperator_eq_ofContinuousLinearMap (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    {C : ℝ} (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    pvmUnbOperator E f hf
      = UnboundedOperator.ofContinuousLinearMap (pvmBorelOp E f hf hb) := by
  rw [pvmUnbOperator_eq_unbOperatorB,
    BorelPVM.unbOperatorB_eq_ofContinuousLinearMap _ f hf hb, pvmBorelOp_eq_offDiagOpB]

/-! ## §8 The clamp bridge: the calculus the legacy `SpectralMeasure` carries

`clampedIntegralUnbounded` is the operator the all-sets `SpectralMeasure.represents`
field is stated over (through `PVMRepresentsC`), and hence the one the Stone `_borel`
twins, `HasMassGap` and `vanishes_off_spectrum` see. It is the third all-sets spelling of
`∫ λ dE`. Below: it IS `pvmUnbOperator _ idℂ`. -/

/-- Each clamp integral is the bounded Borel calculus of the clamp symbol. -/
theorem clampIntegral_eq_pvmBorelOp (E : ProjectionValuedMeasure H) (N : ℕ) :
    clampIntegral E N
      = pvmBorelOp E (clampId N) (clampId_continuous N).measurable (norm_clampId_le N) :=
  (pvmBorelOp_eq_integralBoundedContinuous E (clampId N) (Nat.cast_nonneg N)
    (norm_clampId_le N) (clampId_continuous N) (clampId_bdd N)).symm

theorem norm_clampIntegral_apply_sq (E : ProjectionValuedMeasure H) (N : ℕ) (x : H) :
    ‖clampIntegral E N x‖ ^ 2 = ∫ t, ‖clampId N t‖ ^ 2 ∂(scalarPVMMeasure E x) := by
  rw [clampIntegral_eq_pvmBorelOp, norm_pvmBorelOp_apply_sq]

/-- **Fatou half of the clamp domain**: if the clamp integrals stay bounded at `x`, then
`t ↦ t²` is `μ_x`-integrable. The clamp energies `∫ ‖clampId N‖² dμ_x = ‖clampIntegral E N x‖²`
are bounded by `B²` and converge pointwise to `t²`.

`StonesTheorem.lean`'s `integrable_sq_of_bddAbove_clampIntegrals` states the same fact at
the restricted measure `scalarPVMMeasureB E.toBorelPVM x` (equal to this one by
`scalarPVMMeasure_eq_toBorelPVM`). It is proved again here, from lemmas below
`StonesTheorem`, so that this module stays importable by a Borel-grade Stone port. -/
theorem integrable_sq_of_mem_clampDomain (E : ProjectionValuedMeasure H) {x : H}
    (hx : x ∈ clampDomain E) :
    Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasure E x) := by
  have hbdd : BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖)) := hx
  obtain ⟨B, hB⟩ := hbdd
  have hGint : ∀ N : ℕ, Integrable (fun t => ‖clampId N t‖ ^ 2) (scalarPVMMeasure E x) :=
    fun N => (integrable_const ((N : ℝ) ^ 2)).mono'
      (((clampId_continuous N).measurable.norm.pow_const 2).aestronglyMeasurable)
      (Eventually.of_forall fun t => by
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_le N t) 2)
  refine integrable_of_tendsto (G := fun N t => ‖clampId N t‖ ^ 2) ?_
    (fun N => (hGint N).aestronglyMeasurable) ?_
  · refine Eventually.of_forall fun t => ?_
    refine tendsto_atTop_of_eventually_const (i₀ := ⌈|t|⌉₊) (fun N hN => ?_)
    have habs : |t| ≤ (N : ℝ) := le_trans (Nat.le_ceil _) (Nat.cast_le.mpr hN)
    show ‖clampId N t‖ ^ 2 = t ^ 2
    rw [clampId_of_abs_le N habs, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  · have hle : ∀ N : ℕ, ∫⁻ t, ‖‖clampId N t‖ ^ 2‖ₑ ∂(scalarPVMMeasure E x)
        ≤ ENNReal.ofReal (B ^ 2) := by
      intro N
      rw [← ofReal_integral_norm_eq_lintegral_enorm (hGint N)]
      refine ENNReal.ofReal_le_ofReal ?_
      have : (fun t => ‖‖clampId N t‖ ^ 2‖) = fun t => ‖clampId N t‖ ^ 2 := by
        funext t; rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      rw [this, ← norm_clampIntegral_apply_sq E N x]
      exact pow_le_pow_left₀ (norm_nonneg _) (hB ⟨N, rfl⟩) 2
    exact ne_top_of_le_ne_top ENNReal.ofReal_ne_top
      (Filter.liminf_le_of_frequently_le' (Frequently.of_forall hle))

/-- **The clamp domain is the finite-second-moment domain**, both directions. -/
theorem mem_clampDomain_iff_integrable (E : ProjectionValuedMeasure H) (x : H) :
    x ∈ clampDomain E ↔ Integrable (fun t : ℝ => t ^ 2) (scalarPVMMeasure E x) := by
  constructor
  · exact integrable_sq_of_mem_clampDomain E
  · intro hint
    show BddAbove (Set.range (fun N : ℕ => ‖clampIntegral E N x‖))
    refine ⟨Real.sqrt (∫ t, t ^ 2 ∂(scalarPVMMeasure E x)), ?_⟩
    rintro r ⟨N, rfl⟩
    have hle : ‖clampIntegral E N x‖ ^ 2 ≤ ∫ t, t ^ 2 ∂(scalarPVMMeasure E x) := by
      rw [norm_clampIntegral_apply_sq]
      refine integral_mono ?_ hint (fun t => ?_)
      · refine (integrable_const ((N : ℝ) ^ 2)).mono'
          (((clampId_continuous N).measurable.norm.pow_const 2).aestronglyMeasurable)
          (Eventually.of_forall (fun t => ?_))
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_le N t) 2
      · calc ‖clampId N t‖ ^ 2 ≤ |t| ^ 2 :=
            pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_le_abs N t) 2
          _ = t ^ 2 := sq_abs t
    exact le_trans (le_abs_self _) (Real.abs_le_sqrt hle)

theorem norm_clampId_sub_symTrunc_le (N : ℕ) (t : ℝ) :
    ‖clampId N t - symTrunc idℂ N t‖ ≤ ‖idℂ t‖ := by
  by_cases ht : ‖idℂ t‖ ≤ (N : ℝ)
  · have habs : |t| ≤ (N : ℝ) := by
      simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using ht
    rw [symTrunc_eq_of_le ht, clampId_of_abs_le N habs]
    simp [idℂ]
  · have h0 : symTrunc idℂ N t = 0 := if_neg ht
    rw [h0, sub_zero]
    simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using norm_clampId_le_abs N t

/-- On the domain the clamps converge to the truncation limit: the two approximating
sequences differ by `∫ ‖clampId N − symTrunc idℂ N‖² dμ_x → 0`, dominated by `‖idℂ‖²`
and eventually `0` pointwise. -/
theorem tendsto_clampIntegral_pvmUnbOp (E : ProjectionValuedMeasure H) {x : H}
    (hx : x ∈ pvmUnbDomain E idℂ) :
    Tendsto (fun N : ℕ => clampIntegral E N x) atTop
      (nhds (pvmUnbOp E idℂ idℂ_measurable x)) := by
  have hT := tendsto_pvmUnbOp E idℂ idℂ_measurable hx
  have hint : Integrable (fun t => ‖idℂ t‖ ^ 2) (scalarPVMMeasure E x) := hx
  have hmd : ∀ N : ℕ, Measurable (fun t => clampId N t - symTrunc idℂ N t) := fun N =>
    (clampId_continuous N).measurable.sub (symTrunc_measurable idℂ_measurable N)
  have hbd : ∀ (N : ℕ) (t : ℝ), ‖clampId N t - symTrunc idℂ N t‖ ≤ (N : ℝ) + N :=
    fun N t => (norm_sub_le _ _).trans
      (add_le_add (norm_clampId_le N t) (symTrunc_norm_le idℂ N t))
  have hsq : ∀ N : ℕ, ‖clampIntegral E N x - (pvmBorelOp E (symTrunc idℂ N)
      (symTrunc_measurable idℂ_measurable N) (symTrunc_norm_le idℂ N)) x‖ ^ 2
      = ∫ t, ‖clampId N t - symTrunc idℂ N t‖ ^ 2 ∂(scalarPVMMeasure E x) := by
    intro N
    rw [clampIntegral_eq_pvmBorelOp, ← ContinuousLinearMap.sub_apply,
      ← pvmBorelOp_sub E (clampId N) (symTrunc idℂ N) _ (norm_clampId_le N) _
        (symTrunc_norm_le idℂ N) (hmd N) (hbd N),
      norm_pvmBorelOp_apply_sq]
  have hlim : ∀ᵐ t ∂(scalarPVMMeasure E x), Tendsto
      (fun N : ℕ => ‖clampId N t - symTrunc idℂ N t‖ ^ 2) atTop (nhds 0) := by
    refine Eventually.of_forall (fun t => ?_)
    obtain ⟨N₀, hN₀⟩ := exists_nat_ge ‖idℂ t‖
    refine tendsto_atTop_of_eventually_const (i₀ := N₀) (fun N hN => ?_)
    have ht : ‖idℂ t‖ ≤ (N : ℝ) := le_trans hN₀ (Nat.cast_le.mpr hN)
    have habs : |t| ≤ (N : ℝ) := by
      simpa [idℂ, Complex.norm_real, Real.norm_eq_abs] using ht
    rw [symTrunc_eq_of_le ht, clampId_of_abs_le N habs]
    simp [idℂ]
  have hint0 : Tendsto (fun N : ℕ =>
      ∫ t, ‖clampId N t - symTrunc idℂ N t‖ ^ 2 ∂(scalarPVMMeasure E x)) atTop (nhds 0) := by
    have := tendsto_integral_of_dominated_convergence (fun t => ‖idℂ t‖ ^ 2)
      (fun N => ((hmd N).norm.pow_const 2).aestronglyMeasurable) hint
      (fun N => Eventually.of_forall (fun t => by
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (norm_clampId_sub_symTrunc_le N t) 2))
      hlim
    simpa using this
  have hnorm : Tendsto (fun N : ℕ => ‖clampIntegral E N x - (pvmBorelOp E (symTrunc idℂ N)
      (symTrunc_measurable idℂ_measurable N) (symTrunc_norm_le idℂ N)) x‖) atTop (nhds 0) := by
    have h3 := (Real.continuous_sqrt.tendsto 0).comp hint0
    rw [Real.sqrt_zero] at h3
    refine h3.congr (fun N => ?_)
    simp only [Function.comp_apply]
    rw [← hsq N, Real.sqrt_sq (norm_nonneg _)]
  have hdiff := tendsto_zero_iff_norm_tendsto_zero.mpr hnorm
  simpa using hdiff.add hT

/-- **The clamp calculus IS the truncation calculus at `idℂ`** (hence, by §7, the Borel
calculus of the restriction). -/
theorem clampedIntegralUnbounded_eq_pvmUnbOperator (E : ProjectionValuedMeasure H) :
    clampedIntegralUnbounded E = pvmUnbOperator E idℂ idℂ_measurable := by
  have hD : ∀ x : H, x ∈ clampDomain E ↔ x ∈ pvmUnbDomain E idℂ := by
    intro x
    rw [mem_clampDomain_iff_integrable, mem_pvmUnbDomain]
    simp only [BorelPVM.norm_idℂ_sq]
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    have hx' : x ∈ pvmUnbDomain E idℂ := (hD x).mp hx
    refine ⟨⟨x, hx'⟩, ?_⟩
    rw [← hxy]
    show (x, pvmUnbOp E idℂ idℂ_measurable x) = (x, (clampedIntegralUnbounded E).toFun ⟨x, hx⟩)
    rw [clampedIntegralUnbounded_apply_eq_of_tendsto E x hx (tendsto_clampIntegral_pvmUnbOp E hx')]
  · rintro ⟨⟨x, hx⟩, hxy⟩
    have hx' : x ∈ clampDomain E := (hD x).mpr hx
    refine ⟨⟨x, hx'⟩, ?_⟩
    rw [← hxy]
    show (x, (clampedIntegralUnbounded E).toFun ⟨x, hx'⟩) = (x, pvmUnbOp E idℂ idℂ_measurable x)
    rw [clampedIntegralUnbounded_apply_eq_of_tendsto E x hx' (tendsto_clampIntegral_pvmUnbOp E hx)]

/-- All three all-sets-grade spellings at once: the clamp calculus is the Borel calculus
of the restriction. -/
theorem clampedIntegralUnbounded_eq_unbOperatorB (E : ProjectionValuedMeasure H) :
    clampedIntegralUnbounded E = BorelPVM.unbOperatorB E.toBorelPVM idℂ idℂ_measurable :=
  (clampedIntegralUnbounded_eq_pvmUnbOperator E).trans
    (pvmUnbOperator_eq_unbOperatorB E idℂ idℂ_measurable)

end ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **The two all-sets representing predicates are one predicate.** -/
theorem pvmRepresentsC_iff_pvmRepresentsBorel (T : UnboundedOperator H)
    (pvm : ProjectionValuedMeasure H) :
    PVMRepresentsC T pvm ↔ PVMRepresentsBorel T pvm := by
  unfold PVMRepresentsC PVMRepresentsBorel
  rw [ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator]

/-- A weak-form tie with a genuine operator pins the operator (graph equality). -/
theorem eq_of_pvmRepresentsBorel (T : UnboundedOperator H) (pvm : ProjectionValuedMeasure H)
    (h : PVMRepresentsBorel T pvm) :
    T = pvm.pvmUnbOperator idℂ idℂ_measurable := by
  obtain ⟨hdom, hval⟩ := h
  have hmem : ∀ x : H, x ∈ T.domain ↔ x ∈ (pvm.pvmUnbOperator idℂ idℂ_measurable).domain :=
    fun x => by rw [← SetLike.mem_coe, hdom]; rfl
  have hv : ∀ (x : H) (hx : x ∈ T.domain), T.toFun ⟨x, hx⟩
      = (pvm.pvmUnbOperator idℂ idℂ_measurable).toFun ⟨x, (hmem x).mp hx⟩ :=
    fun x hx => ext_inner_right ℂ (fun y => hval x hx ((hmem x).mp hx) y)
  apply UnboundedOperator.ext
  ext ⟨a, b⟩
  constructor
  · rintro ⟨⟨x, hx⟩, hxy⟩
    exact ⟨⟨x, (hmem x).mp hx⟩, by rw [← hxy, hv x hx]⟩
  · rintro ⟨⟨x, hx⟩, hxy⟩
    exact ⟨⟨x, (hmem x).mpr hx⟩, by rw [← hxy, hv x ((hmem x).mpr hx)]⟩

/-- **Every legacy all-sets `SpectralMeasure` restricts to a `RepresentsBW` witness.** -/
theorem SpectralMeasure.representsBW_toBorelPVM (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) :
    BoundedTransformLift.RepresentsBW T hsa E.pvm.toBorelPVM := by
  have hB := (pvmRepresentsC_iff_pvmRepresentsBorel T E.pvm).mp E.represents
  have hT := (eq_of_pvmRepresentsBorel T E.pvm hB).trans
    (ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB E.pvm idℂ idℂ_measurable)
  exact BorelPVM.representsBW_of_eq_unbOperatorB T hsa _ hT

/-- **Every operator carrying a legacy `SpectralMeasure` is the Borel calculus of that
measure's restriction.** The composition of `representsBW_toBorelPVM` with
`eq_unbOperatorB_of_representsBW`, exported by name: the s913 identification sweep found a
live spelling (`diagGapOperator`, §9) that was an instance of this mechanism but had never
been identified, because the mechanism existed only as an internal step. -/
theorem eq_unbOperatorB_of_spectralMeasure (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) :
    T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW T hsa _
    (SpectralMeasure.representsBW_toBorelPVM T hsa E)

/-- ...hence the legacy structure's PVM is pinned: it restricts to THE Borel spectral
measure of `spectral_theoremB`. -/
theorem SpectralMeasure.toBorelPVM_eq_lift (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] (E : SpectralMeasure T hsa) :
    E.pvm.toBorelPVM = BoundedTransformLift.spectralBorelPVMUnbounded T hsa :=
  (BoundedTransformLift.spectral_theoremB T hsa).unique
    (SpectralMeasure.representsBW_toBorelPVM T hsa E)
    (BoundedTransformLift.representsBW_lift T hsa)

/-- **The `SpectralMeasure`-level model**: every all-sets PVM is a legacy spectral measure
of its own truncation calculus. `SpectralTheorem.lean` recorded this as unavailable until
`pvmUnbOperator` was known to be self-adjoint (the s902 open item, closed in §7) and a
clamp tie existed for it (§8). -/
noncomputable def SpectralMeasure.ofBorelCalculus (E : ProjectionValuedMeasure H) :
    SpectralMeasure (E.pvmUnbOperator idℂ idℂ_measurable)
      (ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint E idℂ idℂ_measurable
        BorelPVM.idℂ_real) :=
  ⟨E, (pvmRepresentsC_iff_pvmRepresentsBorel _ E).mpr (pvmRepresentsBorel_self E)⟩

/-- The model carries the PVM it was built from. -/
theorem SpectralMeasure.ofBorelCalculus_pvm (E : ProjectionValuedMeasure H) :
    (SpectralMeasure.ofBorelCalculus E).pvm = E := rfl

/-- **The `RepresentsBorel` binder of the Stone `_borel` twins is a theorem of the
structure**: every `SpectralMeasure` satisfies it. Dropping that binder from published
signatures is a statement change and is not done here. -/
theorem SpectralMeasure.representsBorel_of_structure (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) : E.RepresentsBorel T hsa :=
  (pvmRepresentsC_iff_pvmRepresentsBorel T E.pvm).mp E.represents

/-- The legacy functional calculus of a `SpectralMeasure` is the Borel calculus of the
restriction of its PVM. -/
theorem pvmUnbFunctionalCalculus_eq_unbOperatorB (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (f : ℝ → ℂ) (hf : Measurable f) :
    pvmUnbFunctionalCalculus T hsa E f hf = BorelPVM.unbOperatorB E.pvm.toBorelPVM f hf :=
  ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB E.pvm f hf

/-- **The legacy functional calculus does not depend on the legacy structure chosen**: for
every `SpectralMeasure` of `T` it is the Borel calculus of THE spectral measure of `T`. -/
theorem pvmUnbFunctionalCalculus_eq_lift (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] (E : SpectralMeasure T hsa) (f : ℝ → ℂ) (hf : Measurable f) :
    pvmUnbFunctionalCalculus T hsa E f hf
      = BorelPVM.unbOperatorB (BoundedTransformLift.spectralBorelPVMUnbounded T hsa) f hf := by
  rw [pvmUnbFunctionalCalculus_eq_unbOperatorB, SpectralMeasure.toBorelPVM_eq_lift T hsa E]

#check @ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator
#check @SpectralMeasure.toBorelPVM_eq_lift

/-! ## §9 The concrete model: the maximal diagonal operator on ℓ² -/

open UnboundedOperator in
/-- POSITIVE CONTROL for §8: the hypothesis of the restriction theorem is inhabited by an
UNBOUNDED operator — the maximal diagonal operator, whose legacy `SpectralMeasure` is the
clamp tie proved in `DiagonalRepresents`. -/
theorem diagOpMax_representsBW (lam : ℕ → ℝ) (hsa : (diagOpMax lam).IsSelfAdjoint) :
    BoundedTransformLift.RepresentsBW (diagOpMax lam) hsa
      (diagPVM stdHilbertBasis lam).toBorelPVM :=
  SpectralMeasure.representsBW_toBorelPVM _ hsa (diagOpMaxSpectralMeasure lam hsa)

open UnboundedOperator in
/-- **The diagonal model is the Borel calculus of its diagonal PVM**: by restriction and
identification, with no Nelson theorem and no diagonal-specific analysis. -/
theorem diagOpMax_eq_unbOperatorB (lam : ℕ → ℝ) :
    diagOpMax lam
      = BorelPVM.unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW _ (diagOpMax_isSelfAdjoint_direct lam) _
    (diagOpMax_representsBW lam (diagOpMax_isSelfAdjoint_direct lam))

open UnboundedOperator in
/-- POSITIVE CONTROL for §9, ported from the Mac seat (commit 6f4e0e1d2, 2026-09-27), where it closed
`DiagonalRepresents.lean`: the representation witness is inhabited by an operator with a
PROPER domain. At the symbol `n ↦ n` the maximal diagonal operator carries the
`RepresentsBW` tie and its domain is not all of `ℓ²`, so the model the identification is
exhibited on is unbounded in the kernel's sense, not only in this section's prose. -/
example : BoundedTransformLift.RepresentsBW
    (diagOpMax (fun n : ℕ => (n : ℝ)))
    (diagOpMax_isSelfAdjoint_direct (fun n : ℕ => (n : ℝ)))
    (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM ∧
    (diagOpMax (fun n : ℕ => (n : ℝ))).domain ≠ ⊤ :=
  ⟨diagOpMax_representsBW _ (diagOpMax_isSelfAdjoint_direct _),
    diagOpMax_natCast_domain_ne_top⟩

open UnboundedOperator in
/-- The Mac seat's name for `diagOpMax_representsBW`: same statement, same proof term, declared
there in `DiagonalRepresents.lean` (commit 6f4e0e1d2, 2026-09-27) and public under this name
on the Mac line since then; the two lines were merged on 2026-10-05. Kept as an alias so the name keeps resolving;
`diagOpMax_representsBW` is the declaration the rest of the library uses. -/
theorem diag_representsBW (lam : ℕ → ℝ) (hsa : (diagOpMax lam).IsSelfAdjoint) :
    BoundedTransformLift.RepresentsBW (diagOpMax lam) hsa
      (diagPVM stdHilbertBasis lam).toBorelPVM :=
  diagOpMax_representsBW lam hsa

section DiagonalOnBasis

variable {ι : Type*} [Nonempty ι]

open UnboundedOperator in
/-- **The operator behind the tree's first `HasMassGap` witness is the Borel calculus of
its diagonal PVM.** `diagGapOperator` (`DiagonalMassGap.lean`) is the bounded diagonal
operator of a real symbol on an arbitrary Hilbert basis, packaged with the legacy
`SpectralMeasure` `diagSpectralMeasure` that `diagPVM_hasMassGap` / `hasMassGap_exists`
consume. It was a live spelling of `∫ λ dE` that the first s913 landing did not identify
(the s913 identify lens, finding DIAG-01); it is an instance of
`eq_unbOperatorB_of_spectralMeasure` (§8). -/
theorem diagGapOperator_eq_unbOperatorB (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) :
    diagGapOperator b lam M hM
      = BorelPVM.unbOperatorB (diagPVM b lam).toBorelPVM idℂ idℂ_measurable :=
  eq_unbOperatorB_of_spectralMeasure _ _ (diagSpectralMeasure b lam M hM)

open UnboundedOperator ProjectionValuedMeasure in
/-- The bounded diagonal calculus on a Hilbert basis agrees with the Borel calculus of the
diagonal PVM, for continuous bounded symbols. Before s913 only the
`integralBoundedContinuous` spelling was tied to `diagOnBasis`
(`integralBoundedContinuous_diagPVM`); this closes the chain to `offDiagOpB`. -/
theorem diagOnBasis_eq_offDiagOpB (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) (f : ℝ → ℂ)
    (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C) (hfc : Continuous f) :
    diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i))
      = BorelPVM.offDiagOpB (diagPVM b lam).toBorelPVM f hfc.measurable hf := by
  rw [← integralBoundedContinuous_diagPVM b lam f C hf hfc,
    ← pvmBorelOp_eq_integralBoundedContinuous (diagPVM b lam) f hC hf hfc ⟨C, hf⟩,
    pvmBorelOp_eq_offDiagOpB]

end DiagonalOnBasis

/-! ## §9b Negative control for §3: both slots must lie in the domain

`inner_unbOpB` asks for `x, y ∈ D_f`. Dropping `y ∈ D_f` makes it false, witnessed on
`ℓ²(ℕ, ℂ)` with eigenvalues `λ_k = 2^k`, the unbounded symbol `f = t²`, `x = e₀`
(`μ_x = δ₁`, so `x ∈ D_f` and `T_f x = e₀`) and `y = (2^{-k})_k ∉ D_f`: then
`⟪y, T_f x⟫ = 1`, while every polarisation state `y + c x` has an infinite first moment
of `f`, so all four Bochner integrals in `offDiagIntegralB` are the junk `0`. The
mechanism: `y` has a component along `x` (that is what makes `⟪y, T_f x⟫ ≠ 0`) and its
tail carries the infinite moment. -/

namespace BothSlotsControl

open UnboundedOperator BorelPVM

/-- Eigenvalues `2^k`. -/
noncomputable def lamC : ℕ → ℝ := fun k => (2 : ℝ) ^ k

theorem lamC_zero : lamC 0 = 1 := pow_zero 2

/-- The Borel PVM: restriction of the diagonal PVM. -/
noncomputable abbrev EC : BorelPVM DiagH := (diagPVM stdHilbertBasis lamC).toBorelPVM

/-- The unbounded symbol `t ↦ t²`. -/
noncomputable def fsq : ℝ → ℂ := fun t => ((t : ℂ)) ^ 2

theorem fsq_measurable : Measurable fsq := (Complex.continuous_ofReal.pow 2).measurable

/-- `x = e₀`. -/
noncomputable def x0 : DiagH := lp.single 2 0 (1 : ℂ)

theorem x0_apply_zero : x0 0 = 1 := lp.single_apply_self 2 0 1
theorem x0_apply_ne {k : ℕ} (hk : k ≠ 0) : x0 k = 0 := lp.single_apply_ne 2 0 1 hk
theorem norm_x0 : ‖x0‖ = 1 := by
  rw [x0, lp.norm_single (by norm_num)]; simp

theorem y_memℓp : Memℓp (fun k : ℕ => ((((1 / 2 : ℝ) ^ k : ℝ)) : ℂ)) 2 := by
  rw [memℓp_gen_iff (by simp)]
  have h2 : ((2 : ENNReal).toReal) = (2 : ℝ) := by simp
  simp only [h2]
  have : (fun k : ℕ => ‖((((1 / 2 : ℝ) ^ k : ℝ)) : ℂ)‖ ^ (2 : ℝ))
      = fun k : ℕ => (1 / 4 : ℝ) ^ k := by
    funext k
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity), Real.rpow_two,
      ← pow_mul, mul_comm, pow_mul]
    norm_num
  rw [this]
  exact summable_geometric_of_lt_one (by norm_num) (by norm_num)

/-- `y = (2^{-k})_k`. -/
noncomputable def yC : DiagH := ⟨fun k => ((((1 / 2 : ℝ) ^ k : ℝ)) : ℂ), y_memℓp⟩

@[simp] theorem yC_apply (k : ℕ) : yC k = ((((1 / 2 : ℝ) ^ k : ℝ)) : ℂ) := rfl

theorem EC_proj_apply (S : Set ℝ) (hS : MeasurableSet S) (v : DiagH) (k : ℕ) :
    ((EC.proj S hS).toClm v) k = indSymbol lamC S k * v k := by
  have h := diagProj_repr_apply stdHilbertBasis lamC S v k
  exact h

theorem EC_proj_x0 (S : Set ℝ) (hS : MeasurableSet S) :
    (EC.proj S hS).toClm x0 = indSymbol lamC S 0 • x0 := by
  apply lp.ext
  funext k
  rw [EC_proj_apply, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
  by_cases hk : k = 0
  · subst hk; rfl
  · rw [x0_apply_ne hk, mul_zero, mul_zero]

/-- `μ_{e₀} = δ₁`. -/
theorem scalarPVMMeasureB_EC_x0 : scalarPVMMeasureB EC x0 = Measure.dirac 1 := by
  refine Measure.ext (fun S hS => ?_)
  rw [scalarPVMMeasureB_apply EC x0 S hS, EC_proj_x0, norm_smul, norm_x0, mul_one,
    Measure.dirac_apply' 1 hS]
  by_cases h : (1 : ℝ) ∈ S
  · rw [indSymbol_apply_mem (by rw [lamC_zero]; exact h), Set.indicator_of_mem h]; simp
  · rw [indSymbol_apply_notMem (by rw [lamC_zero]; exact h), Set.indicator_of_notMem h]; simp

theorem x0_mem : x0 ∈ unbDomainB EC fsq := by
  rw [mem_unbDomainB, scalarPVMMeasureB_EC_x0]
  exact integrable_dirac (by simp)

/-- `T_f e₀ = f(1) e₀ = e₀`, via the Born rule and the isometry at the point mass. -/
theorem unbOpB_EC_x0 : unbOpB EC fsq fsq_measurable x0 = x0 := by
  have h1 : @inner ℂ DiagH _ x0 (unbOpB EC fsq fsq_measurable x0) = 1 := by
    rw [inner_unbOpB_self EC fsq fsq_measurable x0_mem, scalarPVMMeasureB_EC_x0, integral_dirac]
    simp [fsq]
  have h2 : ‖unbOpB EC fsq fsq_measurable x0‖ ^ 2 = 1 := by
    rw [norm_unbOpB_sq EC fsq fsq_measurable x0_mem, scalarPVMMeasureB_EC_x0, integral_dirac]
    simp [fsq]
  have h3 : @inner ℂ DiagH _ (unbOpB EC fsq fsq_measurable x0) x0 = 1 := by
    rw [← inner_conj_symm, h1]; simp
  have h4 : ‖unbOpB EC fsq fsq_measurable x0 - x0‖ ^ 2 = 0 := by
    rw [norm_sub_sq (𝕜 := ℂ), h2, h3, norm_x0]; norm_num
  have h5 : ‖unbOpB EC fsq fsq_measurable x0 - x0‖ = 0 :=
    pow_eq_zero_iff (n := 2) (by norm_num) |>.mp h4
  exact sub_eq_zero.mp (norm_eq_zero.mp h5)

theorem inner_yC_x0 : @inner ℂ DiagH _ yC x0 = 1 := by
  rw [x0, lp.inner_single_right]
  simp

/-- Every polarisation state `y + c x` has an infinite first moment of `f`. -/
theorem not_integrable_fsq (c : ℂ) :
    ¬ Integrable fsq (scalarPVMMeasureB EC (yC + c • x0)) := by
  intro hint
  have hsq : Integrable (fun t => ‖idℂ t‖ ^ 2) (scalarPVMMeasureB EC (yC + c • x0)) := by
    refine hint.norm.congr (Eventually.of_forall (fun t => ?_))
    simp [fsq, idℂ, norm_pow]
  have hmemB : yC + c • x0 ∈ unbDomainB EC idℂ := hsq
  have hdom : (diagOpMax lamC).domain = (unbOperatorB EC idℂ idℂ_measurable).domain :=
    congrArg UnboundedOperator.domain (diagOpMax_eq_unbOperatorB lamC)
  have hmax : yC + c • x0 ∈ maxDomain lamC := by
    show yC + c • x0 ∈ (diagOpMax lamC).domain
    rw [hdom]; exact hmemB
  rw [mem_maxDomain, memℓp_gen_iff (by simp)] at hmax
  have hshift := (summable_nat_add_iff 1).mpr hmax
  have hone : (fun n : ℕ => ‖(lamC (n + 1) : ℂ) * (yC + c • x0) (n + 1)‖ ^ (2 : ENNReal).toReal)
      = fun _ => (1 : ℝ) := by
    funext n
    rw [lp.coeFn_add, lp.coeFn_smul, Pi.add_apply, Pi.smul_apply, smul_eq_mul, yC_apply,
      x0_apply_ne (Nat.succ_ne_zero n), mul_zero, add_zero]
    simp only [lamC]
    rw [← Complex.ofReal_mul, Complex.norm_real, Real.norm_eq_abs, ← mul_pow]
    norm_num
  rw [hone] at hshift
  have hlim := hshift.tendsto_atTop_zero
  have h10 : (1 : ℝ) = 0 := tendsto_nhds_unique tendsto_const_nhds hlim
  exact one_ne_zero h10

theorem offDiagIntegralB_EC_yC_x0 : offDiagIntegralB EC fsq yC x0 = 0 := by
  have h : ∀ c : ℂ, ∫ t, fsq t ∂(scalarPVMMeasureB EC (yC + c • x0)) = 0 :=
    fun c => integral_undef (not_integrable_fsq c)
  have e1 : yC + x0 = yC + (1 : ℂ) • x0 := by rw [one_smul]
  have e2 : yC - x0 = yC + (-1 : ℂ) • x0 := by rw [neg_one_smul, sub_eq_add_neg]
  have e3 : yC - Complex.I • x0 = yC + (-Complex.I) • x0 := by rw [neg_smul, sub_eq_add_neg]
  simp only [offDiagIntegralB]
  rw [e1, e2, e3, h, h, h, h]
  simp

/-- `y ∉ D_f` (otherwise `inner_unbOpB` would contradict the verdict below). -/
theorem yC_not_mem : yC ∉ unbDomainB EC fsq := by
  intro hy
  have hint := integrable_of_mem_unbDomainB EC fsq fsq_measurable hy
  have h0 : yC + (0 : ℂ) • x0 = yC := by simp
  exact not_integrable_fsq 0 (by rwa [h0])

end BothSlotsControl

namespace BorelPVM

open BothSlotsControl UnboundedOperator in
/-- NEGATIVE CONTROL for §3: with `y` arbitrary the defining property is FALSE. The
`y ∈ D_f` hypothesis of `inner_unbOpB` is load-bearing for its truth. -/
theorem inner_unbOpB_y_arbitrary_false :
    ¬ (∀ (E : BorelPVM DiagH) (f : ℝ → ℂ) (hf : Measurable f) (x y : DiagH),
        x ∈ unbDomainB E f →
        @inner ℂ DiagH _ y (unbOpB E f hf x) = offDiagIntegralB E f y x) := by
  intro h
  have := h EC fsq fsq_measurable x0 yC x0_mem
  rw [unbOpB_EC_x0, inner_yC_x0, offDiagIntegralB_EC_yC_x0] at this
  exact one_ne_zero this

open BothSlotsControl UnboundedOperator in
/-- The explicit witness behind `inner_unbOpB_y_arbitrary_false`: the domain facts and the
value gap together. -/
theorem inner_unbOpB_y_offdomain_witness :
    ∃ (E : BorelPVM DiagH) (f : ℝ → ℂ) (hf : Measurable f) (x y : DiagH),
      x ∈ unbDomainB E f ∧ y ∉ unbDomainB E f ∧
      @inner ℂ DiagH _ y (unbOpB E f hf x) = 1 ∧ offDiagIntegralB E f y x = 0 :=
  ⟨EC, fsq, fsq_measurable, x0, yC, x0_mem, yC_not_mem,
    by rw [unbOpB_EC_x0, inner_yC_x0], offDiagIntegralB_EC_yC_x0⟩

end BorelPVM

/-! ## §10 The support lemma: resolvent points carry no spectral mass

The `supp E ⊆ σ(∫ λ dE)` half of the spectral theorem (Reed–Simon I, Thm VII.2), at Borel
grade. Route (s912 PLAN.md §4, probed s913 in `META/s913-verify/support/`):

1. On the band `B = (r − δ, r + δ)` the calculus is the truncated bounded one, and there
   `‖(∫ λ dE − r) x‖ ≤ δ ‖x‖` (`norm_unbOpB_idℂ_sub_smul_le_of_band`).
2. A resolvent point gives `‖x‖ ≤ C ‖(∫ λ dE − r) x‖` on the domain
   (`UnboundedOperator.norm_le_of_mem_resolventSet`). With `δ = 1/(2(C+1))`, `C δ < 1`,
   so every vector in the range of `E(B)` is `0` (`exists_band_proj_zero_of_mem_resolventSet`).
3. A countable subcover of `(a, b)` by such bands (second countability of `ℝ`,
   `TopologicalSpace.countable_cover_nhdsWithin`) and countable subadditivity of each
   `μ_x` give `E((a, b)) = 0` (`proj_Ioo_eq_zero_of_forall_band`).

The route is the band estimate on the truncated calculus, not a symbol-linearity lemma for
`unbOpB` (none was needed). A planted mutant tightening the band bound to the false
`|t − r| ≤ δ/2` fails at the planted line and carries `sorryAx` to the discharge
(`META/s913-verify/support/lensU4_04_mutant.lean`), so the compile measures the
mathematics. -/

namespace BorelPVM

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symBddSet symBddSet_measurable)

/-- A zero spectral projection gives a zero scalar spectral measure of the set. -/
theorem scalarPVMMeasureB_eq_zero_of_proj_zero (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : E.proj S hS = OrthogonalProjection.zero) (x : H) :
    scalarPVMMeasureB E x S = 0 := by
  rw [scalarPVMMeasureB_apply E x S hS, h]
  simp [OrthogonalProjection.zero]

/-- Conversely, if every scalar spectral measure vanishes on `S`, the projection is zero. -/
theorem proj_eq_zero_of_forall_measure_zero (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : ∀ x : H, scalarPVMMeasureB E x S = 0) :
    E.proj S hS = OrthogonalProjection.zero := by
  have hclm : (E.proj S hS).toClm = 0 := by
    ext x
    have hx := h x
    rw [scalarPVMMeasureB_apply E x S hS] at hx
    have h0 : ‖(E.proj S hS).toClm x‖ * ‖(E.proj S hS).toClm x‖ ≤ 0 :=
      ENNReal.ofReal_eq_zero.mp hx
    have hn : ‖(E.proj S hS).toClm x‖ = 0 := by
      nlinarith [norm_nonneg ((E.proj S hS).toClm x)]
    simpa using hn
  cases h_eq : E.proj S hS
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [h_eq] at hclm
  exact hclm

/-- A projection is zero iff it kills every vector. -/
theorem proj_eq_zero_of_forall_apply (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : ∀ x : H, (E.proj S hS).toClm x = 0) :
    E.proj S hS = OrthogonalProjection.zero := by
  refine proj_eq_zero_of_forall_measure_zero E hS (fun x => ?_)
  rw [scalarPVMMeasureB_apply E x S hS, h x]
  simp

/-- A band `(r − δ, r + δ)` sits inside `{|λ| ≤ n}` for `n = ⌈|r| + δ⌉₊`. -/
theorem Ioo_subset_symBddSet_idℂ (r δ : ℝ) :
    Set.Ioo (r - δ) (r + δ) ⊆ symBddSet idℂ ⌈|r| + δ⌉₊ := by
  intro t ht
  show ‖idℂ t‖ ≤ (⌈|r| + δ⌉₊ : ℝ)
  have h1 : |t| ≤ |r| + δ := by
    rw [abs_le]
    constructor
    · linarith [ht.1, neg_abs_le r]
    · linarith [ht.2, le_abs_self r]
  have h2 : |r| + δ ≤ (⌈|r| + δ⌉₊ : ℝ) := Nat.le_ceil _
  have h3 : ‖idℂ t‖ = |t| := by simp [idℂ, Complex.norm_real, Real.norm_eq_abs]
  rw [h3]
  exact le_trans h1 h2

/-- `E(B) w` with `B ⊆ {|f| ≤ n}` is fixed by `E({|f| ≤ n})`. -/
theorem proj_symBddSet_proj_of_subset (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (n : ℕ) {B : Set ℝ} (hB : MeasurableSet B) (hBn : B ⊆ symBddSet f n) (w : H) :
    (E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm ((E.proj B hB).toClm w)
      = (E.proj B hB).toClm w := by
  have h := E.proj_inter (symBddSet f n) B (symBddSet_measurable hf n) hB
  rw [E.proj_congr (Set.inter_eq_right.mpr hBn) _ hB] at h
  have := congrArg (fun L : H →L[ℂ] H => L w) h
  simpa using this.symm

/-- Band projections onto `B ⊆ {|f| ≤ n}` land in the domain of `∫ f dE`. -/
theorem proj_mem_unbDomainB_of_subset (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (n : ℕ) {B : Set ℝ} (hB : MeasurableSet B) (hBn : B ⊆ symBddSet f n) (w : H) :
    (E.proj B hB).toClm w ∈ unbDomainB E f := by
  rw [← proj_symBddSet_proj_of_subset E f hf n hB hBn w]
  exact proj_mem_unbDomainB E f hf n _

/-- **The band estimate**: on the range of `E((r − δ, r + δ))`,
`‖(∫ λ dE − r) x‖ ≤ δ ‖x‖`. On the band the calculus is `offDiagOpB` of the truncated
identity; `(∫ λ dE − r)` there is `offDiagOpB` of `t ↦ t − r`, whose squared norm is
`∫_B |t − r|² dμ_w ≤ δ² μ_w(B) = δ² ‖x‖²`. -/
theorem norm_unbOpB_idℂ_sub_smul_le_of_band (E : BorelPVM H) (r δ : ℝ) (hδ : 0 < δ) (w : H) :
    ‖unbOpB E idℂ idℂ_measurable ((E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w)
        - (r : ℂ) • (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖
      ≤ δ * ‖(E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖ := by
  set B := Set.Ioo (r - δ) (r + δ) with hBdef
  set n : ℕ := ⌈|r| + δ⌉₊ with hndef
  have hBn : B ⊆ symBddSet idℂ n := Ioo_subset_symBddSet_idℂ r δ
  set x := (E.proj B measurableSet_Ioo).toClm w with hxdef
  have hAx : (E.proj (symBddSet idℂ n) (symBddSet_measurable idℂ_measurable n)).toClm x = x :=
    proj_symBddSet_proj_of_subset E idℂ idℂ_measurable n measurableSet_Ioo hBn w
  have hTx : unbOpB E idℂ idℂ_measurable x
      = offDiagOpB E (symTrunc idℂ n) (symTrunc_measurable idℂ_measurable n)
          (symTrunc_norm_le idℂ n) x := by
    conv_lhs => rw [← hAx]
    exact unbOpB_proj_symBddSet E idℂ idℂ_measurable n x
  set g : ℝ → ℂ := fun t => symTrunc idℂ n t - (r : ℂ) with hgdef
  have hgm : Measurable g := (symTrunc_measurable idℂ_measurable n).sub measurable_const
  have hgb : ∀ t, ‖g t‖ ≤ (n : ℝ) + ‖(r : ℂ)‖ := fun t =>
    (norm_sub_le _ _).trans (add_le_add (symTrunc_norm_le idℂ n t) le_rfl)
  have hrc : ∀ _t : ℝ, ‖(r : ℂ)‖ ≤ ‖(r : ℂ)‖ := fun _ => le_rfl
  have hval : unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x = offDiagOpB E g hgm hgb x := by
    rw [hTx]
    have h1 : offDiagOpB E g hgm hgb
        = offDiagOpB E (symTrunc idℂ n) (symTrunc_measurable idℂ_measurable n)
            (symTrunc_norm_le idℂ n) - (r : ℂ) • (1 : H →L[ℂ] H) := by
      rw [← offDiagOpB_const E (r : ℂ) measurable_const hrc]
      exact offDiagOpB_sub E (symTrunc idℂ n) (fun _ => (r : ℂ))
        (symTrunc_measurable idℂ_measurable n) (symTrunc_norm_le idℂ n)
        measurable_const hrc hgm hgb
    rw [h1]
    simp
  have hsq : ‖offDiagOpB E g hgm hgb x‖ ^ 2
      = ∫ t, ‖g t‖ ^ 2 ∂((scalarPVMMeasureB E w).restrict B) := by
    rw [norm_offDiagOpB_apply_sq, hxdef, scalarPVMMeasureB_proj E w measurableSet_Ioo]
  have hpt : ∀ t ∈ B, ‖g t‖ ^ 2 ≤ δ ^ 2 := by
    intro t ht
    have htn : ‖idℂ t‖ ≤ (n : ℝ) := hBn ht
    have hg : g t = ((t - r : ℝ) : ℂ) := by
      show symTrunc idℂ n t - (r : ℂ) = _
      rw [symTrunc_eq_of_le htn]
      simp [idℂ]
    rw [hg, Complex.norm_real, Real.norm_eq_abs]
    have : |t - r| ≤ δ := by
      rw [abs_le]; constructor <;> linarith [ht.1, ht.2]
    exact pow_le_pow_left₀ (abs_nonneg _) this 2
  have hint : ∫ t, ‖g t‖ ^ 2 ∂((scalarPVMMeasureB E w).restrict B)
      ≤ ∫ _t, δ ^ 2 ∂((scalarPVMMeasureB E w).restrict B) := by
    refine integral_mono_ae ?_ (integrable_const _) ?_
    · refine (integrable_const (((n : ℝ) + ‖(r : ℂ)‖) ^ 2)).mono'
        (hgm.norm.pow_const 2).aestronglyMeasurable (Eventually.of_forall fun t => ?_)
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hgb t) 2
    · exact (ae_restrict_iff' measurableSet_Ioo).mpr (Eventually.of_forall hpt)
  rw [integral_const, measureReal_restrict_apply_univ] at hint
  have hreal : (scalarPVMMeasureB E w).real B = ‖x‖ ^ 2 := by
    rw [measureReal_def, scalarPVMMeasureB_apply E w B measurableSet_Ioo,
      ENNReal.toReal_ofReal (mul_self_nonneg _), sq]
  rw [hreal, smul_eq_mul] at hint
  have hfinal : ‖unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x‖ ^ 2 ≤ (δ * ‖x‖) ^ 2 := by
    rw [hval, hsq]
    calc _ ≤ ‖x‖ ^ 2 * δ ^ 2 := hint
      _ = (δ * ‖x‖) ^ 2 := by ring
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) two_ne_zero).mp hfinal

/-- **The Borel-grade support lemma**: a real point of the resolvent set of `∫ λ dE` has a
spectral band of projection zero around it. -/
theorem exists_band_proj_zero_of_mem_resolventSet (E : BorelPVM H) (r : ℝ)
    (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    ∃ δ : ℝ, 0 < δ ∧
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero := by
  obtain ⟨C, hC0, hC⟩ := UnboundedOperator.norm_le_of_mem_resolventSet _ _ hr
  set δ : ℝ := 1 / (2 * (C + 1)) with hδdef
  have hδ : 0 < δ := by positivity
  have hCδ : C * δ < 1 := by
    rw [hδdef, mul_one_div, div_lt_one (by positivity)]
    linarith
  refine ⟨δ, hδ, proj_eq_zero_of_forall_apply E measurableSet_Ioo (fun w => ?_)⟩
  set x := (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w with hxdef
  have hx : x ∈ (unbOperatorB E idℂ idℂ_measurable).domain :=
    proj_mem_unbDomainB_of_subset E idℂ idℂ_measurable _ measurableSet_Ioo
      (Ioo_subset_symBddSet_idℂ r δ) w
  have h1 := hC ⟨x, hx⟩
  have h2 : ‖(unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) ⟨x, hx⟩‖
      ≤ δ * ‖x‖ := by
    show ‖unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x‖ ≤ δ * ‖x‖
    exact norm_unbOpB_idℂ_sub_smul_le_of_band E r δ hδ w
  have h3 : ‖x‖ ≤ C * δ * ‖x‖ := by
    calc ‖x‖ ≤ C * ‖(unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) ⟨x, hx⟩‖ := h1
      _ ≤ C * (δ * ‖x‖) := by gcongr
      _ = C * δ * ‖x‖ := by ring
  have h4 : ‖x‖ ≤ 0 := by nlinarith [norm_nonneg x]
  exact norm_le_zero_iff.mp h4

/-- **The cover**: if every point of `(a, b)` has a band of projection zero, then
`E((a, b)) = 0`. Second countability of `ℝ` gives a countable subcover; countable
subadditivity of each `μ_x` does the rest. -/
theorem proj_Ioo_eq_zero_of_forall_band (E : BorelPVM H) (a b : ℝ)
    (h : ∀ r ∈ Set.Ioo a b, ∃ δ : ℝ, 0 < δ ∧
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  have h' : ∀ r : ℝ, ∃ δ : ℝ, 0 < δ ∧ (r ∈ Set.Ioo a b →
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) := by
    intro r
    by_cases hr : r ∈ Set.Ioo a b
    · obtain ⟨δ, hδ, hz⟩ := h r hr
      exact ⟨δ, hδ, fun _ => hz⟩
    · exact ⟨1, one_pos, fun hr' => absurd hr' hr⟩
  choose δ hδpos hδzero using h'
  have hnhds : ∀ r ∈ Set.Ioo a b,
      (fun r => Set.Ioo (r - δ r) (r + δ r)) r ∈ nhdsWithin r (Set.Ioo a b) := by
    intro r _
    exact mem_nhdsWithin_of_mem_nhds
      (Ioo_mem_nhds (by linarith [hδpos r]) (by linarith [hδpos r]))
  obtain ⟨t, hts, htc, hcover⟩ :=
    TopologicalSpace.countable_cover_nhdsWithin (f := fun r => Set.Ioo (r - δ r) (r + δ r)) hnhds
  refine proj_eq_zero_of_forall_measure_zero E measurableSet_Ioo (fun x => ?_)
  refine measure_mono_null hcover ?_
  refine (measure_biUnion_null_iff htc).mpr (fun r hr => ?_)
  exact scalarPVMMeasureB_eq_zero_of_proj_zero E measurableSet_Ioo (hδzero r (hts hr)) x

/-- **`supp E ⊆ σ(∫ λ dE)` on intervals, at Borel grade**: if every real point of `(a, b)`
lies in the resolvent set of `∫ λ dE`, the spectral projection of `(a, b)` is zero. -/
theorem proj_Ioo_eq_zero_of_forall_mem_resolventSet (E : BorelPVM H) (a b : ℝ)
    (h : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero :=
  proj_Ioo_eq_zero_of_forall_band E a b
    (fun r hr => exists_band_proj_zero_of_mem_resolventSet E r (h r hr))

end BorelPVM

namespace ProjectionValuedMeasure

/-- **Return to all sets**: a zero Borel band of the restriction kills every subset of it
at the all-sets grade — arbitrary subsets, measurable or not — by the all-sets
`proj_subset_zero` (itself `proj_inter`). -/
theorem proj_eq_zero_of_subset_of_toBorelPVM (E : ProjectionValuedMeasure H) (a b : ℝ)
    (h : E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero)
    (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) : E.proj S = OrthogonalProjection.zero :=
  E.proj_subset_zero S (Set.Ioo a b) hS h

end ProjectionValuedMeasure

/-! ## §11 The Mathlib CFC spelling of `g(T)`

For a bounded self-adjoint `T`, two spellings of `g(T)` coexisted at Borel grade, never
identified: Mathlib's continuous functional calculus `BoundedSelfAdjoint.cfcApply T g`
(`PVMBridge.lean`, the calculus every bounded-transform and Gram-resolvent step of the
spectral construction is written in), and the Borel calculus `offDiagOpB` of the Borel PVM
`RMKSpectral.spectralBorelPVM T` constructed FROM it (`RMKSpectralConstruction.lean`). The
s913 identification sweep found the gap (finding CFC-01); `RMKSpectralConstruction` carried
only diagonal and measure identities. The identification is by polarisation from the
diagonal: `⟪v, g(T) v⟫ = ∫ g dμ_v` (`diagMeasure_integral`, cut off to the spectral radius
ball by `cutoff`, reality of the diagonal by `inner_cfc_conj`). -/

namespace BorelPVM

open RMKSpectral in
/-- **Mathlib's CFC is the Borel calculus of the RMK spectral PVM**, for every bounded
continuous real symbol: `g(T) = ∫ g dE_T`. -/
theorem cfcApply_eq_offDiagOpB_spectralBorelPVM (T : BoundedSelfAdjoint H) [Nontrivial H]
    (g : C(ℝ, ℝ)) {C : ℝ} (hb : ∀ t, ‖((g t : ℝ) : ℂ)‖ ≤ C) :
    (T.cfcApply ⇑g).toClm
      = offDiagOpB (spectralBorelPVM T) (fun t => ((g t : ℝ) : ℂ))
          (Complex.continuous_ofReal.comp g.continuous).measurable hb := by
  refine eq_offDiagOpB_of_inner _ _ _ hb _
    (inner_eq_offDiagIntegralB_of_diag _ _ _ (fun v => ?_))
  rw [scalarPVMMeasureB_spectralBorelPVM, integral_complex_ofReal]
  have hcut : ∀ t ∈ Metric.closedBall (0 : ℝ) (specRadius T), g t = (g • cutoff T) t := by
    intro t ht
    simp [cutoff_eqOn_ball T ht]
  rw [diagMeasure_integral_congr_ball T v hcut, diagMeasure_integral T v (g • cutoff T)]
  have hop : (T.cfcApply ⇑g).toClm = (T.cfcApply ⇑(g • cutoff T)).toClm := by
    rw [T.cfcApply_congr (g := ⇑(g • cutoff T))
      (fun t ht => hcut t (spectrum_subset_closedBall T ht))]
  rw [hop]
  exact (Complex.conj_eq_iff_re.mp (inner_cfc_conj T _ v v).symm).symm

end BorelPVM

/-! ## §11b The resolvent and the bounded transform are the Borel calculus

The two residual pairs of the s913 identification sweep (`META/s913-verify/identify/table.md`,
rows B19 and B20), closed by the s913 landing-verify identify lens
(`META/s913-land-verify/identify/lensX_03_B19_resolvent.lean`, `lensX_04_B20_boundedTransform.lean`)
and landed here with their final names.

* **B19.** `T.resolvent z` is the bounded Borel calculus of any weak-grade representing PVM
  at the resolvent symbol `(t − z)⁻¹`, as an OPERATOR equality. Both sides are left inverses
  of `T − z` on the domain (`resolvent_left_inverse_of_representsBW`), and `z ∈ ρ(T)` makes
  `T − z` onto `H`, so they agree everywhere; no density argument is needed.
* **B20.** The bounded transform `B = T(1 + T²)^{-1/2}` IS `∫ ψ dE_T`, `ψ(λ) = λ/√(1+λ²)`,
  at THE spectral measure of `T`: `B = cfc(clip)(B)` because `σ(B) ⊆ [−1, 1]`; §11 identifies
  `cfc(clip)(B)` with the Borel calculus of the RMK PVM of `B` at `clip` (clip is bounded but
  not compactly supported, which is why §11 is stated for every bounded `C(ℝ, ℝ)` symbol);
  and the push-forward along `φ = ψ⁻¹` turns `clip` into `ψ` off the null junk set
  `{1 ≤ |s|}`. -/

namespace BoundedTransformLift

/-- **B19, operator form.** For any Borel PVM representing `T` at weak grade and any
non-real `z` in the resolvent set, the abstract resolvent IS the bounded Borel integral of
the resolvent symbol. -/
theorem resolvent_eq_integralBoundedB_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ)
    (hz : z.im ≠ 0) (hres : z ∈ T.resolventSet)
    (hC : (0 : ℝ) ≤ 1 / |z.im|)
    (hf : ∀ t : ℝ, ‖((t : ℂ) - z)⁻¹‖ ≤ 1 / |z.im|)
    (huc : UniformContinuous (fun t : ℝ => ((t : ℂ) - z)⁻¹)) :
    T.resolvent z hres
      = BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|) hC hf huc := by
  ext y
  obtain ⟨x, hx1, hx2⟩ := hres.2.choose_spec y
  have hR : T.resolvent z hres y = (x : H) := hx2
  rw [hR, ← hx1]
  exact (resolvent_left_inverse_of_representsBW T hsa E hbw z hz hC hf huc x).symm

/-- B19 with the binders discharged: self-adjointness puts every non-real `z` in the
resolvent set (`selfAdjoint_nonreal_in_resolventSet`); the symbol facts are
`resolventSymbol_norm_le` and `resolventSymbol_uniformContinuous`. -/
theorem resolvent_eq_integralBoundedB_of_representsBW' (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ)
    (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.integralBoundedB E (fun t : ℝ => ((t : ℂ) - z)⁻¹) (1 / |z.im|)
          (by positivity) (resolventSymbol_norm_le hz) (resolventSymbol_uniformContinuous hz) :=
  resolvent_eq_integralBoundedB_of_representsBW T hsa E hbw z hz _ _ _ _

/-- B19 at `offDiagOpB`, through `integralBoundedB_eq_offDiagOpB`. -/
theorem resolvent_eq_offDiagOpB_of_representsBW (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : BorelPVM H) (hbw : RepresentsBW T hsa E) (z : ℂ)
    (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.offDiagOpB E (fun t : ℝ => ((t : ℂ) - z)⁻¹)
          (resolventSymbol_uniformContinuous hz).continuous.measurable
          (resolventSymbol_norm_le hz) := by
  rw [resolvent_eq_integralBoundedB_of_representsBW' T hsa E hbw z hz,
    BorelPVM.integralBoundedB_eq_offDiagOpB]

/-- B19 at THE spectral measure of `T` (`spectralBorelPVMUnbounded`, which represents `T` by
`representsBW_lift`). -/
theorem resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) [Nontrivial H] (z : ℂ) (hz : z.im ≠ 0) :
    T.resolvent z (selfAdjoint_nonreal_in_resolventSet hsa hz)
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa) (fun t : ℝ => ((t : ℂ) - z)⁻¹)
          (resolventSymbol_uniformContinuous hz).continuous.measurable
          (resolventSymbol_norm_le hz) :=
  resolvent_eq_offDiagOpB_of_representsBW T hsa _ (representsBW_lift T hsa) z hz

/-- The clip `s ↦ max (−1) (min 1 s)`: continuous, bounded by `1`, the identity on `[−1, 1]`. -/
noncomputable def unitClip : C(ℝ, ℝ) := ⟨fun s => max (-1) (min 1 s), by fun_prop⟩

theorem unitClip_apply_of_abs_le_one {s : ℝ} (hs : |s| ≤ 1) : unitClip s = s := by
  simp only [unitClip, ContinuousMap.coe_mk]
  rw [abs_le] at hs
  rw [min_eq_right hs.2, max_eq_right hs.1]

theorem norm_unitClip_le_one (s : ℝ) : ‖((unitClip s : ℝ) : ℂ)‖ ≤ 1 := by
  simp only [unitClip, ContinuousMap.coe_mk, Complex.norm_real, Real.norm_eq_abs]
  rw [abs_le]
  exact ⟨le_max_left _ _, max_le (by norm_num) (min_le_left _ _)⟩

theorem invBoundedTransformFun_measurable : Measurable invBoundedTransformFun := by
  unfold invBoundedTransformFun
  fun_prop

/-- The squash symbol `ψ(λ) = λ/√(1+λ²)`, as a complex symbol, is measurable. -/
theorem boundedTransformSymbol_measurable :
    Measurable (fun t : ℝ => ((invBoundedTransformFun t : ℝ) : ℂ)) :=
  Complex.continuous_ofReal.measurable.comp invBoundedTransformFun_measurable

/-- ... and bounded by `1`. -/
theorem norm_boundedTransformSymbol_le_one (t : ℝ) :
    ‖((invBoundedTransformFun t : ℝ) : ℂ)‖ ≤ 1 := by
  rw [Complex.norm_real, Real.norm_eq_abs]
  exact (BorelPVM.abs_boundedTransformSymbol_lt_one t).le

open RMKSpectral BoundedSelfAdjoint in
/-- The diagonal identity behind B20: `⟪v, (∫ clip dE_B) v⟫ = ∫ ψ dμ^{E_T}_v`, where `E_B` is
the RMK PVM of the bounded transform and `E_T = φ_* E_B` the spectral measure of `T`. -/
theorem inner_offDiagOpB_unitClip (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] (v : H) :
    @inner ℂ H _ v (BorelPVM.offDiagOpB (spectralBorelPVM (boundedTransform T hsa))
        (fun s => ((unitClip s : ℝ) : ℂ))
        (Complex.continuous_ofReal.comp unitClip.continuous).measurable norm_unitClip_le_one v)
      = ∫ t, ((invBoundedTransformFun t : ℝ) : ℂ)
          ∂(BorelPVM.scalarPVMMeasureB (spectralBorelPVMUnbounded T hsa) v) := by
  rw [BorelPVM.offDiagOpB_inner, BorelPVM.offDiagIntegralB_self, integral_complex_ofReal,
    integral_complex_ofReal, integral_scalarPVMMeasureB_lift T hsa v invBoundedTransformFun_measurable]
  congr 1
  refine integral_congr_ae ?_
  have hae : {t : ℝ | 1 ≤ |t|}ᶜ ∈ ae
      (BorelPVM.scalarPVMMeasureB (spectralBorelPVM (boundedTransform T hsa)) v) :=
    compl_mem_ae_iff.mpr (scalarPVMMeasureB_junk_eq_zero T hsa v)
  filter_upwards [hae] with s hs
  simp only [Set.mem_compl_iff, Set.mem_setOf_eq, not_le] at hs
  rw [inv_fwd_compose_eq_id hs, unitClip_apply_of_abs_le_one hs.le]

open RMKSpectral BoundedSelfAdjoint in
/-- **B20 as an operator equality**: the bounded transform IS the Borel calculus of THE
spectral measure of `T` at the squash symbol `ψ(λ) = λ/√(1+λ²)`. -/
theorem boundedTransformClm_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    boundedTransformClm T hsa
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) boundedTransformSymbol_measurable
          norm_boundedTransformSymbol_le_one := by
  have h1 : boundedTransformClm T hsa = ((boundedTransform T hsa).cfcApply ⇑unitClip).toClm := by
    show (boundedTransform T hsa).toClm = _
    rw [← cfcApply_id (boundedTransform T hsa)]
    exact cfcApply_congr (boundedTransform T hsa)
      (fun t ht => (unitClip_apply_of_abs_le_one
        (abs_le_one_of_mem_spectrum_boundedTransform hsa ht)).symm)
  rw [h1, BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM (boundedTransform T hsa) unitClip
    norm_unitClip_le_one]
  exact BorelPVM.eq_offDiagOpB_of_inner _ _ _ _ _
    (BorelPVM.inner_eq_offDiagIntegralB_of_diag _ _ _ (inner_offDiagOpB_unitClip T hsa))

open RMKSpectral BoundedSelfAdjoint in
/-- B20 for the `BoundedSelfAdjoint` packaging `boundedTransform`. -/
theorem boundedTransform_toClm_eq_offDiagOpB (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    [Nontrivial H] :
    (boundedTransform T hsa).toClm
      = BorelPVM.offDiagOpB (spectralBorelPVMUnbounded T hsa)
          (fun t => ((invBoundedTransformFun t : ℝ) : ℂ)) boundedTransformSymbol_measurable
          norm_boundedTransformSymbol_le_one :=
  boundedTransformClm_eq_offDiagOpB T hsa

end BoundedTransformLift

/-! ## §12 The converse support lemma: spectral points carry spectral mass

§10 proved `supp E ⊆ σ(∫ λ dE)`: a real resolvent point has a band of projection zero around
it. This section proves the converse, **`σ(∫ λ dE) ⊆ supp E`**: if a band `(l − ε, l + ε)`
has spectral projection zero, `l` is in the resolvent set
(`mem_resolventSet_of_proj_Ioo_eq_zero`), with the bounded Borel operator
`R = ∫ g dE`, `g(t) = (t − l)⁻¹` off the band and `0` on it (`bandInvSym`), as the two-sided
inverse of `∫ λ dE − l`. The two halves together are `mem_spectrum_unbOperatorB_idℂ_iff`:
a real `l` is in the spectrum of `∫ λ dE` iff every band around it carries spectral mass.

The inverse identities rest on the calculus's product rules, landed here as exports: the
measure transform `μ_{T_g y} = ‖g‖² · μ_y` (`scalarPVMMeasureB_offDiagOpB`), the product
rule with the bounded factor outside (`offDiagOpB_unbOpB`) and inside (`unbOpB_offDiagOpB`).
Neither needs dominated convergence: `f_n = 1_{A_n} f` for the sublevel set
`A_n = {|f| ≤ n}`, so `T_{g f_n} = T_{g f} ∘ E(A_n)` and `E(A_n) x → x`.

Built as a lock-free probe unit (`META/s913-support-converse/build/deliverable.lean`), with
a mutation control whose mutated statement is kernel-refuted (the band moved off `l`, at
`dirac 1`). The two support predicates of `ItFromBitBridge.lean` become theorems there. -/

namespace BorelPVM

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symTrunc_tendsto norm_symTrunc_le symBddSet symBddSet_measurable symBddSet_monotone
  symBddSet_iUnion)

/-! ### §12.A Symbol helpers -/

/-- `‖a t · b t‖ ≤ Ca · Cb`. -/
theorem mul_bound_of_le {a b : ℝ → ℂ} {Ca Cb : ℝ}
    (hCa : 0 ≤ Ca) (ha : ∀ t, ‖a t‖ ≤ Ca) (hb : ∀ t, ‖b t‖ ≤ Cb) (t : ℝ) :
    ‖a t * b t‖ ≤ Ca * Cb := by
  rw [norm_mul]
  exact mul_le_mul (ha t) (hb t) (norm_nonneg _) hCa

/-- `1_S · g` is measurable. -/
theorem indicator_mul_measurable {S : Set ℝ} (hS : MeasurableSet S) {g : ℝ → ℂ}
    (hg : Measurable g) : Measurable fun t => S.indicator (fun _ => (1 : ℂ)) t * g t :=
  (measurable_const.indicator hS).mul hg

/-- `‖1_S · g‖ ≤ C` whenever `‖g‖ ≤ C` and `0 ≤ C`. -/
theorem indicator_mul_bound {S : Set ℝ} {g : ℝ → ℂ} {C : ℝ} (hC : 0 ≤ C)
    (hg : ∀ t, ‖g t‖ ≤ C) (t : ℝ) : ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ≤ C := by
  by_cases ht : t ∈ S
  · rw [Set.indicator_of_mem ht, one_mul]; exact hg t
  · rw [Set.indicator_of_notMem ht, zero_mul, norm_zero]; exact hC

/-- The truncation is the indicator of the sublevel set times the symbol:
`symTrunc f n = 1_{A_n} · f` with `A_n = {|f| ≤ n}`. -/
theorem symTrunc_eq_indicator_mul (f : ℝ → ℂ) (n : ℕ) (t : ℝ) :
    symTrunc f n t = (symBddSet f n).indicator (fun _ => (1 : ℂ)) t * f t := by
  by_cases ht : t ∈ symBddSet f n
  · have ht' : ‖f t‖ ≤ (n : ℝ) := ht
    rw [Set.indicator_of_mem ht, one_mul, symTrunc_eq_of_le ht']
  · have ht' : ¬ ‖f t‖ ≤ (n : ℝ) := ht
    rw [Set.indicator_of_notMem ht, zero_mul]
    simp [symTrunc, ht']

/-! ### §12.B (P1) The measure transform `μ_{T_g y} = ‖g‖² · μ_y` -/

/-- **(P1) The scalar spectral measure of `T_g y` is `μ_y` with density `‖g‖²`.**
On a measurable `S`: `μ_{T_g y}(S) = ‖E(S) T_g y‖² = ‖T_{1_S g} y‖² = ∫_S ‖g‖² dμ_y`. -/
theorem scalarPVMMeasureB_offDiagOpB (E : BorelPVM H) (g : ℝ → ℂ) {C : ℝ}
    (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ C) (y : H) :
    scalarPVMMeasureB E (offDiagOpB E g hg hgb y)
      = (scalarPVMMeasureB E y).withDensity (fun t => ENNReal.ofReal (‖g t‖ ^ 2)) := by
  have hC : 0 ≤ C := (norm_nonneg _).trans (hgb 0)
  refine Measure.ext (fun S hS => ?_)
  rw [withDensity_apply _ hS, scalarPVMMeasureB_apply E _ S hS]
  have hms := indicator_mul_measurable hS hg
  have hbs := indicator_mul_bound (S := S) hC hgb
  have hproj : (E.proj S hS).toClm (offDiagOpB E g hg hgb y)
      = offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * g t) hms hbs y := by
    have h := offDiagOpB_proj_left_of E g hg hgb hS hms hbs
    exact congrArg (fun L : H →L[ℂ] H => L y) h
  rw [hproj, ← sq, norm_offDiagOpB_apply_sq]
  have hint : Integrable (fun t => ‖S.indicator (fun _ => (1 : ℂ)) t * g t‖ ^ 2)
      (scalarPVMMeasureB E y) :=
    (integrable_const (C ^ 2)).mono' (hms.norm.pow_const 2).aestronglyMeasurable
      (Eventually.of_forall fun t => by
        rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
        exact pow_le_pow_left₀ (norm_nonneg _) (hbs t) 2)
  rw [ofReal_integral_eq_lintegral_ofReal hint (Eventually.of_forall fun t => by positivity),
    ← lintegral_indicator hS]
  congr 1
  funext t
  by_cases ht : t ∈ S
  · rw [Set.indicator_of_mem ht, Set.indicator_of_mem ht, one_mul]
  · rw [Set.indicator_of_notMem ht, Set.indicator_of_notMem ht, zero_mul, norm_zero]
    simp

/-- **`T_g y` lies in the domain of `∫ f dE` whenever `f · g` is bounded.** By (P1),
`∫ ‖f‖² dμ_{T_g y} = ∫ ‖f g‖² dμ_y ≤ Cp² ‖y‖²`. -/
theorem mem_unbDomainB_offDiagOpB (E : BorelPVM H) (f g : ℝ → ℂ) {Cg Cp : ℝ}
    (hf : Measurable f) (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ Cg)
    (hbp : ∀ t, ‖f t * g t‖ ≤ Cp) (y : H) :
    offDiagOpB E g hg hgb y ∈ unbDomainB E f := by
  show Integrable _ (scalarPVMMeasureB E (offDiagOpB E g hg hgb y))
  rw [scalarPVMMeasureB_offDiagOpB E g hg hgb y,
    integrable_withDensity_iff (hg.norm.pow_const 2).ennreal_ofReal
      (Eventually.of_forall fun t => ENNReal.ofReal_lt_top)]
  have hfun : (fun t => ‖f t‖ ^ 2 * (ENNReal.ofReal (‖g t‖ ^ 2)).toReal)
      = fun t => ‖f t * g t‖ ^ 2 := by
    funext t
    rw [ENNReal.toReal_ofReal (by positivity), norm_mul, mul_pow]
  rw [hfun]
  exact (integrable_const (Cp ^ 2)).mono' ((hf.mul hg).norm.pow_const 2).aestronglyMeasurable
    (Eventually.of_forall fun t => by
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hbp t) 2)

/-! ### §12.C (P2) The product rule, bounded factor outside -/

/-- `T_{g · f_n} = T_{g f} ∘ E(A_n)`: the truncated product is the full product cut down
by the sublevel projection, since `f_n = 1_{A_n} f`. -/
theorem offDiagOpB_mul_symTrunc (E : BorelPVM H) (f g : ℝ → ℂ) {Cp Cn : ℝ}
    (hf : Measurable f)
    (hmp : Measurable fun t => g t * f t) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) (n : ℕ)
    (hmn : Measurable fun t => g t * symTrunc f n t)
    (hbn : ∀ t, ‖g t * symTrunc f n t‖ ≤ Cn) :
    offDiagOpB E (fun t => g t * symTrunc f n t) hmn hbn
      = (offDiagOpB E (fun t => g t * f t) hmp hbp).comp
          (E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm := by
  have hCp : 0 ≤ Cp := (norm_nonneg _).trans (hbp 0)
  have hS := symBddSet_measurable hf n
  rw [offDiagOpB_proj_right_of E (fun t => g t * f t) hmp hbp hS
    (indicator_mul_measurable hS hmp) (indicator_mul_bound hCp hbp)]
  refine offDiagOpB_congr E (funext fun t => ?_) _ _ _ _
  rw [symTrunc_eq_indicator_mul]
  ring

/-- **(P2) Product rule, bounded factor outside:** for `x ∈ D_f`, `g` bounded and `g f`
bounded, `T_g ((∫ f dE) x) = T_{g f} x`. Both sides are limits along the truncations:
`T_g (T_{f_n} x) = T_{g f_n} x = T_{g f} (E(A_n) x)`, and `E(A_n) x → x`. -/
theorem offDiagOpB_unbOpB (E : BorelPVM H) (f g : ℝ → ℂ) {Cg Cp : ℝ}
    (hf : Measurable f) (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable fun t => g t * f t) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp)
    {x : H} (hx : x ∈ unbDomainB E f) :
    offDiagOpB E g hg hgb (unbOpB E f hf x)
      = offDiagOpB E (fun t => g t * f t) hmp hbp x := by
  have hCg : 0 ≤ Cg := (norm_nonneg _).trans (hgb 0)
  have hL : Tendsto (fun n : ℕ => offDiagOpB E g hg hgb
      (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x))
      atTop (nhds (offDiagOpB E g hg hgb (unbOpB E f hf x))) :=
    ((offDiagOpB E g hg hgb).continuous.tendsto _).comp (tendsto_unbOpB E f hf hx)
  refine tendsto_nhds_unique hL ?_
  have hterm : ∀ n : ℕ, offDiagOpB E g hg hgb
      (offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n) x)
      = offDiagOpB E (fun t => g t * f t) hmp hbp
          ((E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm x) := by
    intro n
    have hmn : Measurable fun t => symTrunc f n t * g t := (symTrunc_measurable hf n).mul hg
    have hbn : ∀ t, ‖symTrunc f n t * g t‖ ≤ (n : ℝ) * Cg :=
      mul_bound_of_le (Nat.cast_nonneg n) (symTrunc_norm_le f n) hgb
    have hmul := offDiagOpB_mul E g (symTrunc f n) hg hgb (symTrunc_measurable hf n)
      (symTrunc_norm_le f n) hmn hbn
    have h1 := congrArg (fun L : H →L[ℂ] H => L x) hmul
    simp only [ContinuousLinearMap.comp_apply] at h1
    rw [h1]
    have hmn' : Measurable fun t => g t * symTrunc f n t := hg.mul (symTrunc_measurable hf n)
    have hbn' : ∀ t, ‖g t * symTrunc f n t‖ ≤ Cg * n :=
      mul_bound_of_le hCg hgb (symTrunc_norm_le f n)
    rw [offDiagOpB_congr E (funext fun t => mul_comm (symTrunc f n t) (g t)) hmn hbn hmn' hbn',
      offDiagOpB_mul_symTrunc E f g hf hmp hbp n hmn' hbn']
    rfl
  simp only [hterm]
  exact ((offDiagOpB E (fun t => g t * f t) hmp hbp).continuous.tendsto _).comp
    (tendsto_proj_of_monotone_univB E (symBddSet_measurable hf) (symBddSet_monotone f)
      (symBddSet_iUnion f) x)

/-! ### §12.D (P3) The product rule, bounded factor inside -/

/-- **(P3) Product rule, bounded factor inside:** for `g` bounded and `f g` bounded,
`(∫ f dE) (T_g y) = T_{f g} y` (with `T_g y ∈ D_f` by `mem_unbDomainB_offDiagOpB`).
Along the truncations `T_{f_n} (T_g y) = T_{g f_n} y = T_{f g} (E(A_n) y) → T_{f g} y`. -/
theorem unbOpB_offDiagOpB (E : BorelPVM H) (f g : ℝ → ℂ) {Cg Cp : ℝ}
    (hf : Measurable f) (hg : Measurable g) (hgb : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable fun t => f t * g t) (hbp : ∀ t, ‖f t * g t‖ ≤ Cp) (y : H) :
    unbOpB E f hf (offDiagOpB E g hg hgb y)
      = offDiagOpB E (fun t => f t * g t) hmp hbp y := by
  have hCg : 0 ≤ Cg := (norm_nonneg _).trans (hgb 0)
  have hmem : offDiagOpB E g hg hgb y ∈ unbDomainB E f :=
    mem_unbDomainB_offDiagOpB E f g hf hg hgb hbp y
  refine tendsto_nhds_unique (tendsto_unbOpB E f hf hmem) ?_
  have hmp' : Measurable fun t => g t * f t := hg.mul hf
  have hbp' : ∀ t, ‖g t * f t‖ ≤ Cp := fun t => by rw [mul_comm]; exact hbp t
  have hterm : ∀ n : ℕ,
      offDiagOpB E (symTrunc f n) (symTrunc_measurable hf n) (symTrunc_norm_le f n)
        (offDiagOpB E g hg hgb y)
      = offDiagOpB E (fun t => f t * g t) hmp hbp
          ((E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm y) := by
    intro n
    have hmn : Measurable fun t => g t * symTrunc f n t := hg.mul (symTrunc_measurable hf n)
    have hbn : ∀ t, ‖g t * symTrunc f n t‖ ≤ Cg * n :=
      mul_bound_of_le hCg hgb (symTrunc_norm_le f n)
    have hmul := offDiagOpB_mul E (symTrunc f n) g (symTrunc_measurable hf n)
      (symTrunc_norm_le f n) hg hgb hmn hbn
    have h1 := congrArg (fun L : H →L[ℂ] H => L y) hmul
    simp only [ContinuousLinearMap.comp_apply] at h1
    rw [h1, offDiagOpB_mul_symTrunc E f g hf hmp' hbp' n hmn hbn,
      offDiagOpB_congr E (funext fun t => mul_comm (g t) (f t)) hmp' hbp' hmp hbp]
    rfl
  simp only [hterm]
  exact ((offDiagOpB E (fun t => f t * g t) hmp hbp).continuous.tendsto _).comp
    (tendsto_proj_of_monotone_univB E (symBddSet_measurable hf) (symBddSet_monotone f)
      (symBddSet_iUnion f) y)

/-! ### §12.E The band-inverse symbol -/

/-- **The resolvent symbol at a real `l`, cut off on the band `B = (l − ε, l + ε)`:**
`(t − l)⁻¹` off the band and `0` on it. -/
noncomputable def bandInvSym (l ε : ℝ) : ℝ → ℂ :=
  (Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun t => ((t : ℂ) - (l : ℂ))⁻¹)

theorem bandInvSym_measurable (l ε : ℝ) : Measurable (bandInvSym l ε) :=
  Measurable.indicator ((Complex.measurable_ofReal.sub measurable_const).inv)
    measurableSet_Ioo.compl

/-- Off the band `|t − l| ≥ ε`, so the symbol is bounded by `ε⁻¹`. -/
theorem bandInvSym_norm_le (l ε : ℝ) (hε : 0 < ε) (t : ℝ) : ‖bandInvSym l ε t‖ ≤ ε⁻¹ := by
  unfold bandInvSym
  by_cases ht : t ∈ (Set.Ioo (l - ε) (l + ε))ᶜ
  · rw [Set.indicator_of_mem ht, norm_inv]
    have hsub : ((t : ℂ) - (l : ℂ)) = ((t - l : ℝ) : ℂ) := by push_cast; ring
    rw [hsub, Complex.norm_real, Real.norm_eq_abs]
    have hε' : ε ≤ |t - l| := by
      simp only [Set.mem_compl_iff, Set.mem_Ioo, not_and_or, not_lt] at ht
      rcases ht with h | h
      · rw [abs_of_nonpos (by linarith)]; linarith
      · rw [abs_of_nonneg (by linarith)]; linarith
    exact inv_anti₀ hε hε'
  · rw [Set.indicator_of_notMem ht, norm_zero]; positivity

/-- **The symbol identity `(t − l) · g(t) = 1_{Bᶜ}(t)`.** -/
theorem sub_mul_bandInvSym (l ε : ℝ) (hε : 0 < ε) (t : ℝ) :
    ((t : ℂ) - (l : ℂ)) * bandInvSym l ε t
      = (Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t := by
  unfold bandInvSym
  by_cases ht : t ∈ (Set.Ioo (l - ε) (l + ε))ᶜ
  · rw [Set.indicator_of_mem ht, Set.indicator_of_mem ht]
    have hne : ((t : ℂ) - (l : ℂ)) ≠ 0 := by
      intro h
      have htl : t = l := by exact_mod_cast sub_eq_zero.mp h
      simp only [Set.mem_compl_iff, Set.mem_Ioo, not_and_or, not_lt] at ht
      rcases ht with h' | h' <;> linarith
    exact mul_inv_cancel₀ hne
  · rw [Set.indicator_of_notMem ht, Set.indicator_of_notMem ht, mul_zero]

/-- `g · λ = 1_{Bᶜ} + l · g`, since `t = (t − l) + l`. -/
theorem bandInvSym_mul_idℂ (l ε : ℝ) (hε : 0 < ε) (t : ℝ) :
    bandInvSym l ε t * idℂ t
      = (Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t
        + (l : ℂ) • bandInvSym l ε t := by
  rw [← sub_mul_bandInvSym l ε hε t, smul_eq_mul]
  simp only [idℂ]
  ring

/-- `‖g · λ‖ ≤ 1 + |l| ε⁻¹`. -/
theorem bandInvSym_mul_idℂ_norm_le (l ε : ℝ) (hε : 0 < ε) (t : ℝ) :
    ‖bandInvSym l ε t * idℂ t‖ ≤ 1 + |l| * ε⁻¹ := by
  rw [bandInvSym_mul_idℂ l ε hε t]
  refine (norm_add_le _ _).trans ?_
  have h1 : ‖(Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t‖ ≤ 1 :=
    indicatorB_one_bdd _ t
  have h2 : ‖(l : ℂ) • bandInvSym l ε t‖ ≤ |l| * ε⁻¹ := by
    rw [norm_smul, Complex.norm_real, Real.norm_eq_abs]
    exact mul_le_mul_of_nonneg_left (bandInvSym_norm_le l ε hε t) (abs_nonneg l)
  linarith

/-- The symbol `l • g` is measurable. -/
theorem bandInvSym_smul_measurable (l ε : ℝ) :
    Measurable fun t => (l : ℂ) • bandInvSym l ε t :=
  (bandInvSym_measurable l ε).const_smul (l : ℂ)

/-- `‖l • g‖ ≤ |l| ε⁻¹`. -/
theorem bandInvSym_smul_norm_le (l ε : ℝ) (hε : 0 < ε) (t : ℝ) :
    ‖(l : ℂ) • bandInvSym l ε t‖ ≤ |l| * ε⁻¹ := by
  rw [norm_smul, Complex.norm_real, Real.norm_eq_abs]
  exact mul_le_mul_of_nonneg_left (bandInvSym_norm_le l ε hε t) (abs_nonneg l)

/-- **The operator identity `T_{g λ} = E(Bᶜ) + l • T_g`**, from the symbol identity
`g λ = 1_{Bᶜ} + l g` and additivity, the indicator law and homogeneity of the calculus. -/
theorem offDiagOpB_bandInvSym_mul_idℂ (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε) :
    offDiagOpB E (fun t => bandInvSym l ε t * idℂ t)
        ((bandInvSym_measurable l ε).mul idℂ_measurable) (bandInvSym_mul_idℂ_norm_le l ε hε)
      = (E.proj (Set.Ioo (l - ε) (l + ε))ᶜ measurableSet_Ioo.compl).toClm
        + (l : ℂ) • offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε)
            (bandInvSym_norm_le l ε hε) := by
  have hms : Measurable fun t => (Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t
      + (l : ℂ) • bandInvSym l ε t :=
    (indicatorB_one_measurable measurableSet_Ioo.compl).add (bandInvSym_smul_measurable l ε)
  have hbs : ∀ t, ‖(Set.Ioo (l - ε) (l + ε))ᶜ.indicator (fun _ => (1 : ℂ)) t
      + (l : ℂ) • bandInvSym l ε t‖ ≤ 1 + |l| * ε⁻¹ := fun t => by
    rw [← bandInvSym_mul_idℂ l ε hε t]
    exact bandInvSym_mul_idℂ_norm_le l ε hε t
  rw [offDiagOpB_congr E (funext fun t => bandInvSym_mul_idℂ l ε hε t) _ _ hms hbs,
    offDiagOpB_add E _ _ (indicatorB_one_measurable measurableSet_Ioo.compl)
      (indicatorB_one_bdd _) (bandInvSym_smul_measurable l ε) (bandInvSym_smul_norm_le l ε hε)
      hms hbs,
    offDiagOpB_indicator E measurableSet_Ioo.compl,
    offDiagOpB_const_smul E (l : ℂ) (bandInvSym l ε) (bandInvSym_measurable l ε)
      (bandInvSym_norm_le l ε hε)]

/-- `E(Bᶜ) y = y` when `E(B) = 0`. -/
theorem proj_compl_apply_of_proj_eq_zero (E : BorelPVM H) {B : Set ℝ} (hB : MeasurableSet B)
    (h0 : E.proj B hB = OrthogonalProjection.zero) (y : H) :
    (E.proj Bᶜ hB.compl).toClm y = y := by
  rw [proj_compl E hB y, h0]
  simp [OrthogonalProjection.zero]

/-- `R y ∈ D(∫ λ dE)`. -/
theorem mem_unbDomainB_bandInvSym (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε) (y : H) :
    offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε) y
      ∈ unbDomainB E idℂ :=
  mem_unbDomainB_offDiagOpB E idℂ (bandInvSym l ε) idℂ_measurable (bandInvSym_measurable l ε)
    (bandInvSym_norm_le l ε hε)
    (fun t => by rw [mul_comm]; exact bandInvSym_mul_idℂ_norm_le l ε hε t) y

/-- **Left inverse:** `R ((∫ λ dE − l) x) = x` for `x ∈ D(∫ λ dE)`, when `E(B) = 0`.
By (P2), `R (∫ λ dE) x = T_{g λ} x = E(Bᶜ) x + l R x`. -/
theorem bandInv_left_inverse (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero)
    {x : H} (hx : x ∈ unbDomainB E idℂ) :
    offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε)
        (unbOpB E idℂ idℂ_measurable x - (l : ℂ) • x) = x := by
  rw [map_sub, map_smul,
    offDiagOpB_unbOpB E idℂ (bandInvSym l ε) idℂ_measurable (bandInvSym_measurable l ε)
      (bandInvSym_norm_le l ε hε) ((bandInvSym_measurable l ε).mul idℂ_measurable)
      (bandInvSym_mul_idℂ_norm_le l ε hε) hx,
    offDiagOpB_bandInvSym_mul_idℂ E l ε hε]
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply]
  rw [add_sub_cancel_right]
  exact proj_compl_apply_of_proj_eq_zero E measurableSet_Ioo h0 x

/-- **Right inverse:** `(∫ λ dE − l) (R y) = y`, when `E(B) = 0`.
By (P3), `(∫ λ dE) (R y) = T_{λ g} y = E(Bᶜ) y + l R y`. -/
theorem bandInv_right_inverse (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero)
    (y : H) :
    unbOpB E idℂ idℂ_measurable
        (offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε) y)
      - (l : ℂ) • offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε)
          (bandInvSym_norm_le l ε hε) y = y := by
  rw [unbOpB_offDiagOpB E idℂ (bandInvSym l ε) idℂ_measurable (bandInvSym_measurable l ε)
      (bandInvSym_norm_le l ε hε) (idℂ_measurable.mul (bandInvSym_measurable l ε))
      (fun t => by rw [mul_comm]; exact bandInvSym_mul_idℂ_norm_le l ε hε t) y,
    offDiagOpB_congr E (funext fun t => mul_comm (idℂ t) (bandInvSym l ε t)) _ _
      ((bandInvSym_measurable l ε).mul idℂ_measurable) (bandInvSym_mul_idℂ_norm_le l ε hε),
    offDiagOpB_bandInvSym_mul_idℂ E l ε hε]
  simp only [ContinuousLinearMap.add_apply, ContinuousLinearMap.smul_apply]
  rw [add_sub_cancel_right]
  exact proj_compl_apply_of_proj_eq_zero E measurableSet_Ioo h0 y

/-! ### §12.F (P4) The headline: a zero band puts `l` in the resolvent set -/

/-- **`σ(∫ λ dE) ⊆ supp E`, at Borel grade.** If the spectral projection of the band
`(l − ε, l + ε)` is zero, then `l` lies in the resolvent set of `∫ λ dE`: the bounded
operator `R = ∫ g dE` (`bandInvSym`) is a two-sided inverse of `∫ λ dE − l` on the domain
(`bandInv_left_inverse`, `bandInv_right_inverse`), which is exactly the definition of
`resolventSet`. The converse of `exists_band_proj_zero_of_mem_resolventSet` (s913 §10). -/
theorem mem_resolventSet_of_proj_Ioo_eq_zero (E : BorelPVM H) (l ε : ℝ) (hε : 0 < ε)
    (h0 : E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    ((l : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
  set T := unbOperatorB E idℂ idℂ_measurable with hT
  set R := offDiagOpB E (bandInvSym l ε) (bandInvSym_measurable l ε) (bandInvSym_norm_le l ε hε)
    with hR
  have hleft : ∀ x : T.domain, R (T.shiftByScalar (l : ℂ) x) = (x : H) := by
    intro x
    show R (unbOpB E idℂ idℂ_measurable (x : H) - (l : ℂ) • (x : H)) = (x : H)
    exact bandInv_left_inverse E l ε hε h0 x.2
  have hmem : ∀ y : H, R y ∈ T.domain := fun y => mem_unbDomainB_bandInvSym E l ε hε y
  have hright : ∀ y : H, T.shiftByScalar (l : ℂ) ⟨R y, hmem y⟩ = y := by
    intro y
    show unbOpB E idℂ idℂ_measurable (R y) - (l : ℂ) • R y = y
    exact bandInv_right_inverse E l ε hε h0 y
  rw [UnboundedOperator.resolventSet, Set.mem_setOf_eq]
  refine ⟨⟨fun x₁ x₂ h => ?_, fun y => ⟨⟨R y, hmem y⟩, hright y⟩⟩,
    R, fun y => ⟨⟨R y, hmem y⟩, hright y, rfl⟩⟩
  apply Subtype.ext
  calc (x₁ : H) = R (T.shiftByScalar (l : ℂ) x₁) := (hleft x₁).symm
    _ = R (T.shiftByScalar (l : ℂ) x₂) := by rw [h]
    _ = (x₂ : H) := hleft x₂

/-- **`σ(∫ λ dE) ∩ ℝ = supp E`, at Borel grade.** A real `l` is in the spectrum of `∫ λ dE`
iff every band `(l − ε, l + ε)` has nonzero spectral projection: `⇒` is
`mem_resolventSet_of_proj_Ioo_eq_zero` (this section), `⇐` is
`exists_band_proj_zero_of_mem_resolventSet` (§10). -/
theorem mem_spectrum_unbOperatorB_idℂ_iff (E : BorelPVM H) (l : ℝ) :
    ((l : ℝ) : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).spectrum
      ↔ ∀ ε : ℝ, 0 < ε →
        E.proj (Set.Ioo (l - ε) (l + ε)) measurableSet_Ioo ≠ OrthogonalProjection.zero := by
  constructor
  · intro hl ε hε h0
    exact hl (mem_resolventSet_of_proj_Ioo_eq_zero E l ε hε h0)
  · intro h hres
    obtain ⟨δ, hδ, hz⟩ := exists_band_proj_zero_of_mem_resolventSet E l hres
    exact h δ hδ hz

end BorelPVM

end PhysProof

/-! ## Guards

Every public declaration above is sorry-free and pure kernel. The headline set is pinned
again in `PhysProof.lean`, because a guard reads only the environment of its own file
(the s906 gate-blind-spot finding). -/

assert_no_sorry PhysProof.BorelPVM.unbOperatorB
assert_no_sorry PhysProof.BorelPVM.inner_unbOpB
assert_no_sorry PhysProof.BorelPVM.inner_unbOpB_self
assert_no_sorry PhysProof.BorelPVM.unbOpB_eq_offDiagOpB
assert_no_sorry PhysProof.BorelPVM.eq_unbOperatorB_of_representsBW
assert_no_sorry PhysProof.BorelPVM.spectral_theoremB_operator
assert_no_sorry PhysProof.BorelPVM.idOp_eq_unbOperatorB_dirac_one
assert_no_sorry PhysProof.BorelPVM.idOp_ne_unbOperatorB_dirac_neg
assert_no_sorry PhysProof.BorelPVM.mem_unbDomainB_of_adjoint
assert_no_sorry PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
assert_no_sorry PhysProof.BorelPVM.norm_unbOpB_sq
assert_no_sorry PhysProof.BorelPVM.representsBW_unbOperatorB
assert_no_sorry PhysProof.BorelPVM.spectral_correspondenceB
assert_no_sorry PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB
assert_no_sorry PhysProof.ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
assert_no_sorry PhysProof.ProjectionValuedMeasure.integrable_sq_of_mem_clampDomain
assert_no_sorry PhysProof.ProjectionValuedMeasure.mem_clampDomain_iff_integrable
assert_no_sorry PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator
assert_no_sorry PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded_eq_unbOperatorB
assert_no_sorry PhysProof.pvmRepresentsC_iff_pvmRepresentsBorel
assert_no_sorry PhysProof.eq_of_pvmRepresentsBorel
assert_no_sorry PhysProof.SpectralMeasure.representsBW_toBorelPVM
assert_no_sorry PhysProof.SpectralMeasure.toBorelPVM_eq_lift
assert_no_sorry PhysProof.SpectralMeasure.ofBorelCalculus
assert_no_sorry PhysProof.SpectralMeasure.representsBorel_of_structure
assert_no_sorry PhysProof.pvmUnbFunctionalCalculus_eq_unbOperatorB
assert_no_sorry PhysProof.pvmUnbFunctionalCalculus_eq_lift
assert_no_sorry PhysProof.diagOpMax_representsBW
assert_no_sorry PhysProof.diag_representsBW
assert_no_sorry PhysProof.diagOpMax_eq_unbOperatorB
assert_no_sorry PhysProof.BorelPVM.unbDomainB_eq_top_of_bounded
assert_no_sorry PhysProof.BorelPVM.unbOperatorB_eq_ofContinuousLinearMap
assert_no_sorry PhysProof.BorelPVM.eq_unbOperatorB_of_dom_tie
assert_no_sorry PhysProof.BorelPVM.iIdℂ_not_real
assert_no_sorry PhysProof.BorelPVM.unbOperatorB_dirac_iIdℂ_not_selfAdjoint
assert_no_sorry PhysProof.BorelPVM.adjointDomain_dirac_iIdℂ_eq_top
assert_no_sorry PhysProof.BorelPVM.representsBW_iff_dom_tie
assert_no_sorry PhysProof.BorelPVM.isSelfAdjoint_of_dom_tie
assert_no_sorry PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_ofContinuousLinearMap
assert_no_sorry PhysProof.eq_unbOperatorB_of_spectralMeasure
assert_no_sorry PhysProof.diagGapOperator_eq_unbOperatorB
assert_no_sorry PhysProof.diagOnBasis_eq_offDiagOpB
assert_no_sorry PhysProof.BothSlotsControl.unbOpB_EC_x0
assert_no_sorry PhysProof.BothSlotsControl.offDiagIntegralB_EC_yC_x0
assert_no_sorry PhysProof.BorelPVM.inner_unbOpB_y_arbitrary_false
assert_no_sorry PhysProof.BorelPVM.inner_unbOpB_y_offdomain_witness
assert_no_sorry PhysProof.BorelPVM.scalarPVMMeasureB_eq_zero_of_proj_zero
assert_no_sorry PhysProof.BorelPVM.proj_eq_zero_of_forall_measure_zero
assert_no_sorry PhysProof.BorelPVM.proj_eq_zero_of_forall_apply
assert_no_sorry PhysProof.BorelPVM.norm_unbOpB_idℂ_sub_smul_le_of_band
assert_no_sorry PhysProof.BorelPVM.exists_band_proj_zero_of_mem_resolventSet
assert_no_sorry PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_band
assert_no_sorry PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet
assert_no_sorry PhysProof.ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM
assert_no_sorry PhysProof.UnboundedOperator.norm_le_of_mem_resolventSet
assert_no_sorry PhysProof.BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM
assert_no_sorry PhysProof.BoundedTransformLift.resolvent_eq_integralBoundedB_of_representsBW
assert_no_sorry PhysProof.BoundedTransformLift.resolvent_eq_integralBoundedB_of_representsBW'
assert_no_sorry PhysProof.BoundedTransformLift.resolvent_eq_offDiagOpB_of_representsBW
assert_no_sorry PhysProof.BoundedTransformLift.resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded
assert_no_sorry PhysProof.BoundedTransformLift.inner_offDiagOpB_unitClip
assert_no_sorry PhysProof.BoundedTransformLift.boundedTransformClm_eq_offDiagOpB
assert_no_sorry PhysProof.BoundedTransformLift.boundedTransform_toClm_eq_offDiagOpB
assert_no_sorry PhysProof.BorelPVM.scalarPVMMeasureB_offDiagOpB
assert_no_sorry PhysProof.BorelPVM.mem_unbDomainB_offDiagOpB
assert_no_sorry PhysProof.BorelPVM.offDiagOpB_unbOpB
assert_no_sorry PhysProof.BorelPVM.unbOpB_offDiagOpB
assert_no_sorry PhysProof.BorelPVM.bandInv_left_inverse
assert_no_sorry PhysProof.BorelPVM.bandInv_right_inverse
assert_no_sorry PhysProof.BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero
assert_no_sorry PhysProof.BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff

assert_pure_kernel PhysProof.BorelPVM.unbDomainB
assert_pure_kernel PhysProof.BorelPVM.unbOpB
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB
assert_pure_kernel PhysProof.BorelPVM.tendsto_tail_integral_measure
assert_pure_kernel PhysProof.BorelPVM.cauchySeq_offDiagOpB_symTrunc
assert_pure_kernel PhysProof.BorelPVM.tendsto_unbOpB
assert_pure_kernel PhysProof.BorelPVM.unbOpB_eq_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.tendsto_offDiagIntegralB_symTrunc
assert_pure_kernel PhysProof.BorelPVM.inner_unbOpB
assert_pure_kernel PhysProof.BorelPVM.inner_unbOpB_self
assert_pure_kernel PhysProof.BorelPVM.unbOpB_symmetric
assert_pure_kernel PhysProof.BorelPVM.tendsto_proj_of_monotone_univB
assert_pure_kernel PhysProof.BorelPVM.unbDomainB_dense
assert_pure_kernel PhysProof.BorelPVM.eq_unbOperatorB_of_representsBW
assert_pure_kernel PhysProof.BorelPVM.spectral_theoremB_operator
assert_pure_kernel PhysProof.BorelPVM.idOp_eq_unbOperatorB_dirac_one
assert_pure_kernel PhysProof.BorelPVM.idOp_ne_unbOperatorB_dirac_neg
assert_pure_kernel PhysProof.BorelPVM.unbOpB_proj_symBddSet
assert_pure_kernel PhysProof.BorelPVM.mem_unbDomainB_of_adjoint
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB_isSelfAdjoint
assert_pure_kernel PhysProof.BorelPVM.norm_unbOpB_sq
assert_pure_kernel PhysProof.BorelPVM.representsBW_unbOperatorB
assert_pure_kernel PhysProof.BorelPVM.representsBW_of_eq_unbOperatorB
assert_pure_kernel PhysProof.BorelPVM.spectral_correspondenceB
assert_pure_kernel PhysProof.ProjectionValuedMeasure.scalarPVMMeasure_eq_toBorelPVM
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offDiagIntegral_eq_toBorelPVM
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmBorelOp_eq_offDiagOpB
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbDomain_eq_unbDomainB
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOp_eq_unbOpB
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_unbOperatorB
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOperator_isSelfAdjoint
assert_pure_kernel PhysProof.ProjectionValuedMeasure.clampIntegral_eq_pvmBorelOp
assert_pure_kernel PhysProof.ProjectionValuedMeasure.integrable_sq_of_mem_clampDomain
assert_pure_kernel PhysProof.ProjectionValuedMeasure.mem_clampDomain_iff_integrable
assert_pure_kernel PhysProof.ProjectionValuedMeasure.tendsto_clampIntegral_pvmUnbOp
assert_pure_kernel PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded_eq_pvmUnbOperator
assert_pure_kernel PhysProof.ProjectionValuedMeasure.clampedIntegralUnbounded_eq_unbOperatorB
assert_pure_kernel PhysProof.pvmRepresentsC_iff_pvmRepresentsBorel
assert_pure_kernel PhysProof.eq_of_pvmRepresentsBorel
assert_pure_kernel PhysProof.SpectralMeasure.representsBW_toBorelPVM
assert_pure_kernel PhysProof.SpectralMeasure.toBorelPVM_eq_lift
assert_pure_kernel PhysProof.SpectralMeasure.ofBorelCalculus
assert_pure_kernel PhysProof.SpectralMeasure.representsBorel_of_structure
assert_pure_kernel PhysProof.pvmUnbFunctionalCalculus_eq_unbOperatorB
assert_pure_kernel PhysProof.pvmUnbFunctionalCalculus_eq_lift
assert_pure_kernel PhysProof.diagOpMax_representsBW
assert_pure_kernel PhysProof.diagOpMax_eq_unbOperatorB
assert_pure_kernel PhysProof.BorelPVM.unbDomainB_eq_top_of_bounded
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB_eq_ofContinuousLinearMap
assert_pure_kernel PhysProof.BorelPVM.eq_unbOperatorB_of_dom_tie
assert_pure_kernel PhysProof.BorelPVM.iIdℂ_not_real
assert_pure_kernel PhysProof.BorelPVM.unbOperatorB_dirac_iIdℂ_not_selfAdjoint
assert_pure_kernel PhysProof.BorelPVM.adjointDomain_dirac_iIdℂ_eq_top
assert_pure_kernel PhysProof.BorelPVM.representsBW_iff_dom_tie
assert_pure_kernel PhysProof.BorelPVM.isSelfAdjoint_of_dom_tie
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pvmUnbOperator_eq_ofContinuousLinearMap
assert_pure_kernel PhysProof.eq_unbOperatorB_of_spectralMeasure
assert_pure_kernel PhysProof.diagGapOperator_eq_unbOperatorB
assert_pure_kernel PhysProof.diagOnBasis_eq_offDiagOpB
assert_pure_kernel PhysProof.BothSlotsControl.unbOpB_EC_x0
assert_pure_kernel PhysProof.BothSlotsControl.offDiagIntegralB_EC_yC_x0
assert_pure_kernel PhysProof.BorelPVM.inner_unbOpB_y_arbitrary_false
assert_pure_kernel PhysProof.BorelPVM.inner_unbOpB_y_offdomain_witness
assert_pure_kernel PhysProof.BorelPVM.scalarPVMMeasureB_eq_zero_of_proj_zero
assert_pure_kernel PhysProof.BorelPVM.proj_eq_zero_of_forall_measure_zero
assert_pure_kernel PhysProof.BorelPVM.proj_eq_zero_of_forall_apply
assert_pure_kernel PhysProof.BorelPVM.norm_unbOpB_idℂ_sub_smul_le_of_band
assert_pure_kernel PhysProof.BorelPVM.exists_band_proj_zero_of_mem_resolventSet
assert_pure_kernel PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_band
assert_pure_kernel PhysProof.BorelPVM.proj_Ioo_eq_zero_of_forall_mem_resolventSet
assert_pure_kernel PhysProof.ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM
assert_pure_kernel PhysProof.UnboundedOperator.norm_le_of_mem_resolventSet
assert_pure_kernel PhysProof.BorelPVM.cfcApply_eq_offDiagOpB_spectralBorelPVM
assert_pure_kernel PhysProof.BoundedTransformLift.resolvent_eq_integralBoundedB_of_representsBW
assert_pure_kernel PhysProof.BoundedTransformLift.resolvent_eq_integralBoundedB_of_representsBW'
assert_pure_kernel PhysProof.BoundedTransformLift.resolvent_eq_offDiagOpB_of_representsBW
assert_pure_kernel PhysProof.BoundedTransformLift.resolvent_eq_offDiagOpB_spectralBorelPVMUnbounded
assert_pure_kernel PhysProof.BoundedTransformLift.inner_offDiagOpB_unitClip
assert_pure_kernel PhysProof.BoundedTransformLift.boundedTransformClm_eq_offDiagOpB
assert_pure_kernel PhysProof.BoundedTransformLift.boundedTransform_toClm_eq_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.scalarPVMMeasureB_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.mem_unbDomainB_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.offDiagOpB_unbOpB
assert_pure_kernel PhysProof.BorelPVM.unbOpB_offDiagOpB
assert_pure_kernel PhysProof.BorelPVM.bandInv_left_inverse
assert_pure_kernel PhysProof.BorelPVM.bandInv_right_inverse
assert_pure_kernel PhysProof.BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero
assert_pure_kernel PhysProof.BorelPVM.mem_spectrum_unbOperatorB_idℂ_iff

/- PLAIN
Think of a graphic equaliser that assigns a gain to every frequency band. For a bounded
gain the settings apply to any sound. For a gain that grows without limit (the energy
knob, say), only sounds whose loud bands carry finite total power after amplification can
be played at all; that restriction is the domain. On those sounds, turning the knob up
band by band and taking the limit gives one well-defined output, and for a real-valued
gain the result is balanced in the strong sense (self-adjoint). The file also shows that
three equalisers built separately in the library were the same device all along.
confidence: 72
breaks: an equaliser acts on a fixed list of discrete bands, while a spectral measure can spread continuously with no bands at all, and self-adjointness is a statement about domains that no audio analogy captures.
-/
