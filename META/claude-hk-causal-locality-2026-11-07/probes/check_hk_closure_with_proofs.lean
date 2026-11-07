import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
open Lean Meta Elab Command

/-! Dependency closure INCLUDING theorem bodies. In Lean 4.36 `ConstantInfo.value?`
returns `none` for theorems, so a walker built on it sees only types and definition
bodies; this one matches `thmInfo` explicitly. -/

def bodyOf : ConstantInfo → Option Expr
  | .thmInfo t => some t.value
  | .defnInfo d => some d.value
  | .opaqueInfo o => some o.value
  | _ => none

partial def fullClosure (env : Environment) (todo : List Name) (seen : NameSet) : NameSet :=
  match todo with
  | [] => seen
  | n :: rest =>
    if seen.contains n then fullClosure env rest seen else
    let seen := seen.insert n
    match env.find? n with
    | none => fullClosure env rest seen
    | some ci =>
      let cs := ci.type.getUsedConstants ++ ((bodyOf ci).map (·.getUsedConstants) |>.getD #[])
      fullClosure env (cs.toList ++ rest) seen

elab "#hkfull " id:ident : command => do
  let env ← getEnv
  let n := id.getId
  let some modIdx := env.getModuleIdx? `PhysProof.Physics.QFT.Axioms.HaagKastler
    | logInfo "HaagKastler module not found"
  let deps := fullClosure env [n] {}
  let hk := deps.toList.filter fun c => env.getModuleIdxFor? c == some modIdx
  let hk := hk.toArray.qsort (fun a b => a.toString < b.toString)
  let mg := deps.toList.filter fun c => (c.toString.splitOn "hasMassGap").length > 1
  logInfo m!"{n}: {deps.size} consts; HaagKastler.lean: {hk.size}: {hk.toList}; hasMassGap-named: {mg}"

-- instrument controls: a bridge theorem whose PROOF (not type) uses a HaagKastler lemma
#hkfull PhysProof.spacelikeSeparated_iff_lorentz
#hkfull PhysProof.HKTheory.hasMassGap

#hkfull PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local
#hkfull PhysProof.LCQFT.locCovMonoidFunctor_isotony_covariance
#hkfull PhysProof.LCQFT.traceQFT
#hkfull PhysProof.LCQFT.trace_mink_timelike_noncomm
#hkfull PhysProof.LCQFT.trace_refutes_range_keyed
#hkfull PhysProof.LCQFT.trace_refutes_range_keyed_field
#hkfull PhysProof.LCQFT.freeFunctor_fails_locality
#hkfull PhysProof.LCQFT.trace_local_not_surjective
#hkfull PhysProof.LCQFT.mink_eq_ofMixin
#hkfull PhysProof.LCQFT.isCausalSymmetry_dilation
#hkfull PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local_hkLocality
#hkfull PhysProof.subset_causalComplement_iff
#hkfull PhysProof.rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions
#hkfull PhysProof.timelike_pair_disjoint_not_causalComplement
#hkfull PhysProof.null_pair_not_separated
-- the old wall and its s799 companion, for the record
#hkfull PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_unconditional
#hkfull PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_causal
