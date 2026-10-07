import PhysProof

set_option autoImplicit false
set_option maxHeartbeats 0

/-! s920 VERIFY hand spot-checks. For each picked constant: the cached closure
(`#print axioms` = `collectAxioms`) and, for each DIRECT successor under `collect`'s edge set,
that successor's cached closure. Since `collect` never adds an axiom it did not reach,
cached(y) ⊆ truth(y) ⊆ truth(x) for every edge x -> y: a successor whose cached closure holds an
axiom that x's cached closure lacks is a hand-checkable certificate that x under-reports. -/

open Lean Elab Command in
#eval show CommandElabM Unit from do
  let env ← getEnv
  let kenv := env.checked.get
  let picks : List Name := [
    -- 5 random discrepancies (python random.seed(920) over full/census-discrepancies.tsv)
    `Aesop.GlobalRuleSet.modifyBaseM, `CategoryTheory.ShortComplex.RightHomologyData.H,
    `TopologicalAddGroup.IsSES.isClosedEmbedding, `Lean.Elab.Structural.RecArgCandidates,
    `Lean.Meta.Grind.SplitCandidateWithAnchor,
    -- 5 random guarded targets (same seed, over full/guards-verdicts.tsv)
    `PhysProof.LatticeRectangle.not_hits_le_one_wrapped,
    `PhysProof.BorelPVM.inner_unbOpB_y_offdomain_witness, `PhysProof.signal_fraction_bracket,
    `PhysProof.ProjectionValuedMeasure.evenSampleSymbol_norm_le,
    `PhysProof.UnboundedOperator.le_adjoint_adjoint,
    -- s919 known positives and the three exposure structures
    `PhysProof.TightBindingHamiltonian, `PhysProof.Pregeometry.Spinfoam,
    `PhysProof.LCQFT.LorentzianGlobHypSpacetime, `PhysProof.TestablePrediction,
    `PhysProof.Axioms.OrthogonalizingEvolution, `PhysProof.LCQFT.LocCovQFTTheory,
    `PhysProof.LCQFT.LocCovQFT, `PhysProof.ProofEconomy.Net.parallel,
    `PhysProof.ItFromBit.ShortGapDetector.flatCount._unsafe_rec]
  for n in picks do
    let some ci := kenv.find? n
      | logInfo m!"{n}: NOT IN KERNEL ENV"
    let succ : Array Name := match ci with
      | .axiomInfo v  => v.type.getUsedConstants
      | .defnInfo v   => v.type.getUsedConstants ++ v.value.getUsedConstants
      | .thmInfo v    => v.type.getUsedConstants ++ v.value.getUsedConstants
      | .opaqueInfo v => v.type.getUsedConstants ++ v.value.getUsedConstants
      | .quotInfo _   => #[]
      | .ctorInfo v   => v.type.getUsedConstants
      | .recInfo v    => v.type.getUsedConstants
      | .inductInfo v => v.type.getUsedConstants ++ v.ctors.toArray
    let kind := match ci with
      | .axiomInfo _ => "axiom" | .defnInfo _ => "def" | .thmInfo _ => "thm"
      | .opaqueInfo _ => "opaque" | .quotInfo _ => "quot" | .ctorInfo _ => "ctor"
      | .recInfo _ => "rec" | .inductInfo _ => "induct"
    let mine ← collectAxioms n
    let mut seen : NameSet := {}
    let mut lines : Array String := #[]
    let mut certs : NameSet := {}
    for s in succ do
      if seen.contains s then continue
      seen := seen.insert s
      let axs ← collectAxioms s
      let extra := axs.filter (fun a => !mine.contains a)
      for a in extra do certs := certs.insert a
      if !extra.isEmpty then
        lines := lines.push s!"    {s}  cached={axs.toList}  ⟶ certifies {extra.toList}"
    logInfo m!"{n} [{kind}] cached={mine.toList}; {seen.size} direct successors; certified missing (one step) = {certs.toList}\n{"\n".intercalate lines.toList}"
