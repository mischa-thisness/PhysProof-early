# Six data-axiom retirements: combined validation

The fixed candidate `3d27fd5312f299677a8b311a9e8e3827f759872f` replaces six data
axioms with concrete constructions. The source census drops from **124 to 118**,
with zero new axioms. The full wrapper build passed **9193 jobs**. The refreshed
local dashboard, actual ledger, source viewer, and Atlas passed **53 browser
assertions**, with no API interception or fabricated counts.

This is a worker submission for the named canonical integrator. Main and the
public dashboard have not been changed by this worker. Public readback during
this review still reported 124 axioms at the baseline revision. Gemini owns the
canonical session and is concurrently deriving experimental validations; no
Validation source or foreign checkout was edited here.

## Fixed submissions

| Task | Reviewed fixed tip | Result |
| --- | --- | --- |
| G2 octonion construction | `50221a2ea463864374834e935a0ad860bc3536c5` | Three data axioms retired |
| Spin10 Clifford construction | `58dac9a047fbc44a216fd9e02b7276596499ffbf` | Three data axioms retired |
| Unitary Borel conjugation | `ce519c00a59fbf7ecfe894ac61c51c2cafff35c2` | Proved support; zero retirements |
| Mass-shell density | `e39bafa25b69441c5f3835f5a5b377bfb3d036f2` | Proved support; zero retirements |

All four signed tips were merged normally into a fresh worker checkout based on
`85c4d81a79765e098c7f06a4ebec0b32e4982553`. The claim reserves only this META
directory, with the four proof tasks declared as dependencies. The proof tasks
retain their own exact source claims and evidence.

G2 is now the group of real linear automorphisms of an explicit octonion algebra.
Spin10 is the Euclidean Clifford spin group. Each has its inherited group law and
topology, with checked nontriviality and topological-group properties. The six
retired declarations are `G₂`, `instGroupG₂`, `instTopologicalSpaceG₂`, `Spin10`,
`Spin10.instGroup`, and `Spin10.instTopologicalSpace`. Their original types are
preserved. The compact-simple property axioms remain explicit, as do the
existing embedding and compatibility obligations. These data constructions do
not prove the remaining Lie-group classification results.

The two support branches prove commuting Stone groups have commuting Borel
spectral projections, and that real Schwartz mass-shell restrictions have dense
complex span in the actual one-particle space. Their strict guards use only
`propext`, `Classical.choice`, and `Quot.sound`.

## Validation evidence

- `full-build01-result.json` binds 880 Lean/configuration hashes to the exact
  candidate, exit zero, and the lossless wrapper log. All actual input mtimes
  remained unchanged. The genuine previous build cache was copied privately
  with copy-on-write; no timestamp normalization or shared writable Lake cache
  was used. The full build newly compiled 193 project modules.
- `build-lineage.json` records 7016 artifact hashes and all 877 project ileans
  present and fresh. `standalone-unitary-build01.log` separately checks the
  unimported support leaf, passing 2977 jobs.
- `independent-build-review.json` records an independent rehash of source,
  artifacts, receipt, and logs, plus an independent six-removal census. The
  individual proof submissions contain their mathematical reviews and scoped
  honesty checks.
- `axiom-census.json` records exactly six removals and zero additions against the
  fetched baseline. `axiom-census-remaining.json` preserves the remaining list.
- The normal dashboard payload producer ran only in the private source snapshot.
  `payload01-result.json` records the exact payload hash, source `3d27fd531`,
  clean build status, and 118 axioms. Nothing was posted to production.
- Strict Atlas generation passed with hash `33189db30b47`, 24794 nodes, and no
  stale-source override. The binary round-trip check and final JavaScript syntax
  validation passed. The ordinary dashboard smoke passed all hard assertions
  with one soft warning; this fixture test is separate from the actual-data test.
- `browser02/six-browser-check.json` checks the actual local Worker and its
  populated KV store: the visible 118 count, exact build receipt, all six
  definitions absent from the axiom ledger, both retained compact-simple axioms,
  exact source bytes/lines, and all six Atlas nodes classified as definitions
  with pure dependency closures. Screenshots are retained alongside it.
  `browser01` preserves an initial test-harness failure: an overly broad suffix
  match confused `G₂` with `instCompactSimpleLieGroupG₂`; qualified identifier
  matching fixed the test without changing source or dashboard data.
- `dashboard-validation.json` confirms all 880 source hashes and actual mtimes
  remained unchanged after every producer and browser check.

This is **local incremental-build evidence**, with genuine cache lineage and
strict per-export kernel checks. It is not an independent clean kernel replay,
canonical integration, or public deployment. Existing whole-project admissions
and rigor findings remain visible; the new source does not add admissions.

## Reproduction and integration

Use `prepare-snapshot.py`, the recorded predecessor receipt, and the fixed source
commit to reproduce the private snapshot. Run all Lean compilation through
`bash scripts/lake-build.sh`; build the standalone UnitaryBorelConjugation leaf
explicitly and then the full package. `finish-build.py` checks the completed
wrapper output and source/artifact freshness. Regenerate a payload using
`DASHBOARD_PAYLOAD_OUT=... bash scripts/push-dashboard.sh`, generate the strict
Atlas, and select the full build receipt with `PHYSPROOF_SURFACE_RECEIPT` during
the dashboard build. The local preview uses `preview-server.cjs`, and
`browser-check.cjs` validates actual generated data.

The retained local preview is `http://127.0.0.1:8800/`; it is not a public URL.
The integrator should review the exact submitted SHA, merge it with concurrent
validation work, run the canonical full build and dashboard gates, regenerate
canonical reports, publish, and verify public readback before marking this
worker claim integrated. No global lifecycle or publication command was run by
this worker.

Further free-field retirement work is separate from this frozen six-retirement
receipt. Later checkpoints must preserve this evidence and state their own
source revision, build, count, and dashboard result.
