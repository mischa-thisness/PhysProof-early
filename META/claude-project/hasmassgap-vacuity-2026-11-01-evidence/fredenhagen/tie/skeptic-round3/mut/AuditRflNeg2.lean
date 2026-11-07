import WightmanTieFinal
/-! Negative control 2: changing only `spinRep` must break `rfl`. Expected to FAIL. -/
open PhysProof PhysProof.WightmanTie
example : ({ freeWightman 1 one_pos with spinRep := fun _ _ _ => 1, covariance := (freeWightman 1 one_pos).covariance } : WightmanTheory Unit _) = freeScalarField 1 one_pos := rfl
example : ({ zeroFieldTheory (freeWightman 1 one_pos) with spinRep := fun _ _ _ => 2 } : WightmanTheory Unit _).spinRep = (freeScalarField 1 one_pos).spinRep := rfl
