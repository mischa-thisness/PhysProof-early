# Attempted-copy counts and loss selection

This worker extends reviewed predecessor `71421ba110b188b795edb501827ab5ed47bee8de`
(`qd-readout-channel-2026-10-17`). The owned scope is two new Lean modules and
this META directory. No assigned session, lifecycle, main integration or
publication is claimed. Source and validation status are recorded separately.

The mathematical target is a normalized finite experiment with all three raw
outcomes: retained yes, retained no and discard. The recursive product law is
the explicit fresh-iid-copy assumption. The retained-count and no-retained-no
events are defined on that full sample, rather than assuming their final
binomial law. Recurrences lead to the count polynomial and binomial formula.
For Born yes probability p, fixed retention u,v, and D=up+v(1−p),

* Pr(K=k) = choose(N,k) D^k (1−D)^(N−k).
* Pr(K=k and no retained no) = choose(N,k) (up)^k (1−D)^(N−k).
* For D>0 the second mass is the first times (up/D)^k.

The factorization is meaningful even when Pr(K=k)=0, but a conditional ratio
requires positive count mass. The bridge uses 0<D<1 and k≤N. Equal retention
recovers p in the label factor; it does not remove the resource multiplier.
K=0 is vacuous and is excluded from the explicit decision rule.

The fixed five-attempt decision accepts only when K≥3 and every retained label
is yes. Its event mass is derived as the disjoint sum for K=3,4,5. A constructed
all-zero product density has p=1/2. Under equal half retention its acceptance is
51/1024, while u=.9,v=.01 gives 3206871/8000000>2/5 with all raw outcomes positive.
The ideal target with equal half retention has power 1/2, exposing a genuine
attempted-copy cost. Zero retention rejects, rather than counting the empty
retained sample as evidence.

The B witness's represented-biseparable ceiling is c=(5+sqrt(5))/8, not 1/2.
The half-state arithmetic is only a populated control, not a uniform null
guarantee. The actual represented boundary's equal-half-retention pass rate is
(10c³+5c⁴+c⁵)/32>1/4. This explicitly refutes applying the half-state's below-5%
rate to every represented B state. The rejected prospective application is
preserved in the independent protocol addendum; it was not a data correction
or a failed Lean theorem.

Primary source: [Chen et al., arXiv:1808.07388v2](https://arxiv.org/html/1808.07388v2),
Section III/Figure 3 and supplementary apparatus/tomography discussion, reopened
in this batch. The published 729-setting reconstruction and resampling errors
are not measurements of this binary target instrument or its confusion/retention
parameters. A single-photon detection efficiency does not calibrate a global
six-photon target POVM. Fixed-N counts are not an unbounded stopping rule,
and the count factorization alone does not prove a full retained-sequence law.
The copied independent source audit records exact cached-primary hashes.

Preservation is checked against the exact dependency. Existing measurements,
definitions, statements and admissions are byte-preserved. New root imports
remain an integrator action. Failed candidates, actual wrapper logs, exit and
target sidecars are retained per attempt; final source-bound compilation and
independent review are separate evidence grades from physical calibration,
clean replay, hosted CI, integration and publication.

The final targeted attempt11 passes8,362 jobs and26 strict pure-kernel guards. Ten prior failed attempts are preserved with frozen source, actual raw wrapper log, exit/target sidecars and console capture; attempt-summary.json describes their distinct causes, including the warning-cleanup regression in attempt10. The successful source retains one flexible-simp style warning at the clean-zero proof. It is not an admission or failed kernel check. No further source edits are planned.

Final normal full01 passes9,093 jobs with zero root-linter errors and the same26 strict guards. Exact command and frozen hashes are in full-build-receipt.json; independent-review.json binds the final source and verifies all774 inherited Lean files plus root/toolchain against the predecessor. The final package retains12 invocations: ten failed targeted attempts, target11 success, and full01 success. No clean replay, integration, publication or new experimental calibration is claimed.
