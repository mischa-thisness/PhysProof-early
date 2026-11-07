import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
open Lean Meta Elab Command

/-- Print the axiom set of every non-internal constant declared in the two new modules. -/
elab "#census " m:ident : command => do
  let env ← getEnv
  let some idx := env.getModuleIdx? m.getId | logInfo m!"module {m.getId} not found"
  let names := env.constants.toList.filterMap fun (n, _) =>
    if env.getModuleIdxFor? n == some idx && !n.isInternalDetail then some n else none
  let names := names.toArray.qsort (fun a b => a.toString < b.toString)
  for n in names do
    let axs ← liftCoreM (collectAxioms n)
    let axs := axs.qsort (fun a b => a.toString < b.toString)
    logInfo m!"{n} :: {axs.toList}"

#census PhysProof.Physics.QFT.Axioms.CausalComplementBridge
#census PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality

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
  let mg := deps.toList.filter fun c => (c.toString.splitOn "hasMassGap").length > 1
  logInfo m!"{n}: {deps.size} consts; HaagKastler.lean: {hk.length}: {hk.take 20}; hasMassGap-named: {mg}"

#hkdeps PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local
#hkdeps PhysProof.LCQFT.traceQFT
#hkdeps PhysProof.LCQFT.trace_mink_timelike_noncomm
#hkdeps PhysProof.LCQFT.trace_refutes_range_keyed
#hkdeps PhysProof.LCQFT.trace_refutes_range_keyed_field
#hkdeps PhysProof.LCQFT.freeFunctor_fails_locality
#hkdeps PhysProof.LCQFT.trace_local_not_surjective
#hkdeps PhysProof.LCQFT.mink_eq_ofMixin
#hkdeps PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local_hkLocality
#hkdeps PhysProof.subset_causalComplement_iff
-- instrument control: must show HaagKastler constants
#hkdeps PhysProof.HKTheory.hasMassGap

#print axioms PhysProof.spacelikeSeparated_iff_lorentz
#print axioms PhysProof.subset_causalComplement_iff
#print axioms PhysProof.rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions
#print axioms PhysProof.timelike_pair_disjoint_not_causalComplement
#print axioms PhysProof.null_pair_not_separated
#print axioms PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local
#print axioms PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local_hkLocality
#print axioms PhysProof.LCQFT.locCovMonoidFunctor_isotony_covariance
#print axioms PhysProof.LCQFT.traceQFT
#print axioms PhysProof.LCQFT.locCovMonoidQFT_nonempty
#print axioms PhysProof.LCQFT.trace_mink_timelike_noncomm
#print axioms PhysProof.LCQFT.trace_refutes_range_keyed
#print axioms PhysProof.LCQFT.trace_refutes_range_keyed_field
#print axioms PhysProof.LCQFT.freeFunctor_fails_locality
#print axioms PhysProof.LCQFT.trace_local_not_surjective
#print axioms PhysProof.LCQFT.mink_eq_ofMixin
#print axioms PhysProof.LCQFT.isCausalSymmetry_dilation
#print axioms PhysProof.LCQFT.dilation_not_isometric
