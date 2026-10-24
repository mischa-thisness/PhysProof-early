# Active Lean migration tooling review

The bounded static review found no active version, CI or verification-scope
blocker. The accompanying JSON binds 31 inspected inputs to combined commit
`f2da08a64c8ee22a29d7b4736b6d5c8dcdf9ae33`. Those bytes also match the initial
manual-review checkpoint `098e3959af015a4c1dae567c4226cd6eb08b82e7` despite
unrelated proof work advancing the branch. No root source or report was written.

## Pins and active interfaces

- `lean-toolchain`, the coordination test toolchain, `lakefile.toml:17`, and
  `README.md:202,516` agree on Lean/Mathlib `v4.36.0-rc1`. The resolved Mathlib
  revision is `625d8914199bc567cca9b91f90e8e5afafa5ae51`.
- `lakefile.toml:24` and the manifest pin public QuantumInfo commit
  `abd2e3686654ea4790e44209f53e0404e7414c1e`. All ten actual dependency
  checkouts match their manifest revisions and are clean; their exact trees
  are retained in the JSON. This is a local source identity check.
- The active hosted recipe is `.build.yml`, not a GitHub Actions workflow.
  It installs Bubblewrap and invokes `verify-checkout.py` with the checked-in
  selected-theorem manifest. It preserves a failing exit code and excludes
  selected rebuild artifacts from its uploaded archive. Hosted execution and
  namespace availability were not tested by this review.
- `scripts/lake-build.sh:96-100` retains the project build lock and forwards
  arguments to Lake. `verify-checkout.py:102-125` runs the full wrapper build,
  optional selected verification before report regeneration, and the new replay,
  native-trust and selected-runner regression suites. Its local identity checks
  reject dirty/mismatched dependency checkouts.
- The installed Lean reports `4.36.0-rc1`, commit
  `c9afcddf514a6772bd4d649f7cfc04eff0b9f15e`. The runner's checker names and
  command forms match the installed `Lake/CLI/Check.lean` bundled-kernel list:
  Lean default, Lean paranoid, lean4lean, nanoda (`nanoda_bin` executable),
  con-leche, and con-ron. All required binaries exist and are executable.
  Their presence and hashes do not establish checker acceptance.
- Native-trust scanner documentation distinguishes Lean 4.36's generated
  per-use native axioms from historical `Lean.ofReduceBool`, and distinguishes
  lexical source detection from a compiled transitive axiom closure.

## Verification scopes

`docs/AUDIT-PROTOCOL.md:48-60` matches the ordinary replay implementation.
The wrapper's `EnvcheckCoverage.lean` calls bundled
`LeanChecker.replayFromImports` for each enumerated project module. The installed
implementation loads exported/server/private parts, builds an environment from
trusted imports, and replays the module's constants. `Lean/Replay.lean:180-182`
skips unsafe and partial constants. The wrapper checks module coverage and
records a census; project and native axioms remain permitted. A CLEAN ordinary
replay therefore is not strict whole-project certification.

`docs/REPRODUCIBILITY.md:53-151` and `README.md:490` correctly describe a separate
strict selected-theorem result. The checked-in manifest selects four named
theorems, not all declarations in four modules or the entire project. The runner
freshly rebuilds the selected modules' complete import closures without project
or dependency build caches, exports each named theorem's dependency closure,
and requires all six bundled checker verdicts under the strict three-axiom
policy (`propext`, `Classical.choice`, `Quot.sound`). An import-only wrapper does
not prune dependencies. Module import closure and exported theorem closure are
explicitly distinguished.

The selected runner retains the installed compiler/runtime/standard-library
trust boundary, uses a fail-closed sandbox, detects source/artifact/runner
changes, and marks dirty runs as unbound to a commit. Documentation distinguishes
the fresh schema-2 source binding from older proof-term-only evidence and states
that selection does not certify omitted theorems, the full project, or physical
truth. `verify-checkout.py` keeps its full-build/tooling receipt separate from the
optional selected receipt. No certificate was created, rerun or relabeled here.

## Historical references and validation limits

A bounded lexical search covered 501 tracked text files in scripts, tests,
current manuals, `.agents`, and named root configuration/manual files. Its 16
older-version references are retained with exact lines in the JSON. They are
dated retrospectives, explicit historical Mathlib inventories, sorry-diagnostic
history, test fixtures, or an intentional 4.35 mismatch negative control.
`docs/MATHLIB-BLOCKERS-REPORT.md:59` still says "active lean-toolchain" inside its
preserved session-234 body; the file's title and opening explicitly identify it
as a historical snapshot. It is not the current dependency contract.

Archived manuals, generated reports, databases, dashboard output and companion
papers are outside this bounded search. Their historical narratives were not
globally updated or recertified. A fresh deployment/readback remains separate.

Fifteen inspected Python/shell files pass read-only AST parsing or `bash -n`.
No build, test suite, ordinary replay, strict checker execution, report generator,
remote CI, canonical integration or publication was performed by this audit.

The snapshot can be reproduced with `active-version-audit.py --root CHECKOUT
--output NEW-RECEIPT.json`; the output must be a new file in this owned evidence
directory. Its static assertions deliberately fail if an audited input differs
from the reviewed bytes, so changed tooling requires a new review.
