import PhysProof.Physics.QFT.Axioms.CausalMixin
set_option autoImplicit false

/-! P1 (s920 structure census): `PhysProof.LCQFT.LocMorphism` (LCQFT.lean:202).

Questions: uninhabited? subsingleton? content-free fields? healthy?

(1) Exact characterisation: `LocMorphism M N ≃ {f : M.carrier → N.carrier // Injective f}` —
    the two Prop fields `causallyConvex` / `preservesOrientation` add NOTHING.
(2) Uninhabited exactly when there is no injection of carriers (e.g. Bool → PUnit):
    `injective` is load-bearing.
(3) NOT a subsingleton: two distinct self-morphisms of Minkowski (id, time reversal).
(4) Content-free fields witnessed against the INTENDED meaning:
    (a) `preservesOrientation` holds for Minkowski time reversal, which the library's own
        `IsCausalSymmetry` excludes (it breaks `MinkowskiPrecedes`);
    (b) `causallyConvex` holds for the inclusion of the two-point region {0, (1,0,0,0)},
        whose image is not causally convex (the midpoint (1/2,0,0,0) lies causally between);
    (c) `dim` is not constrained: a LocMorphism from a dim-1 to a dim-4 spacetime exists;
        a one-point spacetime embeds in Minkowski.
-/

open PhysProof PhysProof.LCQFT

namespace S920LocM

#check @LocMorphism

/-! ### (1) exact characterisation -/

theorem locMorphism_ext {M N : GlobHypSpacetime} (φ ψ : LocMorphism M N)
    (h : φ.map = ψ.map) : φ = ψ := by
  cases φ
  cases ψ
  cases h
  rfl

/-- The structure is exactly "injective map of carriers". -/
def locMorphismEquiv (M N : GlobHypSpacetime) :
    LocMorphism M N ≃ {f : M.carrier → N.carrier // Function.Injective f} where
  toFun φ := ⟨φ.map, φ.injective⟩
  invFun f := { map := f.1, injective := f.2 }
  left_inv φ := by cases φ; rfl
  right_inv _ := rfl

/-- Every injective map is a `LocMorphism` (no further check): the `causallyConvex`
and `preservesOrientation` fields are satisfied by every value. -/
theorem every_injection_is_locMorphism {M N : GlobHypSpacetime}
    (f : M.carrier → N.carrier) (hf : Function.Injective f) :
    ∃ φ : LocMorphism M N, φ.map = f :=
  ⟨{ map := f, injective := hf }, rfl⟩

/-- The two Prop fields are each implied for EVERY map (not only injective ones). -/
theorem propFields_contentFree {M N : GlobHypSpacetime} (f : M.carrier → N.carrier) :
    CausallyConvexM f ∧ PreservesOrientationM f :=
  ⟨CausallyConvexM.placeholder f, PreservesOrientationM.placeholder f⟩

/-- Inhabitation iff there is an embedding of carriers. -/
theorem nonempty_iff_embedding (M N : GlobHypSpacetime) :
    Nonempty (LocMorphism M N) ↔ Nonempty (M.carrier ↪ N.carrier) := by
  constructor
  · rintro ⟨φ⟩
    exact ⟨⟨φ.map, φ.injective⟩⟩
  · rintro ⟨e⟩
    exact ⟨{ map := e, injective := e.injective }⟩

/-! ### (2) `injective` is load-bearing: uninhabited at some parameters -/

@[reducible] def boolSp : GlobHypSpacetime := { carrier := Bool, dim := 4 }
@[reducible] def unitSp : GlobHypSpacetime := { carrier := PUnit, dim := 4 }

theorem bool_to_unit_empty : IsEmpty (LocMorphism boolSp unitSp) := by
  refine ⟨fun φ => ?_⟩
  have h : φ.map true = φ.map false := Subsingleton.elim _ _
  exact Bool.noConfusion (φ.injective h)

/-- A non-injective (constant) self-map of Minkowski is not the map of any LocMorphism. -/
theorem constant_map_excluded :
    ¬ ∃ φ : LocMorphism minkowskiGlobHyp minkowskiGlobHyp,
        φ.map = fun _ => (0 : MinkowskiSpace) := by
  rintro ⟨φ, hφ⟩
  have h : φ.map (0 : MinkowskiSpace) = φ.map ![1, 0, 0, 0] := by rw [hφ]
  have h2 : (0 : MinkowskiSpace) = ![1, 0, 0, 0] := φ.injective h
  have h3 := congrFun h2 0
  norm_num at h3

/-! ### (3) not a subsingleton; (4a) time reversal passes `preservesOrientation` -/

/-- Minkowski time reversal `(t, x⃗) ↦ (-t, x⃗)`. -/
def timeRev (x : MinkowskiSpace) : MinkowskiSpace := fun i => if i = 0 then -(x i) else x i

theorem timeRev_involutive : Function.Involutive timeRev := by
  intro x
  funext i
  by_cases h : i = 0 <;> simp [timeRev, h]

def timeRevMorphism : LocMorphism minkowskiGlobHyp minkowskiGlobHyp where
  map := timeRev
  injective := timeRev_involutive.injective

/-- The orientation field of the time-reversal morphism is (placeholder-)satisfied. -/
example : PreservesOrientationM timeRevMorphism.map := timeRevMorphism.preservesOrientation

def ptA : MinkowskiSpace := 0
def ptB : MinkowskiSpace := ![1, 0, 0, 0]
noncomputable def ptM : MinkowskiSpace := ![1 / 2, 0, 0, 0]

theorem ptA_precedes_ptB : MinkowskiPrecedes ptA ptB := by
  refine ⟨by simp [ptA, ptB], ?_⟩
  rw [lorentzInner_apply]
  norm_num [ptA, ptB, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]

/-- Time reversal breaks the causal order: ptA ≼ ptB but not timeRev ptA ≼ timeRev ptB.
So the "orientation-preserving" LocMorphism `timeRevMorphism` reverses time orientation —
exactly the map the library's own `IsCausalSymmetry` refuses. -/
theorem timeRev_breaks_causal_order :
    MinkowskiPrecedes ptA ptB ∧ ¬ MinkowskiPrecedes (timeRev ptA) (timeRev ptB) := by
  refine ⟨ptA_precedes_ptB, ?_⟩
  intro h
  have h1 := h.1
  simp [timeRev, ptA, ptB] at h1
  norm_num at h1

theorem timeRev_not_causalSymmetry : ¬ IsCausalSymmetry timeRev := by
  intro hg
  exact timeRev_breaks_causal_order.2 (hg.map_precedes _ _ ptA_precedes_ptB)

/-- (3) Two distinct inhabitants of `LocMorphism Mink Mink` differing in `map`. -/
theorem not_subsingleton :
    timeRevMorphism ≠ LocMorphism.id minkowskiGlobHyp := by
  intro h
  have := congrFun (congrArg LocMorphism.map h) ptB
  have h0 := congrFun this 0
  simp [timeRevMorphism, LocMorphism.id, timeRev, ptB] at h0
  norm_num at h0

/-! ### (4b) `causallyConvex` holds for a non-causally-convex image -/

/-- Causal convexity of a subset of Minkowski space, stated with the library's causal
order (BFV: every causal curve between two points of the image stays in the image; the
point form below is implied by it). -/
def CausallyConvexSet (S : Set MinkowskiSpace) : Prop :=
  ∀ x ∈ S, ∀ z ∈ S, ∀ y, MinkowskiPrecedes x y → MinkowskiPrecedes y z → y ∈ S

/-- Control: the predicate is not `False` (the whole space is causally convex). -/
theorem univ_causallyConvex : CausallyConvexSet Set.univ :=
  fun _ _ _ _ _ _ _ => Set.mem_univ _

theorem ptA_precedes_ptM : MinkowskiPrecedes ptA ptM := by
  refine ⟨by norm_num [ptA, ptM], ?_⟩
  rw [lorentzInner_apply]
  norm_num [ptA, ptM, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]

theorem ptM_precedes_ptB : MinkowskiPrecedes ptM ptB := by
  refine ⟨by norm_num [ptM, ptB], ?_⟩
  rw [lorentzInner_apply]
  norm_num [ptM, ptB, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]

theorem ptM_not_mem : ptM ∉ ({ptA, ptB} : Set MinkowskiSpace) := by
  rintro (h | h)
  · have := congrFun h 0
    norm_num [ptM, ptA] at this
  · have := congrFun h 0
    norm_num [ptM, ptB] at this

/-- The inclusion of the two-point region {ptA, ptB}: a `LocMorphism` (with its
`causallyConvex` field) whose image is NOT causally convex. -/
theorem causallyConvex_field_contentFree :
    CausallyConvexM (minkowskiRegionEmbed ({ptA, ptB} : Set MinkowskiSpace)).map ∧
    ¬ CausallyConvexSet (Set.range (minkowskiRegionEmbed ({ptA, ptB} : Set MinkowskiSpace)).map) := by
  refine ⟨(minkowskiRegionEmbed _).causallyConvex, ?_⟩
  have hr : Set.range (minkowskiRegionEmbed ({ptA, ptB} : Set MinkowskiSpace)).map
      = ({ptA, ptB} : Set MinkowskiSpace) := Subtype.range_val
  rw [hr]
  intro hc
  exact ptM_not_mem (hc ptA (by simp) ptB (by simp) ptM ptA_precedes_ptM ptM_precedes_ptB)

/-! ### (4c) `dim` is not constrained; points embed in Minkowski -/

def lineSp (d : ℕ) : GlobHypSpacetime := { carrier := ℝ, dim := d }

theorem dim_unconstrained :
    ∃ (M N : GlobHypSpacetime.{0}), M.dim ≠ N.dim ∧ Nonempty (LocMorphism M N) :=
  ⟨lineSp 1, lineSp 4, by decide, ⟨{ map := fun x : ℝ => x, injective := fun _ _ h => h }⟩⟩

/-- A one-point "spacetime" of declared dimension 4 embeds into Minkowski (image not open). -/
@[reducible] def pointSp : GlobHypSpacetime := { carrier := PUnit, dim := 4 }

def pointIntoMink (p : MinkowskiSpace) : LocMorphism pointSp minkowskiGlobHyp where
  map := fun _ => p
  injective := fun _ _ _ => Subsingleton.elim _ _

/-- And a 1-dimensional line embeds into 4-D Minkowski as the time axis. -/
def lineIntoMink : LocMorphism (lineSp 1) minkowskiGlobHyp where
  map := fun t : ℝ => (![t, 0, 0, 0] : MinkowskiSpace)
  injective := fun a b h => by
    have := congrFun h 0
    simpa using this

/-! ### Isometric companion: time reversal of the timeline is an IsometricLocMorphism -/

def timelineRev : IsometricLocMorphism timelikeLine timelikeLine where
  map := fun t : ℝ => -t
  injective := fun (a b : ℝ) (h : -a = -b) => (show a = b by linarith)
  isometric := fun (x y : ℝ) => by
    show -((-x) - (-y)) ^ 2 = -(x - y) ^ 2
    ring

noncomputable def tlMap (t : ℝ) : ℝ := timelineRev.map t

theorem tlMap_eq : tlMap = fun t : ℝ => -t := rfl

theorem timelineRev_reverses_order :
    ∃ x y : ℝ, x < y ∧ tlMap y < tlMap x :=
  ⟨0, 1, by norm_num, by rw [tlMap_eq]; norm_num⟩

end S920LocM

#print axioms S920LocM.locMorphism_ext
#print axioms S920LocM.locMorphismEquiv
#print axioms S920LocM.every_injection_is_locMorphism
#print axioms S920LocM.propFields_contentFree
#print axioms S920LocM.nonempty_iff_embedding
#print axioms S920LocM.bool_to_unit_empty
#print axioms S920LocM.constant_map_excluded
#print axioms S920LocM.timeRev_breaks_causal_order
#print axioms S920LocM.timeRev_not_causalSymmetry
#print axioms S920LocM.not_subsingleton
#print axioms S920LocM.univ_causallyConvex
#print axioms S920LocM.causallyConvex_field_contentFree
#print axioms S920LocM.dim_unconstrained
#print axioms S920LocM.pointIntoMink
#print axioms S920LocM.lineIntoMink
#print axioms S920LocM.timelineRev
#print axioms S920LocM.tlMap_eq
#print axioms S920LocM.timelineRev_reverses_order
