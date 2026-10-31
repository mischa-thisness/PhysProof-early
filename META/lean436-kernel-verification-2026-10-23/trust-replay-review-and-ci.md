# Trust replay review and CI wiring followup

Read-only review of trust tooling as present at
`fb322cc2f86a5745e4ace403d9d28f1e49416bb3` found three actionable gaps. The
tooling itself was introduced by `de16dac79e3876c1a6b91b47fc38c55fcdfcf0ad`.
The coordinator received each finding before this record. Fixes to the reviewed
checker and scanner remain with their owning worker.

1. **Missing private module parts can escape the census.**
   `EnvcheckCoverage.lean:14–18` loads server/private parts only if present.
   Bundled `LeanChecker.replayFromImports` also treats those parts as optional.
   For a module-system file, the public part intentionally omits private
   constants: installed Lean's `Environment.mkModuleData` distinguishes the
   levels, and `writeModule` writes all three parts (`Environment.lean:2244`).
   An orphan module whose private sidecar is missing can therefore have only
   its public subset replayed while receiving a complete-module acknowledgement.
   Require both sidecars when the public header has `isModule = true`, and
   test missing-private and missing-server cases. This finding follows from
   source inspection; no destructive fixture manipulation was performed here.

2. **The bundled library import is not bound to the recorded toolchain path.**
   The adapter begins with `import LeanChecker`; `envcheck.sh:465–467` invokes
   Lean with the inherited Lake search path. `Lean/Util/Path.lean:104–115`
   prepends `LEAN_PATH` before the built-in path. A local/dependency module of
   that name can therefore shadow the shipped implementation while the receipt
   hashes the toolchain's files. Force the toolchain library ahead of project
   paths for helper imports and validate/record the actual library identity;
   add a shadowing control. Project target paths are already checked against
   the exact compiled census. This is a source-based identity gap, not a
   reproduced shadowing exploit.

3. **Literal native configurations are missed.** An independent in-memory
   evaluation of the committed scanner finds no site for
   `decide (native := true)`,
   `decide +revert (config := { native := true })`, or
   `decide (config := { revert := true }) +native`, while the plain
   `decide +native` control is found. Lean's `optConfig` grammar permits these
   mixed/repeated items (`Init/Tactics.lean:14–31,1515`). Extend the matcher and
   regression controls. These are literal source forms, not the documented
   computed-configuration limitation.

The replay wrapper otherwise selects every compiled PhysProof module, including
orphans, checks the header/path census and exact acknowledgements, fails closed
on malformed/error output and nonzero exits, rejects a changed module list or
changed artifact fingerprint, and does not cache timeouts. Project artifacts
are content-hashed; dependency/toolchain imports use metadata tripwires, as
the report explicitly states. This is local operational freshness, not
cryptographic provenance for the complete import closure. No source-to-compiled
correspondence claim should be inferred from the source mtime check.

The imports-trusted, project/native-axioms-permitted distinction from strict
selected six-kernel certification is explicit. Upstream replay also skips
unsafe and partial constants; describing the replay as checking eligible safe
declarations would make that boundary clearer. The new tests are meaningful
process-boundary controls, supplemented by the owner's real fixture evidence;
mock tests alone do not exercise Lean's private-part loader. The independently
reviewed receipt's seven source hashes and 51 evidence hashes matched their
committed blobs.

## CI change in this followup

`verify-checkout.py` previously ran only the legacy wrapper suite, omitting
both new regression files. The checkout plan now always includes
`tests/lean436-envcheck-regression.py` and `tests/lean436-trust-scan.py`.
Both are offline Python/mock controls and remain applicable when a legacy
toolchain is selected. A plan regression checks that the legacy and new suites
each run exactly once, with bootstrap on/off and selected certification on/off.

Validation: 17 repository-maintenance tests pass. The exact reviewed versions
of the two suites, materialized in an isolated local scratch tree, pass all
11 bundled-wrapper and five scanner tests. Their passing result does not
refute the uncovered cases above. Logs and hashes are retained alongside this
record. No Lean build or actual replay was run for this review/CI followup.
Integration must include the trust tooling and its two test files before
running the newly wired checkout plan.
