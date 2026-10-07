DONE: 276 277 272 273 266 274 279 119 177 178 281 283 284 (all 13)
NOTES so far:
- PhysProof pinned Lean-QuantumInfo (.lake/packages/quantumInfo, toolchain v4.30.0-rc1, commit 2026-04-10): has POVM (Finite/POVM.lean:37), IsSeparable (MState.lean:659), quantumCapacity (Capacity.lean:85, 7 sorrys); Holevo capacity/HSW = TODO (Capacity.lean:49); IsEntanglementBreaking COMMENTED OUT (CPTP.lean:431-435).
- PhysProof BellTheorem.lean:344 quantumCorrelation_singlet := -cos(...) (asserted, not Born-derived); TsirelsonBound.lean:226 chsh_tsirelson_ceiling (C*-algebra, genuine); no nonlocal-game/strategy/entangled-value notion anywhere (grep 0).
- OAI 277 challenge: Strategy struct (state vector + POVM PSD matrices summing to 1 + born), delta^13 in Lean vs delta^5 manuscript.
NEXT: none — summary written, .done touched
