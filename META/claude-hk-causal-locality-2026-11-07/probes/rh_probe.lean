import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
open Lean Meta Elab Command

/-! Honesty-review probe (read-only scratch).
(A) traceQFT violates EVERY time-slice axiom: the push of any region missing a point is
    not surjective; instantiated on a time slab around t = 0.
(B) full dependency closure (theorem bodies included) for every constant of both modules.
(C) the HK-shaped corollary instantiated on HaagKastler's own causal-complement form. -/

namespace RHReview
open PhysProof PhysProof.LCQFT
open CausalGlobHyp (mink region)
open CausalEmbedding (regionEmbed)

open Classical in
noncomputable def cnt (p : MinkowskiSpace) (z : MinkowskiSpace) : FreeMonoid Bool :=
  if z = p then FreeMonoid.of true else 1

noncomputable def cntHom (p : MinkowskiSpace) : FreeMonoid MinkowskiSpace →* FreeMonoid Bool :=
  FreeMonoid.lift (cnt p)

theorem cnt_commute (p x y : MinkowskiSpace) : Commute (cnt p x) (cnt p y) := by
  by_cases hx : x = p
  · by_cases hy : y = p
    · rw [hx, hy]
    · simp [cnt, hy]
  · simp [cnt, hx]

theorem le_ker (p : MinkowskiSpace) : traceCon mink ≤ Con.ker (cntHom p) := by
  refine Con.conGen_le.2 ?_
  rintro u v ⟨x, y, -, rfl, rfl⟩
  refine (Con.ker_rel _).2 ?_
  simp only [cntHom]
  exact (cnt_commute p x y).eq

noncomputable def cntQ (p : MinkowskiSpace) : TraceAlg mink →* FreeMonoid Bool :=
  (traceCon mink).lift (cntHom p) (le_ker p)

theorem cnt_map_val (O : Set MinkowskiSpace) (p : MinkowskiSpace) (hp : p ∉ O)
    (u : FreeMonoid ↥O) : cntHom p (FreeMonoid.map Subtype.val u) = 1 := by
  refine FreeMonoid.inductionOn' u ?_ ?_
  · simp
  · rintro ⟨b, hb⟩ u ih
    rw [map_mul, map_mul, ih, FreeMonoid.map_of]
    have hb' : b ≠ p := fun h => hp (h ▸ hb)
    simp [cntHom, cnt, hb']

/-- In `traceQFT`, a region's algebra exhausts the global one only if the region is all of
Minkowski space: any missing point gives a non-surjective push. -/
theorem trace_push_not_surjective_of_not_mem (O : Set MinkowskiSpace) (p : MinkowskiSpace)
    (hp : p ∉ O) : ¬ Function.Surjective (traceQFT.push (regionEmbed O)) := by
  intro hs
  obtain ⟨w, hw⟩ := hs ((traceCon mink).mk' (FreeMonoid.of p))
  have h := congrArg (cntQ p) hw
  have h1 : cntQ p (traceQFT.push (regionEmbed O) w) = 1 := by
    refine Con.induction_on w (fun u => ?_)
    change cntQ p (tracePush (regionEmbed O) (u : TraceAlg (region O))) = 1
    rw [tracePush_coe]
    exact cnt_map_val O p hp u
  have e : cntQ p ((traceCon mink).mk' (FreeMonoid.of p)) = FreeMonoid.of true := by
    have : cntQ p ((traceCon mink).mk' (FreeMonoid.of p)) = cntHom p (FreeMonoid.of p) :=
      Con.lift_coe _ _
    rw [this]
    simp [cntHom, cnt]
  rw [h1, e] at h
  exact absurd (congrArg FreeMonoid.toList h) (by decide)

/-- The open slab `|t| < 1` around the Cauchy surface `t = 0`: a region that DOES contain a
Cauchy surface in the physical (BFV Def 2.4) sense. Its push is still not surjective, so
traceQFT violates a contentful time-slice axiom too, not only the U46-009 one. -/
def slab : Set MinkowskiSpace := {x | |x 0| < 1}

theorem slab_contains_t0 : {x : MinkowskiSpace | x 0 = 0} ⊆ slab := by
  intro x hx
  simp only [Set.mem_ofPred_eq] at hx
  simp [slab, hx]

theorem trace_slab_not_surjective : ¬ Function.Surjective (traceQFT.push (regionEmbed slab)) :=
  trace_push_not_surjective_of_not_mem slab ![5, 0, 0, 0] (by
    simp only [slab, Set.mem_ofPred_eq, Matrix.cons_val_zero]
    norm_num)

/-- (C) The HK-shaped corollary fed HaagKastler's own causal-complement hypothesis. -/
example (x₁ : traceQFT.algebra (region (rightDoubleCone 1)))
    (x₂ : traceQFT.algebra (region (leftDoubleCone 1))) :
    Commute (traceQFT.push (regionEmbed (rightDoubleCone 1)) x₁)
      (traceQFT.push (regionEmbed (leftDoubleCone 1)) x₂) := by
  obtain ⟨-, -, h3, -⟩ := rightDoubleCone_leftDoubleCone_causalCompletion_separated
    (a := 1) one_pos
  exact haagKastler_is_lcqft_on_minkowski_local_hkLocality traceQFT _ _ h3 x₁ x₂

end RHReview

#print axioms RHReview.trace_push_not_surjective_of_not_mem
#print axioms RHReview.trace_slab_not_surjective

/-! (B) closure census with theorem bodies (value? with allowOpaque := true). -/

partial def rhClosure (env : Environment) (todo : List Name) (seen : NameSet) : NameSet :=
  match todo with
  | [] => seen
  | n :: rest =>
    if seen.contains n then rhClosure env rest seen else
    let seen := seen.insert n
    match env.find? n with
    | none => rhClosure env rest seen
    | some ci =>
      let cs := ci.type.getUsedConstants ++
        ((ci.value? (allowOpaque := true)).map (·.getUsedConstants) |>.getD #[])
      rhClosure env (cs.toList ++ rest) seen

elab "#rhmod " m:ident : command => do
  let env ← getEnv
  let some idx := env.getModuleIdx? m.getId | logInfo m!"module {m.getId} not found"
  let some hkIdx := env.getModuleIdx? `PhysProof.Physics.QFT.Axioms.HaagKastler
    | logInfo "HaagKastler module not found"
  let names := env.constants.toList.filterMap fun (n, _) =>
    if env.getModuleIdxFor? n == some idx && !n.isInternalDetail then some n else none
  let names := names.toArray.qsort (fun a b => a.toString < b.toString)
  let mut zero : Nat := 0
  for n in names do
    let deps := rhClosure env [n] {}
    let hk := deps.toList.filter fun c => env.getModuleIdxFor? c == some hkIdx
    let mg := deps.toList.filter fun c => (c.toString.splitOn "hasMassGap").length > 1
    let sa := deps.contains ``sorryAx
    if hk.length > 0 || mg.length > 0 || sa then
      logInfo m!"{n}: HK={hk.length} massGap={mg.length} sorryAx={sa}"
    else
      zero := zero + 1
  logInfo m!"{m.getId}: {names.size} constants; {zero} with 0 HK / 0 massGap / no sorryAx"

#rhmod PhysProof.Physics.QFT.Axioms.CausalComplementBridge
#rhmod PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
