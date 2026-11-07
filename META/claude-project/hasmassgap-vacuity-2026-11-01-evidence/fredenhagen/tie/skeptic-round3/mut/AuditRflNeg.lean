import WightmanTieFinal
/-! Negative control for `freeWightman_eq`: `rfl` must reject a theory with different data. Expected to FAIL. -/
open PhysProof PhysProof.WightmanTie
example : zeroFieldTheory (freeWightman 1 one_pos) = freeScalarField 1 one_pos := rfl
