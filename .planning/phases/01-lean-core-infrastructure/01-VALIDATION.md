---
phase: 1
slug: lean-core-infrastructure
status: draft
nyquist_compliant: false
wave_0_complete: false
created: 2026-03-26
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | Lean4 + Mathlib (lake build + #check + example proofs) |
| **Config file** | lakefile.toml |
| **Quick run command** | `lake build PhysProof.Validation.Measurement` |
| **Full suite command** | `lake build` |
| **Estimated runtime** | ~30 seconds (incremental) |

---

## Sampling Rate

- **After every task commit:** Run `lake build PhysProof.Validation.Measurement`
- **After every plan completes:** Run `lake build` (full project)
- **After phase completes:** Run `lake build` + verify `#check` examples compile

---

## Validation Architecture

### From RESEARCH.md

1. **Type-level validation:** Every `Measurement` structure must compile with correct types. `lake build` catches type errors immediately.
2. **Example proofs:** Each module includes `example` blocks that instantiate and test the definitions.
3. **Consistency smoke test:** A simple `example : (⟨2, 1, by norm_num⟩ : Measurement).consistentWith (Set.Icc 0 5)` must compile.
4. **Uncertainty propagation test:** `example` proofs verify interval arithmetic for addition and scalar multiplication.
5. **Falsifiability pattern test:** `example` proof showing contrapositive works on a toy bound.

### Acceptance Criteria Mapping

| Requirement | Validation |
|-------------|------------|
| LEAN-01 | `lake build PhysProof.Validation.Measurement` succeeds; `#check Measurement` outputs expected type |
| LEAN-02 | `example` proof of `consistentWith` compiles for a concrete case |
| LEAN-03 | `example` proofs for `Measurement.add_uncertainty` and `Measurement.smul_uncertainty` compile |
| LEAN-04 | `example` proof of `falsifies` pattern compiles using `mt` |
