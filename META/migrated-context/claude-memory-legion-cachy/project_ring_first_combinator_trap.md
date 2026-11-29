---
name: project_ring_first_combinator_trap
description: "s708 — `ring` inside `first | ring | …` silently falls back to ring_nf and SUCCEEDS without closing, starving later arms — use ring1; plus two companion simp traps (conj_ofNat explicit, fin_cases needs full simp)"
metadata: 
  node_type: memory
  type: project
  originSessionId: 6d359880-a58f-4e05-a504-94dfbab14ea7
---

**s708** — Three Lean traps that cost a build cycle each on the Buzek–Hillery
module (`PhysProof/Physics/Quantum/BuzekHillery.lean`); all three will recur on
any concrete-matrix/ℂ-polynomial work:

1. **`ring` inside `first | ring | <tac2>` never reaches `<tac2>`.** On a goal
   it cannot close, `ring` falls back to `ring_nf`, which SUCCEEDS while only
   normalizing — so `first` commits to the ring arm and leaves an unsolved
   (now ring_nf-mangled) goal. **Use `ring1` in combinators** (fails properly).
2. **Default-simp `map_ofNat` does not fire on `(starRingEnd ℂ) 2`** (numeral
   instance path misses the discrimination tree). Pass `Complex.conj_ofNat`
   EXPLICITLY in the simp list — explicitly-passed lemmas are re-elaborated and
   unify where the default-set entry misses. Symptom: `conj 2` surviving as an
   atom so `ring`/`linear_combination` fail on goals that are "obviously" true.
3. **`fin_cases`-produced indices (`⟨0,⋯⟩`) don't match `simp only`
   cons-lemmas** (`Matrix.cons_val_zero` wants literal `0`). Use full
   `simp [defs, …]` in the branches (the Pauli.lean house recipe) — the default
   set normalizes `Fin.mk` literals first.

**Why:** each failure mode produces a misleading error far from its cause
(unsolved ring goals with unreduced atoms), and the s708 debugging showed the
three MASK each other — fixing one exposes the next.
**How to apply:** on any `ext i j; fin_cases … <;> simp … <;> first | ring1 | linear_combination …`
proof shape, start from that exact template. See BuzekHillery.lean cloneA_eq
for the working instance. Related: [[project_validation_physics_derivation_2026_06_19]].
