import PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
open Lean Meta Elab Command

/-! Fix-round census (task claude-hk-causal-locality-2026-11-07).
(1) `collectAxioms` for every non-internal constant of both new modules.
(2) Dependency closure with theorem bodies (`value? (allowOpaque := true)`), listing every
    HaagKastler.lean constant reached and any `hasMassGap`-named constant.
(3) `#print axioms` for every headline. -/

elab "#census " m:ident : command => do
  let env ← getEnv
  let some idx := env.getModuleIdx? m.getId | logInfo m!"module {m.getId} not found"
  let names := env.constants.toList.filterMap fun (n, _) =>
    if env.getModuleIdxFor? n == some idx && !n.isInternalDetail then some n else none
  let names := names.toArray.qsort (fun a b => a.toString < b.toString)
  let mut pure : Nat := 0
  for n in names do
    let axs ← liftCoreM (collectAxioms n)
    let axs := axs.qsort (fun a b => a.toString < b.toString)
    let isPure := axs.all fun a => a == ``propext || a == ``Classical.choice || a == ``Quot.sound
    if isPure then pure := pure + 1
    logInfo m!"{if isPure then "PURE" else "PLACEHOLDER"} {n} :: {axs.toList}"
  logInfo m!"{m.getId}: {names.size} constants, {pure} pure kernel"

partial def fullClosure (env : Environment) (todo : List Name) (seen : NameSet) : NameSet :=
  match todo with
  | [] => seen
  | n :: rest =>
    if seen.contains n then fullClosure env rest seen else
    let seen := seen.insert n
    match env.find? n with
    | none => fullClosure env rest seen
    | some ci =>
      let cs := ci.type.getUsedConstants ++
        ((ci.value? (allowOpaque := true)).map (·.getUsedConstants) |>.getD #[])
      fullClosure env (cs.toList ++ rest) seen

elab "#hkmod " m:ident : command => do
  let env ← getEnv
  let some idx := env.getModuleIdx? m.getId | logInfo m!"module {m.getId} not found"
  let some hkIdx := env.getModuleIdx? `PhysProof.Physics.QFT.Axioms.HaagKastler
    | logInfo "HaagKastler module not found"
  let names := env.constants.toList.filterMap fun (n, _) =>
    if env.getModuleIdxFor? n == some idx && !n.isInternalDetail then some n else none
  let names := names.toArray.qsort (fun a b => a.toString < b.toString)
  let mut zero : Nat := 0
  for n in names do
    let deps := fullClosure env [n] {}
    let hk := (deps.toList.filter fun c => env.getModuleIdxFor? c == some hkIdx).toArray.qsort
      (fun a b => a.toString < b.toString)
    let mg := deps.toList.filter fun c => (c.toString.splitOn "hasMassGap").length > 1
    let sa := deps.contains ``sorryAx
    if hk.size > 0 || mg.length > 0 || sa then
      logInfo m!"{n}: closure {deps.size}; HK={hk.size} massGap={mg.length} sorryAx={sa}; HK list: {hk.toList}"
    else
      zero := zero + 1
  logInfo m!"{m.getId}: {names.size} constants; {zero} with 0 HK / 0 massGap / no sorryAx"

#census PhysProof.Physics.QFT.Axioms.CausalComplementBridge
#census PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality
#hkmod PhysProof.Physics.QFT.Axioms.CausalComplementBridge
#hkmod PhysProof.Physics.QFT.Axioms.LCQFTCausalLocality

#print axioms PhysProof.spacelikeSeparated_iff_lorentz
#print axioms PhysProof.subset_causalComplement_iff
#print axioms PhysProof.rightDoubleCone_leftDoubleCone_spacelikeSeparatedRegions
#print axioms PhysProof.timelike_pair_disjoint_not_causalComplement
#print axioms PhysProof.null_pair_not_separated
#print axioms PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local
#print axioms PhysProof.LCQFT.haagKastler_is_lcqft_on_minkowski_local_hkLocality
#print axioms PhysProof.LCQFT.locCovMonoidFunctor_isotony_covariance
#print axioms PhysProof.LCQFT.trace_causality
#print axioms PhysProof.LCQFT.traceQFT
#print axioms PhysProof.LCQFT.locCovMonoidQFT_nonempty
#print axioms PhysProof.LCQFT.trace_mink_timelike_noncomm
#print axioms PhysProof.LCQFT.trace_refutes_range_keyed
#print axioms PhysProof.LCQFT.trace_refutes_range_keyed_field
#print axioms PhysProof.LCQFT.einsteinCausality_of_range_keyed
#print axioms PhysProof.LCQFT.freeFunctor_fails_locality
#print axioms PhysProof.LCQFT.trace_push_not_surjective_of_notMem
#print axioms PhysProof.LCQFT.trace_push_surjective_iff
#print axioms PhysProof.LCQFT.trace_violates_timeSlice
#print axioms PhysProof.LCQFT.trace_timeSlab_not_surjective
#print axioms PhysProof.LCQFT.trace_local_not_surjective
#print axioms PhysProof.LCQFT.mink_eq_ofMixin
#print axioms PhysProof.LCQFT.region_eq_ofMixin
#print axioms PhysProof.LCQFT.isCausalSymmetry_dilation
#print axioms PhysProof.LCQFT.dilation_not_isometric
