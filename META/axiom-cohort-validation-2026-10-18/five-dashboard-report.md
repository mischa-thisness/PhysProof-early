# Five-retirement dashboard preview verified locally

Exact source: `6494125080b1363ca415ee6c3520a56b473b3825`.
The generated dashboard and Proof Atlas contain **126 axioms**, down from the
131-axiom shared baseline. This is a disposable local preview, not publication
or integration into main.

## Verified results

- Genuine project artifact regeneration: full wrapper **9176 jobs passed**;
  791 project modules compiled after their stale artifacts were preserved and
  moved aside. All 862 input hashes and mtimes stayed unchanged; all 8306
  dependency trace hashes stayed unchanged. No stale or missing `.ilean`
  files remain. No timestamp normalization or stale-check bypass was used.
- Strict payload export passed and produced the real 126-entry axiom ledger.
- Strict Atlas export passed: **23234 nodes**, hash `1a28ea5abec9`, zero stale
  or missing artifacts. Binary round-trip checks passed.
- Normal `npm run build` and JavaScript source/bundle validation passed.
- Real-data browser verification passed **41 assertions** with no API
  interception: exact source identity and bytes, visible count, ledger,
  theorem kinds, dependency classifications, source lines and source viewer.
- Ordinary fixture-based smoke passed all 16 successful checks, with one
  existing soft warning for the blocked-D3 fallback. It was not run with
  `--soft`. These fixture checks are separate from the real-data browser run.

The five former declarations appear as theorems under their unchanged names:
`minlos_extension_axiom`, `freeScalarField_poincareRep_one_axiom`,
`freeScalarField_momentum_selfAdjoint_axiom`, `su_n_simply_connected_axiom`,
and `psu_simple_axiom`. The two ScalarField results still depend on surviving
model assumptions; Atlas correctly retains their nonzero trust classes.
The other three results have kernel-pure closure in the current census.

## Inspect the result

The local server was confirmed alive at `http://127.0.0.1:8797/` at the time
recorded in `five-dashboard-validation.json`. It uses a private Miniflare KV
store populated with the actual generated payload, Atlas files and Lean
sources. No production credentials or publication endpoint were used.

Durable screenshots remain usable if the local process later stops:

- [Dashboard with 126 axioms](five-browser02/five-real-dashboard.png)
- [Actual axiom ledger](five-browser02/five-real-axiom-ledger.png)
- [PSU theorem in Atlas](five-browser02/five-atlas-psu_simple_axiom.png)
- [PSU theorem in the source viewer](five-browser02/five-source-psu_simple_axiom.png)
- [Structured browser readback](five-browser02/five-browser-check.json)

## Preserved limitations and failures

The initial strict payload failed because 791 copied `.ilean` files predated
checkout source mtimes. A facet-only probe did not regenerate them. Both logs
are retained; the subsequent genuine rebuild resolved the freshness failure.
The first real-data harness attempt expected a top-level `git_hash`, while the
actual API returns it under `state`; its failed report is retained and the
harness was corrected to read that envelope. No product code changed.

Atlas reports docstring coverage 0.728 below its 0.8 advisory threshold.
The normal bundle honestly reports that its hardcoded historical public
surface receipt does not cover the current complete input set. That historic
receipt was not overwritten; current local build evidence is separate.
This work does not establish hosted CI, independent clean kernel replay,
remote deployment or public readback.

Full logs, source/artifact manifests, artifact hashes, and command details are
linked by `five-dashboard-validation.json`, `five-fresh-rebuild-before.json`,
`five-fresh-rebuild-after.json`, and `five-preview-method.md`. Generated large
payloads/binaries and private caches remain in ignored `scratch/`.
