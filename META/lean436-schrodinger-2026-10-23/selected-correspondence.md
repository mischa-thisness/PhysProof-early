# Selected-certificate source correspondence

`selected-correspondence.py` compares the unchanged selected input closure with a later exact commit. It never changes the certificate's original source identity, `e4036e68416bb19ebc35301af2ab526afba8c4c0`, and never represents correspondence as a new verification run or a whole-project result.

The checked inputs are the four selected module files plus `AssertPureKernel.lean`, nine explicit manifest/pin/build/verifier files, all ten dependency revisions and Git trees with clean source checks, and installed Lean/exporter/checker binaries. The same source bytes must occur in the original Git commit, both current checkouts, the later Git commit and the certificate's actual fresh private rebuild. Recursive project imports must still yield exactly these five files.

While the certificate is running, a receipt explicitly says `certificate.passed: false`, retains the selected source declaration headers, and leaves `type_export_identity` null. `selected-correspondence-f040-pending-v2.json` is the current pending observation. The earlier pending observation predates stronger retained-log validation; neither claims a successful certificate.

After certification completes, rerun with a new output path and `--require-certificate-pass`. This additionally binds the unchanged original receipt, retained export SHA and exact theorem declaration/type-DAG references, all three successful stages, retained stage-log hashes and all six checker acceptances. Compiler/checker binary hashes are compared with the original receipt. The full runtime/standard-library trust snapshot remains in that original certificate; this script does not claim a new runtime rebuild or whole-project certification.

Example (substitute the final commit and a new evidence output path):

```sh
PYTHONDONTWRITEBYTECODE=1 python3 META/lean436-schrodinger-2026-10-23/selected-correspondence.py \
  --certificate-root /home/mischa/.codex/worktrees/lean436-selected-cert/PhysProof \
  --certificate-output /home/mischa/.codex/verification/lean436-selected-e4036e6-2026-10-24 \
  --comparison-root /home/mischa/.codex/worktrees/lean436-combined/PhysProof \
  --comparison-commit FINAL_COMMIT \
  --require-certificate-pass \
  --output META/lean436-schrodinger-2026-10-23/selected-correspondence-FINAL_COMMIT.json
```

The comparison checkout must be at that exact commit. Unrelated dirty source is disclosed and does not invalidate the five-file correspondence; any selected source/config difference does. Output uses exclusive creation, preserving earlier receipts. The checker reads the certificate and compared checkouts without changing them; only the explicitly supplied new output file is written. `selected-correspondence-negative-checks.json` records rejection of a mismatched comparison commit and a request to claim pending certification as passed. The completed-certificate branch must still be exercised against the actual final certificate.
