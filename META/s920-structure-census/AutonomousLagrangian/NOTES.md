# s920 structure census — `AutonomousLagrangian` (PhysProof/Physics/Classical/Lagrangian.lean:174)

```lean
structure AutonomousLagrangian (Q : Type*) [NormedAddCommGroup Q]
    [InnerProductSpace ℝ Q] where
  toFun : Q → Q → ℝ
```

Docstring (l.173): "An autonomous Lagrangian L(q, q-dot) does not depend on time." One data field,
no Prop fields. Time-independence is enforced by the type (no time argument). The file header
(l.37) advertises `Lagrangian Q` as "a smooth function L : TQ x R -> R"; neither the abbrev nor
this structure carries any regularity -- regularity is unbundled into consumer hypotheses.

Literature object: a (C^2 / smooth) function L : TQ -> R on the tangent bundle (Arnold MMoCM
Ch. 3 §12; Goldstein). For a vector-space Q, TQ = Q x Q, so `Q -> Q -> ℝ` is the right carrier
modulo regularity.

Consumers (grep, s920; WightmanAxioms/GrandUnification hits are `isEulerLagrangeOpOf`, unrelated):
- Lagrangian.lean: `kineticMinusPotential` l.181, `isEulerLagrange` l.218, `autonomousAction` l.232,
  `isActionStationary` l.243, `fderiv_uncurry_lagrangian_eq` l.424 (hL: Differentiable),
  `first_variation_formula` l.461 (hL: C^2), `first_variation_by_parts` l.585 (hL: C^2),
  `action_stationary_iff_eulerLagrange` l.748 (hL: C^2).
- Noether.lean: `ActionSymmetry` l.167, `NoetherCharge` l.208, `noether_conservation` l.227 (hL C^2),
  `translation_symmetry_implies_momentum_conservation` l.367 (hL C^2),
  `rotation_symmetry_implies_angular_momentum_conservation` l.450 (`_hL` C^2 unused; hEL is a
  HasDerivAt hypothesis), `energy_eq_deriv_form` l.650, `energy_deriv_zero_of_components` l.666,
  `time_translation_implies_energy_conservation` l.696 (hL C^2).
- Hamiltonian.lean: `lagrangianToHamiltonian` l.421, `hamilton_eulerLagrange_equiv` l.452
  (StrictConvexOn + differentiability hypotheses).
Every consumer THEOREM carries its own regularity hypothesis on `L.toFun`.

## Findings log (appended as probes land)

