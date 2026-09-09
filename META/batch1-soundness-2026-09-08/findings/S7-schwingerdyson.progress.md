# S7 schwingerDysonCondition — DONE

- [x] read def WightmanAxioms.lean:847 + docstring 818-846 + module doc 169-182
- [x] read hasClassicalLimit :898 and its 4th conjunct :914
- [x] traced Clay dependency: axiom :454, _unconditional :509, conditional :267,
      s801 refutation record :595, 4 GrandUnification carriers, PhysProof.lean guards
- [x] probe 3 (PURE KERNEL, compiles): schwingerDyson_vacuum_annihilating_testfn_yields_false
- [x] probe 2 (compiles): sd_false_at_freeScalarField, via the PROVED freeScalarField_twoPoint
- [x] probe 4: WightmanTheory has 23 fields; no f-linearity, no f-continuity, no hermiticity
- [x] confirmed no time-ordered smeared 2-point object exists in-tree
- [x] sized the one remaining gap (off-shell test function, ~250 LOC)
