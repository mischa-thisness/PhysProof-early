# Six-retirement dashboard preview: 125 axioms

The exact six-retirement proof source is
`ab20d1b3198a6dbb76f1c0d5b0f078787e1acd21`. Its generated dashboard and Atlas
contain **125 axioms**, compared with 131 in the shared baseline. All six former
axioms appear as theorems with the original names and statements. This report
covers an isolated local validation candidate; main integration and publication
remain with the designated integrator.

## Inspect the result

[Open the local dashboard](http://127.0.0.1:8798/) or
[Proof Atlas](http://127.0.0.1:8798/atlas). HTTP 200 and actual source identity
were verified at `2026-10-19T01:50:31.768243+00:00`. The private Miniflare process serves
actual generated data, not test fixture API responses. The local process may
end later; these durable screenshots and readback remain:

- [Dashboard showing 125 axioms](six-browser01/six-real-dashboard.png)
- [Actual axiom ledger](six-browser01/six-real-axiom-ledger.png)
- [Current verified build receipt](six-browser01/six-build-receipt-dialog.png)
- [SO(n) theorem in Atlas](six-browser01/six-atlas-son_simple_axiom.png)
- [SO(n) theorem in the source viewer](six-browser01/six-source-son_simple_axiom.png)
- [All 50 real-data browser assertions](six-browser01/six-browser-check.json)

## Completed validation

| Check | Result |
| --- | --- |
| Full repository wrapper | **9182 jobs passed** |
| Root lint | Six linters, zero errors in 25238 declarations plus 24285 generated |
| Input preservation | All 868 Lean/configuration hashes and mtimes unchanged |
| Genuine incremental compilation | 70 project modules rebuilt; expensive structural-scan trace preserved |
| Strict artifact freshness | Zero stale or missing `.ilean` files |
| Strict dashboard payload | 125 actual axioms; source `ab20d1b31`; build status clean |
| Strict Proof Atlas | 23348 nodes; hash `8388dc6c759a`; 125 axiom nodes |
| Atlas binary round-trip | Passed |
| Normal npm bundle / JavaScript checks | Passed |
| Actual-data browser | **50 assertions passed**, no uncaught page exceptions |
| Ordinary fixture smoke | All hard checks passed; 16 successful checks and one existing soft warning |

The real-data checks verify the source revision, exact Lean file bytes,
visible count, absence of the six names from the axiom ledger, Atlas theorem
kinds and source lines, dependency classifications, and highlighted source
viewer lines. They also check the selected current build receipt and its
visible label. The ordinary smoke runner uses fixtures and is separate; it
was not invoked with `--soft`.

## The six retired declarations

| Declaration | Current closure |
| --- | --- |
| `minlos_extension_axiom` | Kernel-pure |
| `freeScalarField_poincareRep_one_axiom` | Surviving model assumptions |
| `freeScalarField_momentum_selfAdjoint_axiom` | Surviving model assumptions |
| `su_n_simply_connected_axiom` | Kernel-pure |
| `psu_simple_axiom` | Kernel-pure |
| `son_simple_axiom` | Kernel-pure |

Kernel-pure means no project axioms in the theorem's dependency closure;
standard Lean foundations remain. The two ScalarField results eliminate
independent assumptions but do not make the complete free-field construction
independent of its surviving physical assumptions.

## Artifact lineage and receipt overlay

The separate six snapshot derives from the five snapshot's genuine artifact
regeneration. Ordinary reflink copies preserve actual build metadata for 859
unchanged inputs; only the nine changed/new source paths were restored. No
mtime normalization, stale-check bypass, or replacement of historical records
was used. Artifact restoration was disabled for the six compile. See
[six-build-lineage.json](six-build-lineage.json) and
[six-snapshot-before.json](six-snapshot-before.json).

After the exact proof build, the reviewed receipt-selector script from commit
`6278aa73a8b84e6e5c12eaca789de5affea14530` was applied as a tooling overlay.
All 868 proof/build-configuration inputs remain identical. The ordinary npm
bundle selects [the actual full-build receipt](six-full-build01-result.json),
whose log hash is
`5b791ecbf3195c3ceb28460a0035ea8255d5d8045f602c1238e3000b45690d4b`.
The selector preserved all complete-source and full-log validation. The
receipt link in the preview points to its intended repository path; this does
not assert that the worker branch has already landed on public main.

## Remaining warnings and evidence limits

Atlas retains its advisory docstring coverage warning, 0.728 below 0.8. The
ordinary smoke retains the blocked-D3 fallback warning. The actual browser
record contains a Cloudflare analytics CORS/network error from localhost and
no uncaught page exceptions; the theorem/data checks passed. Normal producers
also retain the project's historical-record, conditional-form, classification,
and progress-currentness disclosures. The separate unified-validation metric
reports its own local-build receipt unavailable; selecting the current surface
receipt does not rewrite other evidence systems.

This is local compilation and browser evidence with reused Mathlib artifacts,
not independent clean kernel replay, hosted CI, remote deployment or public
readback. No production KV sync, main update or lifecycle action was performed.
The five-source failed freshness attempt and its successful genuine rebuild
remain preserved in the preceding evidence commit.

Machine-readable artifacts and hashes are in
[six-dashboard-validation.json](six-dashboard-validation.json). Large payloads,
Atlas binaries, private caches and server storage remain in ignored scratch.
