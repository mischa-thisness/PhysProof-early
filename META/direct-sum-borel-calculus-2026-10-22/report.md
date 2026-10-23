# Exact spectral calculus on the full Hilbert direct sum

The existing bounded Borel calculus of each direct-sum marginal acts exactly
coordinatewise. This is proved for every bounded measurable complex symbol,
every square-summable state, and an arbitrary sector index type. In particular,
the Stone exponential of the full spectral measure agrees with sector evolution
at every time, including on concrete single-sector states.

The proof constructs a uniformly bounded operator on the actual `lp H 2`,
identifies the finite scalar spectral measure with `Measure.sum` of sector
measures, justifies Bochner integration over that sum, and invokes the existing
diagonal-polarization uniqueness theorem. Neither a finite-support restriction
nor an assumed calculus identity replaces the target.

Reviewed dependency: signed commit
`9dc3b4703289fac27cb665b40316a10b67b03d6c`, the direct-sum Borel PVM construction.
This lane adds a new proved helper, with zero direct axiom retirements. Concrete
ScalarField spectral assembly remains separate work.

Validation: build02 passed 2,977 jobs with all 894 input hashes and genuine
mtimes unchanged. Seven strict kernel guards passed, no owned-source warnings,
and all four scoped honesty scans returned zero findings. See `validation.json`,
its input snapshot, log, artifact hashes, and the four scan files. This is a
targeted incremental local build, not a full integration build, independent
kernel replay, or hosted CI.

Physics worker independently reviewed the whole source at SHA-256
`8b3378827f4b7fc3d05959c4d71b7768c4e0fd0523cee18401c8809061c38708`.
It confirmed full `lp` membership including zero uniform bound, justified
integration over the finite measure sum without countability assumptions,
and actual operator identification by polarization. This was source review
without another compiler run.

No original production statement was changed. No lifecycle session is assigned;
builds use `LAKE_NO_EMIT=1`. Gemini's validation work and canonical publication
state remain untouched by this worker lane.
