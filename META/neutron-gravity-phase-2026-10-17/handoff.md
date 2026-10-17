# Neutron gravity phase derivation

Investigation: `neutron-gravity-phase-2026-10-17`  
Owner: Codex neutron gravity phase worker  
Branch: `codex/neutron-gravity-phase`  
Base: `5dd1fec875bca46e4a78c1936f4999d69168072e`  
Worktree: `/home/mischa/.codex/worktrees/neutron-gravity-phase/PhysProof`  
Session: none assigned; no borrowed session, lifecycle or emission.

## Result and boundaries

The new `PhysProof/Physics/Quantum/NeutronGravityPhase.lean` derives a
rectangular two-arm phase by evaluating constant-momentum spatial integrals
and applying an explicit energy balance. It retains distinct inertial and
gravitational masses. The result is the leading uniform-field COW phase times
the exact speed factor `2*v/(v+u)`. De Broglie kinematics then gives a normalized
phase `(mg/mi) * 2*v/(v+u)` relative to a nonzero reference with `mg = mi`.

For `0 <= u <= v` and `v > 0`, the factor is at least one and at most
`1 + eta` when the potential/kinetic energy fraction is independently bounded
by `eta`. A separate normalized additive phase offset remains in the observed
ratio. The model-to-measurement theorem in
`PhysProof/Validation/CosmologyGravity/NeutronInterferometryTest.lean` propagates
both bounds into an interval for `mg/mi`.

The spatial phase law, uniform field, nonrelativistic energy, fixed straight
arms, cancellation of the other segments and de Broglie law are declared
physical assumptions. The theorem does not derive full neutron/crystal
dynamics, a phase estimator from counts, diffraction or alignment corrections,
Sagnac terms, instrument calibration, or a physical equivalence principle.
The reference normalization must use the same inertial mass, wavelength and
geometry; a zero gravitational reference cannot be divided out.

## Controls and interpretation

- Zero area and zero gravity annihilate the leading signal. Reversing signed
  projected area reverses it.
- A free additive offset permits every candidate mass ratio to reproduce any
  observed value. An independent offset bound is therefore indispensable.
- The exact speed correction increases the model phase. With EP and a value
  in the stored `[0.991, 0.993]` interval, a residual normalized offset must
  be at most `-0.007`; this correction alone cannot explain the deficit.
- Under the explicitly hypothetical bounds `eta = 0.001` and
  `|offset| <= 0.01`, a nonnegative mass ratio lies in
  `[981/1001, 1003/1000]`. This permits one and excludes a five-percent deficit.
  These two bounds are sensitivity assumptions, not new calibrated data.
- Nonzero unequal speeds `v = 2001`, `u = 2000`, positive field/height, and
  consistent Planck/de Broglie parameters jointly inhabit the model inputs.
  A constructed offset shows EP compatibility under the scenario; it is
  explicitly not an independent estimate of that offset.

All original validation bytes are preserved after removing the new import and
the appended section, including definitions, theorem types, measured values,
statistical interval, the original systematic envelope and provenance.
`scoped-checks.json` records that exact comparison against the base commit.
The new module is reachable through the existing root import of the validation
module; `PhysProof.lean` was not edited.

## Source audit

The source check applied the repository's science-audit skill. The installed
Python 3.13 interpreter ran the scholarly helper because Python 3.14 rejects
the existing argparse help string containing `%PDF`. No helper was changed.
Public metadata lookups resolved the title, authors, year and DOI for both
primary articles. The Littrell Semantic Scholar request was rate-limited;
Crossref/OpenAlex still resolved the DOI. The lookup receipts are committed.

Galiautdinov and Ryder, *Neutron interference in the Earth's gravitational
field*, General Relativity and Gravitation **49**, 82 (2017),
[DOI 10.1007/s10714-017-2241-8](https://doi.org/10.1007/s10714-017-2241-8),
Section 2, equations (1)–(7), gives the spatial-phase integral, cancellation
of the vertical-arm contributions, lower-minus-upper horizontal phase,
energy conservation and the leading small-potential approximation. The full
[author-hosted PDF](https://www.physast.uga.edu/sites/default/files/2025-04/2017_GenRelGrav%20-%20Neutron_Interference.pdf)
was read for that section; the GET/hash receipt is
`primary-pdf-receipt.json`. Distinct masses and the explicit remainder bound
are the algebraic extension here, not attributed as source theorems. Later
relativistic and rotating-Earth calculations in the paper are outside scope.

Littrell, Allman and Werner, *Two-wavelength-difference measurement of
gravitationally induced quantum interference phases*, Physical Review A
**56**, 1767 (1997),
[DOI 10.1103/PhysRevA.56.1767](https://doi.org/10.1103/PhysRevA.56.1767):
the [primary abstract](https://journals.aps.org/pra/abstract/10.1103/PhysRevA.56.1767)
supports roughly one-part-in-a-thousand statistical precision and a roughly
one-percent discrepancy, and discusses distortion/tilt treatment. Its full
numerical tables were not obtained. The pre-existing `0.992 +/- 0.001`
literal was preserved, not independently re-transcribed or certified. The
older file's unique causal attribution to crystal imperfections is likewise
not established by this addition. Attempts to obtain other full sources
encountered unavailable/captcha endpoints and did not supply evidence.

## Verification

From the worker directory:

```sh
env PHYSPROOF_AGENT=codex-neutron-gravity \
  PHYSPROOF_INVESTIGATION_ID=neutron-gravity-phase-2026-10-17 \
  LAKE_NO_EMIT=1 \
  LAKE_BUILD_LOG=META/neutron-gravity-phase-2026-10-17/build-04.log \
  bash scripts/lake-build.sh \
    PhysProof.Physics.Quantum.NeutronGravityPhase \
    PhysProof.Validation.CosmologyGravity.NeutronInterferometryTest
env PHYSPROOF_AGENT=codex-neutron-gravity \
  PHYSPROOF_INVESTIGATION_ID=neutron-gravity-phase-2026-10-17 \
  LAKE_NO_EMIT=1 \
  LAKE_BUILD_LOG=META/neutron-gravity-phase-2026-10-17/build-05-full.log \
  bash scripts/lake-build.sh
bash scripts/dashboard-yaml-lint.sh --summary
git diff --check
```

Build 04 passed, reporting 8271 jobs including cached dependency replays.
Both changed modules were actually rebuilt in this worker and all 20 inline
`assert_pure_kernel` guards compiled. There are no new sorrys, project axioms,
or native-decide escapes. The old validation `push_neg` deprecation and
pre-existing Units line-length warnings remain; no new warning was introduced.
Build 05 then passed the full worker build: 9080 jobs, including an actual
rebuild of the root module, with zero errors across the six root linters
(21869 declarations plus 22268 automatically generated declarations).
These builds use a private reflinked cache; they are not a clean replay or an
integrator's build of a merged main. The donor cache was copied under its build lock;
the worker `.lake` and package/build directories are not symlinks. Cached
trace lines retain the donor's canonical paths but were replayed messages;
the new module traces execute inside this worker.

The scoped source classifier examined 27 theorems and reported no
conditional-form finding. The PLAIN block passes the repository's validator
and its SVG parses as XML. Dashboard YAML lint reports 499/499 valid,
zero errors and 26 existing warnings. The scholarly helper's six self-test
suites and reference-enrichment helper's 20 tests passed. Its offline
untitled-reference advisory reported 56 existing probable misgrafts; these
were not resolved or treated as a clean audit. The audit's incidental local
generated report was restored to the base, leaving only claimed paths dirty.

Build 01 failed on the energy-factorization tactic and a division-inequality
rewrite; its failure and the guards' rejection of the failed proof terms are
preserved. Build 02 passed the physics module.
Build 03 passed both modules. Build 04 added and checked the joint
nondegeneracy witness. Build 05 passed the full worker build. Exact source and evidence hashes are recorded in
`scoped-checks.json` and `validation.json`; retained build evidence is indexed
by `build-evidence.json`. Full logs are losslessly gzip-compressed; duplicate
console captures map to the same archive where byte-identical. Plain text
excerpts are navigation aids, not replacements for the full archived evidence.

Parent review and a second independent fractional-charge-worker review passed
against the exact source hashes in `review.json` before signing. They checked
the primary derivation, sign conventions, assumptions, inversion, controls
and preservation of the old validation content; no actionable finding remained.
The registry records the exact signed/pushed submission SHA and its committed
evidence. Integration, full root build, canonical regeneration and publication
belong to the named integrator; none is claimed by this worker.
