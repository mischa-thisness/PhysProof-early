# skeptic-math checkpoint (independent attack on the mathematics)
- fresh recompile of 9 chain modules into skeptic-math/build: all rc=0, oleans byte-identical to integrator's build/.
- num/sonine_density.py: independent route (Sonine kernel I0). Identity holds to 1e-13; wrong mass fails; explicit real phi reproduces target vector (1e-13);
  least squares residual drops to 1e-13 iff T > diamond tip, plateaus 0.11/0.82/0.998 outside; locality zero 1e-15 vs 8e-2 wrong mass.
- num/resolve_l07_rows.py: flagged L=0.7 rows RESOLVED at 170 digits: rel err 1e-117, kappa_fit/(pi^2 m^2)=1.000000000000000; wrong dispersion 1.69. Double-precision noise only.
- num/cylinder_scenario.py: massive compact-data solution vanishes on |tau|<2 to 1e-12, law holds 1e-10; decay slope -> D^2 from above.
- src/DensitySkepticCross.lean compiled: collar gap true + hasMassGap false in one env, spatial clustering, no bounded estimate, completed separation bounded d<=24. Wightman cross uses private freeScalarField_locality_axiom.
