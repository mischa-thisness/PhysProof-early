/- @dashboard
id: ovd_adjoint_counterexample
label: Adjoint existence is a field, not a theorem
phase: 1
difficulty: hard
status: done
blocks: ovd
blockedBy: tempered_dist
desc: The pre-2026-09-17 field set of OperatorValuedDistribution, frozen verbatim as OVDWithoutAdjointExistence, and an inhabitant of it on l2(N,C) for which no adjoint field vector exists. The field map is (delta_0 f) times the unbounded functional b_m -> m tensored with b_0; a Riesz representative z of x -> <phi(f)x, b_0> would need <b_m, z> = m for every m, which no square-summable sequence satisfies. Two pure-kernel theorems: the existence is not derivable from the old fields, and assuming it for every old-style OVD yields False.
relevance: This is the kernel-checked reason adjoint_vector_exists had to become a structure field (s904, prop-2026-09-04-001 step 3) rather than a theorem or an axiom. The deleted axiom adjointFieldMap_exists_axiom quantified over exactly the frozen field set; this module derives False from that quantification with no project axiom, so the refutation survives the restatement instead of living only in META/audit-2026-09-03/ovd-refute.lean.txt.
diffRationale: Hard only in the analysis of the counter-model: the unboundedness argument needs the l2 membership of the coefficient sequence, the eventual-smallness of its squares, and a Hilbert-basis representation; the OVD fields themselves discharge routinely.
ref: prop-2026-09-04-001; META/audit-2026-09-03/ovd-refute.lean.txt; Reed & Simon Vol. I Thm II.4 (Riesz needs boundedness)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-17
---
# Adjoint existence is a field, not a theorem

On 2026-09-17 (s904) `OperatorValuedDistribution` gained the field
`adjoint_vector_exists`: for each test function `f` and domain vector `y`
the functional `x ↦ ⟪φ(f)x, y⟫` on the common domain `D` has a Riesz
representative `z ∈ H`. Before that date the same statement was an axiom,
`adjointFieldMap_exists_axiom`, quantified over every OVD; on 2026-09-07 a
probe derived `False` from it and it was deleted.

This module is the kernel-checked record of why the field is genuinely new
information. It freezes the pre-s904 field set as
`OVDWithoutAdjointExistence`, builds an inhabitant on `ℓ²(ℕ, ℂ)` for which
the representative cannot exist, and proves two things:

* `adjoint_vector_exists_not_derivable` — there is an old-style OVD, a test
  function and a domain vector such that **no** `z` represents the adjoint
  functional; and
* `adjointFieldMap_exists_hypothesis_yields_false` — assuming the
  representability for every old-style OVD (the deleted axiom, in
  hypothesis form) proves `False`.

Both are pure-kernel: `#print axioms` shows only `propext`,
`Classical.choice`, `Quot.sound`.

## The counter-model

`H₀ = ℓ²(ℕ, ℂ)` with its standard Hilbert basis `b`, `D = span (range b)`
(dense), and

    φ(f) x = (δ₀ f) · ℓ(x) · b 0,     ℓ(b m) = m.

The functional `ℓ` is linear on `D` and unbounded — it sends the unit vector
`b m` to `m`. Every one of the old fields discharges: linearity in `f` is
linearity of the delta distribution, domain invariance is `b 0 ∈ D`,
weak continuity is `f ↦ (δ₀ f) · ⟪x, ℓ(y) b 0⟫`, and
`domain_invariant_adjoint` holds because any `z` with
`⟪x, z⟫ = ⟪φ(f)x, y⟫` on `D` is forced to be `0` (when the scalar
`conj(δ₀ f) ⟪b 0, y⟫` vanishes) or to satisfy `⟪b m, z⟫ = m · κ` with
`κ ≠ 0` (impossible in `ℓ²`, lemma `key`).

At `f = 1` (so `δ₀ f = 1`) and `y = b 0`, the would-be representative `z` of
`x ↦ ⟪φ(f)x, b 0⟫` must satisfy `⟪b m, z⟫ = m` for every `m`, so
`‖b.repr z m‖² = m²` and the coefficient sequence is not square-summable.
-/

/- PLAIN
Imagine a rule that turns each basis direction number m into the number m itself, then points the result along one fixed direction. The rule is perfectly well defined on finite combinations of basis directions, but it has no "mirror partner" that works on the whole space: the mirror would have to remember the number m in every direction at once, and a square-summable vector cannot hold infinitely many values that grow without bound. This file builds that rule, checks it satisfies every requirement the old definition of a quantum field imposed, and proves the mirror partner cannot exist — so requiring the partner has to be a separate demand on quantum fields, written into the definition itself.
confidence: 78
breaks: The "mirror partner" is the Riesz representative of an adjoint functional and "remember m in every direction" is the inner-product identity <b_m, z> = m; the analogy does not convey that the obstruction is specifically unboundedness on a dense domain rather than any failure of linearity.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="66" x2="72" y2="66" stroke="var(--text2)"/>
  <line x1="14" y1="66" x2="14" y2="60" stroke="var(--green)" stroke-width="2.3"/>
  <line x1="24" y1="66" x2="24" y2="52" stroke="var(--green)" stroke-width="2.3"/>
  <line x1="34" y1="66" x2="34" y2="42" stroke="var(--green)" stroke-width="2.3"/>
  <line x1="44" y1="66" x2="44" y2="30" stroke="var(--green)" stroke-width="2.3"/>
  <line x1="54" y1="66" x2="54" y2="16" stroke="var(--amber)" stroke-width="2.3"/>
  <polyline points="60,14 64,10 68,14" stroke="var(--amber)"/>
  <line x1="64" y1="10" x2="64" y2="26" stroke="var(--amber)"/>
  <circle cx="20" cy="20" r="8" stroke="var(--text2)"/>
  <line x1="14" y1="14" x2="26" y2="26" stroke="var(--text2)"/>
</svg>
-/

import PhysProof.Analysis.Distribution.OperatorValuedDistribution
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Academic Press 1980
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  "Thm II.4 (Riesz): a functional has a representative iff it is bounded"

TEXTBOOK: Streater & Wightman, PCT, Spin and Statistics, and All That, Princeton 1964
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1515/9781400884230
  "Ch. 3: the adjoint domain condition is part of the Wightman axioms, not derived"
-/

/- NARRATIVE
This module answers one question with a kernel certificate: is the Riesz representability
of the adjoint functional a consequence of the other conditions defining an
operator-valued distribution, or an independent demand? Session 197 recorded that it was
not provable from the structure and promoted it to an axiom; the 2026-09-03 audit showed
the stronger fact that it is false for some inhabitant, and the axiom was deleted on
2026-09-07. Session 904 moved the statement into the structure as the field
adjoint_vector_exists, which changes what the counter-model can inhabit: it is no longer an
OperatorValuedDistribution at all. So the pre-s904 field set is frozen here verbatim as
OVDWithoutAdjointExistence and the counter-model — l2(N,C), the span of the standard
Hilbert basis as domain, and the field map (delta_0 f) times the unbounded functional
b_m -> m tensored with b_0 — is built as an inhabitant of it. Two theorems follow, both
pure-kernel. adjoint_vector_exists_not_derivable exhibits the OVD, the constant test
function and the domain vector b_0 for which no representative exists, because such a z
would have <b_m, z> = m for every m and the squares of those coefficients do not tend to
zero. adjointFieldMap_exists_hypothesis_yields_false takes the deleted axiom's universal
statement as a hypothesis over the frozen structure and derives False from it. Together
they make the refutation survive the restatement: the audit probe in META/ has been
promoted to a compiled module that the build checks every time.
-/

open PhysProof
open scoped InnerProductSpace

noncomputable section

namespace PhysProof

/-- The pre-2026-09-17 field set of `OperatorValuedDistribution`, kept verbatim
as the kernel-checked record of what the deleted axiom
`adjointFieldMap_exists_axiom` quantified over; the s903 frozen-record
pattern.

Every field here is copied unchanged from `OperatorValuedDistribution` as it
stood before s904 added `adjoint_vector_exists`. The point of the copy is
that the counter-model below inhabits THIS structure but cannot inhabit the
current one, which is exactly the content of the new field. Nothing in the
tree should build on this structure; it exists to be refuted. -/
structure OVDWithoutAdjointExistence (n : ℕ)
    (H : Type*) [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The common dense invariant domain -/
  commonDomain : Submodule ℂ H
  /-- The domain is dense in H -/
  domain_dense : Dense (commonDomain : Set H)
  /-- The field operator maps test functions to linear maps on the domain -/
  fieldMap : SchwartzSpace n → (commonDomain →ₗ[ℂ] H)
  /-- Linearity in the test function: φ(af + bg) = aφ(f) + bφ(g) -/
  map_add : ∀ (f g : SchwartzSpace n), fieldMap (f + g) = fieldMap f + fieldMap g
  map_smul : ∀ (c : ℝ) (f : SchwartzSpace n),
    fieldMap (c • f) = (c : ℂ) • fieldMap f
  /-- Invariance: φ(f) maps D to D -/
  domain_invariant : ∀ (f : SchwartzSpace n) (x : commonDomain),
    fieldMap f x ∈ commonDomain
  /-- Adjoint invariance: every adjoint field vector (if any) lies in D -/
  domain_invariant_adjoint : ∀ (f : SchwartzSpace n) (y : commonDomain),
    ∀ (z : H), (∀ (x : commonDomain),
      @inner ℂ H _ (x : H) z = @inner ℂ H _ (fieldMap f x) (y : H)) →
    z ∈ commonDomain
  /-- Continuity: for x, y ∈ D, f ↦ ⟨x, φ(f)y⟩ is a tempered distribution -/
  weakly_continuous : ∀ (x y : commonDomain),
    ∃ (T : TemperedDistributionC n),
      ∀ (f : SchwartzSpace n), T f = @inner ℂ H _ (x : H) (fieldMap f y)

namespace OVDAdjointCounterexample

/-- The Hilbert space of the counter-model: `ℓ²(ℕ, ℂ)`. -/
abbrev H₀ : Type := lp (fun _ : ℕ => ℂ) 2

/-- The standard Hilbert basis of `ℓ²(ℕ, ℂ)`. -/
def b : HilbertBasis ℕ ℂ H₀ := default

/-- The common domain: finite linear combinations of basis vectors. -/
abbrev D : Submodule ℂ H₀ := Submodule.span ℂ (Set.range (b : ℕ → H₀))

theorem D_dense : Dense (D : Set H₀) := by
  have h := b.dense_span
  rw [← Submodule.dense_iff_topologicalClosure_eq_top] at h
  exact h

theorem b_mem (m : ℕ) : b m ∈ D := Submodule.subset_span ⟨m, rfl⟩

theorem hli : LinearIndependent ℂ (b : ℕ → H₀) := b.orthonormal.linearIndependent

/-- The unbounded linear functional on `D` with `ℓ (b m) = m`. -/
def ℓ : D →ₗ[ℂ] ℂ := (Finsupp.linearCombination ℂ (fun n : ℕ => (n : ℂ))).comp hli.repr

theorem ℓ_b (m : ℕ) : ℓ ⟨b m, b_mem m⟩ = (m : ℂ) := by
  unfold ℓ
  rw [LinearMap.comp_apply, hli.repr_eq_single m ⟨b m, b_mem m⟩ rfl,
    Finsupp.linearCombination_single, one_smul]

/-- The rank-one unbounded operator `x ↦ ℓ(x) • b 0` on `D`. -/
def A : D →ₗ[ℂ] H₀ := ℓ.smulRight (b 0)

theorem A_apply (x : D) : A x = ℓ x • b 0 := rfl

theorem norm_pt (x : EuclideanSpace ℝ (Fin 0)) : ‖x‖ = 0 := by
  simp [EuclideanSpace.norm_eq]

/-- The constant test function `1` on the zero-dimensional space. -/
def one0 : SchwartzSpace 0 where
  toFun := fun _ => (1 : ℝ)
  smooth' := contDiff_const
  decay' := by
    intro k m
    refine ⟨1, fun x => ?_⟩
    rcases m with _ | m
    · rw [norm_iteratedFDeriv_zero, norm_pt]
      simp only [norm_one, mul_one]
      exact pow_le_one₀ le_rfl zero_le_one
    · rw [iteratedFDeriv_const_of_ne (Nat.succ_ne_zero m)]
      simp

/-- Evaluation at the origin, as a tempered distribution. -/
def d : SchwartzSpace 0 →L[ℝ] ℝ := PhysProof.TemperedDistribution.delta 0

theorem d_one0 : d one0 = 1 := by
  simp [d, PhysProof.TemperedDistribution.delta, one0]
  rfl

/-- The obstruction: no `z ∈ ℓ²` has `⟪b m, z⟫ = m · κ` for all `m` with
`κ ≠ 0`, because `‖b.repr z m‖² = m² ‖κ‖²` does not tend to zero. -/
theorem key (z : H₀) (κ : ℂ) (hκ : κ ≠ 0)
    (hz : ∀ m : ℕ, ⟪b m, z⟫_ℂ = (m : ℂ) * κ) : False := by
  have hmem : Memℓp (b.repr z) 2 := lp.memℓp (b.repr z)
  rw [memℓp_gen_iff (by norm_num)] at hmem
  simp only [ENNReal.toReal_ofNat, Real.rpow_two] at hmem
  have htend := hmem.tendsto_atTop_zero
  have hterm : ∀ m : ℕ, ‖(b.repr z) m‖ ^ 2 = (m : ℝ) ^ 2 * ‖κ‖ ^ 2 := by
    intro m
    rw [b.repr_apply_apply, hz m, norm_mul, Complex.norm_natCast]
    ring
  have hpos : 0 < ‖κ‖ ^ 2 := by positivity
  have hev := htend.eventually (gt_mem_nhds hpos)
  obtain ⟨N, hN⟩ := Filter.eventually_atTop.mp hev
  have h := hN (max N 1) (le_max_left _ _)
  rw [hterm] at h
  have h1 : (1 : ℝ) ≤ ((max N 1 : ℕ) : ℝ) := by exact_mod_cast le_max_right N 1
  have hm2 : (1 : ℝ) ≤ ((max N 1 : ℕ) : ℝ) ^ 2 := one_le_pow₀ h1
  have := mul_le_mul_of_nonneg_right hm2 hpos.le
  linarith

/-- The counter-model: an inhabitant of the pre-s904 field set on `ℓ²(ℕ, ℂ)`
with field map `(δ₀ f) · A`. Every old field discharges;
`domain_invariant_adjoint` does so because the only candidate adjoint vector
is `0`. -/
def φ : OVDWithoutAdjointExistence 0 H₀ where
  commonDomain := D
  domain_dense := D_dense
  fieldMap := fun f => ((d f : ℝ) : ℂ) • A
  map_add := fun f g => by
    rw [map_add]; push_cast; rw [add_smul]
  map_smul := fun c f => by
    rw [map_smul, smul_eq_mul]; push_cast; rw [mul_smul]
  domain_invariant := fun f x => by
    change ((d f : ℝ) : ℂ) • (ℓ x • b 0) ∈ D
    exact D.smul_mem _ (D.smul_mem _ (b_mem 0))
  domain_invariant_adjoint := fun f y z hz => by
    have hz' : ∀ x : D, ⟪(x : H₀), z⟫_ℂ =
        (starRingEnd ℂ) (ℓ x) * ((starRingEnd ℂ) ((d f : ℝ) : ℂ) * ⟪b 0, (y : H₀)⟫_ℂ) := by
      intro x
      rw [hz x]
      change ⟪((d f : ℝ) : ℂ) • (ℓ x • b 0), (y : H₀)⟫_ℂ = _
      rw [inner_smul_left, inner_smul_left]
      ring
    by_cases hκ : (starRingEnd ℂ) ((d f : ℝ) : ℂ) * ⟪b 0, (y : H₀)⟫_ℂ = 0
    · have hz0 : z = 0 := by
        apply D_dense.eq_zero_of_inner_right (𝕜 := ℂ)
        intro v hv
        rw [show v = ((⟨v, hv⟩ : D) : H₀) from rfl, hz', hκ, mul_zero]
      rw [hz0]; exact D.zero_mem
    · exfalso
      refine key z _ hκ (fun m => ?_)
      rw [show b m = ((⟨b m, b_mem m⟩ : D) : H₀) from rfl, hz', ℓ_b, Complex.conj_natCast]
  weakly_continuous := fun x y =>
    ⟨d.smulRight ⟪(x : H₀), A y⟫_ℂ, fun f => by
      change (d f) • ⟪(x : H₀), A y⟫_ℂ = ⟪(x : H₀), ((d f : ℝ) : ℂ) • A y⟫_ℂ
      rw [inner_smul_right, Complex.real_smul]⟩

/-- At `f = 1`, `y = b 0`, any representative `z` of `x ↦ ⟪φ(f)x, b 0⟫`
satisfies `⟪b m, z⟫ = m` for every `m`. -/
theorem no_adjoint_vector (z : H₀)
    (hz : ∀ x : φ.commonDomain,
      ⟪(x : H₀), z⟫_ℂ = ⟪φ.fieldMap one0 x, ((⟨b 0, b_mem 0⟩ : D) : H₀)⟫_ℂ) : False := by
  refine key z 1 one_ne_zero (fun m => ?_)
  have h := hz ⟨b m, b_mem m⟩
  have hb00 : ⟪b 0, b 0⟫_ℂ = 1 := by
    have := orthonormal_iff_ite.mp b.orthonormal 0 0
    simpa using this
  rw [show b m = ((⟨b m, b_mem m⟩ : D) : H₀) from rfl, h]
  change ⟪((d one0 : ℝ) : ℂ) • (ℓ ⟨b m, b_mem m⟩ • b 0), b 0⟫_ℂ = _
  rw [d_one0, ℓ_b, inner_smul_left, inner_smul_left, hb00, Complex.conj_natCast]
  simp

/-- **The field `adjoint_vector_exists` is not derivable from the other
fields of `OperatorValuedDistribution`.** There is an inhabitant of the
pre-s904 field set, a test function and a domain vector for which no vector
represents the adjoint functional. -/
theorem adjoint_vector_exists_not_derivable :
    ∃ (φ : OVDWithoutAdjointExistence 0 H₀) (f : SchwartzSpace 0) (y : φ.commonDomain),
      ∀ z : H₀, ¬ (∀ x : φ.commonDomain,
        ⟪(x : H₀), z⟫_ℂ = ⟪φ.fieldMap f x, (y : H₀)⟫_ℂ) :=
  ⟨φ, one0, ⟨b 0, b_mem 0⟩, fun z hz => no_adjoint_vector z hz⟩

/-- **The deleted axiom, in hypothesis form, is refutable.** Assuming Riesz
representability of the adjoint functional for every inhabitant of the
pre-s904 field set (the statement `adjointFieldMap_exists_axiom` made, at
`n = 0`, `H = ℓ²(ℕ, ℂ)`) yields `False`. This is the s800 hypothesis-form
refutation pattern: the refutation depends on no project axiom. -/
theorem adjointFieldMap_exists_hypothesis_yields_false
    (h : ∀ (φ : OVDWithoutAdjointExistence 0 H₀) (f : SchwartzSpace 0)
      (y : φ.commonDomain), ∃ z : H₀, ∀ x : φ.commonDomain,
        ⟪(x : H₀), z⟫_ℂ = ⟪φ.fieldMap f x, (y : H₀)⟫_ℂ) : False := by
  obtain ⟨φ', f, y, hno⟩ := adjoint_vector_exists_not_derivable
  obtain ⟨z, hz⟩ := h φ' f y
  exact hno z hz

#check @adjoint_vector_exists_not_derivable
#check @adjointFieldMap_exists_hypothesis_yields_false

end OVDAdjointCounterexample

end PhysProof

end

-- ============================================================
-- Sorry regression guards
namespace PhysProof.OVDAdjointCounterexample
assert_no_sorry adjoint_vector_exists_not_derivable
assert_no_sorry adjointFieldMap_exists_hypothesis_yields_false
assert_pure_kernel adjoint_vector_exists_not_derivable
assert_pure_kernel adjointFieldMap_exists_hypothesis_yields_false
end PhysProof.OVDAdjointCounterexample
-- ============================================================
