# Lean 4.36.0-rc2 publication: version docs and clean public clone (2026-10-31)

Claude Code worker (Opus 5.5), Project thread "Publish Lean 4.36.0-rc2 upgrade". Mischa's
"do all of this" (2026-10-31 17:19Z) asked for the post-landing steps after Gemini, the
named integrator, landed f3f5a99fc4a8 on main at 17:08Z. No session number was assigned, so
none is used. Builds used `LAKE_NO_EMIT=1`.

- Registry tasks: `claude-rc2-version-docs-2026-10-31` (docs/MATHLIB-BLOCKERS-REPORT.md,
  META/claude-project/PROJECT-INSTRUCTIONS.md, this directory) and
  `claude-rc2-version-docs-b-2026-10-31` (README.md, docs/GOTCHAS.md, NOTICE.md,
  docs/DISASTER-RECOVERY.md, docs/SESSION-PROTOCOL.md). README.md and docs/GOTCHAS.md were
  reserved by Codex Oct-23 claims until Codex released them at about 17:37Z.
- Base: f3f5a99fc4a8668c28effdeffdadf22759811178 (origin/main). Source commit: 311f38b04
  (signed). Branch: `claude/admiring-torvalds-b86a44`.

## Version-doc edits (311f38b04)

| File | Change |
|---|---|
| README.md:202, :516 | v4.36.0-rc1 to v4.36.0-rc2. The rc1 strings came from the abandoned Oct-23 checkpoint eb9a18d5c. |
| META/claude-project/PROJECT-INSTRUCTIONS.md:9 | The toolchain line now gives the RC2 pins and the public SourceHut QuantumInfo fork. It no longer says "a Forgejo fork that only resolves on the LAN". The same text must be pasted into the claude.ai Project instructions by hand. |
| docs/MATHLIB-BLOCKERS-REPORT.md | A dated banner says the v4.30 upstream-state findings are the session-234 baseline and were not re-checked against v4.36.0-rc2. Line 59 now reads "the `lean-toolchain` pin at session 234" instead of "active". The body is otherwise unchanged. |
| NOTICE.md:12 | The Schur row now describes what SchurHadamard.lean keeps after Mathlib 4.36 absorbed PR #37297: two nonassociative Kronecker identities. It no longer calls the file a verbatim backport pending deletion. |
| NOTICE.md:20 | QuantumInfo is a Lake git dependency on the public fork, not a `../Lean-QuantumInfo` path dependency. |
| docs/SESSION-PROTOCOL.md:36 | The "fork" link now points at the fork that is actually pinned, with the upstream named beside it. |
| docs/DISASTER-RECOVERY.md:145-146 | No sibling clone or quantumInfo symlink is needed; `setup-worktree.sh` copies a private `.lake`. |
| docs/GOTCHAS.md:34 | The exponentiation.threshold default is 256 in v4.30.0-rc1 and still 256 in the RC2 source (`Lean/Util/SafeExponentiation.lean`). |

Method: workflow wf_c23179fc-9fc. Two read-only finders searched by literal version
strings and by reading the setup and reproducibility docs, finding 89 unique hits. All 40
CURRENT_WRONG/UNSURE candidates then went to two skeptics, one checking the classification
and one checking that the replacement is true. Per-candidate votes are in
`version-sweep.json`. Only candidates that no skeptic refuted were edited, apart from the
blockers-report qualifier: there both skeptics judged the body historical and recommended a
dated banner instead of body edits, and that is what was done.

Found but deliberately not edited (follow-ups, each needs its owner or a build):
- Lean docstrings that still call the old pin current: Lean4LeanAdapter.lean:11/54/121,
  Soundness.lean:201/228/298/299, PermanentPosSemidef.lean:96/121,
  CylindricalExtension.lean:87, Interpreter.lean:382, SchurHadamard.lean:68,
  PresentationVanKampen.lean:5. MathLibDebt.lean:90 is in the
  `claude-honesty-docstrings-2026-10-26` reservation. These need a Lean build.
- dashboard/src/data/glossary-entries.json, entry `tactic-decide`, says "the project's Lean
  4.36.0-rc1 toolchain". Editing it changes the entry fingerprint and requires renewing the
  dated source review. docs/generated/dashboard-glossary.md is generated from it; its other
  v4.30 mentions are dated review stamps.
- docs/GOTCHAS.md:24 (Mathlib now has `abs_sub`) and :28 (the native_decide mechanism in
  the RC2 source differs from the session-187 description). These are not version strings.
- README.md:191 links the upstream library name, which is defensible as written.
  dashboard/.planning/physproof-studio defaults to v4.30.0-rc1 (an April prototype).

## Clean public-clone verification of f3f5a99fc4a8

Directory `~/projects/PhysProof-scratch/rc2-public-verify-2026-10-31/` (outside every
checkout). The bulk history came from the anonymous https://git.sr.ht/~thisness-us/PhysProof-alpha clone,
which was then at 52e2b955. The 184 RC2 commits, not yet public, were fetched from the
canonical repository by exact SHA, giving the same commit and tree (edbf8f09eed9). The run
used `GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1` and `scripts/verify-checkout.py`
with fresh Mathlib, npm and browser caches. Every Lake dependency was materialized from the
manifest's public URLs, including `quantumInfo: fetching revision '9eed7dc0…' from
https://git.sr.ht/~thisness-us/Lean-QuantumInfo`. Each package HEAD matches its pin.

Receipt: `verification-f3f5a99fc4a8/receipt.json`, SHA-256
4bf7d85f0b026d74a14142e129560b11c6be819b8ece19fadeaf59547bc4f38d, `passed: false`.

| Step | Exit | Note |
|---|---|---|
| mathlib-cache (dependency resolution) | 0 | public Mathlib cache and all ten packages |
| build (`scripts/lake-build.sh`) | 0 | full build, 20,407 jobs |
| statement-regressions, catalogue scan and classification | 0 | |
| tooling, replay-wrapper, trust-scanner, kernel-wrapper tests, docs verifier, state policy, dashboard-syntax | 0 | |
| integrity | 2 | three gates fail; see below |
| dashboard-build | 1 | Papers/materials-technology/build.py fails; see below |
| glossary-readers | 2 | `make glossary-test`: HARD new-module-review for modules added since the last glossary review |
| dashboard-smoke | 1 | wrangler dev never became ready, which follows from the failed dashboard build |

Integrity failures, all present at f3f5a99:
1. omnibus-check: the RC2 edits shifted `MerminGHZTest.lean:488` to `:489`, so
   `PhysProof/Validation/Omnibus.lean` is stale. Fix: `python3 scripts/generate-validation-omnibus.py`.
2. architecture-layers: two new upward imports that are not in the baseline,
   `PhysProof.Axioms.MathLibDebt -> PhysProof.Analysis.MargolusLevitinBound` and
   `-> PhysProof.Analysis.OrthogonalizingSpectralEvolution`.
3. imports: 57 files contain `import Mathlib`, against a baseline of 50.

Public-reproducibility defect: `Papers/materials-technology/build.py` runs `git show
18a794490eda…:PhysProof/Validation/QuantumInfo/CHSHPrediction.lean`. Commit 18a794490 exists in
the canonical object store, but no ref and no ancestor of main contains it, so a public
clone cannot run `npm run build` and therefore cannot build the dashboard. A deploy from
the canonical checkout is unaffected. Fixing it means re-binding the paper review to a
reachable revision, which is the paper owner's decision.

Not established: a fetch from a machine off this LAN. The fetch here was anonymous public
HTTPS with private git configuration disabled, but it ran on the LAN host. Codex's
independent cold build of the same commit, with no caches, also passed (20,407 jobs; receipt
SHA-256 5f570da5…, in Codex's audit directory).

## Publication receipts (canonical checkout)

- SourceHut: `make sync-srht` printed `SourceHut synced (verified f3f5a99fc)`. Anonymous
  `git ls-remote https://git.sr.ht/~thisness-us/PhysProof-alpha refs/heads/main` returned
  f3f5a99fc4a8668c28effdeffdadf22759811178 (2026-10-31 ~21:21Z).
- Main `.lake`: with `.lake-build.lock` held, `build`, `packages` and `config` were moved
  to `*.v430-2026-10-31` (kept for rollback) and replaced by reflink copies of the clean
  clone's verified build and packages. All ten packages match the manifest, and quantumInfo
  now has the public origin URL. `LAKE_NO_EMIT=1 bash scripts/lake-build.sh` in main printed
  "Build completed successfully (20407 jobs)", exit 0, at 21:22:17Z: 10,197 replayed, none
  recompiled. `_build_status.py`: clean. Stale or missing .ilean files: 0 of 1061.
- Deploy of f3f5a99 from the canonical checkout: started after this submission; its
  readback is reported in the agent mailbox and the Project thread, not in this commit.
