import PhysProof.Geometry.FiberBundle.GaugeQuotient

/-!
# s919 gauge-positive: live carrier list of the two GaugeTransformation.lean axioms

Iterates over every constant declared in the only two modules that can reach the
axioms (GaugeTransformation.lean and its sole importer GaugeQuotient.lean -- computed
from the import graph) and prints those whose axiom closure contains
`gaugeElement_inv_continuous_axiom` or `gribov_no_global_gauge_axiom`.
-/

set_option autoImplicit false

open Lean Elab Command

elab "#gauge_carriers" : command => do
  let env ← getEnv
  let mods := #[`PhysProof.Geometry.FiberBundle.GaugeTransformation,
    `PhysProof.Geometry.FiberBundle.GaugeQuotient]
  for m in mods do
    let some idx := env.getModuleIdx? m | logInfo m!"module {m} not found"
    let names := (env.header.moduleData[idx.toNat]!).constNames
    let mut inv : Array Name := #[]
    let mut gri : Array Name := #[]
    let mut total : Nat := 0
    for n in names do
      total := total + 1
      let axs ← liftCoreM <| Lean.collectAxioms n
      let s := axs.map toString
      if s.any (fun a => (a.splitOn "gaugeElement_inv_continuous_axiom").length > 1) then
        inv := inv.push n
      if s.any (fun a => (a.splitOn "gribov_no_global_gauge_axiom").length > 1) then
        gri := gri.push n
    logInfo m!"{m}: {total} constants; carriers of gaugeElement_inv_continuous_axiom ({inv.size}): {inv}"
    logInfo m!"{m}: carriers of gribov_no_global_gauge_axiom ({gri.size}): {gri}"

#gauge_carriers

#print axioms PhysProof.GaugeTransformation.inv'
#print axioms PhysProof.gaugeEquivalent_equiv
#print axioms PhysProof.gaugeOrbit_eq_of_gaugeEquivalent
#print axioms PhysProof.gaugeSetoid
#print axioms PhysProof.GaugeQuotientSpace
#print axioms PhysProof.gribov_hypothesis_is_necessary
#print axioms PhysProof.gribov_no_global_gauge
#print axioms PhysProof.gaugeActionOnConnection
#print axioms PhysProof.GaugeTransformation.determined_by_function
