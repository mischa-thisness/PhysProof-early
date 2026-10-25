# Actual Lorentz-frame clustering and a common-collar obstruction

The new leaf transports the earned free-scalar bounded-box covariance estimate through every simultaneous public Poincare transformation. Its coefficient is formed from actual local operators in the transformed regions, using the actual algebra embedding, conjugation action and vacuum state. Vacuum invariance identifies it with the preceding spatial coefficient. Unitary conjugation preserves the actual operator norms, so the same fixed prefactor exp(8 pi m) and rate 2 pi m apply for every frame. The complex coefficient tends to zero as L tends to positive infinity.

The geometry is earned separately. The public affine map preserves Lorentz squares of differences, maps bounded regions to bounded regions, and transports the box collar of radius L-4 along its transformed unit-timelike time axis. This makes the geometry and the actual local algebra action refer to the same public transformation.

A genuine centered compact local observable supplies positive variance, nonscalarity and a nonzero star correlation at L=0 in every simultaneous frame, together with the exponential bound and decay at infinity. No claim that separated cross coefficients are nonzero is needed or made.

## Positive and negative geometry controls

The two explicit points q+ = (3/4,5/4,0,0) and q- = (-3/4,5/4,0,0) have Lorentz square one in the (-,+,+,+) convention. They satisfy the original invariant all-pairs separation premises relative to the singleton origin at d=1. For every unit timelike u, the two inner products differ by 3u0/2; since |u0| >= 1, one has absolute value at least 3/4. A signed shift of length |t|=3/4 then gives square at most -11/16. Thus no unit timelike direction, including every actual public frame time axis, supplies a common radius-one collar for this two-point set.

This is an obstruction to that geometric proof strategy, not a refutation of HK clustering. The positive singleton control uses u=(5/4,3/4,0,0), orthogonal to q+, giving square 1-t^2 for |t|<1. The explicit rational matrix with 5/4 on the first two diagonal entries and 3/4 off diagonal is proved metric-preserving, determinant one, and future-directed; it maps the standard time and first spatial axes to u and q+.

## Original-axiom audit and actual history

`HKTheory.hasMassGap` in `HaagKastler.lean` requires one positive C before all region pairs, observables and positive invariant distance lower bounds. The current result covers one concrete bounded-box family and all its simultaneous public frames. A general enclosure radius R would change the prefactor to exp((2 pi m)4R), which would not establish that interface. The new negative control rules out a common-timelike-collar shortcut; it leaves the original statement open.

`borchers_wightman_hk_net` returns an opaque HKTheory for arbitrary Wightman input, and `borchers_wightman_hk_gap_transfer` concerns that output for all inputs. No identification of that opaque output with the concrete net is proved here. Session 919's `META/s919-scope/axiom-sweep/qft-axioms/HKTrivialNet.lean` and `NOTES.md` already documented a trivial scalar-net witness that ignores the field; that is historical statement analysis, not a physical retirement.

`os_reconstruction_with_mass_gap_and_nontriviality_axiom` in `Reconstruction.lean` demands an arbitrary-input nontrivial gapped Wightman theory and an `OSReconstructionTwoPointTie`, including Gram and actual Borel heat matrix elements. Session 919's `OSInputDecorative.lean` documented the collapse of the current all-functions/junk-integral OS gap premise to zero two-point data; using that collapse is not physical reconstruction. Existing `SchwartzTestFunctions.lean` supplies an algebraic reflected-bilinear quotient and translation/symmetry/semigroup structure, but does not tie its B to the given Schwinger functional or earn the input-tied completed complex semigroup/generator and tube reconstruction. The generic OS lane remains explicitly paused.

Read-only attempt-log lookups found no matching catalogued entry for the long HK gap-transfer or OS reconstruction names, and no recorded OSHamiltonian attempt. That is missing catalogue history, not evidence that no work exists: the s919 probes and the present concrete chain are actual prior work. The s919 numerical free-scalar admission description is historical and is not reused as a current count. `freeScalarField_massGap` still takes its spectral-vanishing/nonzero assumptions; the present actual public spectral construction does not identify every opaque canonical spectral datum.

All old axioms, theorem signatures and source files are preserved. No premise is inserted that merely repeats the desired conclusion.

## Validation and evidence grade

Exact reviewed predecessor: `67a6259e172c189d2307971489fd045c2f76c0ef`, the submitted spatial-exponential family. One claimed isolated worktree owns only the new leaf and this META directory; root assigned session 1023. The private cache was independently reflink-copied from that exact predecessor. Every previous tracked Lean source and the four build/configuration files are checked against the original baseline.

All source attempts and raw logs remain in the private attempt directory, with exact hashes, tracked source snapshots and deterministic compressed raw copies retained in this package. The final raw log is also retained uncompressed. The first two attempts repaired affine-metric orientation and finite-vector notation. Attempts 03-10 isolated finite-matrix simplification issues in the explicit boost; the actual covariance and nontrivial controls already checked. No failed attempt is presented as a passing proof and no check was disabled.

The final source-bound wrapper result, strict declaration guards, complete printed closures, eight scoped scans and detailed inherited-warning disclosure are recorded in `validation.json`. Advisory scans are scoped to the new leaf and do not establish whole-import or repository purity. This is a private incremental targeted build using inherited compiled dependencies, not an independent clean replay. All attempts inherit CPU affinity 22-23; LEAN_NUM_THREADS=2 alone is not evidence of an internal thread cap, and affinity is not an exclusive reservation.

The historical predecessor lacks the canonical session 1023 outcome capsule. The owned outcome records this worker; root retains canonical continuity. Source and receipt are frozen for independent review before signed submission. Submission, integration, full canonical validation and publication remain separate stages.

## Final frozen result

Attempt11 passed 8391 jobs in 21.494 seconds. A subsequent docstring-only change explicitly discloses the definitional region-image identity flagged by the construction scanner. The final 399-line source passed attempt12, all 8391 jobs in 23.968 seconds, with 39 active strict declaration guards and seven complete standard-only printed closures. The leaf has zero warnings or errors; all failed finite-matrix simplifier attempts are retained. No elaboration budget or validation option was changed. Detailed inherited diagnostics and scan findings are preserved in the receipt.

Final diagnostics: zero own warnings/errors/PANIC; 1067 inherited warnings, including the unchanged `Reconstruction.lean:2068` admission warning. Seven advisory scans have no findings. The construction scan records only the explicitly disclosed definitional region-image identity; it does not contribute physical or metric content. All 2259 previous Lean files and four baseline build/config files remain unchanged.
