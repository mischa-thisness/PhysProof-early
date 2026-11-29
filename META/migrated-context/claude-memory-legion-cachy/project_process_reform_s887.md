---
name: process_reform_s887
description: "s887 reform → s888 CONFIRMED: D1–D6 all approved+executed (D2 flag ON, attackable 7→2); 10 road units landed in s888 alone; 3 statement bugs caught at unit boundaries; Wilson–Gibbs measure (M1) constructed; both halves of F extracted; remaining units all multi-session (roads 2/6·4/6·5/6)"
metadata: 
  node_type: memory
  type: project
  originSessionId: 2dc5c714-3e11-4f56-b506-5779618821dd
  modified: 2026-08-27T03:50:45.880Z
---

**s887 (2026-08-26).** Mischa asked for a full rethink of the hardest-theorem
process. Diagnosis (3 exploration agents + red-team fork, all verified):
**the hardest theorems are construction-shaped, the scheduler only sees
sorrys** → regime deadlock. 5/7 open sorrys are `.refused-escapes.json`
statement bugs blocked on missing constructions; 2 are the Connection.lean
type-gap refactor. Tracked frontier frozen 47 sessions; brute sweep
0-for-156 lifetime. Landed s887: R4 re-derivation gate, R2 warrant-empty
measurement (62/13) + statement-audit scaffold, R1 roads
(`make road-next`), R3-P0 sweep interlock + lemma-search revival.

**s888 (2026-08-26): the reform's first day — CONFIRMED (pexp-887 held).**
Mischa approved ALL of D1–D6 (D4 = PhysProver-7B local only; D5 =
audit-then-port; D6 = after pilot). Executed same session:
- **D2 flipped** (`PHYSPROOF_ROADS_RECLASSIFY` default-ON): attackable 7→2,
  statement_finding 0→5, measured at flip.
- **D3 landed**: `warrant_empty` (13) + `inhabitation_only` (7) buckets;
  headline 677→**657**; detector artifact rule fixed structurally
  (`refutation_decls` in `.refuted-axioms.json`, shared
  `scripts/_warrant_lib.py`).
- **Ten road units landed** (each a green pathspec-scoped commit):
  road-001 U2 (carriers 62→53); road-002 U1–U4 (statement audit with
  `constIdentification_F_unique`/`sign_dichotomy`, PlanarConnectionC1 + F,
  exact second-order expansion, derivative extraction — both halves of
  F = ∂₁A₂−∂₂A₁+[A₁,A₂] now extracted from proved objects); road-003
  U1–U5 (OSforGFF audit, SU(N) compactness + Matrix Borel bricks,
  **the Wilson–Gibbs measure constructed** — `wilsonGibbs_isProbability`
  kernel-checked, first interacting gauge measure — plaquette expectation
  with |⟨W⟩| ≤ 1, and the β=0 exact zero by the **center trick**:
  −1 ∈ SU(2) on one edge + `integral_eq_zero_of_mul_left_eq_neg`, no
  character theory).
- **Three statement bugs caught at unit boundaries, zero proof effort
  lost**: (1) `WilsonLoopExpectation.expectation_pos` false-justified
  (sign-indefinite integrand; exactly 0 at β=0 — made theorem-grade by
  `haar_point_refutes_positivity`); (2) the s887 U3 draft identity missing
  `−½ΣXᵢ²` (refuted by direct expansion pre-execution); (3)
  PlanarConnectionC1 was differentiable-only, not C1 (joint-continuity
  fields added).

**Instance-wall gotchas found s888:** a `def` (suHaar) hides Haar's
`IsMulLeftInvariant` instance — re-export it; Mathlib's
`Subtype.secondCountableTopology` is Set-typed and never fires on SetLike
submonoid coercions — use `Topology.IsEmbedding.subtypeVal.secondCountableTopology`;
`integral_const` is ambiguous with both `MeasureTheory` and
`intervalIntegral` open.

**Why:** the reclassification was the load-bearing piece and it worked
exactly as pre-measured. **How to apply:** `make road-next` names the next
unit. Remaining units are ALL multi-session: road-001 U3 (split U3a/U3b at
pickup, def-level prop-005 shape), road-002 U5 (needs R5c interval bench) /
U6 (rung-3 identification — read pexp-888-01 when it lands), road-003 U4b
(needs rectangular-loop geometry + β>0 positivity via
g(β)=E[f·exp(βf)], g(0)=0, g′>0). Never sweep a refused-escape target.
See [[gates_that_cannot_fail]], [[verify_elsewhere]],
[[check_the_degenerate_model]].
