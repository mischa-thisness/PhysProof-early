# Independent source review — A3 geometry

Verdict: **PASS**.

Reviewer: Codex root coordinator (`/root`), distinct from the implementing worker.

Reviewed source: `PhysProof/Physics/QFT/Constructive/WilsonReflectedRectangle.lean`.

Exact SHA-256: `d1758a2f4cdf11545e2e9f8136be3da3a8fca60c6eb2af20438d7ee33ec84afe`.

The reviewer read the full source and final guard/build output. The review confirmed that the ordered staple product is a conjugate of the inverse of the actual existing rectangle; the loop and action definitions are preserved; translation uses the same full Gibbs law; locality has the exact height-at-most-two boundary with a height-three negative control; and the direction/length swap retains the same plaquette set. No repair was requested.

This was independent source and evidence review. The reviewer did not claim independent compiler execution. The worker's complete 3379-job targeted wrapper build and exact source fingerprint are recorded in `validation.json` and `attempt-08.log` with its full compressed companion.
