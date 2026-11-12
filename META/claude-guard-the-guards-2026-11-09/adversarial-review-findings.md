# Adversarial review: guard-the-guards diff (2026-11-09)

Reviewer: an independent subagent given the diff, not the author's conclusions. Worktree read-only:
/home/mischa/projects/PhysProof/.claude/worktrees/vibrant-davinci-ea2aae
Findings appended as found. Severity: fail-open / false report / cosmetic.

## Probe setup (CONFIRMED runs)

Probe package outside the worktree: `review-guards/probe/` (TableDrop.lean, TableDropUse.lean
copied verbatim; root `PhysProof.lean` imports both; compiled with the v4.36.0-rc2 `lean --root=src -o`
directly, no lake). The census `QUERY` string was extracted from `scripts/axiom-closure-census.py`
unchanged and run with `lean --run` (LEAN_PATH = probe build). Output: `probe/out-orig.txt`.

Result: SCANNED 842, TABLE_CHECK `842 2 842 <empty foreign>`, 9 TABLE_MISMATCH rows:
V11, V17, V22, their `.ctorIdx`, and s11, s17, s22 — all missing `PhysProof.CompiledHonesty.Opq`.
No W_k / t_k / c_k (sorry family) entry dropped in this build.
`#print axioms PhysProof.CompiledHonesty.s11` in an importing file says "does not depend on any
axioms"; the same command appended to the defining module says `[Opq]`. So the drop is real on
rc2, the walk catches it, and the doc's "only an importing module is exposed" holds here.

Mutants run through the real `assess_table_drop` on this output:
- real output: (True, 9) — passes.
- TABLE_MISMATCH rows stripped (Lean comparison silenced): (False, 0) — fails, as the doc says.
- Python "disagree" reason stripped from `table_check_reasons`: (False, 9) — fails.

## F1 — Upstream exclusion is by module ROOT NAME: a colliding module hides a dropped project axiom (fail-open, latent) — CONFIRMED

Where: `scripts/axiom-closure-census.py` QUERY, the `upstream` list and
`if upstream.contains root then ... continue` (the reverse-walk loop, about lines 188-202).

Scenario (built and run, `review-guards/probe2/`): module `Mathlib.Evil` (root `Mathlib`, but not
Mathlib) imports `PhysProof.Ax` (`axiom PhysProof.CompiledHonesty.Opq`) and holds the V_k structures
from TableDrop.lean. `PhysProof.Use` has `theorem u11 (v : V11) : v = v := rfl` (also u17, u22).
Census query output: `SCANNED 4`, `TABLE_CHECK 4 2 4 <empty>`, no TABLE_MISMATCH rows, and
u11/u17/u22 are `PURE_NAME`. `table_check_reasons` returns `[]`. In truth each depends on `Opq`.
The table dropped it (#15226), and the walk cannot see it because `Mathlib.Evil`'s constants are
never graph nodes. With more carriers through the same module, the non-dropped ones show as
surplus-only mismatches and the census refuses. But that is luck, not design: with only dropped carriers it is
fully clean (`probe2/out-clean.txt`).

Reach today: no module in the current import closure has a colliding root. PhysProof has a single
`PhysProof` root, and quantumInfo has `ClassicalInfo`/`QuantumInfo`/`StatMech`. So this is latent.
The premise in the QUERY comment and RIGOR-DETECTORS.md is that upstream cannot mention project
constants. That holds for packages, not for root names: anything compiled under a listed root is
trusted blind, and nothing checks it. Cheap guard: refuse when any upstream-rooted module imports a
non-upstream module, or classify upstream by package directory rather than name root.

## F2 — `table_drop_accounted` counts any mismatch as a "drop", so a blind walk can pass and report `drop_reproduced: true` (false report) — CONFIRMED (synthetic)

Where: `scripts/compiled-honesty-check.py` `assess_table_drop` (`missing = {m['name']: set(m['missing']) ...}`,
`return refused == bool(missing), len(missing)`) and `trust_controls` (`drops_caught=drops, drop_reproduced=drops > 0`).

`missing` gets a key for every TABLE_MISMATCH row, including surplus-only rows where the table reports the axiom
and the walk does not. `drops_caught` and `drop_reproduced` therefore count walk blindness as drops caught.
`refused` is also `bool(table_check_reasons(...))`, which is true for *any* reason (incomplete, foreign), not
specifically the disagreement.

Scenario, run through the real function: start from the probe output, model a toolchain with #15226 fixed
(the table reports Opq for every s/V name, no drops), and give the walk zero reach, so every impure name gets a
`TABLE_MISMATCH name <empty> <axiom>` row. Result: `assess_table_drop -> (True, 842)`. The control passes, and the
receipt would say `drops_caught: 842, drop_reproduced: true`. The doc says a fixed toolchain yields
`drop_reproduced: false`. That holds only when the walk is also correct. Production would refuse in this state
(surplus everywhere), so the wrong output stays inside the control's receipt.
Severity: false report in the control's receipt. Fix: count only planted names whose `missing` contains the
planted axiom, require no surplus-only rows in the fixture, and require the "disagree" reason specifically.

Related, by design and documented: in the no-drop regime the control passes whatever the walk does. On rc2 the
control has teeth only through 3 of its 72 planted names (s11, s17, s22). All 48 sorry-family names (t_k, c_k)
were reported by the table in my build, so the "importer" family c_k never exercises the walk. The control does
not gate on `drop_reproduced`. A toolchain or name-hash change that makes those 3 stop dropping leaves a silently
vacuous control, which `passed: true` does not distinguish. Suggest gating on `drop_reproduced` for toolchains
known to be affected (>= v4.30.0-rc1; v4.29.0-rc6 does not drop: CONFIRMED with `#print axioms s11` per toolchain).

## F3 — A plain source identifier can forge census rows, including TABLE_CHECK and CENSUS_END (adversarial; pre-existing channel) — CONFIRMED at parse level

Where: QUERY prints `{name}` raw (`PURE_NAME\t{name}\t{modName}` and the impure row); `parse_query_output` splits on `\n`/`\t`.

Lean accepts `def «x<TAB>PhysProof.Forge<NL>TABLE_CHECK<TAB>843<TAB>2<TAB>843<TAB><NL>CENSUS_END<NL>z» : Nat := 1`
with no metaprogramming, and `Name.toString` prints the tab and newline raw. (If a component contains `»`, the
«» wrapper is dropped entirely.) Added to the probe package, the query printed the forged TABLE_CHECK and
CENSUS_END at lines 738-739. `parse_query_output` accepted the output with 0 mismatches, and
`table_check_reasons` returned `[]`, although the real tail held 9 TABLE_MISMATCH rows (`probe/out-forge.txt`).
The parse-level forge is caught here only by `module_totals_violations` (730 parsed vs SCANNED 843), because the
forged CENSUS_END truncated real rows. An author who also pads the forged block with PURE_NAME rows can satisfy
those sums too (not built).
Severity: fail-open against a deliberate adversary only. The same channel existed for CENSUS_END before this diff;
the diff adds TABLE_CHECK/TABLE_MISMATCH to it without hardening it. An honest stray tab or newline in a name
makes a malformed row (fail-closed). Fix: have the Lean side refuse, or count into TABLE_CHECK, any scanned name
whose `toString` contains `\t`, `\n` or `\r`, or JSON-encode each row.

## F4 — "sorryAx ... is seeded" does not cover upstream: an upstream sorry behind a dropped entry is invisible, and an undropped one is misdiagnosed (doc false report + latent fail-open) — CONFIRMED

Where: QUERY `seeds := #[``sorryAx]` plus the upstream `continue`; the QUERY comment and RIGOR-DETECTORS.md
("their only safe non-standard axiom is `sorryAx`, which is seeded").

Seeding sorryAx only reaches constants that are graph nodes. Upstream constants never are, so a sorry used
*inside* an upstream library never propagates in the walk, and nothing inspects upstream bodies for sorry.
(The `foreign` scan looks only at upstream *axiom declarations*.)

Probe (`review-guards/probe3/`): module `Batteries.FakeUpstream` (genuinely upstream-shaped; imports nothing
from the project) is TableDrop.lean with `def Opq : Type := sorry`. `PhysProof.Use` has `theorem u11 (v : V11) ...`
(also u17, u22). Census: `TABLE_CHECK 3 1 3 <empty>`, no mismatches, all three PURE, `table_check_reasons == []`.
`#print axioms u11` in an importer: "does not depend on any axioms". The truth is sorryAx. So the doc's
"Not covered: drops inside upstream libraries" is accurate, but the parenthetical suggests sorry is handled when it is not.

Second effect, also in probe3: with all 24 `u_k`, the 21 non-dropped ones produce surplus-only TABLE_MISMATCH
rows (the table correctly says sorryAx; the walk cannot see it). The census refuses with "Lean's axiom tables
disagree with a kernel walk ... so a guard may have passed wrongly (#15226)". That blames the tables when the
walk is what's blind: fail-closed, but a false diagnosis.

Reach today: the listed upstream packages are sorry-free releases, so this is latent; it would bite on a
dependency bump that introduces a sorry. Fix: in the upstream branch, record any upstream constant whose
`getUsedConstants` contains `sorryAx` as foreign. That costs one more pass over upstream constants. Or word the
refusal as "walk and table disagree" and split the missing and surplus cases in the message.

## F5 — The cited planted fault for `replay_rejects_bypass` exercises the build-failure branch, not the replay verdict (doc overclaim, cosmetic) — PLAUSIBLE

Where: RIGOR-DETECTORS.md, "removing the bypass from the fixture fails `replay_rejects_bypass`";
compiled-honesty-check.py `trust_controls`.

If you remove `set_option debug.skipKernelTC true in`, the kernel rejects `bypassed` at build time. If you remove
the `run_cmd`, `one_eq_two` does not elaborate. Either way the row fails with "fixture build failed; the guard
blind spot was not reached", before replay runs. That planted fault shows the control fails when the build fails,
not that it tells "replay rejected" from "replay accepted". The second property rests on the unit test
`test_replay_rejection_must_come_from_the_kernel` (synthetic logs), which is adequate. The sentence still overstates
what the planted fault demonstrated.

Also: no standing control exercises the EnvcheckCoverage.lean change itself. Reverting the adapter to "print the
input list" keeps both replay controls green, because the bypass module is replayed either way. The Python
exact-list comparison has its offline control (`tests/lean436-envcheck-regression.py`, mode `missing_ack`); the Lean
adapter's per-worker collection has only the one-off skip-last mutant in the doc. Cosmetic.

## Attacks that failed (checked, no finding)

1. Edge set vs `CollectAxioms.collect` (v4.36.0-rc2 source, Lean/Util/CollectAxioms.lean): the edges are
   identical for every ConstantInfo kind. axiom: type (+ itself, via seeds); defn/thm/opaque: type+value;
   quot: none; ctor: type; rec: type only (collect also ignores recursor rules); induct: type+ctors. Same
   `getUsedConstants`. The walk cannot miss anything collect would follow, and on the probe it caught all 9 real drops.
   `level := .private` loads module-system private bodies (27 PhysProof files use `module`). The scope of the
   comparison is right: an importer's guarded theorem T is itself scanned, and T's export-time table entry is a
   subset of its elaboration-time result, so a fooled guard implies a census mismatch on T.
   (Narrow residual: a guard whose *target* is a non-PhysProof, non-upstream constant, e.g. a quantumInfo name.
   The comparison covers only PhysProof-rooted names. A prefix grep found no such guard.)
2. Upstream constants cannot mention project constants through real package imports, so outside F1/F4 the
   exclusion only removes walk edges. Removed edges make the census refuse (surplus), never pass. Foreign upstream
   axioms are flagged. Production evidence (`census-guard-branch-2026-11-09.json`): foreign_axioms [], 0 mismatches,
   compared 69,731 = scanned, nodes 73,433, seeds 132. That matches the doc's numbers.
3. A census lacking `table_check` cannot be current in practice. The `parse_query_output` refusal is
   unconditional; main() writes the parsed `table_check` into the census unchanged. `capture_binding` pins
   `scripts/axiom-closure-census.py` and `_honesty_binding.py` bytes under `instrument`. `validate-proof-release.py`
   refuses to run companions that differ from the release root, and the dashboard freshness check loads the root's
   own census script. A refused fresh measurement leaves the old pair on disk, but its binding no longer matches.
   The `if "table_check" in census` guard in `content_pair_reasons` is still defense-in-depth only. Removing the
   key would also need a recomputed `census_id`, which is an unkeyed digest, so only a forger could do it. Making
   the call unconditional would cost only test-fixture updates.
4. Parsing, honest names: a decl literally named TABLE_CHECK/TABLE_MISMATCH/SCANNED/MODULE, or with a stray tab,
   yields a malformed row and a ValueError (fail-closed). Lean stdout before CENSUS_START (initializers) is ignored.
   The adversarial case is F3.
5. Replay acknowledgements: each worker pushes a name only after `replayFromImports` returned. Errors come back as
   `Except` and are rethrown on the main thread, which makes the `#eval` fail, gives exit 1, and the Python helper
   fails. Later workers' errors are dropped, but the run has already failed. Acks are printed from the main thread
   only, so `lean --json` captures them. envcheck.sh compares the full ordered list
   `[{"replayed": n} for n in sorted(modules)]`, which catches missing, extra and duplicate acks. Lean's
   `String <` and Python `sorted` agree, both ordering by code point. Pre-existing and out of scope: on exit 0 the
   helper discards stderr, and `LEAN_ABORT_ON_PANIC` is not set for it as it is in verify-kernels.py, so a Lean
   `panic!` during replay would be silent.
6. `replay_rejects_bypass` needs a non-zero exit, plus the kernel's "(kernel) declaration type mismatch" (Lean/Message.lean)
   and Replay.lean's "while replaying declaration 'PhysProof.CompiledHonesty.bypassed'". Neither string can come
   from the build log, which is a separate file. `--force` rules out the cache and the lock file is package-local.
   `replay_clean` gets exit 0 only through `verdict_exit` on a CLEAN verdict outside `--summary`/`--async`.
   `table_drop_accounted` fails when nothing planted is found, when the prefix is wrong, when the census is empty,
   when the query fails (None), when the Lean comparison is silenced (CONFIRMED, (False, 0)), and when the
   Python refusal is silenced (CONFIRMED, (False, 9)). Weaknesses are in F2.
7. Doc facts verified: present since v4.30.0 (v4.29.0-rc6 does not drop; v4.30.0-rc1 and v4.36.0-rc2 do,
   CONFIRMED). The defining module is not fooled (CONFIRMED). The twelve rigor detectors match the Makefile list.
   `honesty-self-test` is in INTEGRITY_CHECKS and `test:` depends on it. verify-checkout `--proof-evidence` runs
   compiled-honesty-check and fails on a non-zero exit. The 69,731 / 0 / +24 s figures match the scratch census
   and commit-guards.txt. The three changed unit-test files pass (11, 53 and 37 tests), and `_hermetic_checks()`
   returns [] (h1-h21).

## Cosmetic note

- `.honesty-self-test.json` (the receipt dashboards and end-session read) still records only
  test-honesty-detectors.py's 10 detectors. The rigor fixtures now inside `make honesty-self-test` gate the make
  target but leave no row in that receipt. end-session.sh calls test-honesty-detectors.py directly, so close-out
  does not run them. The doc claims only `make honesty-self-test`/INTEGRITY_CHECKS, which is accurate.

## Verdict

The central mechanism is sound. The reverse walk uses exactly `collect`'s edges. On v4.36.0-rc2 it caught
every real #15226 drop in the planted fixture (9 rows, including s11/s17/s22, which `#print axioms` in an importer
reports as axiom-free). Both planted faults on the census side make `table_drop_accounted` fail. Replay
acknowledgements are now earned and compared exactly. A census without the check cannot be current, because the
instrument binding pins the script.

The real gap is the upstream exclusion, which is trusted blind by module root name. A colliding root (F1) or a
sorry inside a genuine upstream library (F4) behind a dropped table entry gives a clean census and a fooled guard.
Both are CONFIRMED in probes and both are latent for today's dependency set. F4 also shows the doc's "sorryAx is
seeded" reassurance is wrong for upstream. The `table_drop_accounted` receipt can pass, and claim drops were
reproduced, while the walk is blind (F2). It rests on 3 of 72 planted names. The census's text channel can be
forged by a plain «…» identifier containing tab and newline (F3, adversarial, pre-existing). F5 is doc wording.
