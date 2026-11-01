# Integration requirements

This is a worker handoff, not an assertion that canonical publication has passed.
Mischa's November 1 handoff assigns Gemini the unfinished integration lanes.
Gemini owns the selected-theorem manifest,
ordinary-replay wrapper corrections and bounded heavy-job wrapper. Codex owns the
census, declaration-contract controls and standalone receipt admission tool.

## Freeze one source before expensive acceptance

Review and integrate fixed signed submissions in the integrator's isolated
candidate, including the clean mailbox successor rather than the old branch
containing raw mailbox history. Preserve production theorem statements, pins and
permanent admissions. Wire the new tools into the integrator-owned existing CI
and publication path, then freeze the resulting commit before acceptance.

The worker's incremental cache and fixture receipts are local development
evidence. They do not replace validation of the combined source. Keep all new
release evidence outside that checkout so producing evidence does not change the
commit being certified. Retain failed attempts and start a distinct output
directory for a retry.

## Local census and declarations

After the repository wrapper has completed its full build, the new census supports
an external destination without changing canonical stores:

```sh
python3 scripts/axiom-closure-census.py --force --publish-mode \
  --output-dir "$EVIDENCE_DIR/census"
python3 scripts/axiom-closure-census.py --status \
  --output-dir "$EVIDENCE_DIR/census" > "$EVIDENCE_DIR/census-status.json"
python3 scripts/proof-declaration-audit.py export --all-modules \
  --root "$RELEASE_CHECKOUT" \
  --contracts verification/proof-contracts.json \
  --output "$EVIDENCE_DIR/declarations"
```

Set these task-specific variables to explicit absolute paths in the integrator's
shell. A first declaration baseline exits 3 (`review_required`); that is an
explicit review obligation, not a failed kernel or permission to mark it passed.
Exit 1 is a contract violation and exit 2 is unknown/incomplete. A comparison to
an earlier complete snapshot adds `--baseline /absolute/path/snapshot.json`.
Selected snapshots and full-project snapshots are different scopes and cannot be
substituted for each other. Full-project raw data may be large; retain it in the
external artifact bundle with the recorded hashes.

The content census measures the source, toolchain, dependency and existing proof
artifact bytes. It does not prove that those artifacts came from those sources.
The separate source-only selected rebuild establishes that correspondence for
its declared theorem closures.

The November 1 six-lens followup supersedes the earlier owner-wiring proposal.
Use `six-lens-followup/README.md` and its hash-bound patches extracted from the
new signed submission, not mutable files in a worker checkout. The revised
preparation pipeline runs declaration export before one census query and one
forced ordinary replay, copies that census for downstream classification, and
leaves semantic review and release admission explicit. The exact accepted
Gemini dependency is `eec1b41d584939991471d2bfcc40d119d7af1134`: its envcheck
fingerprint/worker/timeout interface is required; the old wrapper cannot admit
a release. Makefile, CI, reproducibility and root secret-policy proposals remain
owner-reviewed changes, not writes made by this worker.

## Adversarial controls

Keep the fast scanner corpus and actually compiled fixture tier distinct:

```sh
python3 scripts/test-honesty-detectors.py \
  --output "$EVIDENCE_DIR/scanner-controls.json"
python3 scripts/compiled-honesty-check.py \
  --output "$EVIDENCE_DIR/compiled-controls"
```

The compiled runner copies the actual production purity guard into isolated
fixture packages and uses the repository build wrapper. A timeout or arbitrary
compilation failure does not count as detecting the expected forbidden axiom.
Valid conditional and contradictory-premise implications remain logically valid;
their explicitly limited contracts must not become unconditional physical claims.

## Review and admission

Review each selected statement and its model restrictions against the elaborated
type and definition closure. Bind the review to the exact contract report,
selected manifest and execution-evidence hashes. An agent-authored review is an
attributed review record; it is not human approval or an authenticated identity.
All public declaration changes in a full comparison require disposition, not just
the selected roots. Keep unresolved scientific/empirical claims unresolved.

The existing `verify-kernels.py` remains the source-only six-checker runner. Run
it against the final committed selected manifest under the agreed shared heavy-job
budget. Ordinary project replay is a separate check with trusted imports and
permitted project/native axioms; its fingerprint cannot replace strict selected
acceptance. Record actual worker and timeout settings in both execution and
resource receipts.

`scripts/validate-proof-release.py --help` defines the offline admission interface.
It reads a clean release checkout and an external evidence bundle and writes a
new report outside both. `--claim selected` checks named selected certification,
current complete compiled census and exact contract/review evidence. It does not
imply full-build, public-clone or ordinary-replay acceptance. `--claim release`
additionally requires the actual full checkout verification, ordinary replay and
public-only bootstrap provenance records. Missing or stale evidence refuses the
claim; admission never silently builds, repairs, fetches or reruns kernels.

Hashes and consistent logs do not authenticate a fully forged execution record.
The integrator or trusted CI must explicitly endorse the evidence origin and
bundle hashes. Admission records this boundary rather than inventing independent
execution. A local public-only clone likewise does not establish off-LAN access.
The QuantumInfo off-LAN test needs an actual authorized external runner and must
remain unverified until it runs.

## Existing dashboard and publication owners

The active dashboard holder owns `scripts/check-dashboard-freshness.py` and the
publication scripts. It must consume `census_status()` from the strengthened
census implementation rather than preserve a separate mtime-only predicate.
Render an unverified census as **unknown**, not as a verified zero. Preserve raw
proof-form observations separately. A census-qualified work count is not an
external-kernel or physical-truth certificate.

Wire admission before the existing publication action, retain its exact evidence
bundle identity, then verify public readback. Only the named integrator closes
submitted claims as integrated after canonical landing. Worker submission,
acceptance and public publication remain separate milestones.
