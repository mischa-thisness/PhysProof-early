# Exact spectral exponential bridge

The next theorem is `BorelPVM.expOp (borelPVM q hq) t = phaseL2 q hq t`.
This is not an assumed generator tie. A concrete proof route already available
in the local library is:

1. For every L2 vector v, prove
   `(borelPVM q hq).scalarPVMMeasureB v =
      Measure.map q (mu.withDensity (fun x => ENNReal.ofReal (norm (v x)^2)))`.
   On measurable sets, `scalarPVMMeasureB_apply`, `lp2_norm_sq_integral`,
   the actual indicator representative formula, `integral_indicator`,
   `ofReal_integral_eq_lintegral_ofReal`, `Measure.map_apply` and
   `Measure.withDensity_apply` give exactly this. Integrability comes from
   `L2.integrable_inner` and its restriction. No finite-measure premise.
2. `integral_map` and
   `integral_withDensity_eq_integral_toReal_smul₀` transport bounded scalar
   spectral integrals to `integral (norm(v x)^2 • phi(q x))`. The density is
   a.e. measurable and finite everywhere; the vector representative need not
   be globally measurable. This must be handled with the zero-subscript API.
3. For bounded measurable phi, identify the diagonal reads of the actual
   bounded multiplier `mulL2 (phi o q)` with these integrals via `L2.inner_def`.
   Existing `BorelPVM.inner_eq_offDiagIntegralB_of_diag` handles complex
   polarization, and `BorelPVM.eq_offDiagOpB_of_inner` yields the full bounded
   calculus identity. No hand-rolled polarization or simple-function limit.
4. Specialize phi to `expFun t` and use
   `expFun t s = phaseSymbol q t x` at s=q x by associativity and ofReal_mul.
   Then existing `BorelPVM.unitaryGroup` and `unitaryGroup_generator` provide
   the spectral evolution/generator bridge.

The completed symmetric realization's range is closed and reduces every
ambient phase group (physics supplies intertwining for t and -t). Its range
projection therefore commutes with those groups. UnitaryBorelConjugation
transports this to coordinate spectral projections. A genuine pi-lambda
commutation extension from coordinate slabs to all Borel subsets of R4 is
still needed before restricting the ambient joint PVM. The current module
must not silently assume that reduction or claim a Scalar retirement.
