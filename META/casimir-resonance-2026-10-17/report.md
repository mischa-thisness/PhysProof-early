# Casimir force-gradient resonance derivation

Author: Codex Casimir resonance worker. Investigation casimir-resonance-2026-10-17, no assigned session. Fresh fetched base: d1d7beb7a16a9aa600d00af2b56832863a43916d. The named canonical integrator retains session lifecycle, generated stores, main and publication.

## Mathematical result

TorsionalResonance differentiates an actual force composition with signed displacement and separately balanced equilibrium torque. Its derivative yields effective stiffness k-b²g. Actual nonzero cosine solutions satisfy the inertial ODE; conversely, the ODE determines their squared frequency. A nonpositive effective stiffness excludes positive-frequency nonzero harmonic motion.

The stable frequency ratio is exactly sqrt(1-epsilon). For 0≤epsilon≤1 the first-order overestimate lies between epsilon²/8 and epsilon²/2, with an exact rationalized remainder identity. The inverse readout recovers the gradient from calibrated inertia, stiffness and lever arm. CasimirResonanceBridge propagates a bounded frequency error through that inverse, with the bound attained in a concrete synthetic example. Apparatus parameter uncertainty is a separate obligation.

The force-offset counterexample uses two affine force laws with slope three, stable stiffness one and frequency one. Their torque increments coincide for every displacement and the model has actual nonzero harmonic solutions. Their absolute-force ratios have opposite membership in the archived [0.99,1.01] interval. Resonance alone therefore cannot certify that force interval. A constant force and a large-perturbation approximation failure provide additional controls.

## Preservation and validation

Only two new Lean modules and this owned META directory are changed. The old CasimirQHETest bytes, measurements, uncertainties, theorem statements and admissions are preserved; preservation.json and check-preservation.py bind this claim to the fetched base. No root import or generated catalogue is changed.

Validation commands and exact final source hashes are in validation.json and full-build-receipt.json. Failed candidate snapshots, successful and failed logs are retained in logs.tar.gz with an independently checked member manifest. Seventeen strict axiom-closure guards cover the principal new results. Independent read-only mathematical and primary-source review passed; independent-review.json names the reviewer and source hashes. Scoped conditional-form and plain-language checks passed; existing untitled-reference suspects were recorded without modifying them.

The wrapper uses a private writable reflinked cache, LAKE_NO_EMIT=1 and no session ID. This is local incremental compilation and strict axiom-closure evidence. It does not claim a fresh whole-environment kernel replay, hosted CI, combined integration, publication, empirical calibration or a derivation of the Casimir field-theory force. The source audit records the archived bibliography/range/uncertainty discrepancy separately. The integrator must add canonical imports and run combined landing gates before publication.
