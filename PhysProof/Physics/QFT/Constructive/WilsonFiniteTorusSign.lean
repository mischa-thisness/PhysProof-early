import PhysProof.Physics.QFT.Constructive.WilsonTorusSymmetry
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Individual SU(2) plaquette signs on finite tori

For every dimension at least two and side length at least two, the actual
full-action SU(2) unit-plaquette expectations are strictly increasing in the
real coupling. They vanish at zero coupling and have the coupling's sign.

The geometric input is proved: each genuine plaquette traverses its first
link exactly once. At Haar this gives zero mean by the center trick. At a
one-link center flip it gives action two; every other action contribution is
nonnegative. Thus the full action is nonconstant, and its genuine positive
variance gives strict aggregate response. Actual spatial symmetry then
transfers that response to every plaquette under the same full Wilson law.

The bounds on dimension and side are explicit. Small dimension gives an
empty family; side one repeats links; SU(1) has a constant reading instead.
No uniform positive lower bound, larger-rectangle positivity, M1 interface
construction, continuum limit or mass-gap claim is made.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonFiniteTorusSign

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs
open LatticeRectangle WilsonPlaquetteGraph WilsonTorusNondegenerate
open WilsonGibbsResponse WilsonFullPlaquetteSign WilsonTorusSymmetry

variable {d L : ℕ}

/-- Explicit dimension hypothesis supplies an actual plane and base site. -/
def originPlaquette (hd : 2 ≤ d) : TorusPlaq d L :=
  (0, ⟨(⟨0, by omega⟩, ⟨1, by omega⟩), by change (0 : ℕ) < 1; decide⟩)

/-- At every side at least two, tuple slot zero is absent from the other slots. -/
theorem first_isolated (hL : 2 ≤ L) (p : TorusPlaq d L) :
    (plaqTuple p 1).1 ≠ (plaqTuple p 0).1 ∧
      (plaqTuple p 2).1 ≠ (plaqTuple p 0).1 ∧
      (plaqTuple p 3).1 ≠ (plaqTuple p 0).1 := by
  rcases p with ⟨x, ⟨⟨μ, ν⟩, hμν⟩⟩
  change (shift x μ, ν) ≠ (x, μ) ∧ (shift x ν, μ) ≠ (x, μ) ∧
    (x, ν) ≠ (x, μ)
  refine ⟨fun h => (ne_of_gt hμν) (congrArg Prod.snd h), ?_,
    fun h => (ne_of_gt hμν) (congrArg Prod.snd h)⟩
  intro h
  have hx := congrFun (congrArg Prod.fst h) ν
  have hplus : x ν + (1 : ZMod L) = x ν := by
    simpa only [shift, shiftBy, Function.update_self, Nat.cast_one] using hx
  have hone : (1 : ZMod L) = 0 :=
    add_left_cancel (by simpa only [add_zero] using hplus)
  have hside := ZMod.one_eq_zero_iff.mp hone
  omega

/-- A center flip at the first link makes this actual plaquette read minus one. -/
theorem plaqObservable_centerFlip (hL : 2 ≤ L) (p : TorusPlaq d L) :
    plaqObservable (N := 2) (plaqTuple p)
      (centerFlip (plaqTuple p 0).1) = -1 := by
  haveI : NeZero L := ⟨by omega⟩
  obtain ⟨h1, h2, h3⟩ := first_isolated hL p
  have h := plaqObservable_centerFlip_mul (plaqTuple p 0).1 (plaqTuple p)
    rfl h1 h2 h3 (1 : ConfigSpace 2 (Edge d L))
  simpa only [mul_one, plaqObservable_one (N := 2) (by decide) (plaqTuple p)] using h

section FiniteTorus

variable [NeZero L]

/-- At zero coupling the genuine plaquette mean is zero even for arbitrary P. -/
theorem plaqExpectation_zero (hL : 2 ≤ L)
    (P : Finset (Fin 4 → Edge d L × Bool)) (p : TorusPlaq d L) :
    plaqExpectation (N := 2) P 0 (plaqTuple p) = 0 := by
  obtain ⟨h1, h2, h3⟩ := first_isolated hL p
  exact plaqExpectation_haar_zero P (plaqTuple p 0).1 (plaqTuple p) rfl h1 h2 h3

/-- The full SU(2) action vanishes at the identity configuration. -/
theorem torusAction_one :
    wilsonGibbsAction (N := 2) (torusPlaquettes d L) 1 = 0 := by
  rw [wilsonGibbsAction_eq_sum_plaqAction]
  exact Finset.sum_eq_zero fun p _ => plaqAction_one (by decide) p

/-- One actual plaquette already gives action two; no incident count is needed. -/
theorem torusAction_centerFlip_ge_two (hL : 2 ≤ L) (p : TorusPlaq d L) :
    2 ≤ wilsonGibbsAction (N := 2) (torusPlaquettes d L)
      (centerFlip (plaqTuple p 0).1) := by
  let V : ConfigSpace 2 (Edge d L) := centerFlip (plaqTuple p 0).1
  have hp : plaqTuple p ∈ torusPlaquettes d L :=
    (mem_torusPlaquettes _).mpr ⟨p, rfl⟩
  have htwo : plaqAction (plaqTuple p) V = 2 := by
    change 1 - plaqObservable (plaqTuple p) (centerFlip (plaqTuple p 0).1) = 2
    rw [plaqObservable_centerFlip hL p]
    norm_num
  have hle := Finset.single_le_sum
    (fun q (_hq : q ∈ torusPlaquettes d L) => plaqAction_nonneg q V) hp
  rw [htwo, ← wilsonGibbsAction_eq_sum_plaqAction] at hle
  exact hle

/-- A constructed pair of configurations witnesses nonconstant full action. -/
theorem torusAction_nonconstant (hd : 2 ≤ d) (hL : 2 ≤ L) :
    ∃ U V : ConfigSpace 2 (Edge d L),
      wilsonGibbsAction (torusPlaquettes d L) U ≠
        wilsonGibbsAction (torusPlaquettes d L) V := by
  let p : TorusPlaq d L := originPlaquette hd
  refine ⟨1, centerFlip (plaqTuple p 0).1, ?_⟩
  rw [torusAction_one]
  have h := torusAction_centerFlip_ge_two hL p
  linarith

/-- Genuine positive action variance, for each real coupling and finite volume. -/
theorem torusAction_variance_pos (hd : 2 ≤ d) (hL : 2 ≤ L) (β : ℝ) :
    0 < variance (wilsonGibbsAction (N := 2) (torusPlaquettes d L))
      (wilsonGibbs (torusPlaquettes d L) β) :=
  variance_wilsonGibbs_pos_of_nonconstant _ β _ (continuous_wilsonGibbsAction _)
    (torusAction_nonconstant hd hL)

/-- Sum of actual SU(2) plaquette means under the same full torus action. -/
def torusPlaquetteReading (d L : ℕ) [NeZero L] : ℝ → ℝ :=
  aggregatePlaquetteExpectation (N := 2) (torusPlaquettes d L)

theorem torusPlaquetteReading_zero (hL : 2 ≤ L) :
    torusPlaquetteReading d L 0 = 0 := by
  apply Finset.sum_eq_zero
  intro q hq
  obtain ⟨p, rfl⟩ := (mem_torusPlaquettes q).mp hq
  exact plaqExpectation_zero hL _ p

/-- Strict aggregate response uses the proved variance, not an assumed sign. -/
theorem torusPlaquetteReading_strictMono (hd : 2 ≤ d) (hL : 2 ≤ L) :
    StrictMono (torusPlaquetteReading d L) := by
  apply strictMono_of_deriv_pos
  intro β
  change 0 < deriv (aggregatePlaquetteExpectation (N := 2) (torusPlaquettes d L)) β
  rw [(hasDerivAt_aggregate (N := 2) (torusPlaquettes d L) β).deriv]
  exact torusAction_variance_pos hd hL β

/-- Actual spatial homogeneity converts the aggregate into any one reading. -/
theorem torusPlaquetteReading_eq_card_mul (β : ℝ) (p : TorusPlaq d L) :
    torusPlaquetteReading d L β = ((torusPlaquettes d L).card : ℝ) *
      plaqExpectation (N := 2) (torusPlaquettes d L) β (plaqTuple p) :=
  aggregate_eq_card_mul β p

/-- Every genuine unit-plaquette mean strictly increases at every real coupling. -/
theorem plaqExpectation_strictMono (hd : 2 ≤ d) (hL : 2 ≤ L) (p : TorusPlaq d L) :
    StrictMono (fun β =>
      plaqExpectation (N := 2) (torusPlaquettes d L) β (plaqTuple p)) := by
  intro a b hab
  have h := torusPlaquetteReading_strictMono hd hL hab
  rw [torusPlaquetteReading_eq_card_mul a p, torusPlaquetteReading_eq_card_mul b p] at h
  have hc : 0 < ((torusPlaquettes d L).card : ℝ) := by
    exact_mod_cast (Finset.Nonempty.card_pos
      ⟨plaqTuple p, (mem_torusPlaquettes _).mpr ⟨p, rfl⟩⟩)
  exact lt_of_mul_lt_mul_left h (le_of_lt hc)

/-- Positive coupling gives positive mean for every unit plaquette of the full action. -/
theorem plaqExpectation_pos (hd : 2 ≤ d) (hL : 2 ≤ L) {β : ℝ}
    (hβ : 0 < β) (p : TorusPlaq d L) :
    0 < plaqExpectation (N := 2) (torusPlaquettes d L) β (plaqTuple p) := by
  have h : plaqExpectation (N := 2) (torusPlaquettes d L) 0 (plaqTuple p) <
      plaqExpectation (N := 2) (torusPlaquettes d L) β (plaqTuple p) :=
    plaqExpectation_strictMono hd hL p hβ
  rwa [plaqExpectation_zero hL _ p] at h

theorem plaqExpectation_neg (hd : 2 ≤ d) (hL : 2 ≤ L) {β : ℝ}
    (hβ : β < 0) (p : TorusPlaq d L) :
    plaqExpectation (N := 2) (torusPlaquettes d L) β (plaqTuple p) < 0 := by
  have h : plaqExpectation (N := 2) (torusPlaquettes d L) β (plaqTuple p) <
      plaqExpectation (N := 2) (torusPlaquettes d L) 0 (plaqTuple p) :=
    plaqExpectation_strictMono hd hL p hβ
  rwa [plaqExpectation_zero hL _ p] at h

theorem plaqExpectation_eq_zero_iff (hd : 2 ≤ d) (hL : 2 ≤ L)
    (β : ℝ) (p : TorusPlaq d L) :
    plaqExpectation (N := 2) (torusPlaquettes d L) β (plaqTuple p) = 0 ↔ β = 0 := by
  constructor
  · intro h
    apply (plaqExpectation_strictMono hd hL p).injective
    exact h.trans (plaqExpectation_zero hL _ p).symm
  · rintro rfl
    exact plaqExpectation_zero hL _ p

/-- Below dimension two there is no coordinate plane, hence no plaquette family. -/
theorem torusPlaquettes_empty_of_lt_two (hd : d < 2) : torusPlaquettes d L = ∅ := by
  rw [Finset.eq_empty_iff_forall_notMem]
  intro q hq
  obtain ⟨⟨x, ⟨⟨μ, ν⟩, hμν⟩⟩, _⟩ := (mem_torusPlaquettes q).mp hq
  have hmn : μ.val < ν.val := hμν
  have hn := ν.isLt
  omega

theorem small_dimension_reading (hd : d < 2) (β : ℝ) :
    torusPlaquetteReading d L β = 0 := by
  unfold torusPlaquetteReading
  rw [torusPlaquettes_empty_of_lt_two hd, aggregate_empty]

end FiniteTorus

/-! ## Boundary controls: minimal side, repeated links and rank one -/

/-- Side one repeats each coordinate link; the isolated-edge argument cannot apply. -/
theorem side_one_repeated_links (p : TorusPlaq d 1) :
    (plaqTuple p 2).1 = (plaqTuple p 0).1 ∧
      (plaqTuple p 3).1 = (plaqTuple p 1).1 := by
  constructor
  · change (shift p.1 p.2.1.2, p.2.1.1) = (p.1, p.2.1.1)
    exact Prod.ext (Subsingleton.elim _ _) rfl
  · change (p.1, p.2.1.2) = (shift p.1 p.2.1.1, p.2.1.2)
    exact Prod.ext (Subsingleton.elim _ _) rfl

/-- Determinant one makes a one-by-one special unitary matrix the identity. -/
theorem su1_eq_one (g : GaugeGroup 1) : g = 1 := by
  apply Subtype.ext
  ext i j
  have hi : i = (0 : Fin 1) := Subsingleton.elim _ _
  have hj : j = (0 : Fin 1) := Subsingleton.elim _ _
  subst i
  subst j
  change (g : Matrix (Fin 1) (Fin 1) ℂ) 0 0 = 1
  have hdet : (g : Matrix (Fin 1) (Fin 1) ℂ).det = 1 := g.property.2
  simpa only [Matrix.det_fin_one] using hdet

/-- Rank one is constant, so no SU(2) zero-anchor or strictness is silently generalized. -/
theorem rank_one_plaqObservable {E : Type*} (p : Fin 4 → E × Bool)
    (U : ConfigSpace 1 E) : plaqObservable p U = 1 := by
  have hU : U = 1 := funext fun e => su1_eq_one (U e)
  rw [hU]
  exact plaqObservable_one (by decide) p

theorem rank_one_plaqExpectation {E : Type*} [Fintype E]
    (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (p : Fin 4 → E × Bool) :
    plaqExpectation (N := 1) P β p = 1 := by
  letI := wilsonGibbs_isProbability (N := 1) P β
  simp [plaqExpectation, rank_one_plaqObservable]

example : ∃ p : TorusPlaq 2 2,
    0 < plaqExpectation (N := 2) (torusPlaquettes 2 2) (1 / 320) (plaqTuple p) := by
  exact ⟨originPlaquette (by decide),
    plaqExpectation_pos (by decide) (by decide) (by norm_num) _⟩

example (p : TorusPlaq 2 2) :
    plaqExpectation (N := 2) (torusPlaquettes 2 2) (-1 / 320) (plaqTuple p) < 0 :=
  plaqExpectation_neg (by decide) (by decide) (by norm_num) p

example (p : TorusPlaq 2 2) :
    plaqExpectation (N := 2) (torusPlaquettes 2 2) 0 (plaqTuple p) = 0 :=
  plaqExpectation_zero (by decide) _ p

example : ¬ StrictMono (torusPlaquetteReading 1 2) := by
  intro h
  have h01 := h (show (0 : ℝ) < 1 by norm_num)
  rw [small_dimension_reading (by decide), small_dimension_reading (by decide)] at h01
  exact lt_irrefl 0 h01

example (p : TorusPlaq 2 1) : ¬ (plaqTuple p 2).1 ≠ (plaqTuple p 0).1 := by
  exact not_not.mpr (side_one_repeated_links p).1

example (p : TorusPlaq 2 2) :
    plaqExpectation (N := 1) (torusPlaquettes 2 2) 0 (plaqTuple p) ≠ 0 := by
  rw [rank_one_plaqExpectation]
  norm_num

#check @first_isolated
#check @torusAction_nonconstant
#check @torusAction_variance_pos
#check @plaqExpectation_strictMono
#check @plaqExpectation_pos

assert_no_sorry first_isolated
assert_no_sorry torusAction_nonconstant
assert_no_sorry torusAction_variance_pos
assert_no_sorry torusPlaquetteReading_strictMono
assert_no_sorry plaqExpectation_pos
assert_no_sorry rank_one_plaqExpectation
assert_pure_kernel first_isolated
assert_pure_kernel plaqObservable_centerFlip
assert_pure_kernel plaqExpectation_zero
assert_pure_kernel torusAction_one
assert_pure_kernel torusAction_centerFlip_ge_two
assert_pure_kernel torusAction_nonconstant
assert_pure_kernel torusAction_variance_pos
assert_pure_kernel torusPlaquetteReading_zero
assert_pure_kernel torusPlaquetteReading_strictMono
assert_pure_kernel torusPlaquetteReading_eq_card_mul
assert_pure_kernel plaqExpectation_strictMono
assert_pure_kernel plaqExpectation_pos
assert_pure_kernel plaqExpectation_neg
assert_pure_kernel plaqExpectation_eq_zero_iff
assert_pure_kernel torusPlaquettes_empty_of_lt_two
assert_pure_kernel small_dimension_reading
assert_pure_kernel side_one_repeated_links
assert_pure_kernel su1_eq_one
assert_pure_kernel rank_one_plaqObservable
assert_pure_kernel rank_one_plaqExpectation
#print axioms torusAction_nonconstant
#print axioms plaqExpectation_pos
#print axioms plaqExpectation_strictMono

end PhysProof.WilsonFiniteTorusSign
