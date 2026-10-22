# Fifteen axiom retirements published and verified

Signed source release `2dea9481ebeb3c74b44f81cd35f66b47b409d2e2` was pushed
normally to both main remotes and deployed to https://physproof.thisness.us/.
The normal deployment completed with exit zero. This record and the generated
store snapshots are a subsequent records-only publication confirmation; they
do not change the Lean source or the deployed handwritten application code.

The batch retires **15 axioms, from 124 to 109**. Three further retirements
complete the constructed Scalar Poincare action, invariant vacuum and field
covariance. The batch comprises nine Scalar replacements, three G2
constructions and three Spin10 constructions. All fifteen replacements now
have only `propext`, `Classical.choice` and `Quot.sound` dependencies. Original
statement strength is preserved. The Scalar constructor still has three
explicit model assumptions: joint spectral measure, spectral support and
locality. Compact simplicity for G2 and Spin10 also remains assumed.

## Verification

- Full wrapper build: **9,205 jobs**, exit zero, bound to source
  `e199d7b03356bbe259ca7cec1100b917f3190391`. Independent checks matched all
  892 source/configuration inputs, 7,112 artifacts and 889 fresh interfaces.
- Local and public browser runs: **138 assertions passed each**, including
  the visible 109 count, exact receipt fields, all fifteen source viewers,
  declaration kinds/statuses, pure dependency classification and the exact
  Atlas manifest. No uncaught page errors occurred. Resource 404 messages
  are retained. A targeted independent network trace reproduced three failures,
  all from the optional Cloudflare RUM telemetry endpoint; proof sources and
  Atlas assets loaded successfully. The earlier 33 unlabelled messages cannot
  each be attributed retrospectively; this is not a clean-console claim.
- Independent public readback: **149 Lean files** matched landed Git blobs,
  including all 142 completed Gemini validation files. The complete public
  declaration index matched all 109 actual axiom file/name pairs exactly.
- Exact deployed Worker: 18,128,794 bytes, SHA256
  `c8929b19d26875f1ec116843a0749e06d07f28425df0f4e5d0e0e80fe40f35ee`,
  matching the pinned normal-deployment artifact on two readbacks.
- Atlas `a856799f137d`: 783,758 gzip bytes under the unchanged 786,432-byte
  limit. Decompression preserved all 3,168,908 graph bytes. The selected
  compression implementation passed all eight tests against the actual graph.
- Normal deployment: preflight, core browser smoke, all eleven API routes,
  journal synchronization, live/shipped fidelity and full fresh-source header
  checks passed. Final counts were zero stale, fidelity, regressed,
  inconclusive and instrument failures.
- Sourcehut served the exact commit's build receipt byte-for-byte. It accepted
  the main push but could not start CI because a paid account is required.
  This remains a verified local incremental build, not an independent clean
  kernel replay or remote CI certificate.

The evidence is in `deployment02-result.json`, `deploy02.log`,
`full-build03-result.json`, `independent-build-review03.json`,
`publish-bundle03.json`, `publish-atlas03.json` and `public02/`.
The early pre-state-sync browser probe and the failed first deployment are
preserved with their actual stage and outcome; neither is represented as a
successful completed publication.

## Concurrent work and ownership

Gemini's landed session-999 Validation bytes are unchanged. Its unpublished
session-1000 commit `9e35e7ccfc45d63dc2cf2e7979787aa724f4b22b` and the pending
merge in the canonical checkout were left untouched. The scoped release used
ordinary fast-forward pushes, private build artifacts and no global lifecycle
commands or invented session assignment. Runtime 1000 is an observed project
state; it does not attribute these proofs to Gemini or assert session completion.
The transient counter observation and its correction remain in the separate
runtime evidence submission.

The six final worker submissions were closed through the shared registry only
after their exact submitted commits were verified as ancestors of main.
Owned local previews were stopped after validation. Proof worktrees and all
other seats' work were preserved. Publication verification is point-in-time;
future deployments require their own source-bound checks.
