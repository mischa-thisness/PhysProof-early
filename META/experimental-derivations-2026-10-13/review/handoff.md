# Experimental-validation derivation batch

Three mathematical gaps are closed in separate isolated worker submissions. The complete experimental-validation programme is not closed. See `remaining-work.md` for the model-to-observable and provenance work that cannot be replaced by arithmetic containment proofs.

Coordinator: Codex experimental derivations coordinator. Investigation: `experimental-derivations-2026-10-13`; no session number assigned. All three branches started from fetched `origin/main` commit `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`. The designated canonical integrator retains main, global lifecycle, canonical stores and publication. Primary checkout and unrelated submitted tasks were preserved.

## Results and source revisions

| Work | Signed source revision | Result and boundary |
|---|---|---|
| Finite Margolus-Levitin | `429710016e6ecb25a7711128386193bcd9ec40dc` | Derives pi*hbar/2 <= mean(E)*t from a normalized finite complex state, nonnegative fixed spectral energies, hbar>0, t>=0 and vanishing actual inner product. Establishes coordinate Schrodinger evolution, norm preservation, sharp two-level saturation and exact coefficient membership in the existing reference interval. Does not retire the opaque general-carrier axiom or cover general driven/open/infinite-spectrum dynamics. |
| BCS enclosure | `190a270b0f2121bb28a914bab2fa8a0195b4c6f5` | Proves the specified formula 2*pi*exp(-gamma) lies in [3.52,3.54], inside stored [3.51,3.55], with error from 3.53 at most .01 and rejection of a +.10 shift. Does not derive the microscopic gap equation or authenticate the stored source value. |
| Universal cloning | `358a42e126e1ef930db26934008f94456349d6dc` | Proves the worst-case common fidelity guarantee of every CPTP qubit-to-two-qubit channel is at most 5/6, through a six-Pauli-state Choi certificate, and constructs a CPTP witness attaining 5/6 for every pure input. No covariance or exchange-symmetry restriction on the upper-bound channel. Does not identify a postselected apparatus with a deterministic channel, prove a Haar-integral identity or cover general 1-to-N cloning. |

## Validation and review

The ML full wrapper build passed at its signed source revision: **9037 jobs**. All 11 new principal ML and validation declarations have pure-kernel guards. The doubled action-floor mutation was rejected by Lean; the correct source was restored before the full build. Scoped conditional-form, axiom-discharge, exfalso and unused-hypothesis detectors returned no findings. All original QSL executable source and experiment metadata are retained, aside from the new import and theorem block. Inherited visible prose was corrected to preserve the theorem's assumptions.

BCS targeted builds passed at its source commit: **8272 jobs**, six pure-kernel guards. All 27 old named signatures, four measurement records and existing instances/bounds are preserved. The read-only reviewer independently checked source meaning, signatures, source/log hashes and toolchain/manifest binding for submitted tip `b18ea7fa26c38a9834a391b5e34041df2689e0c5`.

Cloning targeted builds passed: **8317 jobs**, including the universal ceiling, sharp CPTP witness and validation bridges. The read-only reviewer accepted the exact signed source and scientific scope. The reviewer independently reconstructed all 723 exact-commit fingerprint inputs and verified the packaged build evidence. Final pushed tips are listed below.

These are local builds with private writable dependency-cache reuse. None is an independent external exact-commit kernel replay. The ML full build does not contain the separate BCS/cloning branches; a combined build belongs to the canonical integrator after fixed-tip integration.

The ML `make omnibus-check` returned 1 because six generated source-location comments moved by one line. An independent in-memory render confirmed **only those comments differ**, with counts unchanged: 249 registered predictions, 88 refutations and 261/359 catalogue rows covered. No canonical file was rewritten. The integrity counts are catalogue registrations, not counts of fully derived physics or authenticated experiments. Regenerate the omnibus and other canonical stores at integration.

## Exact source evidence

- `ml-validation.json`: source hashes, toolchain/manifest, command and boundaries.
- `ml-full-build.log.gz`: lossless full build log; `ml-build-summary.txt` gives compact result lines.
- `verify-receipt.py`: verifies exact committed/current source and saved-log binding; does not rerun Lean.
- `ml-negative-control.json` and `.log`: rejected stronger bound.
- `preservation-check.json`, four detector JSON files: interface and honesty checks.
- `omnibus-check.log` and `omnibus-drift-analysis.json`: disclosed generated-line-reference drift.
- BCS evidence: sibling submission `META/experimental-derivations-2026-10-13/bcs/`.
- Cloning evidence: sibling submission `META/experimental-derivations-2026-10-13/cloning/`.

## Integrator next actions

Use the exact pushed tips listed in the shared registry and the final submission table below. Merge one accepted tip at a time, preserve all other seats, then regenerate canonical reports and the omnibus, run the full wrapper and required canonical smoke/integrity checks, and close each task with `coordination.py integrate`. Main push, hosted checks, deployment and live readback are distinct subsequent states. No new observations or inflated experiment totals should be attributed to this batch.

In plain language: the speed-limit result now has its engine attached, the cloning ceiling has both a proof and a machine that reaches it, and the BCS formula has a ruler precise enough to compare with the stored interval. These gains do not certify every physical model or repair unverified source records. Analogy confidence: 85/100; the pictures omit the exact hypotheses and the difference between model applicability and mathematical validity.

## Submitted branches

| Task | Branch | Exact submitted revision |
|---|---|---|
| `experimental-ml-derivation-2026-10-13` | `codex/experimental-derivations` | The evidence commit containing this handoff, pinned by the registry at submission; source revision is `429710016e6ecb25a7711128386193bcd9ec40dc`. |
| `bcs-validation-derivation-2026-10-13` | `codex/bcs-validation-derivation` | `b18ea7fa26c38a9834a391b5e34041df2689e0c5` |
| `cloning-validation-optimality-2026-10-13` | `codex/cloning-validation-optimality` | `ab32d9de5f60f6cce0b0dc927d30864bfea89959` |

BCS and cloning have signed evidence commits, remote exact-SHA readback and registry submission. This ML evidence revision is committed and submitted next; its own hash is recorded by the registry rather than self-embedded. All three sources received independent read-only review. Cloning closeout continued under the same recorded role after transport failures; the receipt attributes original proof authorship and replacement closeout separately.
