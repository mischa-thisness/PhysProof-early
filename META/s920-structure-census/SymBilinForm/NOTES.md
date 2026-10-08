# s920 structure census: `PhysProof.Jacobson.SymBilinForm`

Defined in `PhysProof/Physics/Quantum/JacobsonDerivation.lean:134`.
Fields: `toFun : (Fin 4 → ℝ) → (Fin 4 → ℝ) → ℝ`, `symm`, `bilin_left`
(`B(a•u+v, w) = a·B(u,w) + B(v,w)`), `bilin_right` (the same in the second slot).
Docstring: "a symmetric bilinear form on ℝ⁴ ... a rank-2 symmetric tensor in 4D
spacetime. Used for the metric g, Ricci R and stress-energy T."
In the literature this means a symmetric tensor at one point, that is, a real
symmetric 4×4 matrix (10 real parameters). Jacobson's argument works pointwise,
so no smoothness or field dependence is needed.

Probe: `SymBilinCensus.lean`, output `SymBilinCensus.out`. Exit 0. Every
`#print axioms` shows `[propext, Classical.choice, Quot.sound]` and none shows
`sorryAx`.

## Findings (all kernel-checked)

1. **Uninhabited?** No. `minkowskiMetric`, `energyDensityForm` and every
   `SymBilinForm.smul c minkowskiMetric` are terms. `smul_minkowski_injective`
   shows the map c ↦ c·η is injective, so there are uncountably many terms.
2. **Subsingleton?** No. `minkowski_ne_energyDensity` and `not_subsingleton`.
   The two terms differ on the observable the Jacobson argument uses,
   B(k,k) for null k: on the generator k = (1,1,0,0),
   `minkowski_eval_null` gives η(k,k) = 0 and `energyDensity_eval_null` gives
   T(k,k) = 1.
3. **Content-free fields?** None. `ext'` shows a form is fixed by `toFun`, since
   the Prop fields hold no data. Each Prop field rules out real functions:
   - `symm_constrains`: the bilinear but asymmetric function u⁰v¹ is not the
     `toFun` of any form.
   - `bilin_constrains`: the symmetric quartic (u⁰)²(v⁰)² is excluded.
   - `const_excluded`: any nonzero constant is excluded.
   - `bilin_right` is **redundant**: `bilin_right_redundant` derives it from
     `symm` and `bilin_left`, as its own docstring says. Redundant is not the
     same as content-free. It adds no constraint and removes none.
   The quantifiers range over all of `Fin 4 → ℝ`, which is correct for a
   finite-dimensional vector space. Nothing is "all functions where test
   functions were meant".
4. **Healthy?** Yes, and fully classified. `equivSymMatrix` gives
   `SymBilinForm ≃ {M : Matrix (Fin 4) (Fin 4) ℝ // M.IsSymm}`, built from the
   Gram matrix B(eᵢ,eⱼ) via `LinearMap.toMatrix₂'` and `Matrix.toLinearMap₂'`
   with both round trips proved. So the structure is exactly the
   10-dimensional space of symmetric rank-2 tensors.

## Consumers

- `null_determines_tensor` (JacobsonDerivation.lean:305): `nullHyp_nonvacuous`
  shows its hypothesis holds for 3·η and fails for T = dt⊗dt. So the
  hypothesis is neither vacuous nor universal over this type.
  `nullConclusion_pins_scalar` shows the existential scalar is forced to f = 3
  for 3·η, not to a junk value. The lemma is true of the intended object.
- `null_orthogonal_vanish` (:270), `SymBilinForm.polarization` (:259) and the
  bilinearity helpers (:198–255) quantify over the right space. Their meaning
  is unchanged.
- `JacobsonData` (:565), `ClausiusOnAllHorizons` (:587),
  `jacobson_einstein_from_thermodynamics` (:619),
  `GravityIsEquationOfStateHolds` / `gravity_is_equation_of_state` (:714/:721):
  their meaning is unchanged. Side note, not a SymBilinForm defect: the
  `JacobsonData.ricci` field is any symmetric form, not tied to any metric's
  curvature. At a single point this is the right generality, because the Ricci
  tensor at a point can be prescribed freely. The probe did not check this.
- Zero-form witnesses (`EmergenceChain.lean:161` `zeroForm` / `flatChainProbe`,
  `PregeometryTarget.lean:370` `geometry_to_gravity_unconditional`): these are
  degenerate *witness* choices, not structural collapse. They were already
  disclosed in s647/s859 docstrings, and the non-degenerate
  `nullDustJacobsonData` exists.

## Verdict: HEALTHY
