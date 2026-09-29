
/-! ## SKEPTIC S6 — does the deliverable's `exists_ne` shadow Mathlib's root `exists_ne`? -/

-- (1) under `open ... in`:
open PhysProof.StronglyContUnitaryGroup in
example : ∃ y : ℂ, y ≠ 0 := exists_ne 0

-- (2) inside the namespace:
namespace PhysProof.StronglyContUnitaryGroup
example : ∃ y : ℂ, y ≠ 0 := exists_ne 0
end PhysProof.StronglyContUnitaryGroup
