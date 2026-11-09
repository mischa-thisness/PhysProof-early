# Honesty and proof validation on Lean 4.36: a proposal menu

Written for Mischa, 2026-11-04, by Claude Code in the project thread "Improve honesty and
validation on Lean 4.36". Nothing here changes policy, trails, detectors, statements or counts.
Every item is a proposal.

Source state is `origin/main` 2614e5ec7, on Lean 4.36.0-rc2 (b35cb10c) and Mathlib 9d581dff. Lean probes
on 2026-11-04 read the main checkout's oleans, which are a dirty tree beyond that commit (see "How far to
trust this"). The original probes ran on 2026-10-31 at 8662eb646 and hit the weekly token limit, and main
then moved 497 commits. Numbers say which date they come from when that matters.

## The short version

Kernel guards carry the weight of PhysProof's honesty. The regex detectors do not. So the most useful
question is whether the kernel guards mean what we say they mean. There are two reproducible ways for
`assert_pure_kernel` to pass on something it should refuse:

1. **Lean's stored axiom tables can drop `sorryAx` and project axioms.** In an importing module,
   `collectAxioms` can omit an axiom reached only through an imported structure's constructor. The
   verbatim guard passed 6 of 36 planted theorems whose statements rest on `sorry` or a project axiom.
2. **`debug.skipKernelTC` leaves no trace.** A 7-line module proves `(1 : Nat) = 2`, builds with exit 0,
   prints "does not depend on any axioms" and passes `assert_pure_kernel`. Only replay of that module or
   the export path rejects it.

Neither is new with 4.36, and **neither has hit the live tree.** Both are cheap to close, and everything
else reads these instruments.

**My recommendation is item 1, "Guard the guards":** about 250 lines, level 2, no count or statement moves.

| # | Proposal | What it makes true | Cost | Level |
|---|---|---|---|---|
| 1 | **Guard the guards** (recommended) | A PASS from the guard and a CLEAN from replay have each been shown able to fail | ~250 lines; ~20 s in the census, ~30 s of tests | L2 |
| 2 | **Turn on the statement audit we already have** | A weakened statement or changed project definition on a contract root shows up as a delta in CI | One flag, a reviewed baseline, optional restatement pins | L2 report, L3 to block |
| 3 | **Expr-level honesty scanner, report-only** | Conditional-form and vacuity findings read the elaborated term, not source text. Surfaces 3+ `genuine` theorems that say otherwise in prose | ~950 lines, ~4 min, 8 GB | L2 report, L3 counts |
| 4 | **Decide how trails survive final 4.36.0** | Re-binds get machine receipts instead of hash rewrites. The bump is coming, and only 5 to 18 of 91 trails would carry automatically | ~600 lines, plus a policy from you | L3 |
| 5 | **`lake comparator` for project-axiom claims** | Axiom-using roots get kernel-checked admission with pinned axiom types, which nothing else can do | ~100 lines per config, ~5 min per tier | L2 report, L3 admission |
| 6 | **Compiler-trust housekeeping** | Trust prose and counts match the kernel | ~50 lines | L1/L2 |
| 7 | **Remaining test hygiene** | `make test` stops passing by luck | a few small fixes | L2 |

Items 3 and 4 need decisions from you sooner than item 2 needs work. Item 3 is the only item with a live
public-count mismatch, and item 4 is the only one with a deadline.

## Upstream status (added 2026-11-09)

Mischa ruled on 2026-11-09 to report the axiom-table bug upstream before landing this record. A search of
`leanprover/lean4` showed both Lean bugs described here were already public, with fixes in progress:

- **The axiom-table drop** is [leanprover/lean4#15226](https://github.com/leanprover/lean4/issues/15226), opened
  2026-09-19 (open, labels `bug` and `P-medium`). It gives the same mechanism and affected versions from v4.30.0 on, and a
  comment on its fix PR shows the `sorry` case. Two fixes are open: [#15385](https://github.com/leanprover/lean4/pull/15385)
  caches each inductive block as a unit, and [#15556](https://github.com/leanprover/lean4/pull/15556) (labelled
  `will-merge-soon`) removes the stored tables and collects imported axioms on demand. Neither is in v4.36.0-rc2, the
  newest tag on 2026-11-09, and `CollectAxioms.lean` on `master` is unchanged apart from visibility modifiers.
- **The `leanchecker A B` crash** is [leanprover/lean4#16267](https://github.com/leanprover/lean4/issues/16267), fixed by
  [#16320](https://github.com/leanprover/lean4/pull/16320), merged 2026-11-06. It will reach PhysProof with the next
  toolchain bump. The pre-warm workaround in `EnvcheckCoverage.lean` can then be retired.

Item 1's cross-check stays useful until a fixed toolchain lands, and as a regression guard afterwards.

## What already landed while this was written

Codex and Gemini did several things I set out to propose. I checked each on `origin/main`.

- **Replay no longer crashes on RC2.** Gemini's root-cache pre-warm landed (474eab92a, integrated
  ef1061814), and the helper completes on 1,199 modules. That 11-04 run reported that artifacts changed
  mid-replay, so it is not a verdict on any tree. The last cached CLEAN is 1,125 modules on 2026-11-03. No
  current tree has a replay verdict.
- **Codex's proof-evidence layer landed** (`docs/PROOF-EVIDENCE.md`, `META/honesty-evidence-2026-10-31/`):
  a content-bound census, display counts that go null when evidence is incomplete,
  `scripts/ExportProofDeclarations.lean` with `scripts/proof-declaration-audit.py`, the compiled control
  tier in `tests/compiled-honesty/`, `scripts/validate-proof-release.py`, and 18 contracts in
  `verification/proof-contracts.json`. This removes most of the case I expected to make for custom pin tools.
- **`make test` exits 0 on 2614e5ec7** (298 s, third attempt, in a clone with `node_modules` linked and
  `dashboard/dist` built). Two of the three failures from 10-31 were fixed. The third stopped by luck (item 7).
- **The 91 trails were re-bound** by Gemini in a7b848b0b: 198 input hashes rewritten after a signature check,
  with no new review stamps. The count recovered and the mechanism did not change.

Unchanged: the four core detectors are still regex scanners (last touched 2026-10-22 and 2026-07-28),
`lattice_massGap_uniform` and `freeScalarField_massGap` are still done-counted genuine, and the mutant
findings of 2026-10-26 are still open. No active or submitted registry claim touches a path named here.

## Corrections to the brief

These were in the brief I worked from. Please do not repeat them.

- **"188 axioms"** is a raw grep that counts docstring prose. The environment on 2026-11-04 holds 101
  declared PhysProof axioms, 34 generated `native_decide` axioms and 1 QuantumInfo axiom. The project's
  instruments already report 101, so there is nothing to fix in the repo.
- **"633 sorries"** could not be reproduced by any grep tried (word greps give 1,146 to 1,439). The repo's
  measured count is 40 sorry tokens: 8 open and 32 permanent, in the CLAUDE.md snapshot at 8662eb646.
- **"14,332 purity guards"** is now 17,240 lines matching `assert_pure_kernel ` in 941 files, a text count.
- **"`make test` broken since 10-23"** undercounts. In a fresh checkout it was red from 2026-10-14
  (test-unified-validation), 10-22 (emission guard) and 10-31 (shard test).
- **"Codex holds the trail files"** was wrong on 10-31. The claim was Gemini's.

## What the toolchain offers, one tool at a time

| Tool | What it buys for honesty | Probe result |
|---|---|---|
| `leanchecker`, `leanchecker-paranoid` (bundled lean4checker) | Replay catches a kernel-bypassed declaration in the replayed module | Rejects all bypass mutants. Trusts imports: the module downstream of the bad one exits 0. Two modules in one process still exit 139 |
| `lean4lean`, `nanoda_bin` | Independent kernels, export path only | `lean4lean` cannot read RC2 oleans. Both reject by panic, so record exit codes. `nanoda`'s `permitted_axioms` is name-only: it accepts a `False`-typed axiom with a permitted name |
| `con-leche`, `con-ron` | Verified checkers whose main theorem is "no proof of `False`" | Check standard axiom shapes. Decline every project axiom and native axiom, so they cover the standard-axiom tier only |
| `leanexport`, `lake check --paranoid` | Six kernels from one export | All 376 trail steps pass in 327 s. Accepts a statement relabel, since kernels do not bind a name to a statement. Name-rooted exports can never include 5,450 private or internal constants |
| `lake comparator` | Statement match, permitted-axiom gate and kernels | Item 5 |
| `decide +kernel` | Removes compiler trust | Free on 2 of 34 sites; about 24 more are feasible at 15 to 50 CPU-minutes each; 8 are infeasible. A monolithic 256-case site passed 22 GB |
| `grind`, `plausible` | Automated vacuity and counterexample search | `grind` produces standard axioms only and supplies no witnesses. `plausible` has no sampler for ℝ: 0 of 8 open sorries were testable. 0 new defects in about 69 real targets |
| `#guard_msgs` | Build-gated statement pins | Default `#check` output misses a hidden implicit-argument swap and needs `whitespace := lax`. A plain `example : <statement> := @thm` is better (item 2) |
| Module system | Hidden proof bodies | Not an axiom blind spot: 4 of 4 importer setups report a private axiom, and replay reads private bodies. Env scanners inside a module importer see theorems as axioms. PhysProof has 0 `module` files, so a doc note is enough |
| Per-use native axioms | Each native evaluation is named | `<decl>._native.<tactic>.ax_N_M`; `Lean.ofReduceBool` is gone. Classifiers keying on `native_decide` misfile `decide +native`, in the conservative direction, with 0 live uses |
| `linter.style.native`, `linter.style.setOption` | Early warnings | 34 warnings match 34 axioms, but the linter can be silenced and misses `bv_decide`. `setOption` misses the command-level `set_option ... in` form |
| `lean-beam`, `lean-beam-mcp` | Fast probes for agents | Tactic-position `run-at` reports success on an ill-typed proof of `False`. Only whole-theorem, command-position probes are kernel-checked |
| Stored axiom tables | Faster `#print axioms` | The hazard in item 1. Not new: present since v4.30.0-rc1 |

## 1. Guard the guards (recommended)

### The axiom-table drop

Since v4.30.0-rc1, the project's pin from 2026-04-10, `collectAxioms` reads per-module tables written at
export time (`exportedAxiomsExt`, `Lean/Util/CollectAxioms.lean`) instead of walking imported bodies. The
collector inserts an empty sentinel for each constant to break the cycle between an inductive and its
constructors, and the export pass shares that state. An inductive visited while one of its constructors is
in progress reads the empty sentinel and caches an answer without that constructor's field types. Everything
later that reads the inductive inherits the hole, while the constructor's own entry stays correct.

I reproduced it from scratch with toolchain-only files and the guard's logic copied verbatim:
`def Bad : Type := sorry`, `structure W_k where x : Bad`, `theorem t_k (s : W_k) : s = s := rfl`, for k = 1 to 12,
and the same with `axiom Opq : Type`.

| Guarded in an importer | Result |
|---|---|
| `t8`, `t11` (closure contains `sorryAx`) | **PASS** |
| `s4`, `s6` (closure contains the project axiom) | **PASS** |
| `c8`, `c11` (new same-file theorems over imported `W8`, `W11`) | **PASS** |
| the other 30 | correctly refused |

An independent critic got the same six on v4.30.0-rc1, v4.33.0-rc2, v4.35.0 and v4.36.0-rc2. On v4.29.0-rc6 all 36
are refused.

**What it reaches.** Direct use of the axiom-carrying field is refused: its projection, or `match`, `cases`
or `rec` on that structure. The guard does pass theorems that prove two values equal by kernel eta and proof
irrelevance, project a sibling field, or project, match or recurse on an outer structure containing the dropped
one. With a raw `Expr.proj` it also passes a theorem that consumes the field. Each is conditional on a value of the
structure, and no closed inhabitant that hides the axiom has been found. So the defect is a false PASS on a statement
whose hypothesis type rests on `sorry` or a project axiom. A guard in the module defining the structure is not fooled;
only importers are.

**What decides who loses.** Hash order of the names. The set survived 400 unrelated constants, a docstring edit and 460
new constructor-using definitions, and changed on a rename. A new axiom-carrying structure can land either way: 4 of 24
and 10 of 90 dropped in two planted samples.

**The live tree is clean, on a thin denominator.** My table-free census uses the same edges as `CollectAxioms`, read
from kernel constants, with reverse reachability from each non-standard axiom.

| Tree | Constants | Agree | Dropped | Over-reported | Cost |
|---|---|---|---|---|---|
| Today (main's oleans) | 72,449 | 72,437 | 12, all in the planted control | 0 | 20 s, 8.1 GB |
| Retained v4.30 build, `.lake/build.v430-2026-10-31` | 66,461 | 66,449 | 12, all in the planted control | 0 | 128 s, 7.7 GB |

The control fired both times, so the census can fail. But only 2 of 693 project inductives reach a non-standard axiom at
all (`LocCovQFT`, `LocCovQFTTheory`), and neither is dropped, so the exposure today is to future axiom-carrying structures.
Those two trees say nothing about earlier ones.

**Exposure.** Any `assert_pure_kernel` in a module importing such a structure, and the axiom census
(`scripts/axiom-closure-census.py:133`), which feeds `sorry_transitive` and the confirmed counts. The audit's `axioms` field also
uses `collectAxioms`. `scripts/validation_axiom_evidence.py` already avoids the tables, and the comparator is immune because it reads
exports (verified: 4 of 4 planted theorems rejected). Replay cannot catch this: it is a reporting defect, not a kernel defect.

### The kernel bypass

```lean
set_option debug.skipKernelTC true in
run_cmd liftCoreM <| addDecl (.thmDecl
  { name := `ktcBad, levelParams := [], type := mkConst ``False, value := mkConst ``Nat.zero })
theorem one_eq_two : (1 : Nat) = 2 := ktcBad.elim
```

| Check | Result |
|---|---|
| `lean -o`, plus a downstream `still_false : 2 = 3` | exit 0 |
| `#print axioms one_eq_two` | "does not depend on any axioms" |
| `assert_pure_kernel` on both | PASS |
| `leanchecker`, `leanchecker-paranoid` on the bad module | exit 1, "while replaying declaration 'ktcBad'" |
| `leanchecker` on the downstream module | exit 0 (imports are trusted) |
| Export path, `con-leche`, `con-ron` | exit 1, "type mismatch in theorem ktcBad" |

The class has zero occurrences today: no bypass token in `PhysProof/`, `lakefile.toml`, `scripts/`, `docs/`, `tests/` or the 10
dependency packages. So the expected yield is protection against a mistake, not a new finding. An agent hitting a kernel timeout could
plausibly reach for this option. No test in the repo drives a real kernel rejection through replay: the envcheck tests use a fake
`lake` or a fake `lean`, the study did it once by hand, and Codex's two RC1 rejections live only in `META/`.

### What to build

1. **A table-free cross-check inside `scripts/axiom-closure-census.py`'s Lean query**, about 90 lines, sharing its process, binding
   and cache. Every lifecycle path calls that script directly, so a `make` target would be bypassed. Any non-standard difference refuses
   the census pair. So does an empty scan, or a planted control that stops firing.
2. **Real-kernel reject fixtures** beside `tests/compiled-honesty/`: scoped option, option name built from strings, `addDeclCore` with
   `doCheck := false`, `addAndCompile` through `Core.Context`, a private declaration in a `module` file, and a clean control. Each mutant
   must pass `assert_pure_kernel` and fail replay. Match the kernel's message, not the exit code: without the toolchain on `PATH`,
   `leanchecker` exits 1 on honest modules too. About 150 lines, under 30 s, about 2 GB. Add the table-drop plants to the same tier.
3. **A replay census that can fail.** `scripts/EnvcheckCoverage.lean` prints `{"replayed": m}` for the whole input list after the workers
   finish, and the receipt's `completed_modules` also comes from the input list. A one-token off-by-one gave CLEAN on a planted project at
   e1888449d; the worker loop and the print are textually unchanged on main, though the mutant was not re-run there. Have each worker return
   the names it replayed, join them on the main thread, and print the sorted union. Printing from a worker breaks `lean --json` capture, so
   not there. About 10 lines plus a test that a skipped module fails.
4. **`rigor-selftest` into `INTEGRITY_CHECKS`.** One token and 1.3 s, plus the check count that `check-doc-freshness.py` asserts. Today it runs
   only inside `make test`, which no lifecycle path calls.

Deferred on purpose: an allowlist of metaprogram entry points in `detect-kernel-trust-extension.py` (which has no bypass kinds today). A token list
I prototyped was evaded by two independently written mutants, and it would be one more source-text check.

### What it does not catch

Wrong statements. A bad declaration in a dependency nobody replays. A drop inside Mathlib, which the graph excludes. Any bypass route outside the
fixture set. It tests the instruments and does not prove them complete. Note the overlap: for named roots, item 5's comparator and the export path
already reject both defects. Item 1 is what covers the whole tree.

### Decisions this needs

Level 2 under the s837 blanket, with no count change. The three-clean-runs rule applies to new checks unless argued as an exact kernel fact, as with
`assert_axiom_retired`. If the cross-check ever fires, the resulting count change is gated. Both Lean bugs are already reported upstream (the
axiom-table one since 2026-09-19); see "Upstream status" near the top. No new report is needed.

## 2. Turn on the statement audit we already have

`scripts/proof-declaration-audit.py` landed with `audit(snapshot, contracts, baseline=None)`. With a baseline, a critic's toy run gave: weakened statement,
`review_required` with `raw_type_deltas`; changed definition, `review_required` with `definition_influence`; retyped axiom, `review_required`; `sorry`, `fail`.
Without one, every row reads `review_required` the same way. `scripts/verify-checkout.py:211-214` runs the export and passes no baseline, so CI never compares.

Proposal:

- Keep a reviewed baseline for the 18 contract roots (their hashes are already in `META/honesty-evidence-2026-10-31/contract-scope-review.json`) and pass it.
- Optionally add restatement pins for headline theorems to the ordinary build: `example <binders> : <verbatim statement> := @thm`. A planted-mutant test caught 7 of
  7 statement weakenings, and they were stable from 4.30 to RC2 on 6 of 6 theorems, including 3 where an instance-erased hash pin churned. No new meta code, and an update is a
  readable diff instead of a hex literal. They gate every build.

**What it does not catch:** the audit reports exit 3 for review and does not refuse. It stops at project definitions (`proof-declaration-audit.py:320`, "Upstream definitions are
not expanded"). Restatement pins cannot see a changed definition. Its `axioms` field uses `collectAxioms`, so it inherits item 1's exposure until that lands.

**Level:** the flag and report are level 2. Making CI block on it is level 3, and so is choosing the pinned list, because each update accepts a statement.

## 3. Expr-level honesty scanner, report-only

The regex detectors miss most planted shapes (2026-10-26 study). I rebuilt the probe's Lean scanner from its transcript (778 lines; source hash matches the recorded
`40b24416...`) and re-ran it on today's tree.

| Measure | Regex | Expr scanner |
|---|---|---|
| Conditional form, 10-26 corpus | 5 of 39, 0 of 24 false alarms | 39 of 39, 0 of 24 |
| Exfalso and vacuity, 10-26 corpus | 10 of 66, 5 of 26 false alarms | 63 of 66, 0 of 26 |
| Frozen holdout, first run, conditional form | 2 of 24 | 14 of 24, 1 of 9 false alarms |
| Frozen holdout, first run, vacuity | 0 of 12 | 10 of 12, 0 of 9 false alarms |

Read the corpus rows with care: the rules were written with those corpora in view, and the holdout is author-written. The holdout rows are the honest ones. Today's sweep covered 26,558
Prop declarations in 216 s with 0 errors and 8 budget-exhausted. The hit counts are the same 64 + 1 + 37 as on 10-31, and none of the hits is in a module added since then.

Three done-counted `genuine` theorems are flagged:

- `lattice_massGap_uniform`: conditional form. Its docstring says its "honest-count bucket remains conditional-form", and `.sorry-db` says genuine.
- `freeScalarField_massGap`: its own comment says "Conditional form is retained".
- `selfDual_is_yangMills`: its docstring says "NOT yet a genuine instanton theorem". The hypothesis `_hsd` is unused because `covariantExteriorDerivative` is a placeholder.

All three disclose themselves in prose while the raw bucket says genuine. **The scanner does not cover the whole gap.** At least three more done-genuine theorems in `Curvature.lean`
disclose `PLACEHOLDER_TRIVIAL` and are not flagged (`bianchi_identity_bundle`, `CurvatureForm.is_horizontal`, `yangMills_topological_bound`), so a source-tag join on that marker should go with
the scanner. Two of the three flagged already show `non-kernel-axioms` in Codex's evidence layer.

**Before landing:** the scanner swallows conditional-form and statement-check budget timeouts silently (only the vacuity pass records them), so a timeout reads as clean. That must become a recorded
unknown. Binder order makes modus ponens look like eta-identity, a false positive on `bmv_witness_requires_locc`. Known blind spots: lemma forwarders, specialization, kernel-decided vacuity, index
unification and laundering through a helper. This is measured in-sample, so it is a report and not a gate.

The unused-hypothesis and axiom-discharge half of this probe failed: a safeguards refusal stopped that agent. Those rest on the 2026-10-26 kernel prototypes (unused: 41 of 43, 0 of 19 false alarms, 13 s),
and Lean's own unused-variable linter scores 40 of 43 on RC2. They should be merged into the same scanner.

**Decision for you:** report-only is level 2. Feeding `classify-proof-kind` changes public counts (genuine 567 to at most 564, lower with the placeholder join), so it is level 3. `selfDual_is_yangMills` and the
`Curvature.lean` three need a bucket decision, since they are not conditional form.

## 4. Decide how trails survive final 4.36.0

A trail review is current only while file bytes and the `lean-toolchain` and `lake-manifest.json` hashes match. No statement is bound. `lean-toolchain` still says `v4.36.0-rc2`, and 91 of 91 trails bind it, so
**the final 4.36.0 bump will reset all 365 rows again.** This needs a decision from you before that bump, whichever way you go.

Measured facts:

- RC2 reset 91 of 91. 80 were stale from the pin files alone. The other 11 sat on files with 0 signature changes.
- The binding has decayed into routine: 1,167 hash rewrites across 868 re-binds in 42 commits, keeping the original author and date, with 3 new review stamps. The tests force this, since they assert specific rows are reviewed.
- At source level no wrong statement was found under those re-binds. But session 986 (559612853) changed the measurement sets of 8 trails and removed 2 steps with no new review stamp, so reviews have outlived what they reviewed.
- No document says what justifies a re-bind.

**What a statement binding would and would not do.** A probe fingerprint (proof-erased type, in-project closure, external names, axioms) passed 60 of 60 mutant checks and was deterministic. At the only bump measured, 4.30 to RC2:

| Variant | Constants unchanged | Trails carried exactly |
|---|---|---|
| Proof-erased (V0) | 441 of 764 | 5 of 91 |
| Also erasing instance arguments (V1) | 582 of 764 | 18 of 91 (83 of 364 rows) |

So it does **not** stop a bump from resetting most rows. Nearly all the remaining change traces to 21 of 1,684 in-project constants with unchanged source, led by `⊆` elaborating to `≤` through `Measurement.consistentWith`. V1 is also unsafe as specified: it misses a
scoped norm swap on real Mathlib, exposing 6 CHSH and Mermin roots. The real gain is evidence: machine receipts in place of unverified hash rewrites, and review effort per changed constant (21 at RC2, against 198 hand-edited hashes).

Three options:

- **A. Keep file binding**, and write down what evidence justifies a re-bind. Cheapest. The badge stays unverified.
- **B. Statement closures with exact carry-forward only** (my recommendation). Use V0, keeping instances for meaning-carrying classes. Exact matches carry with a receipt. Drift needs a named, per-constant acknowledgment and does not count as reviewed until then, so the public count will drop at a bump. That drop is honest. About 600 lines.
- **C. B plus a "carried with drift" label** that counts in public. Most of the saving, and the highest risk of a rubber stamp.

Whichever you choose: start from `ExportProofDeclarations.lean`, which already records expression DAGs and definition influence (I have not measured whether it can serve here). Keep binding the `@experiment` annotation, since a fingerprint cannot see value, uncertainty or DOI. Keep showing "reviewed under X, carried to Y", since a fingerprint trusts every module outside `PhysProof.*` by name, including the pinned QuantumInfo package. Extend it to the sibling hash-binding in `Papers/*/claim-audit.json`.

One thing I corrected in my own draft: the export of all 376 trail steps has the same length and recorded sha prefix on 11-04 as on 10-31, across 497 commits. That shows `leanexport` is deterministic and those closures did not change. It does not favor a statement binding, because the bound files did not change either, and that hash moves on proof-only edits.

Changing what `/validation` means is level 3.

## 5. `lake comparator` for project-axiom claims

RC2 bundles `lake comparator`: every named theorem must match a challenge, use only permitted axioms, and pass the kernels. I expected this to replace everything in item 2. A critic's mutant-by-mutant check showed most of what it catches is already caught. Net of the landed stack, it adds four things:

1. Kernel-checked admission of **project-axiom roots** with pinned axiom types. `validate-proof-release.py:262` refuses every non-standard axiom, so nothing else can do this.
2. A pin through **upstream constants** (shown on `Real.instLT`). The audit stops at project definitions.
3. A hard refusal instead of exit 3.
4. A table-free axiom gate (item 1's drop cannot fool it).

Small project, frozen challenge export:

| Case | Verdict |
|---|---|
| Control, including a theorem using permitted project axioms | accepted |
| Statement weakened | rejected: statement mismatch |
| Axiom not on the permitted list | rejected: illegal axiom |
| Permitted axiom retyped to `False`, same name | rejected: statement mismatch |
| Definition changed under identical statement text | rejected: definition mismatch |
| Proof replaced by `sorry` | rejected: illegal axiom `sorryAx` |
| Statement relabel (a theorem takes another's type and proof) | rejected: statement mismatch |

Real scale (from-export mode). The first three rows had no chance to fail on statements: they test kernels and the axiom gate only.

| Run | Result |
|---|---|
| Four s920 capstones, `--paranoid`, re-elaborated wrappers | all six accept (55,566 declarations), 284 s at load ~35 |
| `yang_mills_existence_and_mass_gap`, self-comparison, Lean plus nanoda | accepted, 75 s. With four kernels: 196 s, 1.3 GB |
| 25 axiom-using roots, one union list, Lean plus nanoda | accepted, 286 s, 3.1 GB |
| Yang-Mills, its axiom removed from the list | rejected, 16 s |
| Yang-Mills export edits against a frozen honest challenge: project definition; Mathlib `Real.instLT`; root proof swap | rejected in 17.5 s, 15 s, 89 s |
| 78 standard-tier roots in one export, `--paranoid` | **did not finish in 40 min, reached 41.85 GB in one process** |

**Three challenge modes:**

- **Import-both wrapper** (the s920 shape): I would drop this. It compares two files one author edits together, and it is blind to any definition or axiom change in shared imports. A retyped axiom passes.
- **Restated challenge** against the real declaration: pins project definitions and axioms by text, with no frozen artifact. Tested accept and reject on `a3a_exact_answer` and `it_from_bit` (184 lines, and `Δ ≥ 2` to `Δ ≥ 1` was rejected). Practical for small cones only, about 10 of the 18 roots. Behavior across a bump is untested.
- **Frozen export:** also pins upstream constants. Hundreds of MB, so it cannot be committed, and the wrapper must keep the committed-hash refusal that `lake comparator` lacks. Expect rejection of nearly every claim at a Mathlib bump: statement closures changed for 375 of 376 trail steps at RC2. It reports only the first mismatch, so a re-freeze needs `proof-declaration-audit.py compare`. **Do not freeze before final 4.36.0.**

**Limits to state plainly.** `permitted_axioms` is an upper bound per config, not a per-claim budget, so a claim can start using an axiom permitted for another claim. The 24 axiom-using `_unconditional` theorems have 12 distinct sets, so per-claim budgets need one config per set. From-export mode binds nothing to source and takes paths, with no hash check. An incremental sandboxed build reuses existing oleans, so source correspondence still needs a cold private rebuild like `verify-kernels.py`. Comparator equality ignores binder annotations, so it is not a superset of the audit. It is new in an RC, and nothing checks that it survives to final. A freeze pins a statement and does not endorse it: Yang-Mills is itself a conditional-form hit in item 3, so a receipt reading "accepted" needs a limit line beside it.

**Which claims.** Of 84 `_unconditional` theorems, 54 fit the standard tier, 24 need a project-axiom config, and 6 reach `sorryAx` and must be excluded and listed (`correspondence_falsifier_specified_to_H1`, `correspondence_falsifier_axiom_discharged_to_H2`, `haagKastler_is_lcqft_on_minkowski`, `horizontalLift_exists`, `uniform_area_law`, `latticeGapSurvivesContinuumLimit`, each with the suffix). Axiom-using claims can run four kernels (Lean, paranoid, lean4lean, nanoda) through `external_kernels`, because `con-leche` and `con-ron` decline them.

**Level.** A manual report and Makefile target are level 2, run through `scripts/heavy-job-guard.sh`. A CI gate is level 3. Admission through the validator means changing `validate-proof-release.py:262` and `:462`, an integrator-owned policy change. The claim list and re-freezes are yours, and they need a mechanical guard, because the same author can edit the challenge, config and hash in one commit. Name a trigger and what a failure blocks, or this becomes the next orphan, as `scripts/replay-frozen-capstones.py` did.

## 6. Compiler-trust housekeeping

- Convert `phase6_output_verified` and `phase6_on_scanResult_verified` to `decide +kernel`. Both re-prove with standard axioms only, at 42 ms and 14 ms on 10-31. This removes 2 of 34 compiler-trust axioms and changes no done-counted theorem's grade.
- Three counters report one quantity: environment 34, `detect-kernel-trust-extension.py` 37 and `compiler-trust-scan.py` 38 (they count name literals). Make the environment count authoritative.
- `FuelBoundedAgreeBF.lean` and `Papers/stochastic-superoptimization/claim-audit.json` still say "23 native_decide" where the kernel measured 18 on 10-31. Add a build-checked `assert_native_axiom_count` beside each such sentence. A prototype passed at 18 and failed at 23.
- An `@[implemented_by]` swap at definition time still yields `False` through `native_decide` on 4.36, so any native-count gate must pair with an audit of `implemented_by`, `csimp` and `extern`. All 321 current links are compiler-generated.

The public escape-site count moves, so I would flag it at landing even though each change is small.

## 7. Remaining test hygiene

- The emission guard (`tests/emission-compliance-record-guard.sh`) is unchanged and still seeds from the live DB. It passes only because session 998 left the 50-session window. Use session numbers that can never be real. About 10 lines.
- `build-unified-validation.py --check` is wired to nothing and is red today only on `source_fingerprint` (dbed6b04 committed, 38171192 regenerated; counts match). Decide whether the committed catalogue should stay in git, or run the check before any build. It costs about 70 s.
- `make test` dirties `.honesty-self-test.json` and `dashboard/src/data/unified-validation.json`.
- The kernel-trust self-test has no positive case for `decide +native`. Between 33 and 39 test files run from no target, depending on what counts as wiring. One of them, `tests/validation-evidence-sandbox.py`, has been broken when run alone since at least 2026-10-11.

## Not recommended now

| Idea | Why not |
|---|---|
| Whole standard-axiom tier through six kernels | 2.2 GB export; leanchecker took 1,294 s and 18.6 GB, paranoid gave no verdict in 1,800 s, nanoda passed 24 GB. Six-kernel cost is not linear in export size. Does not fit beside other seats |
| Calling the 376-step six-kernel run a validation upgrade | It is a regression receipt: no source correspondence and no statement binding, and a relabel passes it. Widening the selected manifest would need a rebuild, 358 contract rows and reviews |
| Custom Merkle axiom pins, custom statement-hash command | Item 5 and the landed audit cover them |
| Automated plausible and grind sweep | 0 new defects in about 69 real targets; every real hit was already recorded |
| Re-evaluating `native_decide` results, or kernel-shadow receipts | Re-evaluation uses the same compiler. Kernel shadows cost 20+ CPU-hours and change no closure. Only if you want that specific receipt |
| `lean-beam` for agent probes | Works, but only through a wrapper that submits whole theorems. Not urgent |
| Harvesting build-log warnings | A weaker second route to signals item 3 reads directly |

## How far to trust this

| Dimension | Probe | Reproduce check | Value check | Re-measured 2026-11-04 |
|---|---|---|---|---|
| Kernels and comparator | done | partial (limit; relabel and retyped `propext` reproduced first), then critic | critic | yes, plus critic's planted runs |
| Replay | done | done | done | bypass rebuilt; adapter code read |
| Expr, conditional form and vacuity | done | partial (limit; hit set and counts reproduced first) | partial, then critic | full live re-run |
| Expr, unused and axiom-head | **failed** (safeguards refusal) | not run | not run | no; 10-26 numbers cited |
| `decide +kernel` | done | done | done | both conversions |
| Pins and statement search | done | done | partial (limit) | not re-run |
| Trails | done | done | done | closure export only |
| `make test` | done | done | done | full re-run |
| Other 4.36 features, including the table drop | done | done | done | table drop rebuilt from scratch; live and v4.30 census |

Two final critics tried to refute a draft of this document and returned 41 corrections, all applied or noted above. The largest: the table drop dates from v4.30, not 4.36; the toolchain's "new" comparator mostly duplicates the landed audit; and my trail "natural experiment" proved nothing.

**Not done by anyone here:** a replay verdict on a current tree; a fresh `verify-kernels.py` rebuild; a run of the release validator; comparator's sandboxed mode at PhysProof scale; restated challenges across a bump; a planted definition change rebuilt from source at capstone scale.

**Provenance.** No exact-commit build underlies the 11-04 numbers. Lean probes read the main checkout's oleans read-only: a dirty tree at HEAD 1931d7e32, three modules beyond 2614e5ec7, with 1,163 uncommitted lines. Timings were taken at load 30 to 55 and vary by up to 3x. One critic's 78-root job exceeded the memory cap I gave it (41.85 GB against 16) on the shared machine.

Evidence: `META/claude-honesty-validation-lean436-2026-11-01/`. The original scratch was on tmpfs and a reboot wiped it, so most tools there were rebuilt from agent transcripts; the README says which.

## A side finding that blocks everything

On 2026-11-04 `/home` ran out of btrfs metadata while `df` showed 215 GB free: device unallocated was 1 MiB and metadata was 62.5 of 63 GiB. `mkdir` and git index writes fail intermittently with "No space left on device" for every seat. The likely cause is more than 200 reflinked `.lake` folders (213 to 288 depending on the search), about 160,000 entries each, because a reflink shares data but not metadata. Deleting does not clear it quickly: my own `rm` removed about 8,000 of 160,786 entries in over two hours. Only a balance helps, and that is your call. Read-only `LEAN_PATH` against one checkout's oleans ran all of these probes with no copy, so that could replace per-worktree reflinks for probe work.

*Followup, 2026-11-07: resolved. After a balance, `/home` had 413 GiB unallocated.*
