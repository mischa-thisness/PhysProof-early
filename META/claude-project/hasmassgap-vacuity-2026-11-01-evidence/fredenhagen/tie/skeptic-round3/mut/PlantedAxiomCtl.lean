/-! Scanner control: a planted axiom the scan must report. -/
axiom skepticPlantedAxiom : 1 = 2
theorem skepticUsesPlanted : (1 : Nat) = 2 := skepticPlantedAxiom
theorem skepticClean : (1 : Nat) = 1 := rfl
