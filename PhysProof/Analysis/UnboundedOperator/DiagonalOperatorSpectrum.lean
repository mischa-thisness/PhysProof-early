/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The point spectrum of the diagonal operator, read off the diagonal (s588)

`DiagonalOperator.lean` (s584–585) builds the genuinely *unbounded* diagonal
operator `D` with real eigenvalues `λ : ℕ → ℝ` on `ℓ²(ℕ, ℂ)`, equips it with an
unconditional Stone isometry `e^{is·D}` and (via a Nelson use-site) essential
self-adjointness. But the *defining physical identity* it keeps invoking —
`N |n⟩ = n |n⟩` for the number operator — was never actually a theorem there.
This module closes that gap and reads the **entire point spectrum** off the
diagonal, with **no spectral theorem** and **no new axiom**:

1. **The eigenvalue equation** `diagOp_apply_single`:
      `D (a · eₖ) = λₖ · (a · eₖ)`,   `eₖ = lp.single 2 k 1`.
   A one-line pointwise identity: `(λⱼ xⱼ)` collapses to `λₖ` exactly on the
   support of a basis vector.

2. **The point-spectrum characterization** `diagOp_pointSpectrum`:
      `σₚ(D) = { λₖ : k ∈ ℕ }`   (`= Set.range (fun k => (λ k : ℂ))`).
   - **⊇** Each `λₖ` is an eigenvalue, witnessed by `eₖ ≠ 0`.
   - **⊆** Any eigenvalue `z` has a nonzero finitely-supported eigenvector `x`;
     at any index `k` with `xₖ ≠ 0`, the diagonal kernel condition forces
     `(λₖ − z) xₖ = 0`, hence `z = λₖ`. No off-diagonal eigenvector exists
     because the operator is literally diagonal.
   The argument never uses injectivity of `λ`, so it is exact even with
   repeated eigenvalues (`Set.range` collapses the duplicates).

3. **The number operator** `N |n⟩ = n |n⟩` (`numberOperator_apply_single`),
   its spectrum `σₚ(N) = ℕ ⊂ ℂ` (`numberOperator_pointSpectrum`), its
   **ground state** `0 ∈ σₚ(N)`, its **first excited state** `1 ∈ σₚ(N)`, and
   its **spectral gap = 1**: every eigenvalue is real and either `0` or `≥ 1`
   (`numberOperator_spectral_gap`). This is the discrete-spectrum,
   bounded-below structure of the quantum-harmonic-oscillator occupation
   number — derived, not postulated.

This is the s585 open question answered: the spectrum of the concrete unbounded
operator is established *directly from diagonal structure*, the same elementary
way density was, sidestepping the spectral theorem entirely. It connects the
s584 operator to the project's `pointSpectrum` machinery in
`Spectrum.lean`.

**Why the point spectrum and not the full `spectrum`.** `diagOp` is defined on
the finitely-supported *core*, and `(D − z)` maps finite-support vectors to
finite-support vectors — whose range is dense but never all of `ℓ²`. So
`shiftByScalar z` is *never* surjective on the core, and the `resolventSet` of
`Spectrum.lean` (which requires bijectivity `domain → H`) is empty for the
*un-closed* `diagOp`. The honest full-spectrum statement `σ(D̄) = closure {λₖ}`
is a fact about the **closure** `D̄` (self-adjoint, since `diagOp` is essentially
self-adjoint — `diagOp_isEssSelfAdjoint`, s585), and needs the closure /
bounded-inverse construction, not the bare core. The **point** spectrum, by
contrast, is well-posed directly on the core: every eigenvector `eₖ` already
lives in the finite-support domain. That is what this module establishes.

Charter Layer 1. No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VII (point spectrum).
* Reed-Simon, *Methods of Modern Mathematical Physics II*, X.39 (number operator).
-/

/- @dashboard
id: diagonal_operator_spectrum
label: Diagonal Spectrum σ(D_max) = closure{λₖ} (DiagonalOperatorSpectrum)
phase: 1
difficulty: hard
blocks:
blockedBy: diagonal_operator, diagonal_operator_maximal, operator_closure, spectrum
desc: Computes the complete spectral picture of the diagonal operator: σₚ(D) = {λₖ} on the core, D̄ = D_max (closure equals the maximal multiplication operator), an explicit bounded resolvent diag(1/(λₖ − z)), and the full spectrum σ(D_max) = closure{λₖ}; specialised to the number operator, σ(N_max) = ℕ with spectral gap exactly 1.
relevance: The capstone of the s588–s600 diagonal spectral arc — the first complete first-principles spectrum of a genuinely unbounded self-adjoint operator in the repository, obtained WITHOUT the spectral theorem: eigenvalues are read off the diagonal, and the resolvent is built by hand as a bounded multiplication operator with norm 1/infDist(z, {λₖ}). numberOperatorMax_spectrum_gap is a mass-gap-shaped fact (0 in the spectrum, the strip 0 < Re z < 1 spectrum-free), the toy-model template for the Yang-Mills gap predicate. Key theorems: closure_diagOp_eq_diagOpMax, diagOpMax_spectrum, numberOperatorMax_spectrum_eq, numberOperatorMax_spectrum_gap.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean, PhysProof/Analysis/UnboundedOperator/Spectrum.lean, PhysProof/Analysis/UnboundedOperator/Closure.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Spectrum — functional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Spectrum_(functional_analysis) | wiki
  - Resolvent formalism (Wikipedia) | https://en.wikipedia.org/wiki/Resolvent_formalism | wiki
  - Spectral gap (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_gap | wiki
---
# The full spectrum of the diagonal operator

End-to-end spectral computation for the diagonal model: point spectrum
`σₚ(D) = {λₖ}` read directly off the diagonal, the closure identity
`D̄ = D_max`, a hand-built bounded resolvent `diag(1 ÷ (λₖ − z))`, and the
full spectrum `σ(D_max) = closure{λₖ}`. For the number operator this yields
`σ(N_max) = ℕ` — energies exactly `{0, 1, 2, …}` with spectral gap `1`,
axiom-free. Sorry-free and declares no axiom. Since s808 the self-adjointness
theorems here are axiom-free too: they no longer inherit the Nelson dependency,
because `D_max` is self-adjoint by direct Riesz computation
(`diagOpMax_isSelfAdjoint_direct`) rather than through essential
self-adjointness of the core.
-/
/- PLAIN
Imagine an infinite piano whose key number k is tuned to pitch lam k: this file proves the instrument's complete set of resonant values — its **spectrum** — is exactly those tunings plus their limit points, worked out by hand rather than quoted from a big theorem. Tuning key n to pitch n gives a quantum energy ladder whose bottom rung is 0 and next rung is 1, with machine-checked silence in between: a toy mass gap.
confidence: 72
breaks: limit points of the tunings belong to the spectrum though no single key attains them, and the operator-closure bookkeeping (D-bar = D_max) has no piano counterpart
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="44" x2="72" y2="44" stroke="var(--text3)"/>
  <circle cx="16" cy="44" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="26" cy="44" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="34" cy="44" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="40" cy="44" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="45" cy="44" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="49" cy="44" r="2" fill="var(--text2)" stroke="none"/>
  <circle cx="56" cy="44" r="2.6" stroke="var(--green)"/>
  <text x="50" y="36" font-size="7" fill="var(--green)" stroke="none">limit point</text>
  <path d="M14 56 h44" stroke="var(--green)" stroke-width="2.4"/>
  <text x="12" y="68" font-size="7" fill="var(--green)" stroke="none">spectrum = dots plus their limits</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalOperator
import PhysProof.Analysis.UnboundedOperator.Spectrum
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorMaximal
import Mathlib.Topology.Sequences

namespace PhysProof

namespace UnboundedOperator

/-! ### The eigenvalue equation `D (a·eₖ) = λₖ (a·eₖ)` -/

/-- **The diagonal operator acts on a basis vector by its eigenvalue.**
    `D (a · eₖ) = λₖ · (a · eₖ)` where `eₖ = lp.single 2 k 1`. Pointwise the
    coefficient `λⱼ` multiplies `(lp.single 2 k a) j`, which vanishes off `k`,
    so only the value `λₖ` survives — the defining property of a diagonal
    operator, here for the genuinely unbounded `D`. -/
theorem diagOp_apply_single (lam : ℕ → ℝ) (k : ℕ) (a : ℂ) :
    (diagOp lam).toFun ⟨lp.single 2 k a, single_mem_finiteSupp k a⟩
      = (lam k : ℂ) • lp.single 2 k a := by
  -- the coercion of the explicit domain element back to ℓ² is the basis vector
  have hcoe : ((⟨lp.single 2 k a, single_mem_finiteSupp k a⟩ : (diagOp lam).domain) : DiagH)
      = lp.single 2 k a := rfl
  apply lp.ext
  funext j
  rw [diagOp_toFun_apply, hcoe, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
  by_cases hjk : j = k
  · subst hjk; rfl
  · simp only [lp.single_apply, Pi.single_eq_of_ne hjk, mul_zero]

/-- A single basis vector `eₖ = lp.single 2 k 1` is nonzero in `ℓ²`
    (its `k`-th coordinate is `1`). -/
lemma single_one_ne_zero (k : ℕ) : (lp.single 2 k (1 : ℂ)) ≠ (0 : DiagH) := by
  intro h
  have h1 := congrArg (fun f : DiagH => f k) h
  simp only [lp.single_apply_self, lp.coeFn_zero, Pi.zero_apply] at h1
  exact one_ne_zero h1

/-! ### The point spectrum is exactly the eigenvalue set -/

/-- **Every `λₖ` is an eigenvalue of `D`** — the forward inclusion
    `{λₖ} ⊆ σₚ(D)`. The eigenvector is the basis vector `eₖ = lp.single 2 k 1`,
    which is nonzero and satisfies `(D − λₖ) eₖ = 0` by the eigenvalue
    equation. -/
theorem diagOp_lam_mem_pointSpectrum (lam : ℕ → ℝ) (k : ℕ) :
    (lam k : ℂ) ∈ (diagOp lam).pointSpectrum := by
  refine ⟨⟨lp.single 2 k 1, single_mem_finiteSupp k 1⟩, ?_, ?_⟩
  · -- the basis vector is a nonzero element of the domain
    exact fun hzero => single_one_ne_zero k (Submodule.coe_eq_zero.mpr hzero)
  · -- (D − λₖ) eₖ = λₖ eₖ − λₖ eₖ = 0
    have heq : (diagOp lam).shiftByScalar (lam k : ℂ)
          ⟨lp.single 2 k 1, single_mem_finiteSupp k 1⟩
        = (diagOp lam).toFun ⟨lp.single 2 k 1, single_mem_finiteSupp k 1⟩
          - (lam k : ℂ) • lp.single 2 k 1 := rfl
    rw [heq, diagOp_apply_single, sub_self]

/-- **Every eigenvalue of `D` is some `λₖ`** — the reverse inclusion
    `σₚ(D) ⊆ {λₖ}`. A nonzero eigenvector `x` has some coordinate `xₖ ≠ 0`;
    the diagonal kernel condition `(λₖ − z) xₖ = 0` at that index forces
    `z = λₖ`. No injectivity of `λ` is used, so repeated eigenvalues are
    handled automatically. -/
theorem diagOp_pointSpectrum_subset_range (lam : ℕ → ℝ) :
    (diagOp lam).pointSpectrum ⊆ Set.range (fun k => (lam k : ℂ)) := by
  rintro z ⟨x, hx0, hxeq⟩
  -- the underlying ℓ² vector is nonzero, so it has a nonzero coordinate
  have hxne : (↑x : DiagH) ≠ 0 := fun h => hx0 (Submodule.coe_eq_zero.mp h)
  obtain ⟨k, hk⟩ : ∃ k, (↑x : DiagH) k ≠ 0 := by
    by_contra hcon
    rw [not_exists] at hcon
    apply hxne
    apply lp.eq_zero_iff_coeFn_eq_zero.mpr
    funext j
    exact not_not.mp (hcon j)
  refine ⟨k, ?_⟩
  -- evaluate the kernel condition (D − z) x = 0 at the index k
  have hsub0 : (diagOp lam).toFun x - z • (↑x : DiagH) = 0 := hxeq
  have hk_eq : (lam k : ℂ) * (↑x : DiagH) k - z * (↑x : DiagH) k = 0 := by
    have h2 : ((diagOp lam).toFun x - z • (↑x : DiagH)) k = (0 : DiagH) k := by rw [hsub0]
    rwa [lp.coeFn_sub, Pi.sub_apply, diagOp_toFun_apply, lp.coeFn_smul, Pi.smul_apply,
      smul_eq_mul, lp.coeFn_zero, Pi.zero_apply] at h2
  -- factor (λₖ − z) xₖ = 0; xₖ ≠ 0 ⇒ λₖ = z
  have hfac : ((lam k : ℂ) - z) * (↑x : DiagH) k = 0 := by rw [sub_mul]; exact hk_eq
  rcases mul_eq_zero.mp hfac with h | h
  · exact sub_eq_zero.mp h
  · exact absurd h hk

/-- **The point spectrum of the diagonal operator is exactly its eigenvalue
    set** `σₚ(D) = { λₖ : k ∈ ℕ }`, established directly from diagonal structure
    with no spectral theorem. -/
theorem diagOp_pointSpectrum (lam : ℕ → ℝ) :
    (diagOp lam).pointSpectrum = Set.range (fun k => (lam k : ℂ)) := by
  apply Set.Subset.antisymm (diagOp_pointSpectrum_subset_range lam)
  rintro z ⟨k, rfl⟩
  exact diagOp_lam_mem_pointSpectrum lam k

/-- **The eigenvalues of a real diagonal operator are real** — `σₚ(D) ⊆ ℝ ⊂ ℂ`.
    A direct, elementary witness of the self-adjoint spectral-reality principle
    (`spectrum_real`): here it is read straight off the real eigenvalue sequence
    `λ : ℕ → ℝ` via `diagOp_pointSpectrum`, rather than routed through the adjoint
    machinery. -/
theorem diagOp_pointSpectrum_real (lam : ℕ → ℝ) :
    (diagOp lam).pointSpectrum ⊆ {z : ℂ | z.im = 0} := by
  rw [diagOp_pointSpectrum]
  rintro z ⟨k, rfl⟩
  simp [Complex.ofReal_im]

/-! ### The number operator `N |n⟩ = n |n⟩` and its spectrum -/

/-- **`N |n⟩ = n |n⟩`** — the defining eigenvalue equation of the number
    operator, the special case `λ n = n` of `diagOp_apply_single`. The physical
    identity the module repeatedly invokes, now a theorem. -/
theorem numberOperator_apply_single (n : ℕ) (a : ℂ) :
    numberOperator.toFun ⟨lp.single 2 n a, single_mem_finiteSupp n a⟩
      = (n : ℂ) • lp.single 2 n a := by
  have h := diagOp_apply_single (fun m => (m : ℝ)) n a
  simp only [Complex.ofReal_natCast] at h
  exact h

/-- **The spectrum of the number operator is the natural numbers**
    `σₚ(N) = ℕ ⊂ ℂ`. The discrete, bounded-below occupation-number spectrum,
    derived from the diagonal structure. -/
theorem numberOperator_pointSpectrum :
    numberOperator.pointSpectrum = Set.range (fun n : ℕ => (n : ℂ)) := by
  have h : numberOperator.pointSpectrum = (diagOp (fun n => (n : ℝ))).pointSpectrum := rfl
  rw [h, diagOp_pointSpectrum]
  simp only [Complex.ofReal_natCast]

/-- **The ground state** `0 ∈ σₚ(N)` — the vacuum `|0⟩` has occupation number
    zero, the bottom of the spectrum. -/
theorem numberOperator_groundState_mem : (0 : ℂ) ∈ numberOperator.pointSpectrum := by
  rw [numberOperator_pointSpectrum]
  exact ⟨0, by norm_num⟩

/-- **The first excited state** `1 ∈ σₚ(N)` — `|1⟩` has occupation number one,
    realising the spectral gap above the ground state. -/
theorem numberOperator_firstExcited_mem : (1 : ℂ) ∈ numberOperator.pointSpectrum := by
  rw [numberOperator_pointSpectrum]
  exact ⟨1, by norm_num⟩

/-- **The spectral gap of the number operator is `1`.** Every eigenvalue is
    real (`z.im = 0`) and either the ground-state value `0` or at least `1` —
    there is no eigenvalue strictly between `0` and `1`. Together with
    `numberOperator_firstExcited_mem` (`1` *is* attained) this pins the gap
    above the ground state at exactly `1`. -/
theorem numberOperator_spectral_gap {z : ℂ} (hz : z ∈ numberOperator.pointSpectrum) :
    z = 0 ∨ (z.im = 0 ∧ 1 ≤ z.re) := by
  rw [numberOperator_pointSpectrum] at hz
  obtain ⟨n, rfl⟩ := hz
  rcases Nat.eq_zero_or_pos n with h | h
  · subst h; left; norm_num
  · right
    refine ⟨Complex.natCast_im n, ?_⟩
    rw [Complex.natCast_re]
    exact_mod_cast h

/-! ### Closability, the elementary (axiom-free) way -/

open Filter Topology in
/-- **The diagonal operator is closable — axiom-free.** If `(0, y)` is a limit of
graph points `(xₙ, D xₙ)`, then at each coordinate `k`, `(D xₙ)ₖ = λₖ (xₙ)ₖ → λₖ·0 = 0`
(coordinate evaluation is `1`-Lipschitz on `ℓ²`, `lp.norm_apply_le_norm`), while also
`(D xₙ)ₖ → yₖ`; by uniqueness of limits `yₖ = 0` for all `k`, so `y = 0`. This is the
single-valuedness of the closed graph proved by an elementary limit argument, with
**no appeal to essential self-adjointness** — so it lifts the Nelson dependency off
the point-spectrum transport below. -/
theorem diagOp_isClosable (lam : ℕ → ℝ) : (diagOp lam).IsClosable := by
  intro y h0y
  rw [mem_closure_iff_seq_limit] at h0y
  obtain ⟨p, hp_mem, hp_tend⟩ := h0y
  have h1 : Tendsto (fun n => (p n).1) atTop (𝓝 (0 : DiagH)) :=
    (continuous_fst.tendsto _).comp hp_tend
  have h2 : Tendsto (fun n => (p n).2) atTop (𝓝 y) :=
    (continuous_snd.tendsto _).comp hp_tend
  -- coordinate evaluation is continuous on ℓ² (1-Lipschitz)
  have coord : ∀ (f : ℕ → DiagH) (g : DiagH), Tendsto f atTop (𝓝 g) →
      ∀ j, Tendsto (fun n => (f n) j) atTop (𝓝 (g j)) := by
    intro f g hfg j
    rw [tendsto_iff_norm_sub_tendsto_zero] at hfg ⊢
    refine squeeze_zero (fun n => norm_nonneg _) (fun n => ?_) hfg
    calc ‖(f n) j - g j‖ = ‖((f n) - g) j‖ := by rw [lp.coeFn_sub, Pi.sub_apply]
      _ ≤ ‖(f n) - g‖ := lp.norm_apply_le_norm (by norm_num) _ j
  apply lp.eq_zero_iff_coeFn_eq_zero.mpr
  funext k
  have hc1 : Tendsto (fun n => (p n).1 k) atTop (𝓝 0) := by
    have := coord _ _ h1 k; simpa using this
  have hc2 : Tendsto (fun n => (p n).2 k) atTop (𝓝 (y k)) := coord _ _ h2 k
  -- the diagonal graph relation at coordinate k
  have hrel : ∀ n, (p n).2 k = (lam k : ℂ) * (p n).1 k := by
    intro n
    obtain ⟨z, hz⟩ := SetLike.mem_coe.mp (hp_mem n)
    have e1 : (↑z : DiagH) = (p n).1 := congrArg Prod.fst hz
    have e2 : (diagOp lam).toFun z = (p n).2 := congrArg Prod.snd hz
    rw [← e2, ← e1]
    exact diagOp_toFun_apply lam z k
  have hlim : Tendsto (fun n => (p n).2 k) atTop (𝓝 0) := by
    have hm : Tendsto (fun n => (lam k : ℂ) * (p n).1 k) atTop (𝓝 ((lam k : ℂ) * 0)) :=
      tendsto_const_nhds.mul hc1
    rw [mul_zero] at hm
    simp only [hrel]
    exact hm
  exact tendsto_nhds_unique hc2 hlim

/-! ### The closure is the maximal multiplication operator: `D̄ = D_max` -/

open Filter Topology in
/-- **`D_max ⊆ D̄`** — the reverse of `closure_diagOp_le_diagOpMax` (s596). Every
maximal-domain graph point `(x, D_max x)` is the limit of its finite truncations
`(xₙ, D_max xₙ)`, each a graph point of the core `diagOp`: writing both coordinates
as `lp` sums of basis vectors (`lp.hasSum_single`), the partial-sum pairs lie in the
(submodule) graph of `diagOp`, and converge to `(x, D_max x)`, which is therefore in
`closure Γ(diagOp) = Γ(D̄)`. The s584 density argument, run on the graph. -/
theorem diagOpMax_le_closure (lam : ℕ → ℝ) :
    (UnboundedOperator.closure (diagOp lam)).IsExtensionOf (diagOpMax lam) := by
  rw [UnboundedOperator.IsExtensionOf, closure_graph (diagOp_isClosable lam)]
  rintro p ⟨x, rfl⟩
  have hsum : HasSum
      (fun k => ((lp.single 2 k ((x : DiagH) k) : DiagH),
                 (lp.single 2 k (((diagOpMax lam).toFun x : DiagH) k) : DiagH)))
      ((x : DiagH), ((diagOpMax lam).toFun x : DiagH)) :=
    (lp.hasSum_single (by norm_num) (x : DiagH)).prodMk
      (lp.hasSum_single (by norm_num) ((diagOpMax lam).toFun x))
  refine mem_closure_of_tendsto hsum ?_
  filter_upwards with s
  rw [SetLike.mem_coe]
  refine Submodule.sum_mem _ (fun k _ => ?_)
  refine ⟨⟨lp.single 2 k ((x : DiagH) k), single_mem_finiteSupp k _⟩, ?_⟩
  apply Prod.ext
  · rfl
  · rw [diagOp_apply_single, diagOpMax_toFun_apply, ← lp.single_smul, smul_eq_mul]

/-- **`D̄ = D_max`** — the abstract closure of the core diagonal operator *is* the
explicit maximal multiplication operator. By antisymmetry of `D̄ ⊆ D_max` (s596) and
`D_max ⊆ D̄` (above), the graphs coincide, hence (by `ext`) the operators. -/
theorem closure_diagOp_eq_diagOpMax (lam : ℕ → ℝ) :
    UnboundedOperator.closure (diagOp lam) = diagOpMax lam :=
  UnboundedOperator.ext
    (Set.Subset.antisymm (closure_diagOp_le_diagOpMax lam) (diagOpMax_le_closure lam))

/-- **The maximal multiplication operator is self-adjoint.** The explicit
unbounded self-adjoint operator `(D_max x)ₖ = λₖ xₖ` on `{Σ λₖ²|xₖ|² < ∞}`.

**s808: the Nelson dependency is gone.** The original proof (s593/s596) went
`D_max = D̄` (`closure_diagOp_eq_diagOpMax`) and then quoted
`diagOp_closure_isSelfAdjoint`, which routes through
`nelson_analytic_vector_ess_self_adjoint_axiom`. It now delegates to
`diagOpMax_isSelfAdjoint_direct` (DiagonalOperatorMaximal.lean), the direct
Riesz computation: symmetry plus `D(D_max*) ⊆ D(D_max)`, the latter read off
one coordinate at a time against the basis vectors. Pure kernel.

The statement and every call site are unchanged; what changed is the axiom
closure. Consumers that inherited Nelson only through this lemma — including
`exists_selfAdjoint_proper_domain_yields_false` (SpectralTheorem.lean), the
s807 spectral inconsistency — are now Nelson-free, which narrows that
inconsistency from three axioms to two. `closure_diagOp_eq_diagOpMax` remains
proved and available; it is simply no longer needed here. -/
theorem diagOpMax_isSelfAdjoint (lam : ℕ → ℝ) : (diagOpMax lam).IsSelfAdjoint :=
  diagOpMax_isSelfAdjoint_direct lam

/-! ### The self-adjoint closure `D̄`

Stated *after* `closure_diagOp_eq_diagOpMax` since s808. Both theorems below
were declared earlier in this file and proved through
`isSelfAdjoint_closure_of_isEssSelfAdjoint (diagOp_isEssSelfAdjoint …)`, which
rests on `nelson_analytic_vector_ess_self_adjoint_axiom`; their docstrings
carried a standing HONESTY NOTE recording that dependency.

The dependency was never necessary. `D̄ = D_max` was already proved above, and
`D_max` is self-adjoint by the direct Riesz computation (s808), so transporting
across the identification discharges both statements from the kernel alone. The
declarations moved down to where that identification is in scope; the
statements, the names and the guards are unchanged, and nothing outside this
file consumed either one. -/

/-- **The closure `D̄` of the diagonal operator is self-adjoint** — pure kernel
since s808. `D̄ = D_max` (`closure_diagOp_eq_diagOpMax`) and `D_max` is
self-adjoint without Nelson (`diagOpMax_isSelfAdjoint`). This is the
self-adjoint operator the full spectrum `σ(D̄) = closure {λₖ}` lives on.

The earlier route via `diagOp_isEssSelfAdjoint` remains available; it carried
the Nelson axiom until s918, when Nelson's theorem was proved, and is pure
kernel now. It is simply not what proves this. -/
theorem diagOp_closure_isSelfAdjoint (lam : ℕ → ℝ) :
    (UnboundedOperator.closure (diagOp lam)).IsSelfAdjoint := by
  rw [closure_diagOp_eq_diagOpMax]
  exact diagOpMax_isSelfAdjoint lam

/-- **The closure of the number operator `N̄` is self-adjoint** — the canonical
unbounded self-adjoint operator, here as a genuine `IsSelfAdjoint`
`UnboundedOperator`. Pure kernel since s808. -/
theorem numberOperator_closure_isSelfAdjoint :
    (UnboundedOperator.closure numberOperator).IsSelfAdjoint :=
  diagOp_closure_isSelfAdjoint (fun n => (n : ℝ))

/-! ### The point spectrum survives passage to the closure -/

/-- **Each eigenvalue `λₖ` is still an eigenvalue of the self-adjoint closure `D̄`.**
The eigen-graph-point `(eₖ, λₖ eₖ)` of `D` lies in `D̄`'s graph (since `D̄` extends
`D`), so `eₖ` is a nonzero eigenvector of `D̄` with eigenvalue `λₖ`. This transports
the core point spectrum (s588) onto the genuine self-adjoint operator `D̄` (s593) —
the spectrum lives on the closure, and it still contains every `λₖ`. Axiom-free:
closability comes from the elementary `diagOp_isClosable`, not from Nelson. -/
theorem diagOp_closure_lam_mem_pointSpectrum (lam : ℕ → ℝ) (k : ℕ) :
    (lam k : ℂ) ∈ (UnboundedOperator.closure (diagOp lam)).pointSpectrum := by
  have hT : (diagOp lam).IsClosable := diagOp_isClosable lam
  -- the eigen graph point of D, transported into D̄'s graph (D̄ extends D)
  have hcore : (lp.single 2 k 1, (lam k : ℂ) • lp.single 2 k 1)
      ∈ ((diagOp lam).graph : Set (DiagH × DiagH)) := by
    refine SetLike.mem_coe.mpr ⟨⟨lp.single 2 k 1, single_mem_finiteSupp k 1⟩, ?_⟩
    rw [diagOp_apply_single]
  have hmem := (UnboundedOperator.closure_isExtension hT) hcore
  obtain ⟨x, hx⟩ := SetLike.mem_coe.mp hmem
  have hfst : (↑x : DiagH) = lp.single 2 k 1 := congrArg Prod.fst hx
  have hsnd : (UnboundedOperator.closure (diagOp lam)).toFun x
      = (lam k : ℂ) • lp.single 2 k 1 := congrArg Prod.snd hx
  refine ⟨x, ?_, ?_⟩
  · intro hx0
    apply single_one_ne_zero k
    rw [← hfst, hx0]; simp
  · change (UnboundedOperator.closure (diagOp lam)).toFun x - (lam k : ℂ) • (↑x : DiagH) = 0
    rw [hsnd, hfst, sub_self]

/-- **The number operator's occupation spectrum survives to `N̄`:** every `n ∈ ℕ`
is an eigenvalue of the self-adjoint closure `N̄`. -/
theorem numberOperator_closure_n_mem_pointSpectrum (n : ℕ) :
    (n : ℂ) ∈ (UnboundedOperator.closure numberOperator).pointSpectrum := by
  have h := diagOp_closure_lam_mem_pointSpectrum (fun m => (m : ℝ)) n
  rwa [Complex.ofReal_natCast] at h

/-! ### The exact point spectrum of the self-adjoint operator `D_max` -/

/-- **Each `λₖ` is an eigenvalue of `D_max`** — free, since `D_max = D̄` and `λₖ`
is an eigenvalue of `D̄` (s594). -/
theorem diagOpMax_lam_mem_pointSpectrum (lam : ℕ → ℝ) (k : ℕ) :
    (lam k : ℂ) ∈ (diagOpMax lam).pointSpectrum := by
  rw [← closure_diagOp_eq_diagOpMax]
  exact diagOp_closure_lam_mem_pointSpectrum lam k

/-- **No new eigenvalues appear on the maximal domain:** `σₚ(D_max) ⊆ {λₖ}`. The
same coordinate argument as the core (s588) — a nonzero eigenvector has some
`xₖ ≠ 0`, and the diagonal kernel condition `(λₖ − z) xₖ = 0` forces `z = λₖ`. -/
theorem diagOpMax_pointSpectrum_subset_range (lam : ℕ → ℝ) :
    (diagOpMax lam).pointSpectrum ⊆ Set.range (fun k => (lam k : ℂ)) := by
  rintro z ⟨x, hx0, hxeq⟩
  have hxne : (↑x : DiagH) ≠ 0 := fun h => hx0 (Submodule.coe_eq_zero.mp h)
  obtain ⟨k, hk⟩ : ∃ k, (↑x : DiagH) k ≠ 0 := by
    by_contra hcon
    rw [not_exists] at hcon
    exact hxne (lp.eq_zero_iff_coeFn_eq_zero.mpr (by funext j; exact not_not.mp (hcon j)))
  refine ⟨k, ?_⟩
  have hsub0 : (diagOpMax lam).toFun x - z • (↑x : DiagH) = 0 := hxeq
  have hk_eq : (lam k : ℂ) * (↑x : DiagH) k - z * (↑x : DiagH) k = 0 := by
    have h2 : ((diagOpMax lam).toFun x - z • (↑x : DiagH)) k = (0 : DiagH) k := by rw [hsub0]
    rwa [lp.coeFn_sub, Pi.sub_apply, diagOpMax_toFun_apply, lp.coeFn_smul, Pi.smul_apply,
      smul_eq_mul, lp.coeFn_zero, Pi.zero_apply] at h2
  have hfac : ((lam k : ℂ) - z) * (↑x : DiagH) k = 0 := by rw [sub_mul]; exact hk_eq
  rcases mul_eq_zero.mp hfac with h | h
  · exact sub_eq_zero.mp h
  · exact absurd h hk

/-- **The point spectrum of the self-adjoint maximal multiplication operator is
exactly its eigenvalue set:** `σₚ(D_max) = { λₖ }`. The eigenvalues do not change
on passage from the core to the closure `D̄ = D_max`. -/
theorem diagOpMax_pointSpectrum (lam : ℕ → ℝ) :
    (diagOpMax lam).pointSpectrum = Set.range (fun k => (lam k : ℂ)) := by
  apply Set.Subset.antisymm (diagOpMax_pointSpectrum_subset_range lam)
  rintro z ⟨k, rfl⟩
  exact diagOpMax_lam_mem_pointSpectrum lam k

/-! ### The spectrum contains the eigenvalue closure (the easy half of `σ = closure{λₖ}`) -/

/-- **`closure{λₖ} ⊆ σ(D_max)`** — the eigenvalue closure is contained in the
spectrum. Each `λₖ` is in the point spectrum, hence (for the *closed* operator
`D_max`, `spectrum_eq_union`) in the spectrum; and the spectrum is closed
(complement of the open resolvent set), so it contains the closure of `{λₖ}`. This
is the lower bound for the full spectrum; the matching upper bound
`σ(D_max) ⊆ closure{λₖ}` is the (deferred) bounded-resolvent construction. -/
theorem diagOpMax_closure_range_subset_spectrum (lam : ℕ → ℝ) :
    _root_.closure (Set.range (fun k => (lam k : ℂ))) ⊆ (diagOpMax lam).spectrum := by
  apply closure_minimal
  · rw [← diagOpMax_pointSpectrum, spectrum_eq_union (diagOpMax lam) (diagOpMax_isClosed lam)]
    intro z hz
    exact Or.inl (Or.inl hz)
  · exact isClosed_compl_iff.mpr resolventSet_isOpen

/-! ### The genuine self-adjoint number operator `N_max` -/

/-- **The number operator on its maximal domain** — the genuine *self-adjoint*
realization of `N` (`= N̄`, the closure of the finite-particle number operator),
acting by `N_max |n⟩ = n |n⟩` on `{x : Σ n²|xₙ|² < ∞}`. -/
noncomputable def numberOperatorMax : UnboundedOperator DiagH := diagOpMax (fun n => (n : ℝ))

/-- **`N_max` is self-adjoint** — the canonical unbounded self-adjoint operator,
here as a genuine `IsSelfAdjoint` `UnboundedOperator`. -/
theorem numberOperatorMax_isSelfAdjoint : numberOperatorMax.IsSelfAdjoint :=
  diagOpMax_isSelfAdjoint (fun n => (n : ℝ))

/-- **The spectrum of `N_max` is exactly the natural numbers** `σₚ(N_max) = ℕ ⊂ ℂ`
— the discrete, bounded-below occupation-number spectrum of the *self-adjoint*
operator (no eigenvalue growth on passage from the finite-particle core). -/
theorem numberOperatorMax_pointSpectrum :
    numberOperatorMax.pointSpectrum = Set.range (fun n : ℕ => (n : ℂ)) := by
  have h : numberOperatorMax.pointSpectrum = (diagOpMax (fun n => (n : ℝ))).pointSpectrum := rfl
  rw [h, diagOpMax_pointSpectrum]
  simp only [Complex.ofReal_natCast]

/-- **The ground state** `0 ∈ σₚ(N_max)` — the vacuum, bottom of the spectrum. -/
theorem numberOperatorMax_groundState_mem : (0 : ℂ) ∈ numberOperatorMax.pointSpectrum := by
  rw [numberOperatorMax_pointSpectrum]
  exact ⟨0, by norm_num⟩

/-- **The first excited state** `1 ∈ σₚ(N_max)`. -/
theorem numberOperatorMax_firstExcited_mem : (1 : ℂ) ∈ numberOperatorMax.pointSpectrum := by
  rw [numberOperatorMax_pointSpectrum]
  exact ⟨1, by norm_num⟩

/-- **The spectral gap of `N_max` is `1`** — every eigenvalue is real and either the
ground-state value `0` or `≥ 1`; with `numberOperatorMax_firstExcited_mem` this pins
the gap above the ground state at exactly `1`, now for the genuine self-adjoint
operator. -/
theorem numberOperatorMax_spectral_gap {z : ℂ} (hz : z ∈ numberOperatorMax.pointSpectrum) :
    z = 0 ∨ (z.im = 0 ∧ 1 ≤ z.re) := by
  rw [numberOperatorMax_pointSpectrum] at hz
  obtain ⟨n, rfl⟩ := hz
  rcases Nat.eq_zero_or_pos n with h | h
  · subst h; left; norm_num
  · right
    refine ⟨Complex.natCast_im n, ?_⟩
    rw [Complex.natCast_re]
    exact_mod_cast h

/-! ### Bounded multiplication operator on `ℓ²` (the resolvent's vehicle) -/

/-- Pointwise multiplication of an `ℓ²` vector by a sequence bounded by `M` stays
in `ℓ²` — dominated by the scalar multiple `M·y`. -/
lemma mulℓ2_memℓp (c : ℕ → ℂ) (M : ℝ) (hM : ∀ k, ‖c k‖ ≤ M) (y : DiagH) :
    Memℓp (fun k => c k * (y : DiagH) k) 2 := by
  have hM0 : 0 ≤ M := le_trans (norm_nonneg _) (hM 0)
  refine Memℓp.mono' (g := fun k => (M : ℂ) * (y : DiagH) k) ?_ ?_
  · have h : (fun k => (M : ℂ) * (y : DiagH) k) = (M : ℂ) • (y : ℕ → ℂ) := by
      funext k; simp [smul_eq_mul]
    rw [h]; exact (lp.memℓp y).const_smul (M : ℂ)
  · intro k
    rw [norm_mul, norm_mul]
    refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
    rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hM0]
    exact hM k

/-- **Multiplication by a bounded coefficient sequence is a bounded operator on
`ℓ²`** — `(mulℓ2 c M hM y)ₖ = cₖ yₖ`, with operator norm `≤ M`. The vehicle for the
resolvent `diag(1/(λₖ − z))`. -/
noncomputable def mulℓ2 (c : ℕ → ℂ) (M : ℝ) (hM : ∀ k, ‖c k‖ ≤ M) : DiagH →L[ℂ] DiagH :=
  LinearMap.mkContinuous
    { toFun := fun y => ⟨fun k => c k * (y : DiagH) k, mulℓ2_memℓp c M hM y⟩
      map_add' := fun x y => by
        apply lp.ext; funext k
        simp only [lp.coeFn_add, Pi.add_apply]; ring
      map_smul' := fun a x => by
        apply lp.ext; funext k
        simp only [lp.coeFn_smul, Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring }
    M (by
      have hM0 : 0 ≤ M := le_trans (norm_nonneg _) (hM 0)
      intro y
      calc ‖(⟨fun k => c k * (y : DiagH) k, mulℓ2_memℓp c M hM y⟩ : DiagH)‖
          ≤ ‖(M : ℂ) • y‖ := by
            apply lp.norm_mono (by norm_num : (2 : ENNReal) ≠ 0)
            intro k
            rw [lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
            show ‖c k * (y : DiagH) k‖ ≤ ‖(M : ℂ) * (y : DiagH) k‖
            rw [norm_mul, norm_mul]
            refine mul_le_mul_of_nonneg_right ?_ (norm_nonneg _)
            rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg hM0]
            exact hM k
        _ = M * ‖y‖ := by
            rw [lp.norm_const_smul (by norm_num : (2 : ENNReal) ≠ 0), Complex.norm_real,
              Real.norm_eq_abs, abs_of_nonneg hM0])

@[simp] lemma mulℓ2_apply (c : ℕ → ℂ) (M : ℝ) (hM : ∀ k, ‖c k‖ ≤ M) (y : DiagH) (k : ℕ) :
    ((mulℓ2 c M hM y) : DiagH) k = c k * (y : DiagH) k := rfl

/-! ### The resolvent of `D_max`, and the full spectrum -/

/-- **The resolvent of `D_max`:** for `z` outside the eigenvalue closure, the
bounded operator multiplying coordinatewise by `1/(λₖ − z)` (bounded by
`1/infDist(z, {λₖ})`, positive since `z` is outside a closed set). -/
noncomputable def diagResolvent (lam : ℕ → ℝ) (z : ℂ)
    (hz : z ∉ _root_.closure (Set.range (fun k => (lam k : ℂ)))) : DiagH →L[ℂ] DiagH :=
  mulℓ2 (fun k => 1 / ((lam k : ℂ) - z))
    (1 / Metric.infDist z (Set.range (fun k => (lam k : ℂ))))
    (by
      have hc : 0 < Metric.infDist z (Set.range (fun k => (lam k : ℂ))) :=
        (Metric.infDist_pos_iff_notMem_closure (Set.range_nonempty _)).mp hz
      intro k
      have hle : Metric.infDist z (Set.range (fun k => (lam k : ℂ))) ≤ ‖(lam k : ℂ) - z‖ := by
        rw [norm_sub_rev, ← dist_eq_norm]
        exact Metric.infDist_le_dist_of_mem ⟨k, rfl⟩
      rw [norm_div, norm_one]
      exact one_div_le_one_div_of_le hc hle)

/-- The eigenvalue gap `λₖ − z ≠ 0` for `z` outside the eigenvalue closure. -/
lemma diagResolvent_sub_ne (lam : ℕ → ℝ) {z : ℂ}
    (hz : z ∉ _root_.closure (Set.range (fun k => (lam k : ℂ)))) (k : ℕ) :
    (lam k : ℂ) - z ≠ 0 := by
  intro h
  rw [sub_eq_zero] at h
  exact hz (subset_closure ⟨k, h⟩)

/-- **The resolvent lands in the maximal domain.** `R z y` solves
`(λₖ − z) xₖ = yₖ`, so `λₖ xₖ = yₖ + z xₖ ∈ ℓ²` — the multiplied vector is the sum
of two `ℓ²` vectors, hence `x ∈ maxDomain`. -/
lemma diagResolvent_mem (lam : ℕ → ℝ) {z : ℂ}
    (hz : z ∉ _root_.closure (Set.range (fun k => (lam k : ℂ)))) (y : DiagH) :
    (diagResolvent lam z hz y : DiagH) ∈ maxDomain lam := by
  rw [mem_maxDomain]
  have hid : (fun k => (lam k : ℂ) * (diagResolvent lam z hz y : DiagH) k)
      = ⇑(y : DiagH) + z • ⇑(diagResolvent lam z hz y : DiagH) := by
    funext k
    simp only [diagResolvent, mulℓ2_apply, Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    field_simp [diagResolvent_sub_ne lam hz k]
    ring
  rw [hid]
  exact (lp.memℓp y).add ((lp.memℓp _).const_smul z)

/-- **The resolvent inverts `D_max − z`:** `(D_max − z)(R z y) = y`. -/
lemma diagResolvent_shiftByScalar (lam : ℕ → ℝ) {z : ℂ}
    (hz : z ∉ _root_.closure (Set.range (fun k => (lam k : ℂ)))) (y : DiagH) :
    (diagOpMax lam).shiftByScalar z ⟨diagResolvent lam z hz y, diagResolvent_mem lam hz y⟩ = y := by
  apply lp.ext
  funext k
  change ((diagOpMax lam).toFun ⟨diagResolvent lam z hz y, diagResolvent_mem lam hz y⟩
      - z • (diagResolvent lam z hz y : DiagH)) k = (y : DiagH) k
  rw [lp.coeFn_sub, Pi.sub_apply, diagOpMax_toFun_apply, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]
  simp only [diagResolvent, mulℓ2_apply]
  field_simp [diagResolvent_sub_ne lam hz k]

/-- **Every `z` outside the eigenvalue closure is in the resolvent set of `D_max`.**
`D_max − z` is injective (`(λₖ − z) xₖ = 0 ⇒ xₖ = 0`) and surjective (inverted by
the bounded resolvent), with the bounded inverse `diagResolvent`. -/
theorem diagOpMax_mem_resolventSet (lam : ℕ → ℝ) {z : ℂ}
    (hz : z ∉ _root_.closure (Set.range (fun k => (lam k : ℂ)))) :
    z ∈ (diagOpMax lam).resolventSet := by
  have hsurj : Function.Surjective ((diagOpMax lam).shiftByScalar z) := fun w =>
    ⟨⟨diagResolvent lam z hz w, diagResolvent_mem lam hz w⟩, diagResolvent_shiftByScalar lam hz w⟩
  have hinj : Function.Injective ((diagOpMax lam).shiftByScalar z) := by
    rw [injective_iff_map_eq_zero]
    intro x hx
    rw [← Submodule.coe_eq_zero]
    apply lp.eq_zero_iff_coeFn_eq_zero.mpr
    funext k
    have hk : ((diagOpMax lam).toFun x - z • (↑x : DiagH)) k = 0 := by
      have h0 : (diagOpMax lam).toFun x - z • (↑x : DiagH) = 0 := hx
      rw [h0]; rfl
    rw [lp.coeFn_sub, Pi.sub_apply, diagOpMax_toFun_apply, lp.coeFn_smul, Pi.smul_apply,
      smul_eq_mul] at hk
    have hfac : ((lam k : ℂ) - z) * (↑x : DiagH) k = 0 := by rw [sub_mul]; exact hk
    rcases mul_eq_zero.mp hfac with h | h
    · exact absurd h (diagResolvent_sub_ne lam hz k)
    · exact h
  exact ⟨⟨hinj, hsurj⟩, diagResolvent lam z hz, fun y =>
    ⟨⟨diagResolvent lam z hz y, diagResolvent_mem lam hz y⟩,
      diagResolvent_shiftByScalar lam hz y, rfl⟩⟩

/-- **`σ(D_max) ⊆ closure{λₖ}`** — the spectrum's upper bound: anything outside the
eigenvalue closure is in the resolvent set, hence not in the spectrum. -/
theorem diagOpMax_spectrum_subset (lam : ℕ → ℝ) :
    (diagOpMax lam).spectrum ⊆ _root_.closure (Set.range (fun k => (lam k : ℂ))) := by
  intro z hz
  by_contra hznot
  exact hz (diagOpMax_mem_resolventSet lam hznot)

/-- **The full spectrum of `D_max`:** `σ(D_max) = closure{λₖ}`. The upper bound (the
bounded resolvent) meets the lower bound (s600); the spectrum of the diagonal
operator's self-adjoint realisation is exactly the closure of its eigenvalue set. -/
theorem diagOpMax_spectrum (lam : ℕ → ℝ) :
    (diagOpMax lam).spectrum = _root_.closure (Set.range (fun k => (lam k : ℂ))) :=
  Set.Subset.antisymm (diagOpMax_spectrum_subset lam)
    (diagOpMax_closure_range_subset_spectrum lam)

/-- **The full spectrum of the self-adjoint number operator** `σ(N_max) = closure ℕ`
(the closure of the occupation numbers in `ℂ`). Axiom-free. -/
theorem numberOperatorMax_spectrum :
    numberOperatorMax.spectrum = _root_.closure (Set.range (fun n : ℕ => (n : ℂ))) := by
  have h : numberOperatorMax.spectrum = (diagOpMax (fun n => (n : ℝ))).spectrum := rfl
  rw [h, diagOpMax_spectrum]
  simp only [Complex.ofReal_natCast]

/-- The occupation numbers `ℕ ⊂ ℂ` form a *closed* set: `n ↦ (n : ℂ)` is
`Complex.ofReal ∘ (n ↦ (n : ℝ))`, a closed embedding (closed `ℕ ↪ ℝ` followed by
the isometry `ofReal`). -/
theorem isClosed_range_natCast_complex : _root_.IsClosed (Set.range (fun n : ℕ => (n : ℂ))) := by
  have h : (fun n : ℕ => (n : ℂ)) = Complex.ofReal ∘ (fun n : ℕ => (n : ℝ)) := by
    funext n; exact (Complex.ofReal_natCast n).symm
  rw [h]
  exact (Complex.isometry_ofReal.isClosedEmbedding.comp
    Nat.isClosedEmbedding_coe_real).isClosed_range

/-- **The spectrum of the self-adjoint number operator is exactly the naturals:**
`σ(N_max) = ℕ ⊂ ℂ`. The complete, rigorous, first-principles spectrum of the quantum
occupation number — energies precisely `{0, 1, 2, …}`. Axiom-free. -/
theorem numberOperatorMax_spectrum_eq :
    numberOperatorMax.spectrum = Set.range (fun n : ℕ => (n : ℂ)) := by
  rw [numberOperatorMax_spectrum, isClosed_range_natCast_complex.closure_eq]

/-- **The ground state `0` is in the full spectrum of `N_max`.** -/
theorem numberOperatorMax_zero_mem_spectrum : (0 : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq]
  exact ⟨0, by norm_num⟩

/-- **The spectral gap of `N_max`, on the full spectrum.** Every value in the
*complete* spectrum (not merely the eigenvalues) is either the ground-state value `0`
or real with real part `≥ 1`. With `numberOperatorMax_zero_mem_spectrum` (`0` is in
the spectrum) and `numberOperatorMax_firstExcited_mem` (`1` is), this is a
mass-gap-shaped fact: a self-adjoint operator with `0` in its spectrum and the open
strip `0 < Re z < 1` entirely free of spectrum — a spectral gap of exactly `1` above
the ground state. -/
theorem numberOperatorMax_spectrum_gap {z : ℂ} (hz : z ∈ numberOperatorMax.spectrum) :
    z = 0 ∨ (z.im = 0 ∧ 1 ≤ z.re) := by
  rw [numberOperatorMax_spectrum_eq] at hz
  obtain ⟨n, rfl⟩ := hz
  rcases Nat.eq_zero_or_pos n with h | h
  · subst h; left; norm_num
  · right
    refine ⟨Complex.natCast_im n, ?_⟩
    rw [Complex.natCast_re]
    exact_mod_cast h

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s588): the diagonal-operator point spectrum is
-- entirely sorry-free and introduces no new axiom (no Nelson dependency —
-- the spectrum is read directly off the diagonal).
namespace PhysProof
assert_no_sorry UnboundedOperator.diagOp_apply_single
assert_no_sorry UnboundedOperator.single_one_ne_zero
assert_no_sorry UnboundedOperator.diagOp_lam_mem_pointSpectrum
assert_no_sorry UnboundedOperator.diagOp_pointSpectrum_subset_range
assert_no_sorry UnboundedOperator.diagOp_pointSpectrum
assert_no_sorry UnboundedOperator.diagOp_pointSpectrum_real
assert_no_sorry UnboundedOperator.numberOperator_apply_single
assert_no_sorry UnboundedOperator.numberOperator_pointSpectrum
assert_no_sorry UnboundedOperator.numberOperator_groundState_mem
assert_no_sorry UnboundedOperator.numberOperator_firstExcited_mem
assert_no_sorry UnboundedOperator.numberOperator_spectral_gap
assert_no_sorry UnboundedOperator.diagOp_closure_isSelfAdjoint
assert_no_sorry UnboundedOperator.numberOperator_closure_isSelfAdjoint
assert_no_sorry UnboundedOperator.diagOp_isClosable
assert_no_sorry UnboundedOperator.diagOpMax_le_closure
assert_no_sorry UnboundedOperator.closure_diagOp_eq_diagOpMax
assert_no_sorry UnboundedOperator.diagOpMax_isSelfAdjoint
assert_no_sorry UnboundedOperator.diagOpMax_lam_mem_pointSpectrum
assert_no_sorry UnboundedOperator.diagOpMax_pointSpectrum_subset_range
assert_no_sorry UnboundedOperator.diagOpMax_pointSpectrum
assert_no_sorry UnboundedOperator.diagOpMax_closure_range_subset_spectrum
assert_no_sorry UnboundedOperator.mulℓ2_memℓp
assert_no_sorry UnboundedOperator.mulℓ2
assert_no_sorry UnboundedOperator.diagResolvent
assert_no_sorry UnboundedOperator.diagResolvent_mem
assert_no_sorry UnboundedOperator.diagResolvent_shiftByScalar
assert_no_sorry UnboundedOperator.diagOpMax_mem_resolventSet
assert_no_sorry UnboundedOperator.diagOpMax_spectrum_subset
assert_no_sorry UnboundedOperator.diagOpMax_spectrum
assert_no_sorry UnboundedOperator.numberOperatorMax_spectrum
assert_no_sorry UnboundedOperator.numberOperatorMax
assert_no_sorry UnboundedOperator.numberOperatorMax_isSelfAdjoint
assert_no_sorry UnboundedOperator.numberOperatorMax_pointSpectrum
assert_no_sorry UnboundedOperator.numberOperatorMax_groundState_mem
assert_no_sorry UnboundedOperator.numberOperatorMax_firstExcited_mem
assert_no_sorry UnboundedOperator.numberOperatorMax_spectral_gap
assert_no_sorry UnboundedOperator.diagOp_closure_lam_mem_pointSpectrum
assert_no_sorry UnboundedOperator.numberOperator_closure_n_mem_pointSpectrum
assert_no_sorry UnboundedOperator.isClosed_range_natCast_complex
assert_no_sorry UnboundedOperator.numberOperatorMax_spectrum_eq
assert_no_sorry UnboundedOperator.numberOperatorMax_zero_mem_spectrum
assert_no_sorry UnboundedOperator.numberOperatorMax_spectrum_gap
end PhysProof
-- ============================================================
