# Read-only successor audit: covariance of the actual generated algebras

This is a bounded proposal, not a new claim or implementation. The present fixed leaf earns norm-closed local algebras and exact PVM commutation. It does not establish covariance of that new algebra family or generic reconstruction.

## Proposed leaf

A new `PhysProof/Physics/QFT/FreeField/SegalFieldAlgebraCovariance.lean` with its own META directory, at this leaf's reviewed fixed commit, can prove the actual covariance law in three stages. Preserve all predecessors and protected `ScalarField.lean` / `HaagKastler.lean`.

First prove, for every actual one-particle complex linear isometry `T : h →ₗᵢ[ℂ] h`, every real `t`, and every completed Fock vector `Ψ`,

```lean
secondQuantization h T (((segalUnitaryGroup f).U t).toClm Ψ) =
  ((segalUnitaryGroup (T f)).U t).toClm (secondQuantization h T Ψ)
```

The public `secondQuantization_mem_finiteParticle` and `secondQuantization_segalField` already give the invariant finite core and actual field intertwining. Induction earns the identity for every actual iterate. Apply the continuous linear map to the already proved local Stone-orbit `HasSum`, using `‖T f‖ = ‖f‖` to identify the analytic radii. This gives local-time equality on finite-particle vectors, then on all Fock vectors by the earned density and continuity. The radius is independent of particle cutoff. The existing `segalUnitaryGroup_iterate` and positive-radius subdivision extend it to all real times. No exponential preservation of the finite-particle domain is assumed or needed.

Second specialize to an actual one-particle linear isometry equivalence. Construct its Fock linear isometry equivalence using second quantization of the inverse and the public composition/identity/isometry laws. Mathlib provides `LinearIsometryEquiv.conjStarAlgEquiv`, `StarAlgebra.map_adjoin`, and `StarSubalgebra.topologicalClosure_map`; the associated continuous equivalence supplies the required closed-map/continuity facts. The precise algebra target is

```lean
(segalLocalAlgebra K).map ΓT.conjStarAlgEquiv.toStarAlgHom =
  segalLocalAlgebra (T '' K)
```

where `ΓT` is the actual completed Fock isometry equivalence, not a newly assumed covariance operator. Generator conjugation follows from the all-time group identity; star-algebra generation and norm closure then earn the equality.

Third specialize to the explicit public Poincare family from `FockAntiunitaryPoincare` (with its actually proved group law and one-particle restriction identity). The actual test action is the inverse affine pullback: `poincareActTestFn_apply`, `poincareInverseCoordinate_mul`, and the inverse action laws are public in `PoincareActionLaw`. Define the spacetime region action with the correct Euclidean/Minkowski conversion, and prove equality of supports under the corresponding affine equivalence. This earns equality between the image of `localizedOneParticle m hm O` and the localized modes in the transformed region. Combining it with the algebra theorem gives actual free-field Poincare covariance. Keep the existing distinction from the private historical ScalarField representation: no formal equality with that private object has been established.

## Controls and limits

Use the actual quarter-turn one-particle isometry on `ℂ`, whose one-particle and two-particle effects are already proved, plus the present nonscalar generator. The theorem must conjugate the actual generator for `1` to that for `I` at every time; nonzero vacuum coefficients can exclude a vacuous identity construction. The explicit public Poincare family already has a moved rational-boost vector and strong continuity; include a small actual translation/region or inverse-action control if bounded.

No new analytic gap is apparent for this bounded route: the necessary core invariance, series convergence, density, all-time subdivision and support pullback identities are available. These exact proposed declarations have not been elaborated yet. Full Haag–Kastler packaging, spectrum/state/irreducibility or local cyclicity, and generic Wightman reconstruction remain separate; do not infer them from this covariance proposal.
