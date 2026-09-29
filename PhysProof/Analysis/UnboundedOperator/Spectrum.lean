/- @dashboard
id: spectrum
label: Spectrum
phase: 1
difficulty: medium
blocks: pvm_bridge
blockedBy: adjoint
desc: Resolvent set and spectral decomposition for unbounded operators
relevance: The mass gap is defined spectrally: Δ > 0 means the Hamiltonian's spectrum is {0} ∪ [Δ, ∞). The resolvent set, spectral decomposition into point/continuous/residual spectrum, and reality of the spectrum for self-adjoint operators are all prerequisites for the millennium problem statement.
diffRationale: 0 sorrys — fully proved (the former bounded-inverse sorry in spectrum_eq_union was closed via closed_bijective_boundedInverse). Mathlib already has spectrum and resolventSet for Banach algebras with key results (resolvent set is open, spectrum is nonempty); extending to unbounded operators required defining the resolvent via (T - λ)⁻¹ as a bounded operator.
ref: Reed & Simon Vol. I, Thm VII.11
url: https://en.wikipedia.org/wiki/Spectrum_(functional_analysis)
links:
  - Spectrum — functional analysis (Wikipedia) | https://en.wikipedia.org/wiki/Spectrum_(functional_analysis) | wiki
  - Resolvent formalism (Wikipedia) | https://en.wikipedia.org/wiki/Resolvent_formalism | wiki
  - Self-adjoint operator (Wikipedia) | https://en.wikipedia.org/wiki/Self-adjoint_operator | wiki
  - Mathlib: Spectrum.Basic (resolventSet, spectrum) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Algebra/Spectrum/Basic.html | mathlib
  - Mathlib: InnerProductSpace.Spectrum | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Spectrum.html | mathlib
  - Mathlib: InnerProductSpace.Rayleigh | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Rayleigh.html | mathlib
  - Mathlib: InnerProductSpace.Projection.Submodule | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Projection/Submodule.html | mathlib
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Kato, *Perturbation Theory for Linear Operators* | https://doi.org/10.1007/978-3-642-66282-9 | source
  - Goldbring 2021: A nonstandard proof of the spectral theorem for unbounded self-adjoint operators | https://arxiv.org/abs/2104.01949 | paper
  - Leinfelder 2017: A second look at A Geometric Proof of the Spectral Theorem for Unbounded Self-Adjoint Operators | https://arxiv.org/abs/1712.07988 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Spectrum and Resolvent for Unbounded Operators

This file defines the resolvent set, resolvent operator, and spectrum
for unbounded operators on a Hilbert space, along with the decomposition
into point, continuous, and residual spectrum.

## Main definitions

* `PhysProof.UnboundedOperator.shiftByScalar` — the shifted operator (T - zI)
  restricted to the domain of T.
* `PhysProof.UnboundedOperator.resolventSet` — the resolvent set ρ(T).
* `PhysProof.UnboundedOperator.resolvent` — the resolvent operator R(z, T).
* `PhysProof.UnboundedOperator.spectrum` — the spectrum σ(T) = ℂ \ ρ(T).
* `PhysProof.UnboundedOperator.pointSpectrum` — eigenvalues of T.
* `PhysProof.UnboundedOperator.continuousSpectrum` — continuous spectrum.
* `PhysProof.UnboundedOperator.residualSpectrum` — residual spectrum.

## Key results

* `spectrum_eq_union` — σ(T) = σ_p(T) ∪ σ_c(T) ∪ σ_r(T).
* `IsSymmetric.inner_apply_self_conj` — ⟨Tx, x⟩ is real for symmetric T.
* `IsSymmetric.norm_shiftByScalar_le` — |Im(z)| ‖x‖ ≤ ‖(T-z)x‖ for symmetric T.
* `spectrum_real` — the spectrum of a self-adjoint operator is real.
* `resolvent_identity` — the first resolvent identity R(z) - R(w) = (z-w) R(z) R(w).
* `residualSpectrum_empty_of_isSelfAdjoint` — self-adjoint operators have
  empty residual spectrum.
* `resolventSet_isOpen` — the resolvent set is open (via Neumann series).

## Connection to Yang-Mills

The mass gap is a spectral property: it asserts that the spectrum of the
Yang-Mills Hamiltonian H has the form σ(H) = {0} ∪ [Δ, ∞) with Δ > 0.
The resolvent R(z, H) = (H - zI)⁻¹ is the main analytic tool for studying
this spectrum -- the resolvent identity and its norm estimates control how
the spectrum can be approximated and computed.
-/

/- PLAIN
Think of a self-adjoint operator as a giant tuning dial, and its **spectrum** as the exact set of "notes" the dial can actually sound. This file proves that the set of allowed notes is sealed-off (closed) — no allowed note sits right on the edge of a forbidden one — and it carefully labels a tricky borderline category of almost-but-not-quite-reachable notes (the residual spectrum). The openness proof works like nudging a clean dial setting just slightly: if one setting plays cleanly, every setting close enough also plays cleanly, by summing smaller and smaller correction terms. For the Yang-Mills Hamiltonian the hoped-for picture is one lone reachable note at zero, then a whole reachable band beyond a forbidden gap.
confidence: 77
breaks: The dial-of-notes image blurs the resolvent set (where the dial plays cleanly) with the spectrum itself, and the 'borderline note' has no honest everyday counterpart for residual spectrum's injective-but-not-dense-range condition.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M 28 24 A 13 13 0 0 1 52 24" stroke="var(--text2)"/>
  <circle cx="40" cy="24" r="1.4" fill="var(--text2)" stroke="var(--text2)"/>
  <line x1="40" y1="24" x2="49" y2="15" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="49" cy="15" r="1.9" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="31" cy="15" r="1.7" stroke="var(--amber)"/>
  <line x1="8" y1="52" x2="72" y2="52" stroke="var(--text2)"/>
  <circle cx="18" cy="52" r="2.4" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="30" cy="52" r="6.5" stroke="var(--green)" stroke-dasharray="2 2.4"/>
  <circle cx="30" cy="52" r="1.5" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="44" cy="52" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="44" y1="52" x2="70" y2="52" stroke="var(--green)" stroke-width="2.8"/>
</svg>
-/

import PhysProof.Analysis.UnboundedOperator.Adjoint
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Projection.Submodule
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1972
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. VII, Thm VII.11: spectrum of self-adjoint operators is real; resolvent identity; Neumann series"

TEXTBOOK: Kato, Perturbation Theory for Linear Operators (2nd ed.), Springer 1976
  url: https://doi.org/10.1007/978-3-642-66282-9
  doi: 10.1007/978-3-662-12678-3_9
  cited_by: 11
  "Ch. V.3: resolvent set and spectrum for unbounded operators; resolvent estimates"

TEXTBOOK: Schmudgen, Unbounded Self-adjoint Operators on Hilbert Space, Springer 2012
  url: https://doi.org/10.1007/978-94-007-4753-1
  doi: 10.1007/978-94-007-4753-1_8
  "Ch. 2: spectrum, resolvent, and spectral decomposition into point, continuous, and residual spectrum"

TEXTBOOK: Conway, A Course in Functional Analysis (2nd ed.), Springer 1990
  url: https://doi.org/10.1007/978-1-4757-4383-8
  doi: 10.2307/3618662
  "Ch. X: spectrum of unbounded operators; reality of spectrum for self-adjoint operators"

TEXTBOOK: Dunford & Schwartz, Linear Operators Part II: Spectral Theory, Wiley 1963
  url: https://doi.org/10.1007/978-1-4612-2070-1_13
  doi: 10.1007/978-1-4612-2070-1_13
  cited_by: 4
  "Ch. XII-XIII: spectral theory for unbounded operators; resolvent and spectral decomposition"

PAPER: Reed & Simon Vol I, Theorem III.12
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 349

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Reed & Simon Vol I, Theorem VI.5](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

/- NARRATIVE
This file formalizes the spectral theory of unbounded operators on Hilbert spaces, the
mathematical framework that makes it possible to precisely state what a "mass gap" means
in quantum field theory: the Hamiltonian's spectrum has the form {0} union [Delta,
infinity) with Delta strictly positive. Following the classical development in Reed and
Simon (Vol. I, Thm VII.11) and Kato's perturbation theory, the formalization defines the
resolvent set, resolvent operator, and the three-part spectral decomposition into point,
continuous, and residual spectrum, then proves the key structural theorems that govern
how spectra behave. The central results are that the spectrum of a self-adjoint operator
is real (proved via the norm estimate |Im(z)| times the norm of x is bounded by the norm
of (T-z)x, which gives injectivity and closed range for non-real z, then self-adjointness
forces dense range hence surjectivity), the first resolvent identity R(z) - R(w) =
(z-w)R(z)R(w), the vanishing of the residual spectrum for self-adjoint operators, and
openness of the resolvent set via the Neumann series argument. These results underpin
every spectral measurement in quantum mechanics: the reality of the spectrum corresponds
to the physical requirement that observable quantities yield real measurement outcomes,
while the resolvent identity controls analytic continuation techniques used in scattering
theory and lattice QCD. The file is fully proved with zero open sorrys; the three
declarations that previously carried sorrys (closed_bijective_boundedInverse,
spectrum_eq_union, and resolventSet_isOpen) are now complete and protected by
assert_no_sorry regression guards.
-/

noncomputable section

namespace PhysProof

open scoped InnerProductSpace ComplexConjugate

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

variable (T : UnboundedOperator H)

/-- The operator (T - zI) restricted to the domain of T.
This is the operator whose invertibility determines the resolvent set. -/
def shiftByScalar (T : UnboundedOperator H) (z : ℂ) : T.domain →ₗ[ℂ] H where
  toFun x := T.toFun x - z • (↑x : H)
  map_add' := by
    intro x y
    simp only [map_add, Submodule.coe_add, smul_add, sub_add_sub_comm]
  map_smul' := by
    intro c x
    simp only [map_smul, RingHom.id_apply, Submodule.coe_smul, smul_sub]
    congr 1
    rw [smul_comm]

/-- The resolvent set ρ(T) of an unbounded operator T.

A complex number z belongs to the resolvent set if and only if
(T - zI) : D(T) → H is a bijection with bounded inverse. That is:
1. (T - zI) is injective (z is not an eigenvalue)
2. (T - zI) is surjective (Range(T - zI) = H)
3. The inverse (T - zI)⁻¹ is bounded -/
def resolventSet (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ |
    Function.Bijective (T.shiftByScalar z) ∧
    ∃ (R : H →L[ℂ] H), ∀ (y : H),
      ∃ (x : T.domain), T.shiftByScalar z x = y ∧ R y = (↑x : H) }

/-- The spectrum σ(T) = ℂ \ ρ(T). -/
def spectrum (T : UnboundedOperator H) : Set ℂ :=
  (T.resolventSet)ᶜ

/-- The resolvent operator R(z, T) = (T - zI)⁻¹ for z ∈ ρ(T).
This is a bounded linear operator H → H. -/
def resolvent (T : UnboundedOperator H) (z : ℂ) (hz : z ∈ T.resolventSet) : H →L[ℂ] H :=
  hz.2.choose

/-- **The resolvent bound.** A point `z` of the resolvent set gives the lower bound
`‖x‖ ≤ C ‖(T − z) x‖` on the whole domain, with `C = ‖R‖` the norm of the bounded
inverse the definition of `resolventSet` supplies. This is the quantitative half of
"`z ∉ σ(T)`": it is what forces a spectral measure to put no mass near `z`
(`BorelPVM.exists_band_proj_zero_of_mem_resolventSet`, `BorelGradeUnbounded.lean`, s913).
`HilleYosida.lean`'s `resolvent_left_inverse` states the left-inverse identity it rests on;
the bound is re-derived here from the definition so that modules below `HilleYosida` can
use it. -/
theorem norm_le_of_mem_resolventSet (T : UnboundedOperator H) (z : ℂ)
    (hz : z ∈ T.resolventSet) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ := by
  obtain ⟨hbij, R, hR⟩ := hz
  refine ⟨‖R‖, norm_nonneg _, fun x => ?_⟩
  obtain ⟨x', hx'1, hx'2⟩ := hR (T.shiftByScalar z x)
  have hxx : x' = x := hbij.1 hx'1
  rw [hxx] at hx'2
  rw [← hx'2]
  exact R.le_opNorm _

/-- The point spectrum σ_p(T) consists of eigenvalues of T, i.e.,
those z for which (T - zI)x = 0 has a nonzero solution x ∈ D(T). -/
def pointSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | ∃ (x : T.domain), x ≠ 0 ∧ T.shiftByScalar z x = 0 }

/-- The continuous spectrum consists of z where (T - zI) is injective,
has dense range, but the range is not all of H (so the inverse exists
but is unbounded). -/
def continuousSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | z ∉ T.pointSpectrum ∧
    Dense (Set.range (T.shiftByScalar z)) ∧
    ¬ Function.Surjective (T.shiftByScalar z) }

/-- The residual spectrum consists of z where (T - zI) is injective
but does NOT have dense range. -/
def residualSpectrum (T : UnboundedOperator H) : Set ℂ :=
  { z : ℂ | z ∉ T.pointSpectrum ∧ ¬ Dense (Set.range (T.shiftByScalar z)) }

/-- The Bounded Inverse Theorem for closed unbounded operators:
    if a closed operator is bijective, its inverse is bounded.
    This is used to complete the decomposition of the spectrum.

    The proof applies the closed graph theorem: the inverse map R : H → H
    sending y to the unique x with (T-z)x = y has a closed graph because T
    has a closed graph. -/
theorem closed_bijective_boundedInverse (T : UnboundedOperator H) (z : ℂ)
    (hclosed : T.IsClosed)
    (hinj : Function.Injective (T.shiftByScalar z))
    (hsurj : Function.Surjective (T.shiftByScalar z)) :
    ∃ (R : H →L[ℂ] H), ∀ (y : H),
      ∃ (x : T.domain), T.shiftByScalar z x = y ∧ R y = (↑x : H) := by
  -- Step 1: Construct the inverse as a function H → T.domain
  have hinv : ∀ y : H, ∃! x : T.domain, T.shiftByScalar z x = y :=
    fun y => ⟨(hsurj y).choose, (hsurj y).choose_spec,
      fun x' hx' => hinj (hx'.trans (hsurj y).choose_spec.symm)⟩
  set inv_fun : H → T.domain := fun y => (hinv y).choose
  have hinv_spec : ∀ y, T.shiftByScalar z (inv_fun y) = y :=
    fun y => (hinv y).choose_spec.1
  -- Step 2: The composition H → T.domain → H is linear
  have hinv_add : ∀ y₁ y₂ : H, inv_fun (y₁ + y₂) = inv_fun y₁ + inv_fun y₂ :=
    fun y₁ y₂ => hinj (by rw [map_add, hinv_spec, hinv_spec, hinv_spec])
  have hinv_smul : ∀ (c : ℂ) (y : H), inv_fun (c • y) = c • inv_fun y :=
    fun c y => hinj (by rw [map_smul, hinv_spec, hinv_spec])
  set R_lin : H →ₗ[ℂ] H :=
    { toFun := fun y => ↑(inv_fun y)
      map_add' := fun y₁ y₂ => by rw [hinv_add]; exact Submodule.coe_add _ _
      map_smul' := fun c y => by rw [RingHom.id_apply, hinv_smul]; exact Submodule.coe_smul _ _ }
  -- Step 3: R_lin has a closed graph (using T.IsClosed via the closed graph theorem)
  -- We use the sequential form: if uₙ → y and R(uₙ) → w, show w = R(y).
  have hR_seq_closed : ∀ (u : ℕ → H) (y w : H),
      Filter.Tendsto u Filter.atTop (nhds y) →
      Filter.Tendsto (R_lin ∘ u) Filter.atTop (nhds w) → w = R_lin y := by
    intro u y w hu hRu
    -- R_lin(uₙ) = ↑(inv_fun(uₙ)) =: ↑xₙ where (T-z)(xₙ) = uₙ
    -- We have: ↑xₙ → w and uₙ → y
    -- Also T(xₙ) = uₙ + z • ↑xₙ → y + z • w
    -- So (↑xₙ, T(xₙ)) → (w, y + z • w) in H × H
    -- Since graph(T) is closed, (w, y + z•w) ∈ graph(T)
    -- So w ∈ D(T) and T(⟨w, _⟩) = y + z•w
    -- Then (T-z)(⟨w, _⟩) = y, i.e., inv_fun(y) = ⟨w, _⟩, i.e., R_lin(y) = w
    have hxn_conv : Filter.Tendsto (fun n => (↑(inv_fun (u n)) : H))
        Filter.atTop (nhds w) := hRu
    have hTxn : ∀ n, T.toFun (inv_fun (u n)) = u n + z • ↑(inv_fun (u n)) := by
      intro n
      have h := hinv_spec (u n)
      simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
      -- h : T.toFun (inv_fun (u n)) - z • ↑(inv_fun (u n)) = u n
      rwa [sub_eq_iff_eq_add] at h
    have hTxn_conv : Filter.Tendsto (fun n => T.toFun (inv_fun (u n)))
        Filter.atTop (nhds (y + z • w)) := by
      simp_rw [hTxn]
      exact hu.add (hxn_conv.const_smul z)
    -- (↑xₙ, T(xₙ)) → (w, y+z•w), and graph(T) is closed
    have hgraph_mem : (w, y + z • w) ∈ (T.graph : Set (H × H)) := by
      have hmem_closure : (w, y + z • w) ∈ closure (T.graph : Set (H × H)) :=
        mem_closure_of_tendsto (hxn_conv.prodMk_nhds hTxn_conv)
          (by filter_upwards with n; exact ⟨inv_fun (u n), rfl⟩)
      rwa [hclosed.closure_eq] at hmem_closure
    -- Extract: w ∈ D(T) and T(⟨w, _⟩) = y + z•w
    obtain ⟨x₀, hx₀⟩ := hgraph_mem
    have hx₀_val : (↑x₀ : H) = w := congr_arg Prod.fst hx₀
    have hx₀_Tval : T.toFun x₀ = y + z • w := congr_arg Prod.snd hx₀
    -- (T-z)(x₀) = y
    have hx₀_shift : T.shiftByScalar z x₀ = y := by
      simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
      rw [hx₀_Tval, hx₀_val, add_sub_cancel_right]
    -- By uniqueness: x₀ = inv_fun(y), so w = ↑(inv_fun(y)) = R_lin(y)
    have : x₀ = inv_fun y :=
      hinj (by rw [hx₀_shift, hinv_spec])
    show w = ↑(inv_fun y)
    rw [← hx₀_val, this]
  -- Step 4: Apply closed graph theorem to get ContinuousLinearMap
  set R := ContinuousLinearMap.ofSeqClosedGraph hR_seq_closed
  exact ⟨R, fun y => ⟨inv_fun y, hinv_spec y, rfl⟩⟩

/-- The spectrum decomposes as the disjoint union of point, continuous,
and residual spectrum. Requires the operator to be closed so that the
bounded inverse theorem (closed graph theorem) applies. -/
theorem spectrum_eq_union (hclosed : T.IsClosed) :
    T.spectrum = T.pointSpectrum ∪ T.continuousSpectrum ∪ T.residualSpectrum := by
  ext z
  simp only [spectrum, Set.mem_compl_iff, resolventSet, Set.mem_setOf_eq,
    pointSpectrum, continuousSpectrum, residualSpectrum,
    Set.mem_union, Set.mem_setOf_eq]
  constructor
  · -- Forward: z ∈ spectrum → z in one of the three parts
    intro hz_not_res
    -- Case 1: (T-z) is not injective → point spectrum
    by_cases hinj : Function.Injective (T.shiftByScalar z)
    · -- Injective. Case on whether range is dense.
      by_cases hdense : Dense (Set.range (T.shiftByScalar z))
      · -- Injective + dense range but NOT in resolvent set → not surjective
        left; right
        refine ⟨?_, hdense, ?_⟩
        · -- z ∉ pointSpectrum: injective means no nonzero kernel element
          intro ⟨x, hxne, hxeq⟩
          exact hxne (hinj (by rw [hxeq, map_zero]))
        · -- ¬Surjective: if surjective + injective → bijective → resolvent set
          -- For a general unbounded operator, bijectivity alone doesn't give
          -- bounded inverse. For closed operators, the closed graph theorem
          -- fills this gap — closed here via closed_bijective_boundedInverse
          -- (the former sorry in this narrow case; stale comment fixed 2026-06-11).
          intro hsurj
          exact hz_not_res ⟨⟨hinj, hsurj⟩,
            closed_bijective_boundedInverse T z hclosed hinj hsurj⟩
      · -- Injective + NOT dense range → residual spectrum
        right
        exact ⟨fun ⟨x, hxne, hxeq⟩ => hxne (hinj (by rw [hxeq, map_zero])), hdense⟩
    · -- Not injective → point spectrum
      left; left
      rw [Function.Injective] at hinj
      push_neg at hinj
      obtain ⟨a, b, hab, hne⟩ := hinj
      exact ⟨a - b, fun h => hne (sub_eq_zero.mp h), by rw [map_sub, hab, sub_self]⟩
  · -- Reverse: z in one of three parts → z ∈ spectrum
    intro hz
    rcases hz with (⟨x, hxne, hxeq⟩ | ⟨_, _, hnsurj⟩) | ⟨hnpt, hndense⟩
    · -- Point spectrum: (T-z) not injective → not bijective
      intro ⟨⟨hinj, _⟩, _⟩
      exact hxne (hinj (by rw [hxeq, map_zero]))
    · -- Continuous spectrum: not surjective → not bijective
      intro ⟨⟨_, hsurj⟩, _⟩
      exact hnsurj hsurj
    · -- Residual spectrum: not dense range. If surjective, range = H which is dense.
      intro ⟨⟨_, hsurj⟩, _⟩
      apply hndense
      rw [dense_iff_closure_eq]
      rw [Set.range_eq_univ.mpr hsurj, closure_univ]

/-- For a symmetric operator, ⟨Tx, ↑x⟩ is real: conj(⟨Tx, ↑x⟩) = ⟨Tx, ↑x⟩. -/
theorem IsSymmetric.inner_apply_self_conj {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (x : T.domain) :
    starRingEnd ℂ (@inner ℂ H _ (T.toFun x) (↑x)) = @inner ℂ H _ (T.toFun x) (↑x) := by
  rw [inner_conj_symm]
  exact (hsym x x).symm

/-- For a symmetric operator, Im(⟨Tx, ↑x⟩) = 0. -/
theorem IsSymmetric.inner_apply_self_im {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (x : T.domain) :
    (@inner ℂ H _ (T.toFun x) (↑x)).im = 0 :=
  RCLike.conj_eq_iff_im.mp (hsym.inner_apply_self_conj x)

/-- Key estimate: for symmetric T and any z ∈ ℂ,
    |Im(z)| · ‖x‖ ≤ ‖(T - z)x‖ for all x ∈ D(T).

This follows from: Im(⟨(T-z)x, x⟩) = Im(z)·‖x‖² (since ⟨Tx, x⟩ is real
and the inner product is conjugate-linear in the first argument),
Cauchy-Schwarz gives |⟨(T-z)x, x⟩| ≤ ‖(T-z)x‖·‖x‖, and |Im(c)| ≤ |c|. -/
theorem IsSymmetric.norm_shiftByScalar_le {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) (z : ℂ) (x : T.domain) :
    |z.im| * ‖(↑x : H)‖ ≤ ‖T.shiftByScalar z x‖ := by
  -- Handle x = 0 trivially
  by_cases hx : (↑x : H) = 0
  · simp [hx, shiftByScalar, show T.toFun x = 0 from by
      have : x = 0 := Subtype.ext hx; simp [this]]
  -- Step 1: Compute ⟨(T-z)x, ↑x⟩ = ⟨Tx, ↑x⟩ - conj(z)·⟨↑x, ↑x⟩
  have inner_expand : @inner ℂ H _ (T.shiftByScalar z x) (↑x) =
      @inner ℂ H _ (T.toFun x) (↑x) - starRingEnd ℂ z * @inner ℂ H _ (↑x) (↑x) := by
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
    rw [inner_sub_left, inner_smul_left]
  -- Step 2: |Im(⟨(T-z)x, x⟩)| = |z.im| * ‖x‖²
  have him : (@inner ℂ H _ (↑x : H) (↑x)).im = 0 := inner_self_im (𝕜 := ℂ) _
  have hre : (@inner ℂ H _ (↑x : H) (↑x)).re = ‖(↑x : H)‖ ^ 2 :=
    inner_self_eq_norm_sq (𝕜 := ℂ) _
  have im_eq : (@inner ℂ H _ (T.shiftByScalar z x) (↑x)).im =
      z.im * ‖(↑x : H)‖ ^ 2 := by
    rw [inner_expand, Complex.sub_im, Complex.mul_im, starRingEnd_apply]
    simp only [Complex.star_def, Complex.conj_re, Complex.conj_im]
    rw [hsym.inner_apply_self_im x, him, hre]
    ring
  -- Step 3: |z.im| * ‖x‖² ≤ ‖(T-z)x‖ * ‖x‖ via Cauchy-Schwarz
  have key : |z.im| * ‖(↑x : H)‖ ^ 2 ≤ ‖T.shiftByScalar z x‖ * ‖(↑x : H)‖ :=
    calc |z.im| * ‖(↑x : H)‖ ^ 2
        = |(@inner ℂ H _ (T.shiftByScalar z x) (↑x)).im| := by
          rw [im_eq]; symm; rw [abs_mul]
          congr 1; exact abs_of_nonneg (sq_nonneg _)
      _ ≤ ‖@inner ℂ H _ (T.shiftByScalar z x) (↑x)‖ :=
          Complex.abs_im_le_norm _
      _ ≤ ‖T.shiftByScalar z x‖ * ‖(↑x : H)‖ :=
          norm_inner_le_norm _ _
  -- Step 4: Cancel ‖x‖ from both sides (‖x‖ > 0)
  have hxn : (0 : ℝ) < ‖(↑x : H)‖ := norm_pos_iff.mpr hx
  rw [sq, ← mul_assoc] at key
  exact le_of_mul_le_mul_right key hxn

/-- For symmetric T and z with Im(z) ≠ 0, (T - zI) is injective. -/
theorem IsSymmetric.shiftByScalar_injective {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) {z : ℂ} (hz : z.im ≠ 0) :
    Function.Injective (T.shiftByScalar z) := by
  intro x y hxy
  have hsub : T.shiftByScalar z (x - y) = 0 := by
    simp only [map_sub, hxy, sub_self]
  have est := hsym.norm_shiftByScalar_le z (x - y)
  rw [hsub, norm_zero] at est
  -- |z.im| * ‖x - y‖ ≤ 0, but |z.im| > 0 and ‖·‖ ≥ 0, so ‖x - y‖ = 0
  have hnorm : ‖(↑(x - y) : H)‖ = 0 := by
    nlinarith [abs_pos.mpr hz, norm_nonneg (↑(x - y) : H)]
  have hsub_zero : (↑(x - y) : H) = 0 := norm_eq_zero.mp hnorm
  have : (↑x : H) = ↑y := by
    rwa [Submodule.coe_sub, sub_eq_zero] at hsub_zero
  exact Subtype.ext this

/-- **Eigenvalues of a symmetric operator are real.**

For a symmetric (not necessarily self-adjoint or closed) unbounded operator,
every point of the point spectrum has zero imaginary part: σ_p(T) ⊆ ℝ.

This is strictly more general than `spectrum_real`, which needs the full
`IsSelfAdjoint` hypothesis and argues about the *whole* spectrum via a
closed-range / surjectivity argument. Here only symmetry is required, and the
conclusion concerns eigenvalues alone. The proof is the contrapositive of the
norm estimate `IsSymmetric.norm_shiftByScalar_le`: if `z.im ≠ 0` then `(T - z)`
is bounded below, so it has no nonzero kernel vector — no eigenvector for `z`.

**Reference:** Reed & Simon Vol. I, Thm VIII.3 (symmetric operators have real
eigenvalues). -/
theorem IsSymmetric.pointSpectrum_subset_real {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) :
    T.pointSpectrum ⊆ { z : ℂ | z.im = 0 } := by
  intro z hz
  obtain ⟨x, hxne, hxeq⟩ := hz
  simp only [Set.mem_setOf_eq]
  by_contra hz_im
  -- The norm estimate at the kernel vector: |z.im| * ‖↑x‖ ≤ ‖(T - z)x‖ = 0.
  have est := hsym.norm_shiftByScalar_le z x
  rw [hxeq, norm_zero] at est
  -- x ≠ 0 in the domain gives ↑x ≠ 0 in H, hence ‖↑x‖ > 0.
  have hxc : (↑x : H) ≠ 0 := fun h => hxne (ZeroMemClass.coe_eq_zero.mp h)
  have hxpos : (0 : ℝ) < ‖(↑x : H)‖ := norm_pos_iff.mpr hxc
  -- |z.im| > 0 and ‖↑x‖ > 0 contradict |z.im| * ‖↑x‖ ≤ 0.
  nlinarith [abs_pos.mpr hz_im, hxpos]

/-- **Eigenvectors of a symmetric operator for distinct eigenvalues are
orthogonal.**

If `x` is a nonzero eigenvector of a symmetric operator `T` with eigenvalue
`a`, and `y` is any domain vector annihilated by `(T - b)` with `b ≠ a`, then
`⟨x, y⟩ = 0`.

The proof: symmetry gives `⟨Tx, y⟩ = ⟨x, Ty⟩`, i.e.
`conj a · ⟨x,y⟩ = b · ⟨x,y⟩`. Since `a` is a genuine eigenvalue it is real
(`pointSpectrum_subset_real`), so `conj a = a` and `(a - b)·⟨x,y⟩ = 0`; as
`a ≠ b`, `⟨x,y⟩ = 0`.

**Reference:** Reed & Simon Vol. I, Thm VIII.3. -/
theorem IsSymmetric.inner_eq_zero_of_pointSpectrum_ne {T : UnboundedOperator H}
    (hsym : T.IsSymmetric) {a b : ℂ} {x y : T.domain} (hxne : x ≠ 0)
    (ha : T.shiftByScalar a x = 0) (hb : T.shiftByScalar b y = 0) (hab : a ≠ b) :
    @inner ℂ H _ (↑x : H) (↑y) = 0 := by
  -- Eigenvector equations: Tx = a·x and Ty = b·y.
  have hax : T.toFun x = a • (↑x : H) := by
    have h := ha
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
    exact sub_eq_zero.mp h
  have hby : T.toFun y = b • (↑y : H) := by
    have h := hb
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
    exact sub_eq_zero.mp h
  -- a is a real eigenvalue, so conj a = a.
  have ha_real : a.im = 0 := hsym.pointSpectrum_subset_real ⟨x, hxne, ha⟩
  have hconj : starRingEnd ℂ a = a := RCLike.conj_eq_iff_im.mpr ha_real
  -- Symmetry: ⟨Tx, y⟩ = ⟨x, Ty⟩ becomes a · ⟨x,y⟩ = b · ⟨x,y⟩.
  have hsymxy := hsym x y
  rw [hax, hby, inner_smul_left, inner_smul_right, hconj] at hsymxy
  -- (a - b) · ⟨x,y⟩ = 0.
  have hfactor : (a - b) * @inner ℂ H _ (↑x : H) (↑y) = 0 := by
    rw [sub_mul, hsymxy]; ring
  rcases mul_eq_zero.mp hfactor with hab0 | h
  · exact absurd (sub_eq_zero.mp hab0) hab
  · exact h

/-- If y is orthogonal to the range of (T-z) for a self-adjoint T with z.im ≠ 0,
then y ∈ D(T) and (T - conj(z))y = 0, hence y = 0 by the norm estimate. -/
theorem IsSelfAdjoint.range_shiftByScalar_orthogonal_eq_zero
    {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint) {z : ℂ} (hz : z.im ≠ 0)
    (y : H) (hy : ∀ x : T.domain, @inner ℂ H _ (T.shiftByScalar z x) y = 0) :
    y = 0 := by
  -- Step 1: From hy, deduce ⟪Tx, y⟫ = conj(z)·⟪x, y⟫ for all x ∈ D(T)
  have hfun : ∀ x : T.domain,
      @inner ℂ H _ (T.toFun x) y = starRingEnd ℂ z * @inner ℂ H _ (↑x) y := by
    intro x
    have := hy x
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at this
    rwa [inner_sub_left, inner_smul_left, sub_eq_zero] at this
  -- Step 2: y ∈ D(T*) via explicit witness w = conj(z)·y
  -- From hfun: ⟪Tx, y⟫ = conj(z)·⟪↑x, y⟫. Taking conjugates:
  -- ⟪y, Tx⟫ = z·⟪y, ↑x⟫ = ⟪conj(z)•y, ↑x⟫ (by inner_smul_left).
  have hy_adj : ∀ x : T.domain,
      @inner ℂ H _ y (T.toFun x) = @inner ℂ H _ (starRingEnd ℂ z • y) (↑x) := by
    intro x
    -- ⟪conj(z)•y, ↑x⟫ = conj(conj(z)) * ⟪y, ↑x⟫ = z * ⟪y, ↑x⟫
    rw [inner_smul_left, starRingEnd_apply, starRingEnd_apply, Complex.star_def,
        Complex.conj_conj]
    -- Goal: ⟪y, Tx⟫ = z * ⟪y, ↑x⟫
    -- From hfun: ⟪Tx, y⟫ = conj(z) * ⟪↑x, y⟫. Apply conj to both sides.
    have h1 := congr_arg (starRingEnd ℂ) (hfun x)
    simp only [map_mul, starRingEnd_self_apply, inner_conj_symm] at h1
    exact h1
  have hy_mem : y ∈ T.adjointDomain :=
    ⟨starRingEnd ℂ z • y, hy_adj⟩
  -- Step 3: By self-adjointness D(T*) = D(T), so y ∈ D(T)
  have hy_dom : y ∈ (T.domain : Set H) := by
    rw [hsa.1]; exact hy_mem
  -- Step 4: The adjoint value (= T*y) equals Ty, and also equals conj(z)•y
  -- So (T - conj(z))y = 0. By norm estimate, y = 0.
  -- Get y as element of T.domain
  set y' : T.domain := ⟨y, hy_dom⟩
  -- T*y = conj(z)•y (the witness from adjointDomain)
  -- By SA, Ty = T*y = conj(z)•y
  -- So (T - conj(z))y = 0, i.e., shiftByScalar (conj z) y' = 0
  have hTy : T.toFun y' = starRingEnd ℂ z • y := by
    -- hsa.2 gives: (⟨y, hy_mem⟩ : adjointDomain).property.choose = T.toFun y'
    -- (⟨y, hy_mem⟩ : adjointDomain).property is hy_mem : ∃ w, ∀ x, ⟪y, Tx⟫ = ⟪w, ↑x⟫
    -- choose picks some w₀ satisfying this. We know conj(z)•y also satisfies it.
    -- By density, w₀ = conj(z)•y. Then hsa.2 gives T y' = w₀ = conj(z)•y.
    have hval := hsa.2 y' hy_mem
    -- hval : (⟨y, hy_mem⟩ : adjointDomain).property.choose = T.toFun y'
    -- Exists.choose_spec gives: ∀ x, ⟪y, Tx⟫ = ⟪choose, ↑x⟫
    have hspec : ∀ x : T.domain,
        @inner ℂ H _ y (T.toFun x) =
        @inner ℂ H _ (⟨y, hy_mem⟩ : T.adjointDomain).property.choose (↑x) :=
      (⟨y, hy_mem⟩ : T.adjointDomain).property.choose_spec
    -- conj(z)•y also satisfies: ∀ x, ⟪y, Tx⟫ = ⟪conj(z)•y, ↑x⟫
    -- By density: choose = conj(z)•y
    have huniq : (⟨y, hy_mem⟩ : T.adjointDomain).property.choose = starRingEnd ℂ z • y := by
      refine T.domain_dense.eq_of_inner_left ℂ (fun v hv => ?_)
      have hv_dom : v ∈ (T.domain : Set H) := hv
      set v' : T.domain := ⟨v, hv_dom⟩
      rw [← hspec v', hy_adj v']
    rw [← huniq, hval]
  have hshift : T.shiftByScalar (starRingEnd ℂ z) y' = 0 := by
    change T.toFun y' - starRingEnd ℂ z • (↑y' : H) = 0
    rw [hTy, sub_self]
  -- conj(z).im = -z.im ≠ 0
  have hzbar_im : (starRingEnd ℂ z).im ≠ 0 := by
    rw [starRingEnd_apply, Complex.star_def, Complex.conj_im]
    exact neg_ne_zero.mpr hz
  have est := hsa.isSymmetric.norm_shiftByScalar_le (starRingEnd ℂ z) y'
  rw [hshift, norm_zero] at est
  have : ‖(↑y' : H)‖ = 0 := by
    nlinarith [abs_pos.mpr hzbar_im, norm_nonneg (↑y' : H)]
  exact norm_eq_zero.mp this

/-- **The spectrum of a self-adjoint operator is real.**

If T = T*, then σ(T) ⊆ ℝ (viewed as a subset of ℂ). This is because
for z = a + bi with b ≠ 0, ‖(T-z)x‖ ≥ |b| ‖x‖ for all x ∈ D(T),
which implies (T-z) is bounded below and has closed range. Since T = T*,
the range is also dense, hence surjective. -/
theorem spectrum_real {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint) :
    T.spectrum ⊆ { z : ℂ | z.im = 0 } := by
  -- Contrapositive: if z.im ≠ 0, then z ∈ resolventSet
  intro z hz_spec
  simp only [Set.mem_setOf_eq]
  by_contra hz_im
  apply hz_spec
  -- z ∈ resolventSet
  have hsym := hsa.isSymmetric
  have hinj := hsym.shiftByScalar_injective hz_im
  have hest : ∀ x : T.domain, |z.im| * ‖(↑x : H)‖ ≤ ‖T.shiftByScalar z x‖ :=
    hsym.norm_shiftByScalar_le z
  have him_pos : (0 : ℝ) < |z.im| := abs_pos.mpr hz_im
  -- === Step 1: Range of (T-z) is closed ===
  set K := LinearMap.range (T.shiftByScalar z) with hK_def
  have hK_closed : _root_.IsClosed (K : Set H) := IsSeqClosed.isClosed (fun u p hu hlim => by
    -- Extract preimages: (T-z)(x_n) = u_n
    choose x hx using fun n => LinearMap.mem_range.mp (hu n)
    -- x_n is Cauchy (bounded below estimate)
    have hcauchy : CauchySeq (fun n => (↑(x n) : H)) := by
      rw [Metric.cauchySeq_iff']
      intro ε hε
      obtain ⟨N, hN⟩ := Metric.cauchySeq_iff'.mp hlim.cauchySeq
        (|z.im| * ε) (mul_pos him_pos hε)
      exact ⟨N, fun m hm => by
        have hNm := hN m hm
        rw [dist_eq_norm] at hNm ⊢
        rw [norm_sub_rev] at hNm
        have est := hest (x N - x m)
        rw [map_sub, hx N, hx m, Submodule.coe_sub] at est
        -- |z.im| * ‖x_N - x_m‖ ≤ ‖u_N - u_m‖ < |z.im| * ε ⇒ ‖x‖ < ε
        rw [norm_sub_rev (↑(x m) : H) (↑(x N) : H)]
        nlinarith [lt_of_le_of_lt est hNm]⟩
    -- x_n converges in complete space
    obtain ⟨x₀, hx₀⟩ := cauchySeq_tendsto_of_complete hcauchy
    -- T(x_n) = u_n + z·x_n converges to p + z·x₀
    have hTx_eq : ∀ n, T.toFun (x n) = u n + z • (↑(x n) : H) := fun n => by
      have h := hx n
      simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
      -- h : T.toFun (x n) - z • ↑(x n) = u n
      exact sub_eq_iff_eq_add.mp h
    have hTx_conv : Filter.Tendsto (fun n => T.toFun (x n))
        Filter.atTop (nhds (p + z • x₀)) := by
      simp_rw [hTx_eq]
      exact hlim.add (hx₀.const_smul z)
    -- (x_n, T(x_n)) → (x₀, p+z·x₀). T closed ⇒ limit in graph.
    have hgraph_mem : (x₀, p + z • x₀) ∈ (T.graph : Set (H × H)) := by
      have hmem_closure : (x₀, p + z • x₀) ∈ closure (T.graph : Set (H × H)) :=
        mem_closure_of_tendsto (hx₀.prodMk_nhds hTx_conv)
          (by filter_upwards with n; exact ⟨x n, rfl⟩)
      rwa [hsa.isClosed.closure_eq] at hmem_closure
    -- Extract: x₀ ∈ D(T) and T(x₀) = p + z·x₀
    obtain ⟨w, hw⟩ := hgraph_mem
    have hw1 : (↑w : H) = x₀ := congr_arg Prod.fst hw
    have hw2 : T.toFun w = p + z • x₀ := congr_arg Prod.snd hw
    -- (T-z)(w) = T(w) - z·w = (p + z·x₀) - z·x₀ = p
    exact LinearMap.mem_range.mpr ⟨w, by
      simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
      rw [hw2, hw1, add_sub_cancel_right]⟩)
  -- === Step 2: Orthogonal complement of K is trivial ===
  have hK_orth : Kᗮ = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro y hy
    apply hsa.range_shiftByScalar_orthogonal_eq_zero hz_im
    intro v
    exact (K.mem_orthogonal y).mp hy (T.shiftByScalar z v)
      (LinearMap.mem_range.mpr ⟨v, rfl⟩)
  -- === Step 3: Closed + trivial orthogonal complement ⇒ K = ⊤ ===
  have hK_top : K = ⊤ := by
    haveI : CompleteSpace K := hK_closed.completeSpace_coe
    exact Submodule.orthogonal_eq_bot_iff.mp hK_orth
  -- === Step 4: K = ⊤ gives surjectivity ===
  have hsurj : Function.Surjective (T.shiftByScalar z) := by
    intro y
    have hy_mem : y ∈ K := hK_top.symm ▸ Submodule.mem_top
    exact LinearMap.mem_range.mp hy_mem
  -- === Step 5: Construct bounded inverse ===
  have hbij : Function.Bijective (T.shiftByScalar z) := ⟨hinj, hsurj⟩
  constructor
  · exact hbij
  · -- Define inverse map: for each y, the unique x with (T-z)x = y
    have hinv : ∀ y : H, ∃! x : T.domain, T.shiftByScalar z x = y :=
      fun y => ⟨(hsurj y).choose, (hsurj y).choose_spec,
        fun x' hx' => hinj (hx'.trans (hsurj y).choose_spec.symm)⟩
    -- R as a linear map
    set R_fun : H → T.domain := fun y => (hinv y).choose with hR_def
    have hR_spec : ∀ y, T.shiftByScalar z (R_fun y) = y :=
      fun y => (hinv y).choose_spec.1
    -- R is linear (injectivity transfers linearity from (T-z))
    have hR_add : ∀ y₁ y₂ : H, R_fun (y₁ + y₂) = R_fun y₁ + R_fun y₂ :=
      fun y₁ y₂ => hinj (by rw [map_add, hR_spec, hR_spec, hR_spec])
    have hR_smul : ∀ (c : ℂ) (y : H), R_fun (c • y) = c • R_fun y :=
      fun c y => hinj (by rw [map_smul, hR_spec, hR_spec])
    -- Bound: ‖R(y)‖ ≤ (1/|z.im|) ‖y‖
    have hR_bound : ∀ y : H, ‖(↑(R_fun y) : H)‖ ≤ (1 / |z.im|) * ‖y‖ := by
      intro y
      have est := hest (R_fun y)
      rw [hR_spec] at est
      rw [one_div]
      exact (le_inv_mul_iff₀ him_pos).mpr est
    -- Package as ContinuousLinearMap
    set R_linmap : H →ₗ[ℂ] H :=
      { toFun := fun y => ↑(R_fun y)
        map_add' := fun y₁ y₂ => by rw [hR_add]; exact Submodule.coe_add _ _
        map_smul' := fun c y => by
          rw [RingHom.id_apply, hR_smul]; exact Submodule.coe_smul _ _ }
    exact ⟨R_linmap.mkContinuous (1 / |z.im|) hR_bound, fun y => by
      exact ⟨R_fun y, hR_spec y, rfl⟩⟩

-- Spectrum and resolvent definitions
#check @UnboundedOperator.spectrum_real
#check @UnboundedOperator.resolventSet
#check @UnboundedOperator.spectrum

/-- **First resolvent identity.**

For z, w ∈ ρ(T) with R(z) = (T - z)⁻¹:
  R(z) - R(w) = (z - w) · R(z) ∘ R(w)

Note: the sign convention follows from R = (T - z)⁻¹. With the alternate
convention R = (z - T)⁻¹, the factor would be (w - z).

This algebraic identity is fundamental for studying the analytic
dependence of the resolvent on the spectral parameter. -/
theorem resolvent_identity {T : UnboundedOperator H}
    {z w : ℂ} (hz : z ∈ T.resolventSet) (hw : w ∈ T.resolventSet) :
    (T.resolvent z hz : H →L[ℂ] H) - T.resolvent w hw =
      (z - w) • (T.resolvent z hz).comp (T.resolvent w hw) := by
  ext y
  simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.smul_apply,
    ContinuousLinearMap.comp_apply]
  -- resolvent unfolds to choose
  show hz.2.choose y - hw.2.choose y =
    (z - w) • hz.2.choose (hw.2.choose y)
  -- Extract resolvent preimages via choose_spec
  obtain ⟨xz, hxz_eq, hRz⟩ := hz.2.choose_spec y
  obtain ⟨xw, hxw_eq, hRw⟩ := hw.2.choose_spec y
  obtain ⟨xzw, hxzw_eq, hRzw⟩ := hz.2.choose_spec (hw.2.choose y)
  rw [hRzw, hRz, hRw]
  -- Goal: ↑xz - ↑xw = (z - w) • ↑xzw
  -- Proof: show (T-z) applied to both sides gives the same result,
  -- then use injectivity of (T-z).
  have hinj := hz.1.1
  -- Compute (T-z)(xw) by relating the two shift operators
  have shift_rel : T.shiftByScalar z xw = y + (w - z) • (↑xw : H) := by
    have h := hxw_eq  -- (T.shiftByScalar w) xw = y
    simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h ⊢
    -- h : T.toFun xw - w • ↑xw = y
    -- goal: T.toFun xw - z • ↑xw = y + (w - z) • ↑xw
    have h2 : T.toFun xw = y + w • (↑xw : H) := sub_eq_iff_eq_add.mp h
    rw [h2, sub_smul]
    abel
  -- Show (T-z) sends the difference to zero, then use injectivity
  have key : T.shiftByScalar z (xz - xw - (z - w) • xzw) = 0 := by
    rw [map_sub, map_sub, map_smul, hxz_eq, shift_rel, hxzw_eq, hRw,
      show w - z = -(z - w) from (neg_sub z w).symm, neg_smul]
    abel
  have h0 : xz - xw - (z - w) • xzw = 0 :=
    hinj (by rw [key, map_zero])
  have heq : xz - xw = (z - w) • xzw := sub_eq_zero.mp h0
  exact congr_arg Subtype.val heq

-- Resolvent identity check
#check @UnboundedOperator.resolvent_identity

/-- Self-adjoint operators have empty residual spectrum. -/
theorem residualSpectrum_empty_of_isSelfAdjoint {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : T.residualSpectrum = ∅ := by
  ext z
  simp only [residualSpectrum, Set.mem_setOf_eq, Set.mem_empty_iff_false, iff_false, not_and]
  intro _hz_not_eigen
  -- Show: range of (T-z) is dense
  -- If y ⊥ Ran(T-z) for all x, use SA orthogonal argument
  intro hdense_neg
  -- hdense_neg : ¬Dense (Set.range (T.shiftByScalar z))
  -- We'll derive a contradiction by showing the range IS dense
  apply hdense_neg
  -- Dense means closure = univ. Use: range⊥ = ⊥ → closure(range) = ⊤
  rw [dense_iff_closure_eq]
  -- closure(range) as Submodule = topologicalClosure(LinearMap.range)
  -- Use: K.topologicalClosure⊥ = K⊥ = ⊥ → topologicalClosure = ⊤ → closure = univ
  set K := LinearMap.range (T.shiftByScalar z)
  -- K⊥ = ⊥: any y ⊥ range is zero
  have hK_orth : Kᗮ = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro y hy
    -- Two cases: z.im = 0 or z.im ≠ 0
    by_cases hz_im : z.im = 0
    · -- z is real. y ⊥ range(T-z) ⇒ y ∈ D(T*) with T*y = conj(z)y = zy.
      -- By SA, Ty = zy, so (T-z)y = 0. z ∉ pointSpectrum ⇒ y = 0.
      have hfun : ∀ v : T.domain,
          @inner ℂ H _ (T.toFun v) y = starRingEnd ℂ z * @inner ℂ H _ (↑v) y := by
        intro v
        have := (K.mem_orthogonal y).mp hy (T.shiftByScalar z v)
          (LinearMap.mem_range.mpr ⟨v, rfl⟩)
        simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at this
        rwa [inner_sub_left, inner_smul_left, sub_eq_zero] at this
      -- y ∈ D(T*) with witness conj(z)•y (same pattern as range_shiftByScalar_orthogonal_eq_zero)
      have hy_adj : ∀ v : T.domain,
          @inner ℂ H _ y (T.toFun v) = @inner ℂ H _ (starRingEnd ℂ z • y) (↑v) := by
        intro v
        rw [inner_smul_left, starRingEnd_apply, Complex.star_def, Complex.conj_conj]
        -- Goal: ⟪y, Tv⟫ = z * ⟪y, ↑v⟫
        have h1 := congr_arg (starRingEnd ℂ) (hfun v)
        simp only [map_mul, starRingEnd_self_apply, inner_conj_symm] at h1
        exact h1
      have hy_mem : y ∈ T.adjointDomain := ⟨starRingEnd ℂ z • y, hy_adj⟩
      have hy_dom : y ∈ (T.domain : Set H) := by rw [hsa.1]; exact hy_mem
      set y' : T.domain := ⟨y, hy_dom⟩
      -- T(y') = conj(z)•y. Since z.im = 0, conj(z) = z.
      have hTy : T.toFun y' = starRingEnd ℂ z • y := by
        have hval := hsa.2 y' hy_mem
        have hspec := (⟨y, hy_mem⟩ : T.adjointDomain).property.choose_spec
        have huniq : (⟨y, hy_mem⟩ : T.adjointDomain).property.choose = starRingEnd ℂ z • y :=
          T.domain_dense.eq_of_inner_left ℂ (fun v hv => by
            rw [← hspec ⟨v, hv⟩, hy_adj ⟨v, hv⟩])
        rw [← huniq, hval]
      -- conj(z) = z when z.im = 0
      have hconj_eq : starRingEnd ℂ z = z :=
        RCLike.conj_eq_iff_im.mpr hz_im
      -- (T-z)(y') = 0
      have hshift : T.shiftByScalar z y' = 0 := by
        simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
        rw [hTy, hconj_eq, sub_self]
      -- z ∉ pointSpectrum ⇒ y' = 0 ⇒ y = 0
      have : y' = 0 := by
        by_contra hy'_ne
        exact _hz_not_eigen ⟨y', hy'_ne, hshift⟩
      exact congr_arg Subtype.val this
    · exact hsa.range_shiftByScalar_orthogonal_eq_zero hz_im y
        (fun v => (K.mem_orthogonal y).mp hy _ (LinearMap.mem_range.mpr ⟨v, rfl⟩))
  -- topologicalClosure(K)⊥ = K⊥ = ⊥
  have hcl_orth : K.topologicalClosureᗮ = ⊥ := by
    rw [Submodule.orthogonal_closure]; exact hK_orth
  -- topologicalClosure is complete (closed in complete space)
  haveI : CompleteSpace K.topologicalClosure :=
    isClosed_closure.completeSpace_coe
  have hcl_top : K.topologicalClosure = ⊤ :=
    Submodule.orthogonal_eq_bot_iff.mp hcl_orth
  -- Dense follows: topologicalClosure = ⊤ means closure = univ
  have h := SetLike.ext'_iff.mp hcl_top
  simp only [Submodule.topologicalClosure_coe, Submodule.top_coe] at h
  exact h

/-- **A self-adjoint operator with no eigenvalues has purely continuous
spectrum.**

If `T` is self-adjoint and its point spectrum is empty, then its spectrum
equals its continuous spectrum: σ(T) = σ_c(T). This is the set-equality form
of the phrase "purely continuous spectrum", which appears in many docstrings
of this chapter (position and momentum operators) but is never stated as an
honest equality of the two independently-defined sets.

Both hypotheses are load-bearing: self-adjointness kills the residual spectrum
(`residualSpectrum_empty_of_isSelfAdjoint`) and supplies closedness for the
decomposition (`spectrum_eq_union`); the empty point spectrum removes the
eigenvalue part. The gapped toy model is the live counterexample where the
equality fails — there σ = {0} ∪ [Δ,∞) ≠ σ_c precisely because the point
spectrum {0} is nonempty.

**Reference:** Reed & Simon Vol. I, §VII.3 (spectral decomposition). -/
theorem spectrum_eq_continuousSpectrum_of_pointSpectrum_empty
    {T : UnboundedOperator H} (hsa : T.IsSelfAdjoint)
    (hpt : T.pointSpectrum = ∅) :
    T.spectrum = T.continuousSpectrum := by
  rw [T.spectrum_eq_union hsa.isClosed, hpt,
    residualSpectrum_empty_of_isSelfAdjoint hsa, Set.empty_union, Set.union_empty]

/-- The resolvent set is open (equivalently, the spectrum is closed).

The proof uses the Neumann series: if z₀ ∈ ρ(T) with resolvent R₀ = R(z₀),
then for w with ‖w - z₀‖ < 1/‖R₀‖, the operator I - (w-z₀)R₀ is invertible
(geometric series), and R(w) = [I - (w-z₀)R₀]⁻¹ ∘ R₀. -/
theorem resolventSet_isOpen {T : UnboundedOperator H} :
    IsOpen T.resolventSet := by
  rw [Metric.isOpen_iff]
  intro z₀ hz₀
  set R₀ := T.resolvent z₀ hz₀
  have R₀_spec := hz₀.2.choose_spec
  -- R₀_spec : ∀ y, ∃ x : D(T), (T-z₀)x = y ∧ R₀ y = ↑x
  have hinj₀ := hz₀.1.1
  by_cases hR₀ : ‖R₀‖ = 0
  · -- Degenerate case: ‖R₀‖ = 0 implies H is trivial (R₀ = 0 means all preimages are 0)
    refine ⟨1, one_pos, fun w _ => ?_⟩
    -- R₀ = 0 from norm zero
    have hR₀_zero : R₀ = 0 := (ContinuousLinearMap.opNorm_zero_iff R₀).mp hR₀
    -- Convenient form: R₀ y = ↑x for each preimage
    have R₀_spec' : ∀ y : H, ∃ x : T.domain,
        T.shiftByScalar z₀ x = y ∧ R₀ y = (↑x : H) := R₀_spec
    -- Every y : H is 0
    have hH_trivial : ∀ y : H, y = 0 := by
      intro y
      obtain ⟨x, hx_shift, hx_R⟩ := R₀_spec' y
      have hR₀y : R₀ y = 0 := by rw [hR₀_zero]; simp
      rw [hR₀y] at hx_R
      have hx_zero : x = 0 := Subtype.ext hx_R.symm
      rw [hx_zero, map_zero] at hx_shift
      exact hx_shift.symm
    haveI : Subsingleton H := subsingleton_of_forall_eq 0 hH_trivial
    haveI : Subsingleton T.domain := ⟨fun a b => Subtype.ext (Subsingleton.elim _ _)⟩
    exact ⟨⟨fun _ _ _ => Subsingleton.elim _ _,
            fun y => ⟨0, by rw [map_zero, Subsingleton.elim y 0]⟩⟩,
           0, fun y => ⟨0, by rw [map_zero, Subsingleton.elim y 0],
                            by simp⟩⟩
  · -- Main case: ‖R₀‖ > 0
    have hR₀_pos : 0 < ‖R₀‖ := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hR₀)
    refine ⟨‖R₀‖⁻¹, inv_pos.mpr hR₀_pos, fun w hw => ?_⟩
    simp only [Metric.mem_ball, Complex.dist_eq] at hw
    -- hw : ‖w - z₀‖ < ‖R₀‖⁻¹
    -- ‖(w - z₀) • R₀‖ < 1
    have hnorm : ‖(w - z₀) • R₀‖ < 1 := by
      rw [norm_smul]
      calc ‖w - z₀‖ * ‖R₀‖ < ‖R₀‖⁻¹ * ‖R₀‖ := by exact mul_lt_mul_of_pos_right hw hR₀_pos
        _ = 1 := inv_mul_cancel₀ hR₀
    -- I - (w-z₀)•R₀ is invertible
    set S := (w - z₀) • R₀ with hS_def
    have hunit : IsUnit (1 - S) := isUnit_one_sub_of_norm_lt_one hnorm
    obtain ⟨u, hu⟩ := hunit
    -- Construct R_w = (1-S)⁻¹ ∘ R₀ as the bounded resolvent at w
    set R_w := (↑u⁻¹ : H →L[ℂ] H).comp R₀ with hR_w_def
    -- Key: u.val ∘ u⁻¹.val = id (unit property)
    have hu_inv : ∀ v : H, (↑u : H →L[ℂ] H) ((↑u⁻¹ : H →L[ℂ] H) v) = v := by
      intro v; show ((↑u : H →L[ℂ] H) * ↑u⁻¹) v = v; simp [u.mul_inv]
    have hu_inv' : ∀ v : H, (↑u⁻¹ : H →L[ℂ] H) ((↑u : H →L[ℂ] H) v) = v := by
      intro v; show ((↑u⁻¹ : H →L[ℂ] H) * ↑u) v = v; simp [u.inv_mul]
    -- u.val = 1 - S
    have hu_eq : (↑u : H →L[ℂ] H) = 1 - S := hu
    -- Key: R_w y = R₀(y + (w-z₀)•R_w y), proven from unit property
    have hR_w_fp : ∀ y : H, R_w y = R₀ (y + (w - z₀) • R_w y) := by
      intro y
      have h1 : (↑u : H →L[ℂ] H) (R_w y) = R₀ y := by
        simp only [hR_w_def, ContinuousLinearMap.comp_apply]; exact hu_inv (R₀ y)
      rw [hu_eq] at h1
      simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply,
        hS_def, ContinuousLinearMap.smul_apply] at h1
      -- h1 : R_w y - (w-z₀) • R₀(R_w y) = R₀ y
      -- Goal: R_w y = R₀(y + (w-z₀)•R_w y) = R₀ y + (w-z₀)•R₀(R_w y)
      rw [map_add, map_smul]
      exact sub_eq_iff_eq_add.mp h1
    -- Surjectivity with bounded inverse
    have hsurj : ∀ y : H, ∃ x₀ : T.domain,
        T.shiftByScalar w x₀ = y ∧ R_w y = (↑x₀ : H) := by
      intro y
      obtain ⟨x₀, hx₀_shift, hR₀_eq⟩ := R₀_spec (y + (w - z₀) • R_w y)
      have hRx₀ : R_w y = (↑x₀ : H) := (hR_w_fp y).trans hR₀_eq
      refine ⟨x₀, ?_, hRx₀⟩
      -- (T-w)x₀ = y: expand and use hRx₀
      simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hx₀_shift ⊢
      -- hx₀_shift : T.toFun x₀ - z₀ • ↑x₀ = y + (w-z₀) • R_w y
      rw [hRx₀] at hx₀_shift
      -- hx₀_shift : T.toFun x₀ - z₀ • ↑x₀ = y + (w-z₀) • ↑x₀
      -- Goal: T.toFun x₀ - w • ↑x₀ = y
      have h := sub_eq_iff_eq_add.mp hx₀_shift
      -- h : T.toFun x₀ = y + (w-z₀) • ↑x₀ + z₀ • ↑x₀
      rw [h, sub_smul]; abel
    constructor
    · -- Bijective
      constructor
      · -- Injective: (T-w)(a-b)=0 ⇒ ... ⇒ (I-S)(↑(a-b))=0 ⇒ ↑(a-b)=0
        intro a b hab
        have hsub : T.shiftByScalar w (a - b) = 0 := by rw [map_sub, hab, sub_self]
        -- Derive (T-z₀)(a-b) = (w-z₀)•↑(a-b)
        have hrel : T.shiftByScalar z₀ (a - b) = (w - z₀) • (↑(a - b) : H) := by
          simp only [shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hsub ⊢
          have : T.toFun (a - b) = w • (↑(a - b) : H) := sub_eq_zero.mp hsub
          rw [this, sub_smul]
        -- Apply R₀ to both sides
        obtain ⟨xab, hxab_shift, hxab_R⟩ := R₀_spec (T.shiftByScalar z₀ (a - b))
        -- Convert hxab_R to use R₀ (definitionally equal to hz₀.2.choose)
        change R₀ (T.shiftByScalar z₀ (a - b)) = ↑xab at hxab_R
        have hxab_eq : xab = a - b := hinj₀ (by rw [hxab_shift])
        -- ↑(a-b) = S(↑(a-b)), so (1-S)(↑(a-b)) = 0
        have hfp : (↑(a - b) : H) = S (↑(a - b) : H) := by
          -- Chain: ↑(a-b) = ↑xab = R₀((T-z₀)(a-b)) = R₀((w-z₀)•↑(a-b))
          --      = (w-z₀) • R₀(↑(a-b)) = S(↑(a-b))
          have h1 : (↑xab : H) = ↑(a - b) := congr_arg Subtype.val hxab_eq
          have h2 : R₀ ((w - z₀) • (↑(a - b) : H)) = ↑(a - b) := by
            rw [← hrel, hxab_R, h1]
          rw [hS_def, ContinuousLinearMap.smul_apply, ← map_smul R₀ (w - z₀), h2]
        have hzero : (↑u : H →L[ℂ] H) (↑(a - b) : H) = 0 := by
          rw [hu_eq]; simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply]
          -- Goal: ↑(a-b) - S(↑(a-b)) = 0. Use hfp: ↑(a-b) = S(↑(a-b))
          exact sub_eq_zero.mpr hfp
        -- u invertible: u(v)=0 ⇒ v = u⁻¹(0) = 0
        have hcoe : (↑(a - b) : H) = 0 := by rw [← hu_inv' (↑(a - b) : H), hzero, map_zero]
        rw [Submodule.coe_sub] at hcoe
        exact Subtype.ext (sub_eq_zero.mp hcoe)
      · -- Surjective
        intro y; exact ⟨(hsurj y).choose, (hsurj y).choose_spec.1⟩
    · -- Bounded inverse
      exact ⟨R_w, fun y => ⟨(hsurj y).choose, (hsurj y).choose_spec⟩⟩

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry UnboundedOperator.closed_bijective_boundedInverse
assert_no_sorry UnboundedOperator.resolventSet_isOpen
assert_no_sorry UnboundedOperator.spectrum_eq_union
assert_no_sorry UnboundedOperator.IsSymmetric.pointSpectrum_subset_real
assert_no_sorry UnboundedOperator.IsSymmetric.inner_eq_zero_of_pointSpectrum_ne
assert_no_sorry UnboundedOperator.spectrum_eq_continuousSpectrum_of_pointSpectrum_empty
end PhysProof
-- ============================================================
