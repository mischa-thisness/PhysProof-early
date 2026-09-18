# CausalMixin census unit — progress (session 904)

## DONE
- Read CausalMixin.lean fully; read detector script (witness pass counts def/instance/abbrev/example ONLY, never theorem).
- Finding: IsCausalSymmetry is a `structure ... : Prop`. Three NAMED theorem-level producers already exist
  (isCausalSymmetry_id, IsLorentzMap.isCausalSymmetry, isCausalSymmetry_translation), all assert_pure_kernel'd.
  Census row is a detector blind spot for Prop-structures, not an inhabitation gap.
- All 9 binder sites are `(hg : IsCausalSymmetry g)` in this one file; no anonymous ⟨…⟩ outside named theorems.

## NEXT
- Lift isCausalSymmetry_id into `def trivialIsCausalSymmetry : IsCausalSymmetry id := isCausalSymmetry_id`
  + `theorem isCausalSymmetry_nonempty` + assert_no_sorry + assert_pure_kernel, placed after isCausalSymmetry_id.
- Build PhysProof.Physics.QFT.Axioms.CausalMixin; census --summary; #print axioms; diff; .done.
