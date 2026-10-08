# Frozen capstone replay — session 920

The first four exports passed statement/definition comparison, axiom checking,
and replay in a fresh Lean kernel. Targets: It from Bit, rich AWARENESS, Nelson's
analytic-vector theorem, and Stone's theorem. Exact hashes and tool commits are
in `manifest.json`; the success receipt is `../receipts/capstones-replay.log`.
This is replay through the same Lean kernel implementation, not a Nanoda check.

`Challenge.lean` freezes explicit statements. Its intentional proof holes live
outside the PhysProof library and are never claimed as mathematical results.
`Solution.lean` supplies the existing capstones. The concrete AWARENESS witness
remains a definition whose value Comparator compares recursively. There are no
`definition_names` holes. The compatible Comparator tag actually has no such
configuration field.

`ReplayExports.lean` is a small export-only frontend to the pinned Comparator
and Lean4Checker libraries. It parses text exports, compares statements and all
referenced definition bodies, permits only propext/Quot.sound/Classical.choice,
and replays the candidate into an empty Lean environment. It never loads project
olean files. This does not claim sandboxed adversarial elaboration: source
builds and export generation occurred in a reviewed local checkout. Exporting
untrusted olean files requires a separately secured environment.

## Retained artifacts and routine checks

The large exports are local artifacts, excluded from Git. The reference archive
and candidate are retained under:

`~/.cache/physproof-capstone-replay/<reference_export_sha256>/`

The archive is `frozen.export.gz`, compressed deterministically with `gzip -n`.
Its decompressed SHA-256 is the committed reference identity. Decompress to a
scratch file, then run:

```sh
python3 scripts/replay-frozen-capstones.py \
  --reference /path/to/frozen.export \
  --candidate /path/to/solution.export \
  --replay /path/to/export-replay
```

The wrapper refuses a changed reference. It never refreshes the baseline.
A new baseline is an authored, reviewed change with its own immutable receipt.

## Reproducing the tool and exports

Use the exact three tool commits in the manifest (Comparator's tag is
`v4.30.0-rc1`). Review its TOML and transitive pin file; build the `comparator`
and `lean4export` executables through a copy of `scripts/lake-build.sh` in the
isolated tool checkout. Copy `ReplayExports.lean` there and add a Lean executable
named `export-replay` with root `ReplayExports`; build that target through the
same wrapper. No OpenAI math lakefile or script is executed.

Build the baseline from the **full baseline commit in manifest.json**, not the
current moving checkout. Use an isolated project whose PhysProof path dependency
points to that reviewed checkout. Its `Replay` Lean library contains the supplied
Challenge and Solution sources. Build both modules through the wrapper. Cached
path dependencies may be reused only when their pinned source identities match.
The original run used existing trusted Mathlib caches; it was not a fresh-cache
reproducibility test.

For each module run `lake env /path/to/lean4export MODULE -- TARGETS PRIMITIVES`.
TARGETS are the four manifest names plus the three permitted axioms. PRIMITIVES
are **all** of `Nat.add Nat.sub Nat.mul Nat.pow Nat.gcd Nat.div Nat.mod Nat.beq
Nat.ble Nat.land Nat.lor Nat.xor Nat.shiftLeft Nat.shiftRight String.ofList`.
Omitting a primitive is an error, not permission to weaken the comparison.
Record the export hashes before replay. A regenerated reference must equal the
committed reference hash to use the routine wrapper; an unexpected difference
requires investigation, not a new checksum pasted over the old one.
