---
name: project_companion_refusal_boundary
description: "s579 — most \"missing _unconditional companions\" must NOT be added; a sorry over a textbook/opaque-Prop axiom fakes intent. The convention is only for project-intended placeholders."
metadata: 
  node_type: memory
  type: project
  originSessionId: 8948e85f-f48a-4807-a077-104beaa36e38
---

**s579** — When "harden low-confidence theorems" surfaces N axiom-discharged /
conditional-form capstones lacking an `_unconditional` companion, the naive move
(add a companion for each) is usually **wrong**. The s247 / [[feedback_effort_protocol]]
witness-depth companion convention applies **only** when a capstone discharges a
*placeholder axiom standing for work the project intends to construct in-house*
(a witness-depth gap, e.g. Targets/HolographicEntropy, Targets/PregeometryTarget).

It is **dishonest** for:
- **textbook-result named axioms** the project never intends to re-derive
  (`spectral_theorem`, `hauptvermutung`, `malament_theorem`, Killing-Cartan
  classification, Cheeger-Müller, `strongSubadditivity`, `baez_huerta`, …) — a
  `sorry` companion fakes intent to prove a classical theorem from scratch.
- **opaque-Prop placeholders** (`theorem foo : FooHolds := FooHolds.placeholder`):
  a companion `theorem foo_unconditional : FooHolds := sorry` discharges the *same*
  opaque Prop via sorry — the AVOID-listed "Nonempty-of-opaque-axiom" pattern
  (0% win rate). Net-neutral theatre. The named axiom already IS the honest end state.

In the s579 sweep, 19 of 21 candidate companions were refused as unwarranted + 2
(SymmetryRecovery) as the opaque-Prop AVOID pattern. The refusal IS the deliverable.

Also from s579: the high-value statement-bugs are **vacuous CONCLUSIONS on
`sorry`/`le_refl` bodies** (the s573/s574 closed-body-detector gap) — strengthen
them (`n20q`: `n ≤ n` → `card(Fin n→Bool)=2^n`; `csg_preserves_causet`: size-only
∃ → real order-extension with the downward-closure hypothesis load-bearing) or, if
blocked on infra/design, **surface the vacuity at the docstring/signature level**
(don't leave it admitted only in a proof-body NOTE). Full record:
`META/hardening-dossier-s579.md`. See also [[feedback_true_placeholder_fix_pattern]].

## Former index line (preserved verbatim at the s646 trim)

- [project_companion_refusal_boundary.md](project_companion_refusal_boundary.md) — **s579** — Most "missing _unconditional companions" must NOT be added (textbook/opaque-Prop axioms → fake intent; AVOID pattern). Convention is only for project-intended placeholders. High-value statement-bugs = vacuous CONCLUSIONS on sorry/le_refl bodies (s573/s574 gap); strengthen or surface vacuity at signature level. See META/hardening-dossier-s579.md.
