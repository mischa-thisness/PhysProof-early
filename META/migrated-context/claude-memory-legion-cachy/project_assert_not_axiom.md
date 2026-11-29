---
name: project_assert_not_axiom
description: s573 mechanical-honesty command suite (assert_not_axiom / assert_not_vacuous / assert_pure_kernel) + the collectAxioms-follows-TYPES trap that lets bridge lemmas leak axioms
metadata: 
  node_type: memory
  type: project
  originSessionId: efc01fd6-a787-45f2-9996-70e40c8744d1
---

**The s573 suite** (all standalone meta files in `PhysProof/Util/`, no rebuild
cascade): `assert_no_sorry X` (Mathlib, no sorryAx) · `assert_not_axiom X uses AX`
(no named axiom) · `assert_not_vacuous X` (`AssertNotVacuous.lean`; conclusion not
`True`/nested `∃_,True`) · `assert_pure_kernel X` (`AssertPureKernel.lean`; ONLY
propext/Classical.choice/Quot.sound — no project/debt axiom, no sorry). Certificate
files applying them: `PVMIntegrationAxiomAudit`, `CapstoneVacuityAudit`,
`NeuralGapAxiomAudit`, `TransferMatrixKernelAudit`. Add-one pattern: import target +
command file, list assertions, add audit file to `PhysProof.lean`.

**s573** — `PhysProof/Util/AssertNotAxiom.lean` defines `assert_not_axiom X uses AX`
— a build-gated command (thin shell over `Lean.collectAxioms`, the axiom-level
twin of Mathlib's `assert_no_sorry`) that FAILS compilation if `X` transitively
depends on the named axiom `AX`. It is the fail-closed witness behind any
"axiom-free route" claim. Adversarially verified to fail-closed.

**The trap it caught:** `Lean.collectAxioms` follows a declaration's **TYPE**,
not just its proof term. So a theorem proved by `rw [bridge_lemma]` inherits
every axiom that `bridge_lemma` depends on — and if `bridge_lemma`'s *statement*
mentions an axiom-backed object (e.g. an agreement theorem
`continuous_thing = measurable_axiom_backed_thing`), the axiom rides in through
the back door of the type. Session 498 shipped 9 "axiom-free" continuous-f PVM
artifacts; 7 were silently axiom-tainted because they bridged through such an
agreement lemma. The "axiom-free" docstrings overclaimed for ~75 sessions.

**How to apply:** Any docstring claiming "X is axiom-free / no longer depends on
axiom AX" is an unverified promise until `assert_not_axiom X uses AX` is added to
a build-gated audit file (see `PVMIntegrationAxiomAudit.lean` for the pattern:
import the decl + `PhysProof.Util.AssertNotAxiom`, list assertions, wire into
`PhysProof.lean`). To genuinely retire an axiom on a route, re-prove the route's
theorems DIRECTLY (don't bridge through the axiom-backed sibling) — mirror the
sibling's proof skeleton but point it at the axiom-free lemma. See
[[project_mathlib_debt_axioms]]. Discovery workflow: `#print axioms <decl>` in a
scratch file builds fast on cached oleans and shows the full axiom set.

Verify-then-act: build the tripwire BEFORE fixing proofs, so you know which were
already broken and that your fix actually worked.

## Former index line (preserved verbatim at the s646 trim)

- [project_assert_not_axiom.md](project_assert_not_axiom.md) — **s573** — mechanical-honesty command suite (assert_not_axiom/not_vacuous/pure_kernel); collectAxioms follows TYPES, so bridge-lemma rewrites leak axioms (caught 7 s498 overclaims). Re-prove routes directly to retire.
