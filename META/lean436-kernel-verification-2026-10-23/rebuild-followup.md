# Correct source correspondence with a private rebuild

This follow-up supersedes the source-binding claims of the original tooling
report and schema-version-1 receipts. Their six-checker acceptance still applies
to their retained exports, but the freshness procedure did not establish that
those exports came from the recorded source files.

A real negative control compiled a valid alternate `Fixture.result : 7 + 8 = 15`
then transplanted that `.olean` into a clean fixture whose original source said
`Fixture.result : 2 + 2 = 4`. Original trace/hash sidecars and source bytes stayed
unchanged. `lake-build.sh --no-build --rehash --offline Fixture` exited zero,
and all six kernels correctly accepted the replacement export. The before/after
hashes, source declaration, logs and original false-positive receipt are retained
in `rebuild-evidence.tar.gz`, under `artifact-transplant/`. This is a source
provenance failure of the original wrapper, not a kernel rejection failure.

Schema version 2 copies recorded source inputs and exact clean pinned dependency
sources into a fresh `rebuild/` tree. No compiled artifacts, trace/hash sidecars,
Git metadata or `.lake` caches are copied. A retained, hashed Lake `--packages`
file points every dependency to its copied source directory, preserving the
original manifest. The ordinary project build wrapper compiles the selected
module import closure with caches disabled and network unavailable. Source is
mounted read-only; only new package `.lake` directories are writable. The named
export comes from this private build, and all six checkers remain mandatory.

The installed Lean binaries, runtime and precompiled standard library are
explicit trusted inputs, hashed under the toolchain's `bin/` and `lib/` trees.
The Lean bootstrap, host OS and source-controlled build logic are not themselves
verified. The receipt records two Lean threads, a default 7200-second timeout per
subprocess, 600-second build-lock wait, and measured stage durations. No cached
fallback exists. The retained `rebuild/` directory may be large and can be omitted
from archived evidence while preserving source hashes, export and logs.

Validation uses Lean 4.36.0-rc1 commit
`c9afcddf514a6772bd4d649f7cfc04eff0b9f15e` on Linux with bubblewrap:

- 25 dedicated controls pass, including missing/excluded checker, mutated export,
  source, manifest, runtime and proof artifacts; timeout; invalid names; and
  refusing to copy existing build caches or compiled source inputs.
- 16 repository-maintenance controls pass.
- A pure fixture passes all six checkers after the clean private rebuild.
- A separate pinned Git dependency fixture rebuilds both dependency and root
  modules with no copied Git metadata, then passes all six checkers.
- Selecting a user axiom dependency, `sorry`, or native-decision theorem fails
  strict replay; a nonexistent theorem fails export.
- A valid alternate `.olean` plus forged `.hash` and `.trace` sidecars in the
  original cache is ignored. The rebuilt export is byte-for-byte identical to
  the untampered original-source export. This is the regression for the actual
  discovered provenance bug.

Wrapper telemetry warnings about missing Git metadata/read-only state remain
visible. They do not mask the Lake build exit. No full-project strict acceptance,
remote CI execution, canonical integration or deployment is claimed here.
The parent owns CI wiring, toolchain pins and final project certification.
