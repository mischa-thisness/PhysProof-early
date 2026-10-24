# A locally finite random counting measure on Minkowski coordinates

Author: Codex Poisson locally finite worker. Assigned session: 1014.
Task: `poisson-minkowski-locally-finite-2026-10-23`.
Reviewed predecessor: `poisson-minkowski-covariance-2026-10-23` at exact commit
`5d371c799340a85c3dee97712aaad9a555e2a1ca`. The coordinator explicitly approved
this dependent base and the one-source/META scope. The registry supplies the
fixed signed submission SHA without a self-referential hash in this document.

The new source constructs a genuine infinite-volume random measure on
`EuclideanSpace ℝ (Fin 4)`. It is measurable for the Giry evaluation sigma-algebra,
is locally finite for every realization, and assigns every compact region a
natural-number count. Compact counts are integrable and their expectation is
exactly nonnegative density times actual Lebesgue four-volume. The expectation
and integrability are also transported to the measure-valued pushforward law.
At strictly positive density, the event of exactly one point in shell zero and
exactly one point in shell one has positive probability.

## Construction and mathematical content

`PoissonMinkowskiLocallyFinite.lean` defines half-open shells
`n ≤ ‖x‖ < n + 1`. Norm continuity gives measurability, natural-floor bounds
prove coverage, and the defining inequalities prove pairwise disjointness.
Each shell has positive volume because it contains a nonempty open annulus,
with a point of norm `n + 1/2`. Each has finite volume by containment in a
compact closed ball. No covering, positivity, disjointness or local-finiteness
condition is inserted as an assumption.

`shellVolume` is the comap of actual Lebesgue measure by the shell subtype
inclusion. Its total mass equals ambient shell volume; its regional mass equals
ambient volume of the region intersected with the shell. Proved nonzero and
finite measure instances allow `finiteVolumeLaw` to normalize it legitimately.
The ambient infinite volume is never treated as a probability measure.

`ShellSample n` contains a natural cutoff and a sequence of positions in the
actual shell subtype. `samplingLaw` is Mathlib's actual independent infinite
product of those finite-volume laws. `shells_independent` is proved from that
product construction. `sampleMeasure` is the countable sum of the finite Dirac
counting measures mapped from shell subtypes into spacetime. It retains all
multiplicities. The countable sum is a genuine countably additive measure;
measurability follows from measurable evaluations and ENNReal sums.

A bounded region has a natural radius cutoff. Shell contributions beyond that
cutoff are exactly zero for every sample, because positions carry their shell
membership in their type. Its measure therefore equals a finite sum of finite
measures. This proves finiteness on compact sets, hence local finiteness on the
actual locally compact Euclidean coordinate space. The finite indicator-card
formula proves each compact mass is a natural number. There is no substitution
of sigma-finiteness for local finiteness and no merely AE support argument.

Each shell's regional count is integrable under the full product by its actual
coordinate marginal and the already proved finite-volume count theorem.
The compact observable is a finite sum of those integrable functions. Its
expectation is computed from the marginal integrals, then the finite disjoint
partition reconstructs the region's Lebesgue volume. The argument needs no
exchange of an infinite Bochner sum and integral. `Measure.real` is used only
after the actual region mass has been proved finite, so its value at infinity
is not a route around integrability or finiteness. Integrability is separately
proved under the actual pushforward law before the transported expectation.

`sampleMeasure_shell` proves pointwise that a shell's evaluation is its own
sample size; all other shells contribute zero by disjointness. The positive
two-shell control uses the true finite-coordinate cylinder formula for the
independent product and the positive Poisson singleton probability at each
positive shell rate. An inline zero-density compact expectation is included.

## Preserved scope and remaining obligations

All prior sources and theorem signatures are unchanged. The new file directly
imports the reviewed covariance module and the Mathlib norm-surjectivity API.
No root import, catalogue, global lifecycle file, foreign Lean 4.36 checkout,
opaque sprinkling declaration or permanent admission was modified.
No existing axiom is retired by this construction.

The auxiliary radial partition uses a Euclidean norm on actual Minkowski
coordinates. This file does not claim that its partition is Lorentz invariant.
Full arbitrary-region Poisson laws, partition independence, global Lorentz
covariance, simplicity and causal-order properties remain separate obligations.
The existing finite-volume covariance and noncollision results retain their
own hypotheses and are not silently promoted to infinite-volume conclusions.
The measure-valued law lives on `Measure Spacetime`; the pointwise local-finiteness
theorem does not assert measurability of an uncountable global simplicity event.

The old `LorentzianManifold.volume` is only a nonnegative real-valued set function,
without a supplied measurable space or countable-additivity law. `Sprinkling`
is a deterministic finite skeleton. The opaque expected-count proposition
cannot be identified with this constructed stochastic model merely by naming.
Those target-interface obligations are preserved. The fresh read-only attempt
query for `sprinklingExpectedCount` reported no recorded attempts. New local
construction/elaboration attempts are retained here rather than mutating the
integrator's global attempt catalogue.

## Validation and worker provenance

The final two-thread, no-emission wrapper check passed **8315 jobs**. The new
module took **48 seconds**, with **zero new-module warnings**. All **11** named
standard-only kernel guards passed. Four printed transitive dependency lists
(local finiteness, natural compact counts, compact expectation, positive
two-shell event) contain only `propext`, `Classical.choice`, and `Quot.sound`.
This certifies those declarations, not every imported declaration.

Nine scoped honesty scans report zero findings. Their heuristic limitations,
external-symbol exclusions and data-alias exclusions are retained in
`honesty.json`. `validation.json` binds the source hash/blob, toolchain, Mathlib,
manifest, preserved predecessor hashes, exact command, result and raw-log hashes.
`validated-output.log` contains actual final axiom output; initial elaboration
failures remain in `failed-elaboration.log`. Three attempts are recorded:
namespace repair, finite-sum/coercion/API repairs, then all endpoints passing.
No stated hypothesis or conclusion was weakened during those repairs.

The managed worktree tool's first exact-SHA lookup failed before creation.
Retrying with the existing worker branch completed; its resulting HEAD was
verified equal to the approved exact SHA before claiming or writing. The fresh
atomic claim covers only this new source and META directory. Token-bearing
owner state is private outside tracked paths; the tracked claim is sanitized.
The private writable `.lake` was reflinked from the clean completed covariance
worker at that same SHA. Config/source identity and distinct artifact inodes
were checked. The donor was not modified and no unexpected dependency rebuild
occurred. The cache receipt names the donor and checks.

This is a targeted incremental local check, not an independent clean replay,
full integration check or publication. Normal hooks and signing are retained.
The coordinator owns root imports, integration, full validation and lifecycle.

## Authored reflection for the coordinator

Putting positions in shell subtypes moved local finiteness from a probability
support argument into a pointwise geometric theorem. The resulting advantage
is specific: every compact count reduces to finitely many already integrable
observables. It does not settle the distributional invariance of the complete
random measure. In plain language, each bounded viewing window sees finitely
many bands, each carrying a finite cloud; moving or deforming the window still
requires a separate proof that the full statistical law is unchanged.
Confidence in this explanation: 95/100. The analogy does not cover global
covariance, noncollision or causal structure.
