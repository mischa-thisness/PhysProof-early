# Lean 4.36 parameters for the session loop scripts

Written for Mischa, 2026-11-12, by Claude Code in the project thread "Adopt Lean 4.36 options in loop
scripts". Mischa asked whether any parameters from the new Lean version should go into the session loop
scripts. This record holds the answer and its evidence. One script fix ships with it; everything else is a
proposal.

## Method

- Diffed the two installed toolchains, `v4.30.0-rc1` (the pin before the upgrade) and `v4.36.0-rc2`:
  `lean --help`, `lake --help`, `lake help build|lint|shake|cache|env`, the environment variables Lake reads,
  the Lake package and library config fields, and the options registered in the bundled `src/lean` tree
  (238 options then, 287 now, 49 new, 0 removed).
- Read the release notes for 4.31.0, 4.32.0, 4.33.0, 4.34.0, 4.35.0 and 4.36.0-rc2 on lean-lang.org.
- Compared with what `lakefile.toml`, `scripts/lake-build.sh`, `scripts/start-session.sh`,
  `scripts/lean-oracle.sh`, `scripts/session-loop.sh` and `scripts/superend-session.sh` pass today.
- Ran single-file probes with the rc2 `lean` binary against the main checkout's oleans, read-only. No full
  build was run. Base commit `768f3ac68`.

## Result

One new flag is worth adopting. One real bug in the loop scripts turned up on the way. Nothing else new in
4.31 to 4.36 belongs in the loop.

### 1. The loop's sorry count is always 0 (bug, fixed in part here)

Three scripts count sorry warnings with the pattern `uses 'sorry'` (straight quotes). Lean prints
``declaration uses `sorry` `` with backticks, so the pattern matches nothing. `scripts/brute-prove.py` records
that this was already true on Lean 4.30 and fixed its own copy in session 901. The other three were left:

| Site (line at `768f3ac68`) | What reads 0 |
|---|---|
| `scripts/lean-oracle.sh:33` | `make build` and `make check` print "COMPILES (… 0 sorry's)" and never list sorry locations |
| `scripts/lake-build.sh:137` | every live-feed build event says "0 sorry" |
| `scripts/start-session.sh:1148` | the session-start event says "build clean (N lines, 0 sorry)" |

Measured on the main checkout's `.last-build-output` on 2026-11-11: 0 lines match the straight-quote pattern
and 50 match the backtick form. That log had no exit sidecar when read, so 50 may be a partial count.

**Shipped on this branch:** `scripts/lean-oracle.sh` now matches either quote. Controls, with the pattern
read out of the shipped script: real rc2 output with one sorry declaration counts 1; backtick form 1;
straight-quote form 1; a clean build 0; prose that mentions sorry 0. The old pattern on the same real
output counts 0.

**Requested from the integrator:** `scripts/lake-build.sh` and `scripts/start-session.sh` are reserved by the
submitted task `gemini-infra-coordination-and-detectors-2026-11-11` (branch head `454cc43f9`, which rewrites
both files and keeps the old pattern at `lake-build.sh:189` and `start-session.sh:1155`). After that branch
lands, replace the pattern in both with the one in `lean-oracle.sh`:

```sh
SORRY_WARN_RE='declaration uses [`'\'']sorry[`'\'']'
... grep -c "$SORRY_WARN_RE" ...
```

The only visible effect is that the live-feed sorry number becomes non-zero. Inside these three scripts the
values feed printed and emitted text only; consumers of the emitted event text were not traced.

### 2. `lake build --fail-fast` (new in 4.35; proposal, not applied)

It stops scheduling new build jobs after the first required failure and marks the rest as canceled.
Proposed as an opt-in `LAKE_FAIL_FAST=1` in `scripts/lake-build.sh`, set by callers that need only pass or
fail: the Phase 0 build gate in `scripts/superend-session.sh`, `make quick`, and worker pre-submit builds. It
should stay off in `scripts/start-session.sh`, which collects every error into `.last-build-errors` for the
briefing. Benefit: a broken gate build releases the shared build lock sooner. Risk: one error per run. The
saving is not measured, because that needs a failing full build.

### Looked at and not recommended

| Candidate | Why not |
|---|---|
| `autoTry.onSorry` (4.33) | One probe on `PhysProof/Targets/GridAreaLaw.lean`: 10.3 s against 1.8 s. Its only suggestion was `exact` of the sorried theorem itself, which fails with "Unknown identifier" when applied. `try?` can also suggest any sorry-backed or axiom-backed lemma of the right type. Never put it in `lakefile.toml` |
| `lake lint --builtin-lint`, `linter.extra.*` (4.31 to 4.32) | Duplicates Mathlib's standard linter set, which `weak.linter.mathlibStandardSet = true` already turns on. Lake mixes every Lean option into the module trace (`Lake/Build/Module.lean`, `traceOptions`), so a lint run with different options would rebuild PhysProof, and the next normal build would rebuild it again. Read from source, not run |
| `lake check`, `lake check --paranoid` (4.35) | Fails by design on any non-standard axiom. Covered by `honesty-validation-lean436-2026-11-01.md`, item 5 |
| `lean --incr-save`, `--incr-load`, `--incr-header-save` (4.32) | Marked experimental. Single-file probes already take about 2 s |
| `LAKE_RESTORE_ARTIFACTS` (4.32) and the artifact cache | With the cache on, oleans leave `.lake/build` unless restore copies them back. Read-only `LEAN_PATH` probes and the environment-reading scripts take oleans from `.lake/build` directly |
| Skipping C output | The default facet is now `irArts`, and the main build holds 5.4 GB of `.c` files in `.lake/build/ir` that nothing uses. `compiler.postponeCompile` only applies to `module` files, and PhysProof has none, so there is no switch |

### Changes in 4.31 to 4.36 that the scripts already survive

`leanArts` is deprecated in favour of `elabArts` and `irArts` (no script, Makefile or lakefile line names
`leanArts`). `lake challenge` became `lake comparator` (nothing calls `lake challenge`). `Lean.toolchain`
gained a `v` prefix (no script parses it).
Lake no longer prints `error: Lean exited with code 1` after Lean's own diagnostics (4.34), so `grep -c
"error:"` counts drop by one per failing module; the lifecycle callers branch on zero against non-zero, and
the number itself is only printed.

## Open item for Mischa

The current build log already carries Mathlib's unused-instance warnings: 20 `linter.unusedDecidableInType`
notes and 34 `linter.unusedFintypeInType` notes in the log read above. That is the instance-binder defect
class from session 906. Nothing in the loop reads them. A report-only tally in the briefing would be small,
but it is detector-shaped, so it waits for Mischa's word.

## Limits

The probes are one file each. The build-log counts come from a log with no exit status. The trace claim
about `lake lint` and the `--fail-fast` behaviour come from Lake's source and help text, not from a run.
