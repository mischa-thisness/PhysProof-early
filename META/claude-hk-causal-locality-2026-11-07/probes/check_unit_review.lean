import PhysProof.Physics.QFT.Axioms.CausalMixin
set_option autoImplicit false
set_option linter.mathlibStandardSet true

/-! check_hk_monoid_restatement (2026-11-07, read-only analyst probe; NOT a library file)

Candidate corrected statement for `haagKastler_is_lcqft_on_minkowski_unconditional`
that answers BOTH s920 skeptic refutations of sketch (B):

* SKEPTIC 1 (∀-bound `[CausalOrderOn N]` collapses to range disjointness): here the causal
  order is DATA OF THE OBJECT (`CausalGlobHyp`), and the algebra is indexed by the object,
  so a different order is a different object with a different algebra.
* SKEPTIC 2 / U46-009 (degenerate `timeSlice` makes every nonempty region's algebra exhaust
  the global one, so causality forces a commutative A(Minkowski)): the new structure has
  NO time-slice field (BFV treat causality and time-slice as separate properties of the
  functor; Haag-Kastler recovery needs only isotony + causality).

Non-vacuity is shown by a NON-COMMUTATIVE inhabitant: the spacelike trace monoid
(free monoid on spacetime points modulo commutation of spacelike-separated generators).
Separating checks: in that model timelike-related one-point regions are range-disjoint
yet their observables do NOT commute (so the model refutes the range-keyed TODO field),
and a one-point region's algebra does NOT exhaust A(Minkowski) (no U46-009 collapse).
Mutant: the free-monoid functor satisfies every field except causality and fails the
locality conclusion. -/

open PhysProof PhysProof.LCQFT

namespace HKFix

/-- A spacetime skeleton whose causal order is part of the object. -/
structure CausalGlobHyp extends GlobHypSpacetime.{0} where
  order : HasCausalOrder carrier

def CausalGlobHyp.Prec (M : CausalGlobHyp) (x y : M.carrier) : Prop :=
  @causallyPrecedes M.carrier M.order x y

def CausalGlobHyp.Sep (M : CausalGlobHyp) (x y : M.carrier) : Prop :=
  @PhysProof.SpacelikeSeparated M.carrier M.order x y

def CausalGlobHyp.SepRegions (M : CausalGlobHyp) (O₁ O₂ : Set M.carrier) : Prop :=
  @PhysProof.SpacelikeSeparatedRegions M.carrier M.order O₁ O₂

/-- A causal embedding: a `LocMorphism` that preserves and reflects the causal order
(reflection is the order-theoretic shadow of causal convexity). -/
structure CausalEmbedding (M N : CausalGlobHyp) extends
    LocMorphism M.toGlobHypSpacetime N.toGlobHypSpacetime where
  map_prec : ∀ x y, M.Prec x y → N.Prec (map x) (map y)
  reflect_prec : ∀ x y, N.Prec (map x) (map y) → M.Prec x y

def CausalEmbedding.id (M : CausalGlobHyp) : CausalEmbedding M M where
  toLocMorphism := LocMorphism.id M.toGlobHypSpacetime
  map_prec := fun _ _ h => h
  reflect_prec := fun _ _ h => h

def CausalEmbedding.comp {M N P : CausalGlobHyp}
    (f : CausalEmbedding N P) (g : CausalEmbedding M N) : CausalEmbedding M P where
  toLocMorphism := LocMorphism.comp f.toLocMorphism g.toLocMorphism
  map_prec := fun x y h => f.map_prec _ _ (g.map_prec x y h)
  reflect_prec := fun x y h => g.reflect_prec x y (f.reflect_prec _ _ h)

theorem CausalEmbedding.sep_map {M N : CausalGlobHyp} (f : CausalEmbedding M N)
    {x y : M.carrier} (h : M.Sep x y) : N.Sep (f.map x) (f.map y) :=
  ⟨fun hc => h.1 (f.reflect_prec _ _ hc), fun hc => h.2 (f.reflect_prec _ _ hc)⟩

/-- The functor layer: monoid-valued, push along causal embeddings by monoid homs. -/
structure LocCovMonoidFunctor where
  algebra : CausalGlobHyp → Type
  [inst : ∀ M, Monoid (algebra M)]
  push : ∀ {M N : CausalGlobHyp}, CausalEmbedding M N → (algebra M →* algebra N)
  push_id : ∀ (M : CausalGlobHyp) (a : algebra M), push (CausalEmbedding.id M) a = a
  push_comp : ∀ {M N P : CausalGlobHyp} (f : CausalEmbedding N P) (g : CausalEmbedding M N)
    (a : algebra M), push (CausalEmbedding.comp f g) a = push f (push g a)

attribute [instance] LocCovMonoidFunctor.inst

/-- Einstein causality keyed on CAUSAL separation in the target object's own order. -/
structure LocCovMonoidQFT extends LocCovMonoidFunctor where
  einsteinCausality : ∀ (M₁ M₂ N : CausalGlobHyp) (f₁ : CausalEmbedding M₁ N)
    (f₂ : CausalEmbedding M₂ N),
    N.SepRegions (Set.range f₁.map) (Set.range f₂.map) →
    ∀ (a₁ : algebra M₁) (a₂ : algebra M₂), Commute (push f₁ a₁) (push f₂ a₂)

/-! ### Minkowski and its regions as causal objects -/

def mink : CausalGlobHyp where
  toGlobHypSpacetime := minkowskiGlobHyp
  order := inferInstanceAs (HasCausalOrder MinkowskiSpace)

def region (O : Set MinkowskiSpace) : CausalGlobHyp where
  toGlobHypSpacetime := minkowskiRegion O
  order := inferInstanceAs (HasCausalOrder ↥O)

def regionEmbed (O : Set MinkowskiSpace) : CausalEmbedding (region O) mink where
  toLocMorphism := minkowskiRegionEmbed O
  map_prec := fun _ _ h => h
  reflect_prec := fun _ _ h => h

def regionIncl {O₁ O₂ : Set MinkowskiSpace} (h : O₁ ⊆ O₂) :
    CausalEmbedding (region O₁) (region O₂) where
  toLocMorphism := minkowskiRegionIncl h
  map_prec := fun _ _ h => h
  reflect_prec := fun _ _ h => h

def symMorph {g : MinkowskiSpace → MinkowskiSpace} (hg : IsCausalSymmetry g) :
    CausalEmbedding mink mink where
  toLocMorphism := causalSymmetryMorphism hg
  map_prec := fun x y h => hg.map_precedes x y h
  reflect_prec := fun _ _ h => hg.reflect h

def symOnRegion {g : MinkowskiSpace → MinkowskiSpace} (hg : IsCausalSymmetry g)
    (O : Set MinkowskiSpace) : CausalEmbedding (region O) (region (g '' O)) where
  toLocMorphism := causalSymmetryOnRegion hg O
  map_prec := fun x y h => hg.map_precedes x.val y.val h
  reflect_prec := fun _ _ h => hg.reflect h

theorem mink_sepRegions_iff (O₁ O₂ : Set MinkowskiSpace) :
    mink.SepRegions O₁ O₂ ↔ PhysProof.SpacelikeSeparatedRegions O₁ O₂ := Iff.rfl

/-! ### The corrected wall: isotony as law + FULL-grade locality + covariance -/

theorem haagKastler_is_lcqft_on_minkowski_local (A : LocCovMonoidQFT) :
    -- (i) isotony as law (identity, composition, embedding compatibility)
    (∀ (O : Set MinkowskiSpace) (x : A.algebra (region O)),
        A.push (regionIncl (Set.Subset.refl O)) x = x)
    ∧ (∀ (O₁ O₂ O₃ : Set MinkowskiSpace) (h₁ : O₁ ⊆ O₂) (h₂ : O₂ ⊆ O₃)
        (x : A.algebra (region O₁)),
        A.push (regionIncl (h₁.trans h₂)) x = A.push (regionIncl h₂) (A.push (regionIncl h₁) x))
    ∧ (∀ (O₁ O₂ : Set MinkowskiSpace) (h : O₁ ⊆ O₂) (x : A.algebra (region O₁)),
        A.push (regionEmbed O₂) (A.push (regionIncl h) x) = A.push (regionEmbed O₁) x)
    -- (ii) Haag-Kastler locality at FULL grade: commuting embedded observables
    ∧ (∀ (O₁ O₂ : Set MinkowskiSpace), PhysProof.SpacelikeSeparatedRegions O₁ O₂ →
        ∀ (x₁ : A.algebra (region O₁)) (x₂ : A.algebra (region O₂)),
          Commute (A.push (regionEmbed O₁) x₁) (A.push (regionEmbed O₂) x₂))
    -- (iii) covariance over causal symmetries
    ∧ (∀ (g : MinkowskiSpace → MinkowskiSpace) (hg : IsCausalSymmetry g)
        (O : Set MinkowskiSpace) (x : A.algebra (region O)),
        A.push (regionEmbed (g '' O)) (A.push (symOnRegion hg O) x)
          = A.push (symMorph hg) (A.push (regionEmbed O) x)) := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro O x
    exact A.push_id (region O) x
  · intro O₁ O₂ O₃ h₁ h₂ x
    exact A.push_comp (regionIncl h₂) (regionIncl h₁) x
  · intro O₁ O₂ h x
    exact (A.push_comp (regionEmbed O₂) (regionIncl h) x).symm
  · intro O₁ O₂ h x₁ x₂
    apply A.einsteinCausality
    have h₁ : Set.range (regionEmbed O₁).map = O₁ := Subtype.range_val
    have h₂ : Set.range (regionEmbed O₂).map = O₂ := Subtype.range_val
    rw [h₁, h₂]
    exact h
  · intro g hg O x
    exact (A.push_comp (regionEmbed (g '' O)) (symOnRegion hg O) x).symm.trans
      (A.push_comp (symMorph hg) (regionEmbed O) x)

/-! ### Non-commutative inhabitant: the spacelike trace monoid -/

def traceRel (M : CausalGlobHyp) (u v : FreeMonoid M.carrier) : Prop :=
  ∃ x y, M.Sep x y ∧ u = FreeMonoid.of x * FreeMonoid.of y ∧ v = FreeMonoid.of y * FreeMonoid.of x

def traceCon (M : CausalGlobHyp) : Con (FreeMonoid M.carrier) := conGen (traceRel M)

abbrev TraceAlg (M : CausalGlobHyp) : Type := (traceCon M).Quotient

theorem traceCon_of_rel (M : CausalGlobHyp) {u v : FreeMonoid M.carrier}
    (h : traceRel M u v) : traceCon M u v :=
  Con.conGen_le.1 le_rfl u v h

theorem trace_gen_commute (M : CausalGlobHyp) {x y : M.carrier} (h : M.Sep x y) :
    Commute ((traceCon M).mk' (FreeMonoid.of x)) ((traceCon M).mk' (FreeMonoid.of y)) := by
  show (traceCon M).mk' (FreeMonoid.of x) * (traceCon M).mk' (FreeMonoid.of y)
      = (traceCon M).mk' (FreeMonoid.of y) * (traceCon M).mk' (FreeMonoid.of x)
  rw [← map_mul, ← map_mul]
  exact (Con.eq _).2 (traceCon_of_rel M ⟨x, y, h, rfl, rfl⟩)

theorem traceCon_le_ker {M N : CausalGlobHyp} (f : CausalEmbedding M N) :
    traceCon M ≤ Con.ker ((traceCon N).mk'.comp (FreeMonoid.map f.map)) := by
  refine Con.conGen_le.2 ?_
  rintro u v ⟨x, y, h, rfl, rfl⟩
  refine (Con.ker_rel _).2 ?_
  simp only [MonoidHom.comp_apply, map_mul, FreeMonoid.map_of]
  exact (trace_gen_commute N (f.sep_map h)).eq

def tracePush {M N : CausalGlobHyp} (f : CausalEmbedding M N) : TraceAlg M →* TraceAlg N :=
  (traceCon M).lift ((traceCon N).mk'.comp (FreeMonoid.map f.map)) (traceCon_le_ker f)

theorem tracePush_coe {M N : CausalGlobHyp} (f : CausalEmbedding M N) (w : FreeMonoid M.carrier) :
    tracePush f (w : TraceAlg M) = (traceCon N).mk' (FreeMonoid.map f.map w) :=
  Con.lift_coe _ w

theorem tracePush_mk' {M N : CausalGlobHyp} (f : CausalEmbedding M N) (w : FreeMonoid M.carrier) :
    tracePush f ((traceCon M).mk' w) = (traceCon N).mk' (FreeMonoid.map f.map w) :=
  Con.lift_coe _ w

theorem map_id_apply {α : Type} (w : FreeMonoid α) : FreeMonoid.map (fun x : α => x) w = w := by
  refine FreeMonoid.inductionOn' w ?_ ?_
  · simp
  · intro b a ih
    rw [map_mul, FreeMonoid.map_of, ih]

theorem map_comp_apply {α β γ : Type} (f : β → γ) (g : α → β) (w : FreeMonoid α) :
    FreeMonoid.map (fun x => f (g x)) w = FreeMonoid.map f (FreeMonoid.map g w) := by
  refine FreeMonoid.inductionOn' w ?_ ?_
  · simp
  · intro b a ih
    rw [map_mul, map_mul, map_mul, FreeMonoid.map_of, FreeMonoid.map_of, FreeMonoid.map_of, ih]

theorem tracePush_id (M : CausalGlobHyp) (a : TraceAlg M) :
    tracePush (CausalEmbedding.id M) a = a := by
  refine Con.induction_on a (fun w => ?_)
  rw [tracePush_coe]
  exact congrArg (traceCon M).mk' (map_id_apply w)

theorem tracePush_comp {M N P : CausalGlobHyp} (f : CausalEmbedding N P) (g : CausalEmbedding M N)
    (a : TraceAlg M) : tracePush (CausalEmbedding.comp f g) a = tracePush f (tracePush g a) := by
  refine Con.induction_on a (fun w => ?_)
  rw [tracePush_coe, tracePush_coe]
  show _ = tracePush f ((FreeMonoid.map g.map w : FreeMonoid N.carrier) : TraceAlg N)
  rw [tracePush_coe]
  exact congrArg (traceCon P).mk' (map_comp_apply f.map g.map w)

theorem commute_map_words {α β γ : Type} (c : Con (FreeMonoid α)) (f : β → α) (g : γ → α)
    (h : ∀ b e, Commute (c.mk' (FreeMonoid.of (f b))) (c.mk' (FreeMonoid.of (g e))))
    (u : FreeMonoid β) (v : FreeMonoid γ) :
    Commute (c.mk' (FreeMonoid.map f u)) (c.mk' (FreeMonoid.map g v)) := by
  refine FreeMonoid.inductionOn' u ?_ ?_
  · simp
  · intro b u ihu
    rw [map_mul, map_mul, FreeMonoid.map_of]
    refine Commute.mul_left ?_ ihu
    clear ihu
    refine FreeMonoid.inductionOn' v ?_ ?_
    · simp
    · intro e v ihv
      rw [map_mul, map_mul, FreeMonoid.map_of]
      exact Commute.mul_right (h b e) ihv

theorem trace_causality (M₁ M₂ N : CausalGlobHyp) (f₁ : CausalEmbedding M₁ N)
    (f₂ : CausalEmbedding M₂ N) (h : N.SepRegions (Set.range f₁.map) (Set.range f₂.map))
    (a₁ : TraceAlg M₁) (a₂ : TraceAlg M₂) : Commute (tracePush f₁ a₁) (tracePush f₂ a₂) := by
  refine Con.induction_on a₁ (fun w₁ => Con.induction_on a₂ (fun w₂ => ?_))
  rw [tracePush_coe, tracePush_coe]
  exact commute_map_words (traceCon N) f₁.map f₂.map
    (fun b e => trace_gen_commute N (h _ ⟨b, rfl⟩ _ ⟨e, rfl⟩)) w₁ w₂

def traceQFT : LocCovMonoidQFT where
  algebra := TraceAlg
  push := fun f => tracePush f
  push_id := tracePush_id
  push_comp := tracePush_comp
  einsteinCausality := trace_causality

theorem locCovMonoidQFT_nonempty : Nonempty LocCovMonoidQFT := ⟨traceQFT⟩

/-! ### Separating checks in the trace model -/

def ptA : MinkowskiSpace := 0
def ptB : MinkowskiSpace := ![1, 0, 0, 0]

theorem ptA_precedes_ptB : MinkowskiPrecedes ptA ptB := by
  refine ⟨by simp [ptA, ptB], ?_⟩
  rw [lorentzInner_apply]
  norm_num [ptA, ptB, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons,
    Matrix.head_cons]

theorem ptB_ne_ptA : ptB ≠ ptA := by
  intro h
  have := congrFun h 0
  simp [ptA, ptB] at this

open Classical in
noncomputable def detGen (z : MinkowskiSpace) : FreeMonoid Bool :=
  if z = ptA then FreeMonoid.of true else if z = ptB then FreeMonoid.of false else 1

theorem detGen_commute {x y : MinkowskiSpace} (h : mink.Sep x y) :
    Commute (detGen x) (detGen y) := by
  have hAB : ¬ mink.Sep ptA ptB := fun hs => hs.1 ptA_precedes_ptB
  have hBA : ¬ mink.Sep ptB ptA := fun hs => hs.2 ptA_precedes_ptB
  by_cases hx : x = ptA
  · subst hx
    by_cases hy : y = ptA
    · subst hy; exact Commute.refl _
    · by_cases hy' : y = ptB
      · subst hy'; exact absurd h hAB
      · simp [detGen, hy, hy']
  · by_cases hx' : x = ptB
    · subst hx'
      by_cases hy : y = ptA
      · subst hy; exact absurd h hBA
      · by_cases hy' : y = ptB
        · subst hy'; exact Commute.refl _
        · simp [detGen, hy, hy']
    · simp [detGen, hx, hx']

noncomputable def detect : FreeMonoid MinkowskiSpace →* FreeMonoid Bool := FreeMonoid.lift detGen

theorem traceCon_mink_le_ker : traceCon mink ≤ Con.ker detect := by
  refine Con.conGen_le.2 ?_
  rintro u v ⟨x, y, h, rfl, rfl⟩
  refine (Con.ker_rel _).2 ?_
  simp only [detect]
  exact (detGen_commute h).eq

noncomputable def detectQ : TraceAlg mink →* FreeMonoid Bool :=
  (traceCon mink).lift detect traceCon_mink_le_ker

/-- The global Minkowski algebra of the trace model is NOT commutative: the generators of
the causally related (timelike) points ptA ≼ ptB do not commute. -/
theorem trace_mink_timelike_noncomm :
    ¬ Commute ((traceCon mink).mk' (FreeMonoid.of ptA))
      ((traceCon mink).mk' (FreeMonoid.of ptB)) := by
  intro hc
  have h := congrArg detectQ hc.eq
  simp only [map_mul] at h
  have e1 : detectQ ((traceCon mink).mk' (FreeMonoid.of ptA)) = FreeMonoid.of true := by
    have : detectQ ((traceCon mink).mk' (FreeMonoid.of ptA)) = detect (FreeMonoid.of ptA) :=
      Con.lift_coe _ _
    rw [this]
    simp [detect, detGen]
  have e2 : detectQ ((traceCon mink).mk' (FreeMonoid.of ptB)) = FreeMonoid.of false := by
    have : detectQ ((traceCon mink).mk' (FreeMonoid.of ptB)) = detect (FreeMonoid.of ptB) :=
      Con.lift_coe _ _
    rw [this]
    simp [detect, detGen, ptB_ne_ptA]
  rw [e1, e2] at h
  exact absurd (congrArg FreeMonoid.toList h) (by decide)

/-- In canonical-net form: the one-point regions {ptA}, {ptB} are RANGE-DISJOINT (the old
`LCQFT.SpacelikeSeparated` / in-file TODO hypothesis fires), yet their embedded observables
do NOT commute in `traceQFT`. So `traceQFT` satisfies causal-keyed causality and refutes
range-keyed causality: the corrected axiom is strictly weaker, and not collapsed. -/
theorem trace_refutes_range_keyed :
    Disjoint (Set.range (regionEmbed {ptA}).map) (Set.range (regionEmbed {ptB}).map) ∧
    ¬ Commute (traceQFT.push (regionEmbed {ptA})
                ((traceCon (region {ptA})).mk' (FreeMonoid.of ⟨ptA, Set.mem_singleton ptA⟩)))
              (traceQFT.push (regionEmbed {ptB})
                ((traceCon (region {ptB})).mk' (FreeMonoid.of ⟨ptB, Set.mem_singleton ptB⟩))) := by
  refine ⟨?_, ?_⟩
  · rw [Set.disjoint_left]
    rintro _ ⟨⟨a, ha⟩, rfl⟩ ⟨⟨b, hb⟩, hab⟩
    have hba : b = a := hab
    rw [Set.mem_singleton_iff] at ha hb
    exact ptB_ne_ptA (hb.symm.trans (hba.trans ha))
  · show ¬ Commute (tracePush (regionEmbed {ptA}) _) (tracePush (regionEmbed {ptB}) _)
    rw [tracePush_mk', tracePush_mk']
    exact trace_mink_timelike_noncomm

/-! ### Mutant: the free-monoid functor (all fields but causality) fails locality -/

def freeFunctor : LocCovMonoidFunctor where
  algebra := fun M => FreeMonoid M.carrier
  push := fun f => FreeMonoid.map f.map
  push_id := fun _ a => map_id_apply a
  push_comp := fun f g a => map_comp_apply f.map g.map a

theorem freeFunctor_fails_locality :
    ¬ (∀ (O₁ O₂ : Set MinkowskiSpace), PhysProof.SpacelikeSeparatedRegions O₁ O₂ →
        ∀ (x₁ : freeFunctor.algebra (region O₁)) (x₂ : freeFunctor.algebra (region O₂)),
          Commute (freeFunctor.push (regionEmbed O₁) x₁) (freeFunctor.push (regionEmbed O₂) x₂)) := by
  intro hall
  have hsep : PhysProof.SpacelikeSeparatedRegions ({0} : Set MinkowskiSpace) {![0, 1, 0, 0]} := by
    intro x hx y hy
    rw [Set.mem_singleton_iff] at hx hy
    subst hx; subst hy
    exact spacelikeSeparated_spatial_displacement
  have := (hall _ _ hsep (FreeMonoid.of ⟨0, rfl⟩) (FreeMonoid.of ⟨![0, 1, 0, 0], rfl⟩)).eq
  change FreeMonoid.of (0 : MinkowskiSpace) * FreeMonoid.of (![0, 1, 0, 0] : MinkowskiSpace)
    = FreeMonoid.of (![0, 1, 0, 0] : MinkowskiSpace) * FreeMonoid.of (0 : MinkowskiSpace) at this
  have h2 := congrArg FreeMonoid.toList this
  simp only [FreeMonoid.toList_mul, FreeMonoid.toList_of, List.singleton_append,
    List.cons.injEq] at h2
  have h3 := congrFun h2.1 1
  simp at h3

/-! ### No U46-009 collapse: a one-point region's algebra does NOT exhaust A(Minkowski),
although the OLD `IsCauchyMorphism` holds for that embedding. So adding the existing
`timeSlice` field to this structure would exclude `traceQFT`: time-slice must stay out
(or be re-keyed on a contentful Cauchy predicate). -/

theorem old_cauchy_holds_for_point :
    IsCauchyMorphism (minkowskiRegion {ptA}) minkowskiGlobHyp (minkowskiRegionEmbed {ptA}) :=
  ⟨HasCauchySurfaceP.placeholder _ _, HasCauchySurfaceP.placeholder _ _,
    CausallyConvexM.placeholder _, ⟨ptA, ⟨ptA, Set.mem_singleton ptA⟩, rfl⟩⟩

open Classical in
noncomputable def countGen (z : MinkowskiSpace) : FreeMonoid Bool :=
  if z = ptB then FreeMonoid.of true else 1

noncomputable def countB : FreeMonoid MinkowskiSpace →* FreeMonoid Bool := FreeMonoid.lift countGen

theorem countGen_commute (x y : MinkowskiSpace) : Commute (countGen x) (countGen y) := by
  by_cases hx : x = ptB
  · by_cases hy : y = ptB
    · rw [hx, hy]
    · simp [countGen, hy]
  · simp [countGen, hx]

theorem traceCon_mink_le_ker_countB : traceCon mink ≤ Con.ker countB := by
  refine Con.conGen_le.2 ?_
  rintro u v ⟨x, y, -, rfl, rfl⟩
  refine (Con.ker_rel _).2 ?_
  simp only [countB]
  exact (countGen_commute x y).eq

noncomputable def countBQ : TraceAlg mink →* FreeMonoid Bool :=
  (traceCon mink).lift countB traceCon_mink_le_ker_countB

theorem countB_map_val (u : FreeMonoid ↥({ptA} : Set MinkowskiSpace)) :
    countB (FreeMonoid.map Subtype.val u) = 1 := by
  refine FreeMonoid.inductionOn' u ?_ ?_
  · simp
  · rintro ⟨b, hb⟩ u ih
    rw [map_mul, map_mul, ih, FreeMonoid.map_of]
    rw [Set.mem_singleton_iff] at hb
    subst hb
    simp [countB, countGen, ptB_ne_ptA.symm]

theorem countBQ_push_ptA (w : TraceAlg (region {ptA})) :
    countBQ (tracePush (regionEmbed {ptA}) w) = 1 := by
  refine Con.induction_on w (fun u => ?_)
  rw [tracePush_coe]
  exact countB_map_val u

theorem trace_local_not_surjective :
    IsCauchyMorphism (minkowskiRegion {ptA}) minkowskiGlobHyp (minkowskiRegionEmbed {ptA}) ∧
    ¬ Function.Surjective (traceQFT.push (regionEmbed {ptA})) := by
  refine ⟨old_cauchy_holds_for_point, ?_⟩
  intro hs
  obtain ⟨w, hw⟩ := hs ((traceCon mink).mk' (FreeMonoid.of ptB))
  have h := congrArg countBQ hw
  have h1 : countBQ (traceQFT.push (regionEmbed {ptA}) w) = 1 := countBQ_push_ptA w
  have e : countBQ ((traceCon mink).mk' (FreeMonoid.of ptB)) = FreeMonoid.of true := by
    have : countBQ ((traceCon mink).mk' (FreeMonoid.of ptB)) = countB (FreeMonoid.of ptB) :=
      Con.lift_coe _ _
    rw [this]
    simp [countB, countGen]
  rw [h1, e] at h
  exact absurd (congrArg FreeMonoid.toList h) (by decide)

/-! ### Shape (c) consumes shape (a): any spacetime carrying the s799 optional mixin is an
object of the new category, and the Minkowski object IS the mixin-derived one by rfl. -/

def CausalGlobHyp.ofMixin (M : GlobHypSpacetime.{0}) [c : CausalOrderOn M] : CausalGlobHyp :=
  ⟨M, c.order⟩

theorem mink_eq_ofMixin : mink = CausalGlobHyp.ofMixin minkowskiGlobHyp := rfl

theorem region_eq_ofMixin (O : Set MinkowskiSpace) :
    region O = CausalGlobHyp.ofMixin (minkowskiRegion O) := rfl


/-! ### Reviewer additions (2026-11-07, adversarial review of the LCQFTCausalLocality unit) -/

/-- The dilation `x ↦ 2 • x` preserves and reflects `MinkowskiPrecedes`: a causal symmetry. -/
theorem isCausalSymmetry_dilation :
    IsCausalSymmetry (fun x : MinkowskiSpace => (2 : ℝ) • x) := by
  refine ⟨fun x y h => ?_, ⟨fun x => (1 / 2 : ℝ) • x, fun x y h => ?_, ?_, ?_⟩⟩
  · obtain ⟨h0, h1⟩ := h
    refine ⟨?_, ?_⟩
    · simp only [Pi.smul_apply, smul_eq_mul]; linarith
    · rw [lorentzInner_apply] at h1 ⊢
      simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at h1 ⊢
      nlinarith [h1]
  · obtain ⟨h0, h1⟩ := h
    refine ⟨?_, ?_⟩
    · simp only [Pi.smul_apply, smul_eq_mul]; linarith
    · rw [lorentzInner_apply] at h1 ⊢
      simp only [Pi.sub_apply, Pi.smul_apply, smul_eq_mul] at h1 ⊢
      nlinarith [h1]
  · intro x; simp [smul_smul]
  · intro x; simp [smul_smul]

/-- So every `LocCovMonoidQFT` carries a dilation action on A(Minkowski): the dilation is a
`CausalEmbedding mink mink`. -/
def dilationEmbedding : CausalEmbedding mink mink := symMorph isCausalSymmetry_dilation

/-- ... and the dilation is not an isometry of the interval (it scales it by 4). -/
theorem dilation_not_isometric :
    lorentzInner ((2 : ℝ) • ptB - (2 : ℝ) • ptA) ((2 : ℝ) • ptB - (2 : ℝ) • ptA)
      ≠ lorentzInner (ptB - ptA) (ptB - ptA) := by
  rw [lorentzInner_apply, lorentzInner_apply]
  norm_num [ptA, ptB]

/-- The covariance clause of the new wall therefore includes scale covariance. -/
theorem wall_includes_dilation_covariance (A : LocCovMonoidQFT) (O : Set MinkowskiSpace)
    (x : A.algebra (region O)) :
    A.push (regionEmbed ((fun x : MinkowskiSpace => (2 : ℝ) • x) '' O))
        (A.push (symOnRegion isCausalSymmetry_dilation O) x)
      = A.push (symMorph isCausalSymmetry_dilation) (A.push (regionEmbed O) x) :=
  (haagKastler_is_lcqft_on_minkowski_local A).2.2.2.2 _ isCausalSymmetry_dilation O x

end HKFix

open Lean Meta Elab Command

partial def hkDepClosure (env : Environment) (todo : List Name) (seen : NameSet) : NameSet :=
  match todo with
  | [] => seen
  | n :: rest =>
    if seen.contains n then hkDepClosure env rest seen else
    let seen := seen.insert n
    match env.find? n with
    | none => hkDepClosure env rest seen
    | some ci =>
      let cs := ci.type.getUsedConstants ++ (ci.value?.map (·.getUsedConstants) |>.getD #[])
      hkDepClosure env (cs.toList ++ rest) seen

elab "#hkdeps " id:ident : command => do
  let env ← getEnv
  let n := id.getId
  let some modIdx := env.getModuleIdx? `PhysProof.Physics.QFT.Axioms.HaagKastler
    | logInfo "HaagKastler module not found"
  let deps := hkDepClosure env [n] {}
  let hk := deps.toList.filter fun c => env.getModuleIdxFor? c == some modIdx
  logInfo m!"{n}: {deps.size} consts; HaagKastler.lean: {hk.length}: {hk.take 20}"
  let mg := deps.toList.filter fun c => (c.toString.splitOn "hasMassGap").length > 1
  logInfo m!"{n}: hasMassGap-named: {mg}"

#hkdeps HKFix.haagKastler_is_lcqft_on_minkowski_local
#hkdeps HKFix.traceQFT
#hkdeps HKFix.trace_mink_timelike_noncomm
#hkdeps HKFix.trace_refutes_range_keyed
#hkdeps HKFix.freeFunctor_fails_locality
#hkdeps HKFix.trace_local_not_surjective
#hkdeps HKFix.mink_eq_ofMixin
#hkdeps HKFix.region_eq_ofMixin
#hkdeps HKFix.wall_includes_dilation_covariance
-- instrument control
#hkdeps PhysProof.HKTheory.hasMassGap

#print axioms HKFix.haagKastler_is_lcqft_on_minkowski_local
#print axioms HKFix.traceQFT
#print axioms HKFix.trace_refutes_range_keyed
#print axioms HKFix.isCausalSymmetry_dilation
#print axioms HKFix.wall_includes_dilation_covariance
