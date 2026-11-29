---
name: vacuous-x-true-conclusions-hide-on-sorried-theorems
description: "A sorry'd theorem can carry a vacuous conclusion (∃x,True) that the closed-vacuity detectors miss — they scan closed bodies, not sorried-theorem conclusions. Check a sorry's conclusion for vacuity BEFORE attempting it."
metadata: 
  node_type: memory
  type: project
  originSessionId: b1dcbd6a-492c-49fe-9438-8134f8d777c9
---

**The trap.** A theorem with body `sorry` can have a *vacuous conclusion* —
e.g. `∃ _σ : Equiv (Fin 3) (Fin 3), True`, inhabited by `⟨Equiv.refl _, trivial⟩`.
It looks like an honest open companion, but if any future session (or the OTS
autopilot) "closes" it, the close registers as a **genuine proof** while proving
nothing — a core-principle-#5 violation (no `∃ x, True` weakening).

**Why detectors miss it.** The closed-vacuity / `make vacuous` / conditional-form
scanners inspect *closed* proof bodies (`:= trivial` on `True`, tuple-projection
into existentials, etc.). A vacuity sitting on a **sorried** theorem's *conclusion*
is invisible to them — the body is `sorry`, not a vacuous term. This is the
"audit-coverage as A1-incompleteness" koan in the wild: coverage is what you knew
to look for. (See [[project_vacuous_axioms]] for the bare-Prop sibling gap.)

**The discipline.** When picking a sorry target, run the Statement Verification
Protocol on the CONCLUSION first: is it `∃ x, True`, `True`, or otherwise trivially
inhabited regardless of the hypotheses? If so, the honest move is to STRENGTHEN the
type (or prove the strongest honestly-statable fact and demote the aspiration to a
documented prose open question) — NOT to close the vacuity.

**s573 instance.** `triangleFamily_isomorphic_via_role_unconditional`
(`PhysProof/Foundations/TrianglePattern.lean`) carried `∃ σ, True` + sorry. The real
claim (vertex-permutation iso uniqueness) is genuinely unstatable there: V₁/V₂/V₃
inhabit independent universes (no `Fin 3`-indexed vertex-type vector) and `unity`
collapses all projection values to one `commonRole` (any permutation is value-level
decorative). Fixed by proving `triangleFamily_sameRole_commonRole_heq :
HEq T₁.commonRole T₂.commonRole` (`ht₁.trans ht₂.symm`) and demoting the iso claim
to a prose open question. Commit on the s573 main branch.

**Tooling follow-up — DONE (s573).** `assert_not_vacuous X`
(`PhysProof/Util/AssertNotVacuous.lean`) is a build-gated command that fails
compilation if `X`'s conclusion reduces to `True` / nested `∃ _, True` / vacuous
conjunction — inspecting the STATEMENT, so it catches the vacuity independent of a
`sorry` body, closing the A1-gap. It completes the mechanical-honesty trio with
`assert_no_sorry` (Mathlib) and `assert_not_axiom` (see [[project_assert_not_axiom]]).
`PhysProof/Targets/CapstoneVacuityAudit.lean` applies it to lock the four headline
`_unconditional` capstones. Note it catches *literal* vacuity, not "morally
∃x,True" (e.g. `∃ x, 0 < x` closable by a constant witness passes) — for those the
Statement Verification discipline above is still the guard.

**s649 instance — degenerate TYPE-VALUED conclusions (beyond literal `∃x,True`).**
`haagKastler_is_lcqft_on_minkowski_unconditional` (`LCQFT.lean`) sat ranked #2
"attackable" for sessions while its Σ-type conclusion was degenerately true:
`⟨fun _ => PEmpty, fun _ _ _ h => h, fun _ e => e.elim⟩` typechecks.
`assert_not_vacuous` cannot see this (the conclusion is not literally `True`/`∃_,True`
— it is a Type-valued existential with a cheap inhabitant). **The 5-minute probe
ritual:** before pricing ANY `_unconditional` companion, write a scratch `example`
trying PEmpty, Unit, and constant-function witnesses against the conclusion via
`lake env lean`. Fixed in s649 by an in-file ⚠ DO-NOT-CLOSE note + attempt-log
verification verdict (no restatement possible until the Lorentzian/algebra layers
land — locality/covariance are unstateable at the current abstraction).

## Former index line (preserved verbatim at the s646 trim)

- [project_vacuous_existential_sorry_trap.md](project_vacuous_existential_sorry_trap.md) — **s573** — Sorried theorems can hide vacuous `∃x,True` conclusions the closed-vacuity detectors miss; check a sorry's conclusion for vacuity before attempting. Fixed one in TrianglePattern.
