# Verified kernels (v4.35.0 bundle) on PhysProof's existing v4.30.0-rc1 build

Work dir: .scratch/kernels-v430 (gitignored, .gitignore:58 `.scratch/`).
Machine: 24 cores, 62 GiB RAM (22 GiB in use at start), 126 GiB swap. A separate v4.35.0 trial
`lake build` was running in the worktree W throughout (PIDs 2902751 lake, lean children, cwd = W);
it competes for CPU/RAM, so wall times below are upper-ish bounds.

## Step 1 — provenance (2026-10-19)
- `git -C MAIN rev-parse HEAD` = 3aecebab5513f1cbebc199eb30ebd2efe37c6e10 (2026-10-18 17:45 -0600)
- MAIN/lean-toolchain = leanprover/lean4:v4.30.0-rc1
- MAIN/.lake/build/lib/lean/PhysProof.olean mtime 2026-10-18 17:34:49.918 -0600, 87976 bytes; 845 PhysProof .olean files
- MAIN/.build-status.json: state "passed", revision 4e94876b03ec98c626aa779b865566e09c93cd0f,
  started 2026-10-18T23:31:49Z finished 23:34:50Z, exit_code 0, sources_clean true, inputs_unchanged true
- `git diff --stat 3aecebab5 4e94876b0 -- '*.lean'` is empty => the built revision and HEAD have identical Lean sources.
- MAIN working tree: 38 dirty entries, none are .lean / lakefile / manifest / toolchain (JSON reports, dashboard, JOURNAL).
- No lake/lean process has cwd or args under MAIN/.lake (the only lean/lake processes are W's v4.35.0 trial build).
  => MAIN/.lake is quiescent; oleans read-only from here on.

## Tooling note
`/usr/bin/time` is NOT installed on this host (no GNU time binary at all; `time` is only the zsh
keyword). All timings/RSS below come from `ptime.py` (in this dir): it runs the command in its own
session, enforces the timeout by killing the process group, and reports wall seconds, exit status,
user/sys CPU and peak RSS = ru_maxrss of getrusage(RUSAGE_CHILDREN) (same quantity GNU time
reports as "Maximum resident set size"). Each run's report is saved as `<step>.time`.

## Step 2 — lean4export at v4.30.0-rc1
- `git clone https://github.com/leanprover/lean4export lean4export && git checkout v4.30.0-rc1`
  -> fb517af7d71065b28c256348afdf764308acc369 (2026-04-02, "chore: bump toolchain to v4.30.0-rc1 (#31)")
- lean-toolchain = `leanprover/lean4:v4.30.0-rc1` (confirmed); lake-manifest has no packages.
- Export.lean writes metadata exporter {name lean4export, version 3.1.0}, format {version 3.1.0}.
- Added (untracked, not upstream): `ExportFile.lean` (exe `lean4export-file`: reads constant names
  from a JSONL file, one JSON array of name components per line, so names round-trip exactly;
  otherwise identical to upstream Main: importModules, initState, dumpMetadata, dumpConstant each)
  and `AxiomScan.lean` (exe `axiomscan`, step 3). lakefile.toml gained two `[[lean_exe]]` stanzas.
  Upstream `Main.lean` / `Export.lean` unchanged (`git diff --stat` only shows lakefile.toml).
- Build: `lake build lean4export lean4export-file axiomscan` with the v4.30.0-rc1 lake
  (PATH=<v4.30.0-rc1>/bin). First attempt exit 1 (my AxiomScan used `SMap.size`, absent in
  4.30; lean4export + lean4export-file built fine), fixed, second attempt exit 0,
  wall 4.17 s, peak RSS 1.58 GB (first attempt 9.18 s, 1.51 GB). Receipts: step2-build.{time,log,err}.

## Pipeline smoke test (before step 3 finished)
- `lean4export-file` on `["Nat","add_comm"]` with `Init` imported: exit 0, 0.47 s, 0.72 GB RSS,
  1138 lines / 60701 bytes; metadata `"lean":{"githash":"714601baf118066cbf3f282361339c6d06665b2a","version":"4.30.0-rc1"}`, format 3.1.0; 0 axiom records.
- All six v4.35.0 checkers accept it (exit 0): con-leche "accepted 37 declarations (--verified)",
  con-ron "accepted 37 declarations (--verified)", nanoda "Checked 52 declarations with no
  typechecker errors, 1 pretty printer errors: [Unable to print axioms]" (exit 0), leanchecker and
  leanchecker-paranoid "Lean default kernel accepts the solution", lean4lean "checked 37 declarations".
  Receipts: results/smoke-*.{time,out,err}.
- Scan bookkeeping (corrected): run 1 (every constant cross-checked against Lean.collectAxioms)
  was too slow and I killed it myself (SIGTERM, exit -15 after 623 s). Run 2 (stride 20) was
  still alive when I mistook run 1's leftover .time file for its end, and I launched run 3
  (stride 50, `setsid -f`) on top of it; I then killed run 2 (exit -15 after 174 s,
  receipt step3-scan.run2-killed.time). Only run 3's outputs are used below.

## Step 3 — axiom closure of every PhysProof constant (v4.30.0-rc1, MAIN oleans read-only)
- LEAN_PATH (LEAN_PATH.txt) = MAIN/.lake/build/lib/lean + packages aesop, batteries, importGraph,
  LeanSearchClient, mathlib (0c154d671), plausible, proofwidgets, Qq, quantumInfo (c5b75059d);
  `Cli` has no build dir (not imported). No lake was run in MAIN.
- Command (run 3): `setsid -f ptime.py -t 3600 -- env PATH=<v4.30.0-rc1>/bin LEAN_PATH=... CROSSCHECK_STRIDE=50 axiomscan scan PhysProof`
  exit 0, wall 551.76 s, user 481 s, peak RSS 6.87 GB (receipt step3-scan.{time,err}; outputs scan/).
  Import 2.5 s (800,816 constants, 11,287 modules); Tarjan SCC pass over the PhysProof-reachable
  graph 12.9 s (149,303 nodes, 7,094,954 edges); the rest (536 s) is almost all the Lean.collectAxioms
  cross-check (521 s for 1,054 calls, ~0.5 s/call).
- Method: (A) my own iterative Tarjan SCC + axiom-set propagation, edges = CollectAxioms' relation
  (type+value consts; inductive -> ctors; ctor/rec/axiom -> type; quot -> none);
  (B) Lean's own `Lean.collectAxioms` on every 50th PhysProof constant plus every notable name.
  Agreement: 1,054 checked, 0 mismatches (scan/crosscheck-mismatches.txt empty).
- PhysProof constants (defining module starts with `PhysProof`): 48,822 incl. internal; 34,840 non-internal
  (`Name.isInternal` false; note this excludes `_private.*` names, which are internal).
- Non-internal, exclusive class (priority sorryAx > physproof-axiom > native_decide > trustCompiler > other):
  standard-only 34,357 (98.6%); sorryAx 50; physproof-axiom 401; native_decide 32;
  trustCompiler/ofReduceBool 0; other-axiom 0. Multi-label: physproof-axiom 405 (4 also use sorryAx).
- Standard-only by kind: theorem 20,472; def 11,560; ctor 918; rec 666; inductive 665; opaque 76.
  Non-standard by kind: sorryAx 47 thm + 3 def; physproof-axiom 194 thm, 88 def, 110 axiom, 3 ind/3 ctor/3 rec;
  native_decide 32 thm.
- Internal (not counted above): standard-only 13,814; physproof-axiom 101; native_decide 66; sorryAx 1.
- Distinct non-standard axioms reached by non-internal constants: 157 = 131 PhysProof-declared
  + 25 `..._native.native_decide.ax_*` + sorryAx; NONE from Mathlib / QuantumInfo / Lean core
  (no Lean.trustCompiler / ofReduceBool use anywhere). PhysProof declares 165 axioms in total
  (110 non-internal + 55 private), 34 of them native_decide auxiliaries. scan/nonstandard-axioms.tsv.
- Notable (scan/notable.tsv; 79 names = the 3 named + 76 `*_unconditional`): 51 standard-only,
  22 physproof-axiom, 6 sorryAx. Standard-only: PhysProof.it_from_bit, PhysProof.gapDetectorUnary_correct,
  PhysProof.bfRunOnInputImplFast_ne_bfRunOnInput (axiom set EMPTY), it_from_bit_not_LHV_unconditional,
  truncation_eigenvalue_upper_bound_unconditional, KraftInequalityHolds.placeholder_unconditional,
  stones_theorem_unconditional, PregeometryTarget.pregeometry_thesis_unconditional, ... .
  Not standard-only: lattice_to_wightman_unconditional, yang_mills_3d_mass_gap_unconditional,
  yang_mills_existence_and_mass_gap_unconditional, SU2Irreps.clebschGordanDecomp_unconditional,
  OS_reconstruction_unconditional, cpt_theorem_unconditional (PhysProof axioms);
  horizontalLift_exists_unconditional, latticeGapSurvivesContinuumLimit_unconditional,
  GridAreaLaw.uniform_area_law_unconditional (sorryAx).
- Lead re-check: PhysProof/Foundations/ItFromBit/GapCorrectness*.lean contain NO `axiom` declaration
  (all 5 grep hits are the comment line "axiom per use)..."); they contain native_decide users only.
- Saved: scan/standard-only.txt (34,357 names, Name.toString), scan/standard-only.jsonl (same names
  as JSON component arrays, the exporter's input), scan/constants.tsv (all 48,822 with kind/module/class/axioms).

## Step 6 (a)/(b) — axiom negative controls (run early, while step 4 exported)
Exports (lean4export-file, PhysProof imported): exit 0, 4.3 s / 4.95 s, 6.74 GB RSS each.
- (a) `PhysProof.SU2Irreps.clebschGordanDecomp_unconditional` (module PhysProof.Algebra.LieGroup.SU2Irreps;
  its ENTIRE axiom set is {PhysProof.SU2Irreps.clebschGordan_equivariant_iso_inhabited_axiom}) ->
  exports/ctl-ppaxiom.ndjson, 175 lines, 10,846 B, 1 axiom record (that axiom). No ItFromBit
  constant uses a PhysProof-declared axiom, so (a) is taken from SU2Irreps.
- (b) `PhysProof.scan_iter_frame_0` (GapCorrectnessFrames, `by native_decide`; axiom set
  {PhysProof.scan_iter_frame_0._native.native_decide.ax_1_1}) -> exports/ctl-native.ndjson,
  13,314 lines, 736,910 B, 1 axiom record (that axiom).
Verdicts (all six checkers; results/ctl-*-*.{time,out,err}; each < 0.2 s, < 106 MB RSS):
| checker | (a) PhysProof axiom | (b) native_decide axiom |
|---|---|---|
| con-leche --verified --jobs=8 | exit 2 DECLINE: "not implemented yet: non-standard axiom (PhysProof.SU2Irreps.clebschGordan_equivariant_iso_inhabited_axiom) [at axiom ..., fold position 18]" | exit 2 DECLINE: same message for PhysProof.scan_iter_frame_0._native.native_decide.ax_1_1, fold position 354 |
| con-ron --verified --jobs=8 | exit 2 "declined: non-standard axiom [at axiom ..., fold position 18]" | exit 2, same, fold position 354 |
| nanoda_bin (lake-style config) | exit 101 Rust panic "declaration not found in infer_const, <axiom>" (unpermitted axiom skipped, then used) | exit 101, same panic for the native axiom |
| leanchecker --from-export | exit 0 "Lean default kernel accepts the solution" (the kernel admits declared axioms; `lake check` polices axioms in a separate pass) | exit 0 accepts |
| leanchecker-paranoid --from-export | exit 0 accepts | exit 0 accepts |
| lean4lean --import | exit 0 "checked 10 declarations" | exit 1 "uncaught exception: at Nat.mod: (kernel) unknown constant 'Decidable.intro'" — NOT an axiom verdict: a v4.30 export has no `Decidable.intro`: v4.30.0-rc1 Init/Prelude.lean:971 has `class inductive Decidable` with ctors isFalse/isTrue, while v4.35.0 Init/Prelude.lean:1146 has `class Decidable` with ctor `intro` (lean4 PR #8309 per the v4.35.0 release notes); lean4lean's Nat.mod handling expects the v4.35 shape |

## Step 4 — export of the closure of ALL 34,357 standard-only non-internal PhysProof constants
- Command: `setsid -f ptime.py -t 5400 --stdout exports/std-all.ndjson -- env PATH=<v4.30.0-rc1>/bin LEAN_PATH=... lean4export-file scan/standard-only.jsonl PhysProof`
- exit 0, wall 83.75 s, user 80.3 s, peak RSS 8.80 GB (receipt exports/std-all.{time,err}).
- exports/std-all.ndjson: 1,487,872,347 bytes (1.49 GB), 27,240,074 lines,
  sha256 31931baed7a34ebb9ba2f2ef6d18c2ba0cf4cbf660c4cd9ddca5731cf7953891; metadata lean 4.30.0-rc1
  githash 714601baf118066cbf3f282361339c6d06665b2a, exporter lean4export 3.1.0, format 3.1.0.
- Census (census.py -> exports/std-all.census.json): 901,048 name / 5,975 level / 26,194,835 expr records;
  declaration records: thm 104,326, def 31,445, inductive 2,239 (blocks), opaque 198, quot 4, axiom 3
  = 138,215 records naming 143,405 constants. Axiom records are EXACTLY propext, Quot.sound,
  Classical.choice (no sorryAx, no Lean.trustCompiler/ofReduceBool, no PhysProof/native axiom).
  PhysProof-named records in the closure: thm 27,399, def 12,521, inductive 663, opaque 76 (40,659; includes
  internal/private PhysProof helpers reached from the 34,357 roots).
- The whole standard-only set exported in one go (no subset was needed): 84 s << 60 min.

## Step 5 — bundled v4.35.0 checkers on exports/std-all.ndjson (sequential, each ptime -t 5400, LEAN_ABORT_ON_PANIC=1 as lake sets)
Runner: `run-checkers.sh exports/std-all.ndjson std-all` (launched with setsid -f; log results/std-all.runner.log;
per-checker results/std-all-<checker>.{time,out,err}). Commands exactly as in run-checkers.sh.
Columns: exit, wall s, user s, sys s, peak RSS.
- con-leche --verified --jobs=8: exit 0, 158.34 s, 586.3 s user, 72.2 s sys, 18.00 GB — "con-leche: accepted 138215 declarations (--verified)"
- con-ron --verified --jobs=8: exit 0, 68.70 s, 256.8 s, 17.3 s, 13.13 GB — "con-ron: accepted 138215 declarations (--verified)"
- nanoda_bin results/std-all-nanoda.json (use_stdin false, export_file_path, permitted_axioms
  [propext, Classical.choice, Quot.sound], unpermitted_axiom_hard_error false, num_threads 8,
  nat_extension true, string_extension true, print_success_message true): exit 0, 78.52 s, 425.0 s, 2.6 s,
  10.50 GB — "Checked 143405 declarations with no typechecker errors, 1 pretty printer errors:
  [Unable to print axioms]" (the same pretty-printer line appears on the 37-decl smoke export; it is
  not a type-checking verdict; user/wall = 5.4 => multithreaded).
  None of these three declined on account of the export coming from v4.30.0-rc1.
- leanchecker --from-export: exit 0, 472.27 s, 8.41 GB — "Lean default kernel accepts the solution"
- leanchecker-paranoid --from-export: exit 0, 598.31 s, 10.25 GB — "Lean default kernel accepts the solution"
  (paranoid/plain wall = 1.27, consistent with PR #14884's "+26% wall-clock" for MI_SECURE=3)
- lean4lean --import: exit 1, 26.83 s, 2.58 GB — "uncaught exception: at Nat.mod: (kernel) unknown constant 'Decidable.intro'".
  This is a toolchain-mismatch failure, not a verdict on PhysProof: Nat.mod is the 225th of 138,215
  declaration records (line 8,015; Decidable is record 114, Nat.decLt 180, Nat.div 271), so lean4lean
  stopped after ~0.16% of the stream. Cause (source + inference): lean4lean's Lean4Lean/Primitive.lean
  (digama0/lean4lean HEAD 67f63b0c, cloned to src-ref/) verifies the Nat primitives' definitions
  (checkDef: Nat.add/sub/mul/pow/mod/div/gcd/beq/ble/land/lor/xor/shiftLeft...) against template terms built
  with `q(...)` at lean4lean's BUILD time; `Reflection.toDec` there uses `isTrue`/`isFalse`, which under
  the v4.35.0 prelude (Decidable = structure with ctor `intro`, Init/Prelude.lean:1146) elaborate to terms
  mentioning `Decidable.intro`; a v4.30.0-rc1 export (Decidable = `class inductive` with isFalse/isTrue,
  Init/Prelude.lean:971) has no such constant. Inference: the bundled binary is that code compiled
  against v4.35.0 (its exact bundled commit was not verified). The same failure occurred on the
  13,314-line ctl-native export, and did NOT occur on the Nat.add_comm smoke export (no Nat.mod).
  No lean4lean CLI flag disables the primitive recognizer (flags in the binary: --import, --fresh, --compare, --verbose).

### Step 5 summary
5 of 6 bundled checkers ACCEPT the v4.30.0-rc1 export of all 34,357 standard-only PhysProof constants
(+ their 143,405-constant closure): con-leche --verified, con-ron --verified, nanoda, leanchecker,
leanchecker-paranoid. lean4lean cannot read it (prelude mismatch at Nat.mod, exit 1).
Total sequential wall for the six: 158+69+79+472+598+27 = 1,403 s (23.4 min).

## Step 6 (c) — mutation controls (instrument validation)
Mutator: `mutate.py IN OUT LINE NEW_VALUE_ID` copies the stream byte for byte except ONE `thm` record's
`"value":<id>`, after asserting NEW_VALUE_ID is an `ie` defined on an earlier line (stream stays
well-formed: every reference is a back-reference; same line count). Receipts exports/mut-*.diff.txt.
- M1 "swap-proof" (primary): line 15,587,622, theorem PhysProof.gapDetectorUnary_correct (name id 595650,
  levelParams []): value 14895187 -> 14862042, i.e. the (genuine, closed) proof term of the EARLIER theorem
  PhysProof.gapDetectorDirect_eq_hasGap (line 15,553,987). 5 bytes differ; sha256 895f0866...dd1.
  The donor proof proves `∀ spec, gapDetectorDirect spec = hasGap spec`, not the target's BF-execution statement.
  | checker | exit | wall s | RSS | message |
  |---|---|---|---|---|
  | con-leche --verified --jobs=8 | 1 (reject) | 39.06 | 1.64 GB | "invalid: type mismatch in theorem PhysProof.gapDetectorUnary_correct [at theorem ..., fold position 91376] (--verified)" |
  | con-ron --verified --jobs=8 | 1 | 23.98 | 2.14 GB | "rejected: type mismatch in theorem [at theorem PhysProof.gapDetectorUnary_correct, fold position 91376]" |
  | nanoda_bin | 101 (panic) | 73.96 | 10.58 GB | "panicked at src/tc.rs:955:71: assertion failed: self.def_eq(u, v)" (no declaration named) |
  | leanchecker --from-export | 1 | 222.33 | 2.66 GB | "Lean default kernel rejects the solution: while replaying declaration 'PhysProof.gapDetectorUnary_correct': (kernel) declaration type mismatch ... has type ∀ spec, gapDetectorDirect spec = hasGap spec but it is expected to have type ∀ spec fuel, ... bfRunOnInput gapDetectorUnaryAST (encodeUnary spec) fuel = some [...]" |
  | leanchecker-paranoid | 1 | 255.72 | 2.99 GB | same rejection, printed with explicit universes |
  (lean4lean not run: it cannot read any v4.30 stream containing Nat.mod.)
- M2 "value := its own statement": line 24,379,440, theorem PhysProof.it_from_bit (levelParams []):
  value 23419788 -> 23419691 (= the record's own type id; the value then has type Prop, not the statement).
  con-leche --verified --jobs=8: exit 1, 145.06 s, 18.03 GB — "invalid: type mismatch in theorem
  PhysProof.it_from_bit [at theorem PhysProof.it_from_bit, fold position 124696] (--verified)".
  Every checker that accepted the unmutated stream rejects M1; con-leche rejects M2. The accepts in step 5 therefore
  are not produced by checkers that skip theorem bodies.

## Step 7 — cleanup / disk
- Deleted the two 1.49 GB mutant copies (reproducible with mutate.py from std-all.ndjson + the
  line/id pairs above; their sha256 kept in exports/SHA256SUMS-small-and-mutants.txt).
- Kept: exports/std-all.ndjson (1.49 GB) + controls + smoke; scan/ (12 MB, name lists); results/ (logs);
  lean4export/ clone with the three built exes (606 MB); src-ref/lean4lean shallow clone (3.4 MB).
- `du -sh .scratch/kernels-v430` = 2.0 GB after cleanup (peak 4.8 GB with the mutants).
- MAIN check: `find MAIN/.lake -newer step1-procs.txt -type f` lists ONE file, MAIN/.lake/lean4checker/.git/index
  (mtime 09:23:56); none of my commands referenced that directory (I ran no git there), so it was touched by
  another process. MAIN HEAD unchanged (3aecebab5), PhysProof.olean mtime unchanged. Nothing written under W/.lake,
  W/lean-toolchain, W/lakefile.toml, W/lake-manifest.json or W/.scratch/lean435-trial.

## Bottom line
Yes for 5 of 6: without touching PhysProof's toolchain, a lean4export@v4.30.0-rc1 closure export of all
34,357 standard-only PhysProof constants (138,215 records, 1.49 GB, made in 84 s from MAIN's existing
oleans) is accepted by the v4.35.0-bundled con-leche --verified (158 s), con-ron --verified (69 s),
nanoda (79 s), leanchecker (472 s) and leanchecker-paranoid (598 s). lean4lean cannot read a v4.30 stream
(prelude mismatch: "at Nat.mod: (kernel) unknown constant 'Decidable.intro'"). Controls: con-leche/con-ron
decline (exit 2) PhysProof-axiom and native_decide closures, nanoda panics on them, the Lean kernels
accept them (axiom policing is lake check's separate pass); a one-theorem proof swap is rejected by all five.
Not done: `lake check` itself (it builds/exports with its own v4.35 leanexport inside bwrap and would need the
project on v4.35); this probe bypasses lake and calls the binaries directly.
