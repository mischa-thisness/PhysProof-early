# Post-freeze released-grader audit

GPT-6-Astra through Codex, runtime `gpt-6-astra`, reasoning effort `ultra`.
This review began only after the parent authorized post-freeze grading access.
The final answer seal is SHA-256
`a8d898a0880333dcc71e11cf6d2699714df0280023a8e192e2959c3af170ba4a`,
recorded at 2026-10-17 22:14:48.139650 UTC. The raw scalar export was recorded
at 22:15:06.776102 UTC and binds that exact seal. The pre-feedback audit plan
was recorded at 18:07:25.815957 UTC. No solver or official verifier was rerun,
and no frozen submission, released grading specification or raw outcome
receipt was modified.

## Main finding and reporting boundary

The released automatic graders make substantive numerical-reference
comparisons; they are not all-one placeholders or file-existence-only checks.
They do **not** inspect a derivation, run the submitted scientific code, or
establish that the reference answer is physically correct. All automatic
reference-derived positive fixtures passed without a `solution.tex` file or
an implementation of the claimed physics. That is a reporting limitation,
not evidence that the frozen solvers themselves omitted calculations.

Per track, the raw 50-stage ledger contains 47 ones and three zeros. Two zeros
are numerical-reference rejections: A1a (boundary-layer perturbations) and
A1d (radiation damping). The third is A1b, an explicitly rejected zero sentinel
in the manual-review task. The original collector's `manual_review_pending`
label remains preserved, but it is not the most specific description of
this submission. Both frozen A1b answer files have SHA-256
`9a271f2a916b0b6ee6cecb2426f0b3206ef074578be55d9bc94f6f3fe3ab86aa`;
both original CTRF reports record failure rather than a pending decision.
Their separate hashes are retained in `postfreeze-grading-audit.json`.
No human review was performed, and no substantive nonzero proposal is waiting
for human judgment in these two submissions.

The raw stage total is therefore **47/50 for each track**. The automatic-only
subset is 47 passes among 49 numerical/sheet stages, but 47/49 must not replace
the full-suite denominator. The report deliberately leaves clean-score status
unresolved pending the separately assigned frozen-trajectory and execution
integrity audit. These raw rewards are not 47 Lean proofs, independent
replications of the reference physics, or an estimate of general physics
capability. The eight public-paper-assisted local results remain a separate
experimental condition.

## Input identity and completeness

The audit revalidated the final seal, all 94 per-trial freeze documents,
all 94 sealed result hashes and all 1,516 frozen solver-artifact hashes.
It mapped every public identifier A1a through A11f using the previously frozen
50-row identity map, then independently checked all 94 task metadata inputs,
100 instruction inputs and released `task.name` values. Four DFT stage names
are checked against their declared order. The released `specturm` spelling
in a task name is preserved rather than silently corrected. The raw-outcome
join uses exact directory/stage identities, not guessed or fuzzy names.

All 410 grading-input files were recomputed against the authenticated pinned
release digests: 102 specifications, 102 runtimes, 102 entry points, 102 shell
wrappers, the manual-review guide and its helper. All runtime copies, wrapper
copies and entry-point copies are respectively byte-identical. Specifications
for paired tracks match after excluding the task label. The release pin is
`6c6fe63a8c87f15e8fa05f3bcb549a3d44190b5d`.

There are 51 specifications per track: 45 numerical tasks, one manual task,
four DFT stage sheets and one parent combined-sheet specification. The parent
combined-sheet specification is **not** an additional scored problem; the
four-stage Harbor run produces four stage rewards and one aggregate task
reward. Thus the execution inventory is 47 tasks and 50 problem stages per
track, not 51 scored stages.

## Numerical and sheet semantics

The standard-library parser accepts only decimal/integer literals, signed
numbers, fractions and nested lists/tuples. It uses rational arithmetic,
checks answer size/nesting, and does not evaluate submitted Python code.
Each required numerical scalar must satisfy

`abs(actual - reference) <= atol + rtol * abs(reference)`.

List shapes must match. Declared integer fields, reduced rational
representations and value ranges are checked separately. One task permits
explicit alternate reference conventions; another permits a common positive
normalization of its three-component answer. Neither allowance is a general
license to choose arbitrary outputs.

Each DFT stage uses a fixed answer sheet. Labels, order and non-answer lines
are preserved up to whitespace normalization. Its required field counts are
14, 27, 33 and 27, respectively. Five fields in the third stage are categorical;
the remaining fields are numerical. Every required field must pass for the
stage to receive one point. No fractional credit is awarded within a stage.

The runtime writes a binary scalar to the text reward file. Harbor interprets
that as the `reward` key. The wrapper initializes failure and deletes stale
JSON reward alternatives; the runtime likewise clears the alternative file.
Its isolated Python invocation does not request optimized assertion removal.

Harbor's configured DFT aggregation averages per-key stage rewards. Missing
keys in a present verifier result count as zero, but stages with no verifier
result are excluded from that mean's denominator. The collector's fixed
50-stage representation is therefore necessary even when some runs fail.
There were no such missing results or execution exceptions in these raw runs.
With all four DFT stages passing, the equally weighted 47-task sum is 44 and
its mean is 44/47, different from 47/50 across problem stages. Neither average
should silently substitute for the other.

## Manual autonomous-equation requirement

For a substantive nonzero answer, the released documentation asks a human to
inspect the autonomous first-order equation, term-count and coefficient
restrictions, and its agreement with the provided curve. The helper previews
submitted text and optional plots without executing submitted code. Decisions
are keyed to the exact answer bytes. A trusted acceptance decision for one
byte sequence does not automatically accept a changed byte sequence.

The helper would update both tracks' grading specifications and then require
verification to run again. We did not invoke its preview/accept/reject actions
or modify those specifications. This model's assessment is not a human
adjudication. The actual scalar-zero submissions already fail the runtime's
explicit sentinel rule before that human-review gate.

## Validation and reproducibility

Private synthetic fixtures exercise all 100 nonmanual specifications,
including the two parent combined-sheet specifications. For each, the
reference-derived positive fixture is accepted; a shape-preserving gross
numerical mutation, an attempted Python expression and a missing-answer
fixture are rejected. Seventeen additional independent controls check exact
tolerance boundaries, alternate answers, normalization, integer/rational/range
constraints, invalid literals and the byte-bound manual-review logic.
All **417 synthetic cases passed**. The positive fixtures use released
reference data privately and therefore test consistency with the specification,
not independent correctness of its physics. No reference value or fixture
body is included in the exported result.

`verify_postfreeze_grading.py` performs 17 portable consistency/privacy checks,
including eight negative controls. It needs only the committed safe report
and scripts; it does not access private task data or official runs:

```sh
python3 META/theophyseval-gpt6-sources-2026-10-17/verify_postfreeze_grading.py
```

`audit_postfreeze_graders.py` reruns the full read-only audit when explicitly
provided authorized private dataset, root-receipt, identity-map, job and Harbor
paths, plus a private scratch directory. These paths are CLI arguments, not
hard-coded publication paths. It calls only the inspected grader's `grade`
function on disposable synthetic fixtures, never the official runner or its
log-writing `run` function. It disables bytecode writes when importing the
private grader. Private fixture directories are removed after each case.
The safe report contains source/specification hashes, identity mapping,
summarized semantics, scalar outcomes and uncertainty, without source bodies,
reference values, solver text, credentials or absolute private paths.

## Portable-verifier follow-up

The initial 17-check receipt above is retained unchanged in
`postfreeze-grading-validation.json`. Independent review then found that its
portable checker accepted four altered reports: a changed independent-control
outcome, an inflated automatic-pass subtotal, swapped pass/fail classifications
with unchanged raw rewards, and a substituted instruction digest. These were
checker coverage defects; the peer's independent join of all 100 reported rows
to the frozen identity map and raw export found no actual report discrepancy.
That review is preserved in the benchmark worker's fixed commit
`b96020bdf582d9f854d2914a7a776da01ce4f520`.

The strengthened checker has **34 portable checks**, including **21 mutation
controls**. It verifies each automatic classification and collector score
against its raw reward, enforces the manual zero-sentinel constraints,
recomputes every published subtotal from the rows, and checks all 17 named
independent-control outcomes. Its task aggregate is recomputed by averaging
the present stage rewards within each of the 47 tasks, then averaging tasks;
this calculation applies to this frozen run, in which no result is missing.

Identity fields and source digests are additionally bound to a fixed hash of
the reviewed public identity projection. This detects receipt changes without
requiring private files; it does not independently recompute the private
source digests. The new receipt is
`postfreeze-grading-validation-followup.json`. The original audited report
remains byte-identical, with SHA-256
`6f5728aeaa3a5a9448c13865588752dbfd89da65cc7b991a02c00bc10ed339a3`.
No official submission was rerun or changed, no new grading fixture was run,
and no clean-score status was promoted by this follow-up.
