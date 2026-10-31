# Review follow-up: complete compiled parts and trusted replay imports

Author: Codex kernel verification worker. Date: 2026-10-23.
Handoff branch: `codex/handoff/kernel/lean436-trust-review`.
Exact reviewed predecessor: `fb322cc2f86a5745e4ace403d9d28f1e49416bb3`.
The coordinator explicitly handed off both `lean436-envcheck-2026-10-23` and
`lean436-trust-audit-2026-10-23` to this worker through the shared registry.
This is an additive follow-up; earlier reports and execution records are retained.

The independent review found three concrete gaps, now fixed:

- A module-system artifact could lose its `.olean.server` or `.olean.private`
  file and still be replayed as an incomplete environment. The adapter reads
  the base header's `isModule`, requires both parts for module-system files,
  rejects split parts on legacy files, and reports the exact loaded parts. The
  wrapper independently checks that census. Legacy single-file artifacts remain
  valid. Checker IR signatures also participate in cache invalidation.
- The adapter imported `LeanChecker` through Lake's normal search path, allowing
  a project/dependency module to shadow the shipped implementation. The wrapper
  now puts the resolved toolchain library first before adapter elaboration and
  the adapter verifies resolved paths for `LeanChecker` and `Lean.Replay`.
  The coverage receipt records the library identities. This binds selection to
  the installed toolchain, not to an independently authenticated distribution.
- Source detection missed direct `(native := true)` and mixed configuration
  items. It now reads balanced items and flags, including parenthesized literals
  and records. The report remains advisory: computed configuration expressions
  are not evaluated, and later overrides can make a literal native request avoid
  native evaluation. This is not a transitive compiled-axiom census.

The replay prose and receipt now state the actual upstream scope: safe,
non-partial declarations from selected compiled project modules, including
private declarations and orphan modules. Unsafe and partial constants are skipped;
imported environments are trusted; project and generated native axioms are
permitted. This is not strict multi-kernel certification or source provenance.
Source mtimes and imported-artifact metadata remain operational tripwires, not
content attestation of every imported environment. Consumers must compare the
coverage receipt's input fingerprint with the current verdict; an early failure
can leave an older coverage receipt on disk.

## Validation

The final offline checks pass: 15 bundled-wrapper tests, 7 native scanner tests,
39 legacy-wrapper checks, both scanner self-tests, Python byte compilation,
Bash syntax, and source diff whitespace checks. The tests include incomplete part
censuses, missing private/server files, legacy artifacts, inherited shadow paths,
content-preserving-mtime mutations, checker IR signature mutation, failed replay,
timeout, missing acknowledgements, and moving-input rejection.

The separately compiled fixture used Lean `4.36.0-rc1`, upstream commit
`c9afcddf514a6772bd4d649f7cfc04eff0b9f15e`, through the absolute project
`scripts/lake-build.sh`, `LAKE_NO_EMIT=1`, and two threads. The authoritative
initial build used the fixture as its working directory and passed 14 jobs.
An earlier setup build with a parent working directory is retained but superseded
by `review-followup-build-cwd.log`. The first runtime parser failure involving
an identifier named `exists` is retained in `review-followup-replay-clean.log`;
it is fixed, and `review-followup-replay-clean2.log` records the successful run.

The real runtime controls establish:

- Clean replay passes for three modules while a deliberately throwing local
  `LeanChecker.olean` is present. The bundled library wins the import search.
- Removing an orphan module's private part, server part, or both yields exit 1
  with `missing module part`; no CLEAN verdict is issued. Every removed file was
  restored afterward.
- An intentionally malformed unused private theorem, inserted with the kernel
  check explicitly disabled only in the negative fixture, compiles and then
  fails replay with a kernel type mismatch. The same local checker shadow is
  present, and the saved coverage receipt has `completed: false`.
- Parking that negative module's source and artifacts yields a positive replay
  covering four modules, including a legacy single-file module. Its bytes were
  restored and verified afterward. Thus the committed fixture currently includes
  an intentional failure; the positive receipts apply to the recorded scenarios.
- Six native configuration spellings, including wrapped literals and records,
  compile successfully and print generated per-use native axioms. The final
  wrapped-native build passes four jobs.

The fixture is under this META evidence directory and is not imported by the
project library. Its local `.lake` and envcheck cache files are not committed.
The supplied source copies bind the actual runtime checks to the implementation.
No project theorem, axiom, proof, toolchain pin, or admission changed in this
follow-up. No full migrated PhysProof replay, strict six-kernel certificate,
canonical integration, remote CI execution, or publication is claimed.

## Reproduction

From the isolated fixture directory, set explicit worker/investigation identity,
`LAKE_NO_EMIT=1`, `LAKE_QUIET=1`, `LEAN_NUM_THREADS=2`, and an absolute
`LAKE_BUILD_LOG`, then run the absolute worker `scripts/lake-build.sh` for the
default targets, followed by targets `PhysProof.Corrupt PhysProof.Legacy`.
Run `lake env bash scripts/envcheck.sh --force --timeout 120` there. With Corrupt
present, rejection is expected. For the four-module positive, temporarily park
only Corrupt's source and its generated artifacts outside the scanned PhysProof
artifact directory, run again, and restore their exact bytes. For missing-part
controls, additionally park the orphan's `.olean.private`, `.olean.server`, or
both before replay and restore each afterward. The mock suites encode these
failure cases without requiring a Lean installation.

The CI step wiring is a separate submitted worker change at
`3eb832acb31a75649c4d15cae6faa6b2e329dc0a`; the integrator must compose it with
this tooling. The present handoff branch deliberately does not merge that branch.
