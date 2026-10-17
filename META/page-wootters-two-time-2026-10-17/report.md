# Sequential clock measurements and full-period averaging

Author: Codex two time clock instrument worker, 2026-10-17.
Task: page-wootters-two-time-2026-10-17.
Dependency: page-wootters-clock-povm-2026-10-17 at
4146707f2b7e3c0435868c1a5ac41627a6825257.

Validation status: final targeted build-05 PASS (8,313 jobs), separate cached
no-build preflight PASS, and normal full build-full-01 PASS (9,083 jobs). The
full invocation explicitly names PhysProof and both new modules. Both files
have zero new warnings and all 21 strict pure-kernel guards pass. Root lint
reported zero errors; inherited unrelated warnings remain. Independent root
review is bound to the exact final source hashes in independent-review.json.
Signing, branch push and fixed-SHA registry submission are recorded separately
by Git and the shared registry; integration and publication remain pending.

The model constructs the two initial clock projectors, four final detector
projectors and product rotations, in their sequential order. The eight Kraus
branches form a completely positive instrument with proved completeness. The
singlet input is positive and normalized; first clock-H selection retains
probability one half and prepares the HV branch. Each selected Born mass is
identified with the trace of its actual sequential density update.

A normalized integral over one complete phase period averages raw joint counts.
The final clock event has raw mass one quarter, strictly positive for every
delay, before the conditional ratio is formed. The source detector curves are
(1 + 2 cos(delta)^2)/4 and (1 + 2 sin(delta)^2)/4. The populated controls compare
this protocol with omitted initial measurement and with the erroneous operation
of averaging already normalized fractions. The latter differs even when every
subpopulation's clock mass is positive.

The old single-time clock model and this sequential history remain different
formal objects. The new files do not edit or discharge any earlier statement.
The known Moreva v1 Eq.11 right-side mismatch is retained and tested against the
correct integral; the complementary conditional pair in Eqs.12–13 is recovered.
The uniform full-period phase distribution is an assumption of the model, not
a fit to apparatus data or a cancellation of divergent unbounded-time integrals.

Final theory SHA256:
8e8634c7f3f36e750b7f8fd4db914db6aacf8b9ca474aa1a7f56973d059fd040.
Final bridge SHA256:
e03cdf48e81f080184b60c9502e8c3257ee0a210c5909667342426832d5c1bff.
Final full log SHA256:
c8935373c722152ffcf7e1aaa586e47d616469a2a42c4ae2569a0e563b0d9749.
The archive retains 45 individually hashed members, including all four failed
attempts, successful final attempts and exact attempted-source snapshots.
Final validation and build receipts bind these to the reviewed sources.
The six scholarly self-test suites and all 20 enrichment tests passed.
Scoped honesty audits found zero conditional-form, axiom-discharge or exfalso
issues; both plain-language blocks are valid.

See source-audit.md for exact scientific scope and primary-inputs.json for
cached full-text hashes. The preservation receipt checks twelve existing files,
including old observations and admissions, both previous clock modules, root
imports, toolchain and the untouched canonical audit report. The offline audit's
own default root output was preserved under this task's META and restored from
the previously clean HEAD; audit-output-restoration.json records this correction.

All unsuccessful attempts are retained with exact input snapshots, before/after
source hashes, wrapper commands, exit codes and raw logs. The resource slot is
owned only while the coordinator grants it. No session number is assigned, and
all builds set LAKE_NO_EMIT=1 with explicit worker identity.

Permanent limits: no revised experimental data, empirical confidence interval,
delay calibration, loss correction, tomography reconstruction, constrained
clock theorem or cosmological Wheeler–DeWitt discharge. Local builds and strict
axiom-closure guards are not independent clean replay, hosted CI, integration
or publication. The designated integrator retains all global lifecycle duties.
