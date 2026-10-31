# Known Gotchas

Reference document for common pitfalls in Lean4/Mathlib, PhysProof, and physics formalization.
Read when stuck on errors or starting work in an unfamiliar module.

## Lean4/Mathlib Specific

1. **Universe issues:** Physics uses ℝ and ℂ which live in `Type`. Mathlib's category theory uses universe-polymorphic types. Solution: use `ULift` or keep physics in `Type` and category theory in `Type u`.

2. **Sorry in definitions vs. theorems:** A `sorry` in a **theorem proof** is honest. A `sorry` in a **definition body** (`def Foo : Bar := sorry`) is dangerous: downstream code inherits a silent axiom dependency. This is the #1 integrity risk — tracked by `axiom-contagion.py`. Use `opaque` or `axiom` for definitions whose values matter downstream.

3. **Noncomputable:** Almost everything in analysis is `noncomputable` (depends on choice). Mark definitions `noncomputable` proactively.

4. **Coercion hell:** Mathlib uses extensive coercions (Submodule → Set, ContinuousLinearMap → LinearMap → Function). Use `show` or explicit `↑` to force coercions when types don't unify.

5. **Import order:** If you get "unknown identifier" for something you know exists, you need an additional import. Use `import Mathlib` as nuclear option for debugging, then narrow down.

6. **In-house build-queue items (per the YM construction charter):** Before investing time, search Mathlib for key typeclasses/lemmas. The historical v4.30 inventory listed these gaps for in-house work: `SymmetricPower`/`ExteriorPower` lack `InnerProductSpace` instances, `SimplyConnectedSpace` instances are absent for the non-contractible spaces we need (the typeclass itself exists in v4.30), fibration long exact sequence missing. Recheck these gaps against the current Mathlib pin; the historical CFC inventory (17 files in v4.30) may also have changed.

7. **Lp-via-def pattern (session 178):** When a type needs L2 structure, define it AS `MeasureTheory.Lp E p mu` — instances become `unfold; exact inferInstance`. Using `def` (not `abbrev`) blocks typeclass synthesis, so explicit instances are needed, but they're trivial once the definition is right. Three "medium" sorrys that survived 177 sessions were actually trivial with this pattern.

8. **Missing hypotheses vs hard proofs (session 180):** A sorry that resists all proof attempts may be protecting a false statement. Check if the type signature is missing physical hypotheses (e.g., `Continuous trace`, `SecondCountableTopology G`) before investing time in proof strategies. An arbitrary `trace : G -> R` could be non-measurable or unbounded.

9. **`norm_sub_le` for |1-x| <= 1+|x| (session 180):** There is no standalone Mathlib lemma for `|a - b| <= |a| + |b|` on reals. Use `norm_sub_le` (normed group) + `Real.norm_eq_abs` + `abs_one`.

10. **Opaque equivalences (session 179):** `equivOfCardEq` uses `Classical.choice` via `Trunc.out`. This makes theorems about the ORDER of `eigenvalues` (vs `eigenvalues0`) unprovable. Use `eigenvalues0` directly.

11. **`native_decide` build cost is per-file, not per-call (session 187).** Even ONE `native_decide` triggers Lean's full native pipeline (generate C for every declaration, compile to .so, dlopen, run) for the whole file; removing ALL of them eliminates it entirely, not proportionally (GapCorrectnessStructure: 25min → 5sec via splitting them into a separate stable file). Pattern: isolate `native_decide` proofs in rarely-changed files; keep active proof work in a `native_decide`-free file.

12. **`Measurement.consistentWith` is a `Set.Subset`, not a tuple (session 270).** `consistentWith m bound` unfolds to `m.interval ⊆ bound`, which is a `∀ x ∈ ...` proposition — not a product of lower/upper witnesses. Attempting `h.1` / `h.2` fails with "projections cannot be used on functions". Use `Measurement.consistentWith_Icc_iff` + `norm_num` / `linarith` for closed-interval bounds, or `Set.mem_Ioi.mpr` for half-open. Same trap applies to any `def _ : Set.Subset _ _ := _` proposition.

13. **Lean block comments NEST — a literal `/-` substring in prose breaks `/- ... -/` (session 348).** Block comments nest (`/- /- ... -/ -/`), so a `/-` inside prose opens a sub-comment needing its own `-/`. Asymmetric uncertainty like `+0.7/-0.6` or `+0.004/-0.002 M☉` (common in physics reports) contains `/-`; inside a `/- @dashboard ... -/` YAML block or a `/-- ... -/` docstring it opens a nested comment and yields "unterminated comment" at EOF. Fix: use `± 0.7` (cleanest, most common in physics), spaces (`+0.7 / -0.6`), or em-dash (`+0.7 / −0.6`); keep asymmetric `(+x/-y)` notation outside comment blocks. Detected by `lake build`.

14. **`exponentiation.threshold` stops `norm_num` silently (session 904).** Lean's default `exponentiation.threshold` (256 in v4.30.0-rc1 and still 256 in v4.36.0-rc2) makes the elaborator refuse to evaluate a numeral power whose exponent exceeds it — `(2 : ℚ) ^ 398`, `(7 / 8 : ℚ) ^ 330` — so `norm_num` hands back the goal with the power intact and no message names the cause; it reads as "norm_num cannot prove this". `set_option exponentiation.threshold 1000 in` on the declaration lifts the guard and assumes nothing (`#print axioms` is unchanged); `7 ^ 420` (355 digits) then closes in seconds. Three numeric cells in `RandomSAT.lean` and both Lloyd crossovers in `PhysicalSearchBudget.lean` needed it. Grep for `exponentiation.threshold` before diagnosing a stuck `norm_num` on a big power as a mathematics problem.

## PhysProof-Specific

1. **Sorry'd typeclass instances are the most dangerous sorrys.** Lean resolves `[InnerProductSpace ℂ X]` implicitly, silently bringing in sorry'd fields. Tracked by `instance-sorry-audit.py`.

2. **True placeholder fields are invisible to sorry scanning.** A structure with `smooth : True := trivial` passes all checks. Tracked by `structure-field-audit.py`.

3. **Bare `Prop` fields are invisible to ALL checks.** Unlike `True` placeholders, a `Prop` field can be instantiated with `True` for every field. Tracked by `vacuous-axiom-audit.py`.

4. **FockSpace was the historical critical-path blocker — closed in-house (s328-333).** Boson/Fermion n-particle spaces were migrated to `UniformSpace.Completion` via `HilbertSymmetricPower`/`HilbertExteriorPower` wrappers; the continuity surface is sorry- and axiom-free in both Bose and Fermi sectors (s333). At the v4.30.0-rc1 inventory, Mathlib lacked `InnerProductSpace` on `SymmetricPower`/`ExteriorPower`, so we built it ourselves per the Yang-Mills construction charter. Recheck the current pinned Mathlib before reusing that gap assessment. The residual n-particle-Core sorrys in `FockSpace.lean` are tracked (`done` in `.sorry-db`), not blocking — zero FockSpace entries are open or stuck.

5. **Permanent-by-design sorrys are content, not targets.** Three sorrys in `PhysProof/Foundations/Metatheory/HonestGaps.lean` (paper-§8 admissions: `is_implies_ought_gap`, `predicate_extension_gap`, `vagueness_ontological_gap`) are intentional open gaps. Project policy preserves these as permanent admissions — the sorry IS the content. Closing one without corresponding paper revision falsifies the framework. Since session 308, `scripts/_sorry_classify.py` routes them to the briefing's `Permanent admissions` section and `effort-check.py` keeps them clear of RED/KEEP-TRYING lists. If you see a permanent-by-design sorry in the briefing's ATTACKABLE list, that's a regression — check the classifier.

6. **The sorry-db guard hook matches shell keywords and heredoc text, and macOS `cp`/`head` are not GNU (s902).** `.claude/hooks/sorry-db-guard.sh` intercepts any Bash command whose text matches `*update-sorry*--status*` followed by the four letters d-o-n-e anywhere later — including a `for … do … d​one` loop whose body calls `update-sorry.py --status permanent`, and a heredoc that merely *mentions* those tokens — and blocks the whole command with a misleading "last successful build was 29807999m ago" (the build-stamp branch runs only inside the match). Call `update-sorry.py` in straight-line commands, never inside a loop, and write prose that mentions it with the Edit tool. On the Mac satellite, `cp --reflink` and `head -n -1` are GNU-only: `scripts/setup-worktree.sh` now has a Darwin branch (`cp -c -a`, APFS clonefile) and `scripts/dashboard-yaml-lint.sh` uses `sed '$d'`; and macOS `/bin/bash` is 3.2, which has no `shopt -s globstar` — `scripts/check-imports.sh` died on that line under `set -e` and took `make integrity` red on the Mac until it was rewritten over `find`. And BSD `mktemp` does not randomise a template with a suffix: `mktemp /tmp/physproof-axioms-XXXXXX.lean` creates that literal name, so an interrupted `make axioms` / `proof-metrics` / `lint` / `imports` leaves a fixed file behind and the next run dies with `mkstemp failed … File exists` — the scripts now `mktemp -d` and write the `.lean` inside. A fifth offender surfaced in s904: `scripts/emit.sh` built `/tmp/physproof-api-XXXXXX.json` the same way, which took the close-out's dashboard sync down with `mkstemp failed … File exists` plus two `line 345: : No such file or directory` errors; it now `mktemp -d`s one directory and names both files inside, verified by running the path twice (one run never showed the bug).  A sixth: `scripts/push-dashboard.sh` used `grep -oP 'session-\K\d+'`; BSD grep rejects `-P` ("invalid option -- P"), so `LATEST_SESSION` came back empty, the script's own "is the latest journal on the dashboard?" verification was SILENTLY SKIPPED on every satellite run, and the failed grep set a non-zero exit that `deploy-dashboard.sh` reported as "(push-dashboard failed)" *after* the sync had actually succeeded — a failure message about work that was done, hiding a check that was not. Replaced with `sed -n 's/.*session-\([0-9][0-9]*\)\.md$/\1/p'`, tested against `/usr/bin/sed`. **And note how nearly this one escaped:** the Claude Code shell defines a `grep` shell function (a ugrep shim) that DOES accept `-P`, so reproducing the bug from the interactive shell shows it passing. Test a portability fix against the absolute path the script will reach — `/usr/bin/grep`, `/usr/bin/sed` — never against the interactive shell's `grep`. Grep for `--reflink`, `head -n -`, `globstar` and `mktemp …XXXXXX.<suffix>` before adding shell tooling. Also: two `Validation/` files in bare `namespace PhysProof` cannot share an unqualified name (`anchoringScope` clashed at the ROOT import only — every per-module build passed), so prefix per-file helpers (`vericodingAnchoringScope`) and run the full build before declaring a new Validation module finished.

7. **`git ls-remote <remote> main` is a suffix pattern, not a branch name (session 808).** It lists every ref ending in `/main`, `--heads` included. On sourcehut, `refs/heads/lean-quantuminfo/main` (c5b75059, the vendored quantumInfo branch) comes before `refs/heads/main`, so `head -1` or `awk '{print $1}'` reads a foreign branch; that reading produced the false "mirror stuck at April-10" belief. Even `refs/heads/main` matches `refs/heads/x/refs/heads/main`, so filter the exact name: `git ls-remote <remote> refs/heads/main | awk '$2=="refs/heads/main"{print $1}'` vs `git rev-parse --verify refs/heads/main`, and treat an empty or multi-line result as failure. `git fetch <remote> main` resolves by ref rules and is not affected (the rewind guard in `scripts/sync-sourcehut.sh` is sound).

## Dashboard / JavaScript

The full dashboard-JS gotcha list (deploy method, `minify: true`, array-bracket balance, `new Function` vs `vm.Script`, apostrophe escaping, comment separators, incremental deploy) lives in **[DASHBOARD-GUIDE.md](DASHBOARD-GUIDE.md)** — the canonical home per `../OPERATIONS.md` — and is enforced by `scripts/validate-dashboard-js.js`. Read it before editing `shell.js` / `esbuild.config.mjs`.

The responsive/CSS gotchas live in the same file's **Responsive tiers** section: the `min-height: 0` flex default (three failures in s851, appearing as both panel *overlap* and body *clipping*), a probe that measures absent chrome and reports a passing `0`, and landscape as a tier width breakpoints cannot express (844×390 carried a 255 px header — 65 % of the viewport — while all eight audited widths passed). Verify CSS with `make mobile-audit`; a green build does not prove a stylesheet survived, only a render does.

## Physics-Specific

1. **Inner product convention:** Mathlib uses the usual bra-ket convention: conjugate-linear in the first argument and linear in the second. Thus `inner_smul_left` conjugates the scalar, while `inner_smul_right` does not. Check `Mathlib/Analysis/InnerProductSpace/Defs.lean` when translating a source that uses the opposite convention.

2. **Natural units:** Work in general units and specialize via typeclass or parameter, rather than hardcoding ℏ = c = 1.

3. **Operator domains:** The #1 source of bugs in formal QM. Composition domains may be smaller than either individual domain. Track explicitly.

4. **Bra-ket vs. Lean types:** |ψ⟩ is a vector in H. ⟨φ| is H → ℂ. ⟨φ|A|ψ⟩ is ⟨φ, Aψ⟩. Work with Mathlib's inner product and dual spaces directly.
