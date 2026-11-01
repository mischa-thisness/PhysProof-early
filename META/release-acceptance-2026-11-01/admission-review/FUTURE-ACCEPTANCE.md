# Future acceptance recipe — not executed

This recipe targets exact source
`4f5c5ada31397ffb2759011d7d7f790deed67be8`. For any later source commit, rebind
the source review, preparation and explicit attestation to that commit; do not
rewrite the old outputs. The recipe's admission arguments were checked against
the exact landed argparse definition without executing the validator.

The owner must provide these variables explicitly:

- `RELEASE_ROOT`: a clean, complete disposable checkout obtained through the
  approved public URL, at the exact source commit, with no preexisting `.lake`
  before preparation. This sparse source-review worktree does not qualify.
- `EVIDENCE_ROOT`: a new absolute output directory disjoint from the checkout
  in both containment directions. Keep it and the original checkout after CI.
- `LEAN_PREFIX`: the exact installed Lean 4.36.0-rc2 toolchain prefix whose bytes
  match the retained kernel receipt. Do not substitute an ambient toolchain.
- `ADMISSION_JSON`: a new absolute file outside both checkout and evidence
  bundle. Its parent directory must already exist.

Resolve disk space and the shared heavy-job schedule before the preparation
stage. Preserve public-only clone commands/logs and relevant isolated Git
configuration from the start; do not fabricate them retrospectively. Do not use
private fetches or a local cached clone and describe it as public bootstrap.

Run the source-bound preparation from the disposable checkout:

```sh
cd "$RELEASE_ROOT"
python3 -B scripts/verify-checkout.py \
  --output "$EVIDENCE_ROOT" \
  --kernel-manifest verification/selected-theorems.json \
  --proof-evidence
```

The successful preparation outcome is **raw exit 3**, `passed=true`,
`overall_status=review_required`, and `publication_admitted=false`, with no
errors. Keep that original status and receipt. Failure or unknown state must not
be converted into a prepared result. This stage runs the actual build, selected
checkers, compiled controls, census, declaration export and ordinary replay; it
was not run by this review.

Before admission:

1. Preserve all externally retained reports, raw exports, commands, logs and
   receipt hashes. Inspect `changed_tracked_inputs` and `untracked_after` in the
   preparation receipt. In that disposable checkout only, restore the reviewed
   generated-report changes needed to recover exact HEAD cleanliness. Do not
   use blanket resets or change proof inputs, dependencies or compiled artifacts.
   Resolve any unexpected source/configuration change as a failed attempt.
2. Retain the original checkout path and measured `.lake` artifacts. The current
   consumer cannot reconstruct these from `verification.tar.gz`. Do not move the
   checkout or edit absolute paths in receipts to make validation pass.
3. Supply real `public-clone-provenance.json` and its retained clone log inside
   the evidence bundle. They must describe the approved HTTPS URL, the exact
   commit/tree and checkout-receipt hash, public-only retrieval, isolated Git
   configuration and absence of private fetches. The reviewer must identify the
   actual observation; local public retrieval does not itself prove off-LAN CI.
4. Supply real `review.json` in the evidence bundle. It must use schema 1 and
   kind `proof-release-review`, bind the exact commit/tree, contract report and
   selected manifest, endorse all required evidence hashes, and record explicit
   execution review plus a reasoned semantic decision for each required name.
   The consumer derives required names from the selected manifest and any
   comparison `public_review_candidates`. An unchanged structural result is not
   automatic semantic approval. Empirical status remains `not_established` or
   `not_applicable`; this interface does not certify empirical evidence.

After those conditions hold, the admission command is:

```sh
python3 -B "$RELEASE_ROOT/scripts/validate-proof-release.py" \
  --root "$RELEASE_ROOT" \
  --bundle "$EVIDENCE_ROOT" \
  --toolchain-root "$LEAN_PREFIX" \
  --bubblewrap /usr/bin/bwrap \
  --manifest verification/selected-theorems.json \
  --kernel-receipt selected-kernels/receipt.json \
  --census census/.axiom-closure-census.json \
  --pure-census census/.axiom-closure-pure.json \
  --contracts declarations/report.json \
  --review review.json \
  --claim release \
  --checkout-receipt receipt.json \
  --envcheck-receipt envcheck/coverage.json \
  --envcheck-result envcheck/result.txt \
  --envcheck-log ordinary-envcheck.log \
  --public-provenance public-clone-provenance.json \
  --public-url https://git.sr.ht/~thisness-us/PhysProof-alpha \
  --output "$ADMISSION_JSON"
```

Require exit 0, `passed=true`, `claim=release`, no errors, and the exact expected
source commit/tree in the output. Preserve the result and its checked-input
inventory without editing older artifacts. A failed result remains a separate
immutable attempt. The consumer performs offline consistency admission; it does
not independently authenticate execution origins or run fresh kernel checkers.
The named integrator still owns the final publication decision and freshness
gate. Nothing in this recipe manufactures approval or authorizes deployment.
