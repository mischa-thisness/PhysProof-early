# Two statement repair projects

These projects address demonstrated defects in the present types. The user's
s920 repository-maintenance approval authorizes specifications, regression wiring
and acceptance criteria. It does not establish repaired mathematics or authorize
silently changing public theorems. Review each replacement specification before
migrating consumers. Keep current sorrys and honest-count exclusions visible.

The approved next deliverables now have compiled prototypes and a consumer
inventory in [STATEMENT-REPAIR-PROTOTYPES.md](STATEMENT-REPAIR-PROTOTYPES.md).
Both public migrations remain open.

The machine-readable index is [statement-repairs.json](statement-repairs.json).
The briefing surfaces it before ordinary proof targets. `next-target.py` and
`meta-orchestrator.py` exclude the three named declarations from ordinary proof
dispatch while these projects remain open. This is a route to specification work,
not deletion from the sorry catalogue or permission to weaken their statements. Horizontal lift retains
the owner's existing priority. OS test functions follow as the QFT design task.

## 1. Horizontal lifts: repair existence and uniqueness together

Evidence: `PhysProof/Geometry/FiberBundle/HorizontalLiftChoice.lean`, especially
`pair_unsat` and `live_pair_unsat`, and `META/s920-wall-reverify/VERDICTS.md`.
The allowed velocity choice is constrained too weakly; the claimed existence and
uniqueness properties cannot hold together. The checks use `assert_no_sorry`;
they still depend on the disclosed smooth-form placeholder. This is not a
pure-kernel or completed geometric model claim.

First design review:

- Specify a differentiable path and its actual tangent velocity, with the model
  spaces, regularity, interval and initial conditions stated explicitly.
- Specify a genuine smooth principal connection. Merely choosing a velocity
  function that satisfies the old weak witness predicate is insufficient.
- State existence and uniqueness on the same domain, including the assumptions
  needed for global extension on the chosen interval. Local ODE existence alone
  must not be reported as global path lifting.
- Choose between a scoped explicit derivative model and the Layer-7 manifold
  construction by the first nonconstant inhabited example each can support.

Acceptance before migration:

1. Provide a nonconstant base path with a lift in an inhabited explicit model;
   prove its derivative and horizontal condition from that derivative.
2. Establish both existence and uniqueness under consistent shared hypotheses;
   record axiom closures separately. No new smoothness or ODE placeholders.
3. Reproduce the old inconsistency over frozen legacy types in the regression
   module. The replacement types should prevent the old jumping-path argument
   for a mathematical reason, not by hiding a declaration or dropping a guard.
4. Inventory all consumers of `horizontalLift_exists_unconditional` and
   `horizontalLift_unique`; review each changed assumption and migrate together.
5. Run the guarded regression build, full build and integrity checks. Document
   any remaining sorrys without converting refuted claims into proof-count wins.

Decision: `s920-horizontal-lift-restatement`. Next deliverable: proposed types,
one concrete derivative model, and the consumer inventory for review.

## 2. OS theory: test functions before reconstruction

Evidence: `PhysProof/Physics/QFT/Axioms/OSTheoryCollapse.lean` proves
`OSTheory_eq_trivial` and `hasMassGap_iff` with `assert_pure_kernel` guards.
Linearity over *all* functions plus translation invariance makes every positive
order correlation zero. Proving the remaining reconstruction gap from this
collapse would exploit the defect, not construct the intended physics.

First design review:

- Represent Schwinger functionals on Schwartz test functions as continuous linear
  functionals (tempered distributions). Check the real/complex scalar convention,
  the zero-point normalization, Euclidean action and involution explicitly.
- Prove translations preserve the test-function space and continuity. The old
  discrete antiderivative need not belong to this space, which is the intended
  reason the collapse argument should cease to apply.
- State covariance, reflection positivity, symmetry and clustering on the right
  test-function domains. Do not inherit the old all-functions quantifiers.

Acceptance before migration:

1. Construct a nonzero continuous translation-invariant functional and show why
   the old coboundary proof cannot apply. This is a domain test, not a claim of a
   complete OS theory or nontrivial four-dimensional interacting QFT.
2. Give an inhabited model of the proposed full OS axioms at the claimed scope,
   including a nonzero correlation. Check both a satisfying example and a failing
   control for the mass-gap condition; positive Δ alone must not suffice by design.
3. Preserve the old pure-kernel collapse proof over explicitly frozen legacy
   types. No `fail_if_success` trick standing in for a nontriviality witness.
4. Inventory reconstruction, thermodynamic-limit and lattice-to-Wightman consumers.
   Review the joint signature changes and each remaining axiom before migration.
5. Build regressions, the full library and integrity checks; report what remains
   conditional. No weakened theorem, count inflation or permanent-gap closure.

Decision: `s920-ostheory-test-function-restatement`. Next deliverable: proposed
Schwartz-domain interface, a nonzero functional, and a consumer inventory.

## Checks

```sh
python3 scripts/statement-repairs.py --check  # registry/guard wiring only
python3 scripts/statement-repairs.py --build  # actual Lean compilation
```

Both modules are imported by `PhysProof.lean`, so the ordinary full build checks
their existing guards too. Registry and briefing checks do not replace compilation.
