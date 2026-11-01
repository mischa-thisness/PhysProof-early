# Codex RC2 port, batch `spin10-anomaly-refinement`

Evidence for registry task `claude-codex-port-spin10-anomaly-refinement-2026-11-01`. It carries Codex's 1 submitted Lean 4.30 task(s) below onto Lean v4.36.0-rc2 main. Codex keeps attribution and its submitted claims; this directory holds only the RC2 repair (`port.patch`) and its receipts, per the integrator's route A (2026-11-01).

| Field | Value |
|---|---|
| Author / model | Claude Code worker (Opus 5.5), Codex RC2 port thread; port and review by Opus 5.5 subagents |
| Authorization | Mischa, project chat 2026-11-01 01:44Z, "Do what is best for all open questions" (answering the coordinator's offer of a porting thread); route chosen by the integrator thread |
| Integration base | origin/main `6e341a1436d059a9c86ec545f910422becbad5ae` plus batch(es) `spin10` integrated first |
| Codex heads merged | `5d38401dad318ffdfc1a2da3126c04ea4414cf2e` (chain tips; every task head below is an ancestor) |
| Merge tree (before patch) | `77c0eb6b6201a2c9ef4e2dd731eb37ee69626265` |
| Patched tree | `77c0eb6b6201a2c9ef4e2dd731eb37ee69626265` (local candidate commit `66b8b8166401b0e28f177a7373f217355ac281a9`) |
| port.patch | sha256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`, files: none (builds unchanged) |
| Toolchain | leanprover/lean4:v4.36.0-rc2, Mathlib `9d581dfff2e41de989072ea63abf3daf69311520`, QuantumInfo `9eed7dc0387f29f24f6f746163d4d9613de0c680` |
| Session | none assigned, none invented; every build ran with `LAKE_NO_EMIT=1` |

## Codex tasks in this batch

| Task | Submitted head | Branch | Scopes | Registry state |
|---|---|---|---|---|
| `spin10-anomaly-concrete-refinement-2026-10-26` | `5d38401dad318ffdfc1a2da3126c04ea4414cf2e` | `codex/spin10-anomaly-concrete-refinement-2026-10-26` | `META/spin10-anomaly-concrete-refinement-2026-10-26`, `PhysProof/Physics/GUT/AnomalyCancellation.lean` | submitted |

`tasks.json` has the full rows as read from `coordination.py status` at 2026-11-01T03:33:08Z.

## How to reproduce the candidate

```sh
git switch -c <integration-branch> <main with spin10 integrated>
git merge --no-ff 5d38401dad318ffdfc1a2da3126c04ea4414cf2e
git apply --index META/claude-codex-port-2026-11-01/spin10-anomaly-refinement/port.patch
git write-tree   # expect 77c0eb6b6201a2c9ef4e2dd731eb37ee69626265 on the candidate base recorded in candidate.json
```

## What the patch changes

Nothing: every module of this batch builds unchanged on RC2.

## Validation

- **Build.** `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof PhysProof.Physics.GUT.AnomalyCancellation` exited 0 after 82.2 s: Build completed successfully (20413 jobs). Error lines: 0. Log: `build.log.gz`, receipt: `build-receipt.json`. The default target `PhysProof` is named so that every root consumer of a modified main file is rebuilt; the batch modules are named because the root does not import them.
- **Honesty detectors** (`detector-diff.json`, run with `--root` on exported trees of the base and the candidate; keys exclude line numbers):

| Detector | Base | Candidate | Added | Removed |
|---|---|---|---|---|
| conditional-form | 28 | 28 | 0 | 0 |
| unused-hyp | 479 | 479 | 0 | 0 |
| axiom-discharge | 56 | 55 | 0 | 1 |
| exfalso | 1 | 1 | 0 | 0 |
  - removed `axiom-discharge`: `anomaly_cancels_spin10_spinor` (PhysProof/Physics/GUT/AnomalyCancellation.lean:369, Spin10SpinorAnomalyFreeHolds.placeholder)

- **Statement preservation** (`preservation-receipt.json`, `tools/preserve-port.py`). The ported, Lake-built declarations are compared with (a) Codex's original source compiled on the same RC2 toolchain by the probe frontend `tools/ForceFrontend.lean.txt` (structural type hashes, and data-value hashes with proof subterms erased), (b) Codex's own Lean 4.30 build in Codex's task worktree (pretty-printed types), and (c) source text: declaration headers, `assert_pure_kernel`/`assert_no_sorry` lines byte-identical, `#print axioms` set, and no added sorry/admit/native_decide/axiom/opaque/implemented_by/maxHeartbeats tokens.

| Module | Decls (ported/RC2-orig/4.30) | Type hash changed | Data changed beyond proofs | pp type differs vs 4.30 | Headers identical | Guards identical | Preserved |
|---|---|---|---|---|---|---|---|
| AnomalyCancellation | 48/48/55 | 0 | 0 | 0 | yes | yes | yes |

## Existing main file

`PhysProof/Physics/GUT/AnomalyCancellation.lean` exists on main. It is unchanged on main since Codex's base (`git log 1d6d34264..6e341a143` and `71075c2de..6e341a143` on the path are empty), so RC2 main did not change its declarations. Codex's version compiles unchanged on RC2; `port.patch` is empty. RC2 type dumps, main's build against this candidate: no main declaration is dropped or retyped; `Spin10SpinorAnomalyFreeHolds` changes kind from opaque Prop to a concrete def (both chiralities: finrank 16, irreducible, symmetric cubic trace zero for every so(10) triple) and `Spin10SpinorAnomalyFreeHolds.placeholder` from axiom to theorem; `spin10_anomaly_coordinate_derivative` and `spin10_anomaly_quadratic_control` are added (`preservation-receipt.json`, fields `main_*`). The axiom-discharge detector loses `anomaly_cancels_spin10_spinor`. This is a public statement refinement that retires a named axiom and gains content in every `GrandUnification` capstone that uses the Prop as a conjunct (GrandUnification.lean:444, :707). Approval: the integrator thread reported Mischa's 02:44Z reply in that thread, "What ever you think is best, execute", and approved the change on condition that integration review confirms it is a strengthening (the concrete def carries at least the content the old docstrings claimed for the opaque Prop; the placeholder theorem uses no axiom, sorry or native_decide; each capstone only gains content). I relay that; I did not see the message myself. Audit note: the Prop's third conjunct concerns the Lie-algebra action and is not tied inside the Prop to the group representation of conjunct two, and the Prop alone does not exclude a zero action; the nonzero and group-link controls (`spin10_anomaly_quadratic_control`, `spin10_anomaly_coordinate_derivative`) are separate theorems. The old docstring's stronger rationale (no cubic invariant for so(10), hence every representation anomaly-free) is not proved. Codex disclosed both.

## Review of Codex's originals

An independent audit agent compared each task's report, outcome and boundary files with the Lean it submitted (rev 5bbe7080f), looking for dropped content, vacuity, conditional form and degenerate controls. Findings for this batch (`review-findings.json`):

- **minor** (spin10-anomaly-concrete-refinement-2026-10-26): After the refinement, downstream prose in GrandUnification still says the Spin(10) anomaly conjunct is 'held by the named build-queue axiom Spin10SpinorAnomalyFreeHolds.placeholder'. Its @audit axiom-trace still lists the placeholder as an axiom. That is now false: the placeholder is a theorem with closure [propext, Classical.choice, Quot.sound].
- **minor** (spin10-anomaly-concrete-refinement-2026-10-26): The frontier-research axiom ledger still lists "Spin10SpinorAnomalyFreeHolds.placeholder", which is now a theorem. frontierResearchCount and scripts/axiom-stratification.py's Level-4 classification therefore over-count by one retired axiom.
- **minor** (spin10-anomaly-concrete-refinement-2026-10-26): The public Prop's meaning changed under an unchanged name. Its third conjunct is about a Lie-algebra action that the Prop itself never ties to the group representation in conjunct 2. Within the Prop, nothing excludes the zero-action model, where the cubic trace vanishes trivially. Consumers such as GrandUnification receive the Prop without the separate controls. The old docstring's stronger rationale, that so(10) has no symmetric cubic invariant and so every representation is anomaly-free, is not proved.
- **minor** (spin10-anomaly-concrete-refinement-2026-10-26): The file's other headline theorems have no assert_pure_kernel guard. Only the five Spin(10) declarations Codex changed or added are guarded, plus the pre-existing assert_no_sorry on anomaly_cancels_spin10_spinor. This gap already existed on main; Codex did not introduce it.

## Review of the port

An adversarial verifier re-read every hunk of the diff, re-checked the build logs and re-elaborated the edited leaf files. Findings:

- none

## For the integrator

- Stale consumers to fix in the same landing (not touched by this patch): `PhysProof/Axioms/MathLibDebt.lean:1497` ("MyrheimMeyer2dHolds.placeholder") and `:1559` ("Spin10SpinorAnomalyFreeHolds.placeholder") still list the retired names as frontier axioms; `PhysProof/Targets/GrandUnification.lean:71`, `:417`, `:441`, `:705` docstrings say the Spin(10) conjunct is axiom-held, and `:613` has an `@audit type:axiom-trace` comment naming `Spin10SpinorAnomalyFreeHolds.placeholder` (line numbers at 6e341a143). Generated stores (`.axiom-closure-census.json`, `.axiom-dependency-matrix.json`, `.axiom-discharge-report.json`, `.axiom-stratification.json`) regenerate.
- Depends on batch `spin10` (the anomaly head's ancestry includes the three Spin10 heads).
- None of this batch's new modules is imported by `PhysProof.lean` except through the modified main file, so the default build does not compile them unless they are wired into the root import list (integrator-owned).
- The integrator closes the Codex tasks above with `integrate` once their heads are ancestors of main, and this port task likewise.

## Limits

- The preservation comparison against RC2 is exact only for declarations that elaborated in the original source on RC2; where the original failed to elaborate (the reason for the port), the comparison falls back to the 4.30 pretty-printed type and the header text. These cases are listed per module in `preservation-receipt.json`.
- A successful build is local evidence for this candidate tree, not an exact-commit verification receipt for main (docs/REPRODUCIBILITY.md).
