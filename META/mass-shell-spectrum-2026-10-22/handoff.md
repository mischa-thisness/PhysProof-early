# Mass-shell spectrum support

The actual finite-particle momentum symbol is proved to lie in the existing forward light cone, with invariant mass and energy at least `2π n m` for nonnegative mass. Every nonempty massive sector has energy at least `2π m`; no sector has energy in `(0,2πm)`. These are genuine pointwise geometric theorems, independent of ScalarField, PVM data, spectral-condition assumptions or any claimed mass-gap theorem.

- Base: `17f197c73417a9710c358e8d4728b5e81f939bfa`.
- Branch: `codex/mass-shell-spectrum-2026-10-22`.
- Exact owned paths: new `PhysProof/Physics/QFT/FreeField/MassShellSpectrum.lean` and this META directory.
- Source SHA256: `22029179d1b2acc5dcc5f702bb7db671003c81d39b03095f42debf228397a31b`.
- Final wrapper: `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.MassShellSpectrum`, build05, exit 0, **8305 jobs**.
- Full log SHA256: `1eaf5554d1cebffb81ecf90c95017d1ce4a6b556a45162b7f4dcb837e60e4b90`.
- All 893 Lean/config input hashes and actual mtimes unchanged during the build. Private COW cache, no session assignment, `LAKE_NO_EMIT=1`, four Lean threads. This is a local targeted wrapper build, not an independent clean replay or full integration build.
- 18 strict pure-kernel guards. Printed cone/invariant-mass closures contain only `propext`, `Classical.choice`, `Quot.sound`. Zero owned-source warnings. Existing imported warnings remain visible in full logs.
- Four exact-source scoped honesty scans: zero findings. No axioms or holes added; no existing source or statement changed.

## Mathematical route and usable API

`totalMomentum m n p μ` is exactly `Σ i, 2π * MassShellLorentz.shell m (p i) μ`, matching the finite-product L² total-frequency convention. The Euclidean triangle inequality for augmented vectors `(m,pᵢ)` gives the invariant-mass bound under the existing (-,+,+,+) Lorentz convention. Cone support holds for any real mass because energy uses its square; unsquared positive bounds retain the appropriate nonnegative mass and nonempty-sector hypotheses.

Primary exports in `PhysProof.MassShellSpectrum`:

- `totalMomentum_mem_forwardLightCone`, `preimage_compl_forwardLightCone`.
- `invariantMass_sq_lower_bound`, `invariantMass_lower_bound`.
- `energy_lower_bound`, `positive_sector_energy_gap`, `totalMomentum_energy_not_mem_Ioo`.
- `continuous_totalMomentum`, `measurable_totalMomentum`, `totalMomentum_permute`.
- `massShellMeasure_sigmaFinite`: actual `MassShellLorentz.measure m` supports the product-measure construction without importing ScalarField.

Controls include the empty vacuum, exact rest threshold, one moving particle's exact invariant mass, a nonzero concrete spatial momentum, opposite-momentum cancellation, and zero-mass nonempty rest configuration. Vacuum and massless controls show why a positive energy gap needs its stated hypotheses.

## Coordination and limits

Fresh seats/status were inspected before exact atomic claims. Gemini Validation and Claude scopes were preserved; no canonical checkout, lifecycle or publication was touched. The token remains outside the checkout. Failed build01–03 and successful build04–05 logs/manifests are preserved. Build01–03 failures were local elaboration/simplification repairs; no theorem statement was weakened.

The parent coordinator and physics peer independently reviewed the entire mathematical source and controls, bound to the final source hash; see `independent-review.md`. This helper itself retires no axiom. It supplies pointwise support and positive-sector geometry for the separately constructed joint PVM and Fock realization. Integration, full project build and eventual axiom retirement remain distinct coordinator obligations.

Source checkpoint: `a6bcb221682c0d344c612ecf6cc1c260eb752bf8`, signed normally. The normal pre-commit guard reported advisory catalogue drift because only the owned new Lean file was staged; it explicitly left `.sorry-db` unchanged. Canonical catalogue regeneration remains the integrator's job. No hooks or signing were bypassed.
