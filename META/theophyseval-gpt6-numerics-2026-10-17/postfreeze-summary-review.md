# Independent post-freeze summary review

GPT-6-Astra, separate Codex subagent review of the fixed source-audit commit
`20eab7b7c7e0d8b80063a0c0cbf5268e7cddd0a6`.

No current row-mapping, scalar, aggregation, denominator or manual-status
contradiction was found. The accompanying script independently joins all
100 stage rows to the frozen identity map and raw export, verifies all 94
per-trial freeze-manifest hashes, checks sealed declared task names and input
digests, and recomputes every Harbor task mean from its stage rewards.
It checks that feedback collection follows the final seal and that each
recorded solver phase ends before that seal.

Both tracks have 47 raw stage points out of 50. The equally weighted Harbor
task total is 44 out of 47 because the four passing DFT stages form one task.
The numerical-reference failures are A1a and A1d. A1b is a zero-sentinel
rejection: its sealed answer hash equals the SHA-256 of the already-disclosed
bytes `0\n`. This hash corroboration opens no answer body. The original
collector's `manual_review_pending` and null accepted score remain preserved;
the later audit classification is an additional interpretation, not a
retroactive rewrite or a human adjudication. The CTRF interpretation is taken
from the signed source audit, not independently reread in this review.

The exact committed portable checker passes its 17 checks. Four adversarial
mutations are nevertheless accepted: changing an independent synthetic
control's outcome, changing an aggregate automatic-pass count, swapping two
row pass/fail classifications while retaining their raw scalars, and replacing
an instruction digest with a different well-formed digest. The first three
can be rejected through internal consistency checks. The last requires an
external identity binding or a pinned report digest. These are limitations of
the portable checker, not errors observed in the fixed report. They were
reported to its owner for an append-only correction. The receipt deliberately
retains this original failed negative-control evidence.

The review reads only safe signed report/scripts, the frozen identity map,
scalar outcome export, seal, task-name manifest and per-trial freeze metadata.
It does not read graders, reference values, solver trajectories, answer bodies
or artifact bodies, and does not rerun official solvers or graders. Counting
1,516 artifact metadata entries is distinct from independently rehashing those
artifact bodies; that latter claim belongs to the signed source audit.

Raw reference agreement is not independent reproduction of the physics.
The parent reports successful connected search calls in the purportedly
isolated track; this review does not recount those calls and does not endorse
a closed-book score. The separate trajectory/integrity audit determines
conditions under which the raw grades may be interpreted.

Reproduce with `review_postfreeze_summary.py --help`, providing the fixed
source repository/commit, root receipt directory, frozen identity-map file,
private scratch directory, and an explicit output receipt path. No network
or official job directory is required. The resulting receipt binds all input
digests and this review script. The source report and earlier validation
records remain unchanged.

## Portable-checker correction

The independent review was repeated against signed source-worker followup
`fde6224a0692627aaca22e8c0006832b8db0b09d`. The report remains byte-identical.
The revised verifier recomputes row-derived aggregate fields, relates each
automatic status and collector score to its raw reward, enforces all 17
synthetic control names/outcomes, and binds a fixed reviewed identity projection.
All four original mutation probes are now rejected, and the unchanged report
passes all 34 portable checks (including 21 mutation controls). The independent
100-row/freeze-manifest review also passes again. Evidence is appended as
`postfreeze-summary-review-followup.json`; the original accepted-mutation
receipt is preserved. The projection hash guards this reviewed report's source
identities; it does not substitute for hashing private source bytes.
