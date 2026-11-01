# Codex RC2 port, batch `sprinkling-2d-refinement`

Evidence for registry task `claude-codex-port-sprinkling-2d-refinement-2026-11-01`. It carries Codex's 1 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` plus batch(es) `myrheim-meyer` integrated first |
| Codex heads merged | `dc418fc7a7a2aa864b22a9db525b025b1923e6ad` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `a819c0aba74f8470a2f1c64c9cd62401b1d54800` |
| Patched tree | `a819c0aba74f8470a2f1c64c9cd62401b1d54800` (local candidate commit `9859c463f8f4ee4d206a77d09e909a2602709270`) |
| port.patch | sha256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`, files: none (builds unchanged) |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `myrheim-meyer-2d-refinement-review-2026-10-27` | `dc418fc7a7a2aa864b22a9db525b025b1923e6ad` | `codex/myrheim-meyer-2d-refinement-review-2026-10-27` | `META/myrheim-meyer-2d-refinement-review-2026-10-27`, `PhysProof/Foundations/Pregeometry/Sprinkling.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:09Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> <main with myrheim-meyer integrated>
git merge --no-ff dc418fc7a7a2aa864b22a9db525b025b1923e6ad
git apply --index META/claude-codex-port-2026-11-01/sprinkling-2d-refinement/port.patch
git write-tree   # expect a819c0aba74f8470a2f1c64c9cd62401b1d54800 on the candidate base recorded in candidate.json
```

## What the patch changes

Nothing: every module of this batch builds unchanged on RC2.

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Foundations.Pregeometry.Sprinkling` exited 0 after 69.1 s: Build completed successfully (20413 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):

| Detector | Base | Candidate | Added | Removed |
|---|---|---|---|---|
| conditional-form | 28 | 28 | 0 | 0 |
| unused-hyp | 485 | 485 | 0 | 0 |
| axiom-discharge | 56 | 55 | 0 | 1 |
| exfalso | 1 | 1 | 0 | 0 |
  - removed `axiom-discharge`: `myrheimMeyer_2d` (PhysProof/Foundations/Pregeometry/Sprinkling.lean:316, MyrheimMeyer2dHolds.placeholder)

- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with (a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), (b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and (c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.

| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |
|---|---|---|---|---|---|---|---|
| Sprinkling | 37/37/37 | 0 | 0 | 0 | yes | yes | yes |

## Existing main file

`PhysProof/Foundations/Pregeometry/Sprinkling.lean` exists on main. It is unchanged on main since Codex's base (`git log 71075c2de..6e341a143` on the path is empty), so RC2 main did not change its declarations. Codex's version compiles unchanged on RC2; `port.patch` is empty. RC2 type dumps, main's build against this candidate: no main declaration is dropped or retyped; `MyrheimMeyer2dHolds` changes kind from opaque Prop to a concrete def (2D Minkowski diamond statistics: pair comparability probability 1/2, iid mean fraction 1/2 for n ≥ 2, Poisson mean pair count r²/4, unconditional mean fraction (1-e^{-r}(1+r))/2, conditioned mean 1/2) and `MyrheimMeyer2dHolds.placeholder` from axiom to theorem; `myrheimMeyer_2d_finite_poisson_bias` and `myrheimMeyer_2d_realized_controls` are added. The axiom-discharge detector loses `myrheimMeyer_2d`. The file's other two opaque predicates and axioms stay. Approval on record: `META/myrheim-meyer-2d-refinement-review-2026-10-27/approval.json` ("Approve the concrete 2D refinement (Recommended)", a direct human reply in Codex's chat, 2026-10-28). The integrator will still check at integration that the def carries at least the content the docstrings claimed for the opaque Prop. Audit notes: Codex wrapped the PLAIN `breaks:` field over three lines, which the project parser reads as one line; the reviewer's request to say that r is the total Poisson mean, not the sprinkling density, was not applied.

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (myrheim-meyer-2d-refinement-review-2026-10-27): Codex wrapped the PLAIN `breaks:` field over three lines. The project parser reads only the first line, so the caveat is cut off mid-sentence and the rest spills into the analogy text.
- **minor** (myrheim-meyer-2d-refinement-review-2026-10-27): Codex turned the axiom into a proved theorem but did not update the files that use it. The in-house build-queue registry still lists it as a live axiom. The companion paper and the generated ledgers still describe myrheimMeyer_2d as discharged by an opaque axiom.
- **minor** (myrheim-meyer-2d-refinement-review-2026-10-27): The independent reviewer asked that the public docstring say r is the total Poisson mean, not the sprinkling density. That request was not applied.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- none

## For the integrator

- Stale consumer: `PhysProof/Axioms/MathLibDebt.lean:1497` still lists "MyrheimMeyer2dHolds.placeholder" as a frontier axiom (line at 6e341a143); generated axiom stores regenerate.
- Depends on batch `myrheim-meyer` (imports `MyrheimMeyerPoisson`).
- None of this batch's new modules is imported by `PhysProof.lean` except through the modified main file, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
