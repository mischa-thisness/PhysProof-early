import Lean
theorem directConfig : 7 + 8 = 15 := by decide (native := true)
theorem flagsThenRecord : 7 + 8 = 15 := by decide +revert (config := { native := true })
theorem recordThenFlag : 7 + 8 = 15 := by decide (config := { revert := true }) +native
#print axioms directConfig
#print axioms flagsThenRecord
#print axioms recordThenFlag
theorem wrappedNative : 7 + 8 = 15 := by decide (native := (true))
theorem wrappedField : 7 + 8 = 15 := by decide (config := { native := (true) })
theorem wrappedRecord : 7 + 8 = 15 := by decide (config := ({ native := true }))
#print axioms wrappedNative
#print axioms wrappedField
#print axioms wrappedRecord
