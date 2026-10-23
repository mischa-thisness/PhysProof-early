**Completeness critique: PhysProof upgrade to v4.35 and use of the verified kernels**

**(1) Where verdicts and probes disagree, and what the evidence supports**

- **C8 against the kernels-v430 probe.** All three C8 verdicts say nobody has checked a v4.30 export with the v4.35 kernels. The probe did exactly that.
  - leanchecker, leanchecker-paranoid, nanoda, con-leche and con-ron all accepted a 1.49 GB export from v4.30.0-rc1. Only lean4lean failed, with "Decidable.intro unknown" at Nat.mod.
  - Report that 5 of 6 checkers work today, without upgrading.
  - The trustCompiler failure only affects whole-environment exports. The probe's closure export contains only the three standard axiom records.
  - Drop the argument based on con-leche's CI matrix. Direct evidence replaces it.
- **C5 against the probe: native_decide count, 34 vs 25.** Both are right; they measure different things.
  - 34 auxiliary axioms exist in total.
  - Only 25 are reachable from non-internal constants, according to `W/.scratch/kernels-v430/scan/nonstandard-axioms.tsv`.
  - Some of the 9 missing ones are in private theorems that nothing references. In `GapCorrectnessStructureNative.lean`, `endToEnd_alt_tail_verified` (line 983) and `allPositions_single1_verified` (line 1000) are private, use native_decide, and have no users in the four GapCorrectness files.
  - The probe summary also shows 1 internal sorryAx user, 66 internal native_decide users and 101 internal users of PhysProof axioms.
  - `lake check` and the closure export both ignore private or internal declarations that nothing reaches. State this as a scope limit on any "kernel-checked" claim.
- **C5 and C6: where `--paranoid` fails.** The source vote says at the axiom gate. Counter and scope say at the kernel stage. The kernel stage is correct for v4.35.0: con-leche and con-ron decline, nanoda hard-errors, and the axiom report is never printed.
  - Upstream master PR #15762 (merged 2026-10-19, no backport label) puts the axiom check first.
  - C6's first sentence ("kernel verdicts are printed even when the axiom gate fails") will therefore stop being true in a later release.
- **C1.** The source vote confirms it; counter and scope corrected it. Every correction adds to the claim and none contradicts it: say "first stable", and add #14607, #14609 and #14849. Both counter and scope read the GMP version 6.1.2 directly from the bundled `libgmp.a`. Only the version inside the `.so` is inferred.
- **C7.** Scope confirmed it; the other two corrected it. Accept the corrections:
  - `--from-export` skips the manifest and network steps.
  - "Not Linux" also covers Windows.
- **C14 against the probe.** The 3–4 h estimate is for whole-Mathlib exports at Kernel Arena speed. On PhysProof's closure the probe measured 23.4 min for all five checkers together. That is 138k records, against roughly 700k for all of Mathlib.
  - Report the measured figures, and say that whole-environment `lake check` is a different and roughly 5× larger object: 11,286 modules, 1.34× the size of Mathlib.
  - Memory: con-leche peaked at 18.0 GB with 8 jobs on the probe export. con-leche's own PERF.md reports 4–6 GiB for all of Mathlib. Treat 18 GB as unexplained until it is re-measured.
- **Incidents, already explained.**
  - The probe's note that `MAIN/.lake/lean4checker/.git/index` changed at 09:23:56 was caused by the C12 counter agent running `git status` there, which it admitted. That is a small write under MAIN and breaks the rules; tell Mischa.
  - The fork-v435 probe's comment that "someone may be partway through a port" refers to `/home/mischa/projects/Lean-QuantumInfo`. That work has mtimes of 2026-08-04 (C10 counter). It is an abandoned v4.33.0-rc2 attempt, not live work.

**(2) Questions the assessment has not answered**

- **Upgrading and using the kernels are separate decisions. Say so first.**
  - The verified-kernel benefit is available today through the closure-export route.
  - The v4.30.0-rc1 toolchain already ships a `leanchecker` binary: see `~/.elan/toolchains/leanprover--lean4---v4.30.0-rc1/bin` and `src/lean/LeanChecker.lean`, which supports `--fresh`. So `envcheck.sh` could drop the archived lean4checker now.
  - The closure export also re-checks the Mathlib and fork constants in the closure. That closes the "imported .oleans are trusted" gap noted in C2 and C12.
  - Still to do: run plain `lake check --from-export W/.scratch/kernels-v430/exports/std-all.ndjson` with the v4.35.0 `lake`. The probe never ran `lake check`; that run would give the official verdict.
- **The quantumInfo fork: physlib is a third option, and the assessment never measured it.** I checked this myself.
  - leanprover-community/physlib has a tag `v4.35.0` (af04d60b, Mathlib rev v4.35.0, `lean-toolchain` v4.35.0).
  - It contains all nine QuantumInfo modules PhysProof imports, under new paths:
    - `QuantumInfo/Channels/{Bundled,CPTP,Unbundled}`
    - `Measurements/POVM`
    - `States/Pure/Qubit`
    - `States/{Entanglement,Ensemble,Mixed/MState}`
    - `Entropy/{VonNeumann,SSA,Relative,DPI}`
  - Mischa already approved a move from quantumInfo to physlib as part of D6 (prop-2026-08-26-001).
  - Moving would avoid publishing a new fork branch to SourceHut, which needs Mischa's approval. The port is estimated at 56–96 failing declarations.
  - Not yet measured: whether declaration names and APIs differ, and how many sorries and axioms physlib's QuantumInfo has. The fork's 20 sorries and 1 axiom alone are enough to make whole-environment `lake check` fail.
- **The W trial build cannot show the import breaks it is meant to find.**
  - `W/.lake/packages/mathlib` contains "TRIAL SHIM" files for all four deleted modules (`Analysis/Matrix`, `Topology/Semicontinuous`, `Distribution/SchwartzSpace`, `Enumerative/Catalan`).
  - The trial uses the pinned fork c5b75059d, which fails its imports at v4.35. So no PhysProof module downstream of the 10 files that import QuantumInfo can be built.
  - There is still no count of PhysProof-side breaks at v4.35. The only figure is s787's 62, measured on about 358 files; the tree now has 845.
- **CI.**
  - `.build.yml` (SourceHut, debian/trixie, `ENVCHECK_TIMEOUT` 3600, 1 worker) has no `bubblewrap` package.
  - SourceHut VM RAM and time limits against the probe's peaks (18 GB for con-leche, 10 GB for the others) are unknown.
  - These also need updating:
    - `scripts/envcheck.sh` lines 59–111, which build the archived lean4checker.
    - `scripts/lean4checker-revision`.
    - `scripts/verify-checkout.py`, which records `checker.expected_revision` at lines 141–142.
    - `tests/envcheck-wrapper-regression.sh`.
- **Mac seat.**
  - The `lake check` sandbox is Linux-only, so the Mac would need `--inadvisably-no-sandbox`, which the tool itself calls untrustworthy.
  - `envcheck.sh` lines 77, 130 and 250 have Mac-specific branches.
  - Not checked: whether the macOS v4.35.0 toolchain bundles con-leche, con-ron, nanoda_bin and lean4lean. The `CMakeLists` builds them "explicitly in release CI", and I found no platform guard. Check by listing `~/.elan/toolchains/leanprover--lean4---v4.35.0/bin` on the Mac.
  - Also not checked: the Mac's RAM, and whether the arm64 Mathlib cache exists for v4.35.0.
- **Running `lake check` from a worktree is untested.** `W/.git` points into `/home`, which the sandbox replaces with tmpfs. Most seats work in worktrees.
- **Keeping the honest sorry/axiom design.**
  - Whole-environment `lake check` can never pass while the design's axioms exist. That includes the fork's sorries.
  - Proposal: a project gate that exports the standard-only closure, checks it with the five kernels (six after the upgrade), and reconciles the result with `.axiom-closure-census.json`. To that list, add the internal and private constants nothing reaches, using explicit names in the export list.
  - Not evaluated: `lake comparator` with a `permitted_axioms` list that names PhysProof axioms. Note that con-leche and con-ron still decline any non-standard axiom.
- **GapCorrectness native_decide sites.**
  - The chain StructureNative (552 s) → ScanChecks (2,542 s) is about 97% of the cold build's critical path.
  - Its native_decide axioms trust the v4.30 runtime, which links GMP 6.1.2.
  - Not measured: the build time of this chain under v4.35, given #8309 (Decidable becomes a structure) and #13956 (kernel limited by maxRecDepth). The hand-written isTrue/isFalse instances in `Brainfuck.lean` around line 182 need checking against #8309.
  - The two dead private native_decide theorems named above could simply be deleted.
- **Module-system warnings.**
  - PhysProof has 1,501 Mathlib import lines; the fork has 157. Unless each package's lakefile sets `allowNonModules := true`, every one of those lines produces a warning.
  - The fork needs its own setting.
  - Check whether any build-log parser or "0 warnings" gate treats these as failures (see the memory note output_scan_fails_open).
- **When to move to v4.36.**
  - v4.36.0-rc1 has no kernel-soundness fixes, and its bundled con-leche is not the faster build.
  - Inference from the roughly monthly cadence: v4.36.0 lands around mid-November.
  - Mathlib and physlib both have v4.35.0 tags now, so target v4.35.0.
- **Governance and coordination.**
  - prop-2026-08-02-006 expired on 2026-09-01, so a new level-3 proposal is needed.
  - The upgrade changes every file. It needs a freeze window with the Gemini integrator loop in MAIN and the Codex and Claude worker loops.
  - Every one of the 118 worktrees currently on v4.30 needs a new Mathlib cache.
- **Documentation that would need updating.**
  - `README.md:202` (version table).
  - `README.md:489` is wrong today: it says lean4checker is "Lean4Lean's executable" and replays "all .olean files through the verified kernel".
  - `docs/SESSION-PROTOCOL.md:36`, which also links Timeroot's repo instead of the SourceHut fork.
  - `docs/MATHLIB-BLOCKERS-REPORT.md:59,150`.
  - `docs/REPRODUCIBILITY.md:5`.
  - `docs/AXIOM-LEDGER.md` section 3.
  - `scripts/axle.py:20`: AXLE "tops out at 4.29". Its v4.35 support is unknown.
  - `.kernel-trust-report.json`, which says native_decide adds ofReduceBool. That is wrong even today.

**(3) Claims that should not be reported as written**

- C9: "Nat.div_eq/mod_eq old name reused". False; they are deprecated aliases.
- C9: "Mathlib now uses the module system". Mathlib was already 100% module files at the current pin. What is new is `requiresModuleSystem := true`, and it produces warnings only.
- C12: "last 11 runs timed out". The last 9 consecutive runs timed out, and 11 of the 12 runs since the last CLEAN. Also, the denominator is 762 of 845, not 844.
- C13: "critical path ~2,542 s" and the date 2026-10-06. The 2,542 s is one job's time; the critical path is about 3,523 s. The run was on 2026-10-07.
- C5: "exits 1 at the axiom gate on any toolchain". `lake check` only exists from v4.35.0, and with `--paranoid` it fails at the kernel stage.
- C4: "con-leche and con-ron accept only the three standard axioms". They also accept the pinned trust-compiler family.
- C8: "`lake check --from-export` on a v4.30 export fails the axiom step". True only for whole-environment exports.
- C10: "stalled on governance". The upgrade was approved twice and then deferred.
- C11: the error counts 40/2/1/1 "on v4.32.2". These were measured at v4.31 and are superseded by the fork-v435 measurement: Relative 29, POVM 2, Qubit.Basic 1, Ensemble 1, plus DPI 6 and Entanglement 2.
- C14: "3–4 h" as PhysProof's cost, and "con-leche ~100 s". Use the measured 23.4 min. The 100 s figure is for con-leche master, not the bundled 67f04630.
- C2: "ordinary elaborated code does not trigger them". The GMP bugs are an exception.
- Fork-v435: "1–2 days" and "+1–2 days" are guesses based on the fork's own past pace and must be labelled as estimates.

Downloads (physlib tree and lakefile, the v4.35.0 `CMakeLists`) and copies of the GapCorrectness sources are in `/tmp/claude-1000/-home-mischa-projects-PhysProof--claude-worktrees-affectionate-mestorf-67e2ea/1313f6cb-9344-41de-904c-c67cda9d1324/scratchpad/` under `crit-dl/`, `crit-dl2/` and `crit_*.lean`.