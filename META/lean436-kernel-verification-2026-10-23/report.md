# Selected theorem kernel verification

This worker implements source-bound verification of explicit theorem closures
using all six Lean 4.36.0-rc1 bundled checkers. This is tooling and fixture
evidence. No PhysProof theorem or whole-project strict acceptance is claimed.

The owned branch starts at `dd3145b01284f9eedb8b447060609db2d50f29f5` under
investigation `lean436-kernel-verification-2026-10-23`, without a session number.
The parent upgrade worker owns toolchain/dependency pins and integration. This
branch changes only the two receipt scripts, their dedicated tests, reproduction
documentation and this evidence directory. It changes no scientific statements.

The runner requires a manifest of modules and exact theorem names, verifies
rehashed Lake freshness while holding the build lock, exports dependency-complete
named theorem closures in a read-only network-isolated sandbox, then invokes
`lake check --paranoid --from-export`. It requires all six explicit checker
acceptances and the strict Lake axiom-policy result. Export version/commit,
source/tree/file identity, dependency pins, proof artifacts, runner and checker
binaries are recorded and checked for mutation. The output is create-only and
outside the checked source tree. Dirty snapshot receipts are explicitly opt-in
and never claim commit binding.

`verify-checkout.py` records bundled `leanchecker` identity when present, retaining
the pinned legacy helper fallback for old toolchains. `--kernel-manifest` requests
a separate selected-closure receipt immediately after the full build and before
report regeneration. The ordinary environment-replay cache is not changed here.

Validation on Linux x86_64 with bubblewrap and Lean commit
`c9afcddf514a6772bd4d649f7cfc04eff0b9f15e`:

| Case | Observed result |
| --- | --- |
| `Fixture.result : 2 + 2 = 4` by `rfl` | All six checkers accept; no axioms |
| Same module contains unrelated axiom, `sorry`, native theorem | Pure selected closure still accepts |
| `Fixture.by_axiom` | Strict replay rejects, exit 1 |
| `Fixture.by_sorry` | Strict replay rejects, exit 1 |
| `Fixture.by_native` | Strict replay rejects, exit 1 |
| Missing theorem `Fixture.absent` | Export exits 134; no replay or success |
| Source changed after build | Rehashed freshness exits 3; no export or replay |
| Python control tests | 21 pass |
| Existing repository-maintenance tests | 16 pass |
| Python syntax compilation | Pass |

Full receipts, exports and logs are retained under `fixtures/`; `validation.json`
indexes their hashes and exit codes. The fixture source is saved as
`fixtures/Fixture.lean.txt` to keep intentional negative-control admissions out
of normal Lean source inventories. Runtime files and its nested temporary Git
repository remain ignored under `scratch/`. The receipt paths intentionally show
their original execution locations. Copying evidence does not retroactively make
this a replay of the later tooling commit.

The freshness wrapper logs advisory failures to write build telemetry because
the source tree is read-only. Those warnings are preserved. Its Lake freshness
exit determines this stage; source is not masked to hide the warnings. The
runner relies on Lake's `--no-build --rehash` semantics and unchanged snapshots,
not a clean rebuild or proof of exporter correctness. Per-command timeout is
1800 seconds and build-lock wait is 600 seconds by default; both are configurable
and bounded. Proof-artifact hashing may add significant I/O on a large checkout.

Primary semantics inspected at the pinned upstream version:

- [Lake checking and checker selection](https://github.com/leanprover/lean4/blob/v4.36.0-rc1/src/lake/Lake/CLI/Check.lean)
- [Lake flags and build configuration](https://github.com/leanprover/lean4/blob/v4.36.0-rc1/src/lake/Lake/CLI/Main.lean)
- [Named exporter CLI](https://github.com/leanprover/lean4/blob/v4.36.0-rc1/src/LeanExport.lean)
- [Exporter dependency closure](https://github.com/leanprover/lean4/blob/v4.36.0-rc1/src/LeanExport/Basic.lean)

Remaining integration work: combine with the upgrade pins, build actual project
modules through `lake-build.sh`, select explicit ready theorem closures, and
record their own receipts. Full-root ordinary replay, scientific assumptions,
admissions, main-branch integration and deployment remain separate claims.

## Source-binding correction

The later artifact-transplant control showed that the freshness method above
cannot establish source correspondence. See `rebuild-followup.md` for the
counterexample and schema-version-2 private rebuild. Original receipts remain
export-acceptance evidence only; their source-binding claims are superseded.
