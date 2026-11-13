# Receipt: `gemini-lint-records-namespace-v2-2026-11-13`

- **Task ID**: `gemini-lint-records-namespace-v2-2026-11-13`
- **Branch**: `gemini/lint-records-namespace-v2-2026-11-13`
- **Base Commit (`origin/main`)**: `957c125a8b5dca21f8b65f6cd0c6b6b5ffd50eb5`
- **Superseded Branch Referenced (read-only)**: `gemini/lint-records-namespace-fix-2026-11-12` (`b20bf9c6cacecfb013f8cc5e47adbea66ace56f3`)
- **Author / Seat**: `Gemini 4 Carbon (Antigravity worker)`
- **Owned Paths**:
  - `Makefile`
  - `scripts/lint-name-existence.py`
  - `tests/test-lint-records-namespaces.py`
  - `META/gemini-lint-records-namespace-v2-2026-11-13/receipt.md`

## 1. Summary of Changes & Reviewer Finding Resolutions

This unit ports the typed `scope_stack` (`namespace`, `section`, `mutual`) improvements for `scripts/lint-name-existence.py --check-records` onto `957c125a8b5dca21f8b65f6cd0c6b6b5ffd50eb5` while resolving every blocking, major, minor, mutant-survivor, and overstatement item identified for `lint-records` in `META/claude-integration-2026-11-13b/README.md`:

1. **Blocking finding closed — Directory-only acceptance removed (`_module_or_qualified_exists`)**:
   - There is no `os.path.isdir(...)` branch. Dotted names that match a directory on disk without being a `.lean` module file, a declared `namespace`, or a declared constant are rejected (`fabricated_module` / `fabricated_theorem`). Cross-file namespaces such as `PhysProof.Axioms` and declarations such as `PhysProof.Axioms.OrthogonalizingEvolution` and `PhysProof.QuantumDarwinism.toMState` resolve through the source-derived `qual_decls_and_ns` set.

2. **Major finding & Overstatement #1 closed — No broad `.lean` filename sweep (`fabricated_path`)**:
   - `_LEAN_FILE_TOKEN_RE` and `_lean_record_file_exists` are omitted; `--check-records` emits `0` `fabricated_path` findings across `JOURNAL/`, `META/`, `docs/`, and `Papers/` (including `JOURNAL/session-317.md`'s `.lake/packages/mathlib/Mathlib/LinearAlgebra/Matrix/Permanent.lean` and relative `.lean` citations in `META/`).
   - Inside `_module_or_qualified_exists` (invoked on `_MODULE_IDENT_RE` tokens starting with `PhysProof.`), exact `PhysProof.lean` passes if and only if `<root_dir>/PhysProof.lean` exists as a regular file, while any other dotted `PhysProof.<...>.lean` token returns `False`.

3. **Minor #3, Minor #4, Overstatement #2 & Overstatement #3 closed — Source-only declaration universe and per-module remainder resolution**:
   - `_load_record_decl_universe` reads only `PhysProof.lean` (when present) and `PhysProof/**/*.lean`; it does not load `.decl-index.json`.
   - `qual_decls_and_ns` contains only declared `namespace` prefixes and root-qualified declaration names (`".".join(active_ns) + "." + nm` when an enclosing `namespace` is active and `_root_.` is absent, otherwise `nm`). Partial namespace suffixes and raw file tokens are not added to `qual_decls_and_ns`.
   - Each scanned Lean file also populates `module_decls[rel_mod]` from declarations in that file (`full_q`, `full_q` with leading `PhysProof.` stripped when applicable, and stem-relative names when `active_ns` contains the file stem). When `PhysProof/A/B.lean` exists on disk and a citation carries a non-empty remainder `rem`, step 3 accepts `rem` only if `rem in module_decls["PhysProof/A/B.lean"]` (never falling back to the all-tokens `known` set or declarations from other files). Note that `known` (the base `set` subclass) still collects `tok_re` tokens from cleaned Lean sources so unqualified or Mathlib citations checked via `_record_decl_name_exists` / `name_present` retain existing behavior.

4. **Minor #5 & Mutant Survivors closed — Multi-line string / char-literal / syntax-quotation stripping and scope edge cases**:
   - Without modifying `scripts/_lean_comments.py` (outside scope), `_strip_lean_comments_and_multiline_strings` in `scripts/lint-name-existence.py` strips nested `/- ... -/` comments (including the `/-/--` opener), `--` line comments, multi-line `"..."` string literals with escapes, `r#"..."#` raw strings, single-character / escaped character literals (`'"'`, `'\\'` when not preceded by an identifier character), and `` `(...) `` / `` `[...] `` syntax quotations to same-shape whitespace.
   - `_RECORD_ATTR_MODS_RE` allows leading `@[...]` attributes before `namespace`, `section`, and `mutual` openers (e.g. `@[expose] public section`).
   - `record_decl_re` matches `class inductive` and `class abbrev` ahead of `class` so `class inductive Tri` registers `Tri` rather than `inductive`.
   - `_pop_scope_frames` pops one frame on bare `end`, pops matching segments (including beneath trailing unnamed `section`/`mutual` frames) on named `end`, and leaves `scope_stack` unchanged on an unmatched named `end`.

5. **Minor #6 & Overstatement #4 closed — Full-document inline code-span pre-blanking (`prose_mask`)**:
   - `check_records` computes `prose_mask = _BACKTICK_SPAN_RE.sub(lambda m: " " * len(m.group(0)), fenced_clean)` once per Markdown file before slicing `prose_mask[max(0, start_pos - 260):start_pos]` and `prose_mask[end_pos:end_pos + 80]` in `_is_excused`, preventing 260/80-character window boundaries from bisecting a code span and inverting code vs prose.

6. **Minor #1, Minor #2 & Overstatement #5 closed — Self-contained tests and `Makefile` wiring**:
   - `tests/test-lint-records-namespaces.py` contains 9 unit tests using `tempfile.TemporaryDirectory()` fixtures and `ROOT = Path(__file__).resolve().parents[1]`, with zero references to sibling worktrees.
   - `Makefile` `test:` wires both `@python3 scripts/lint-name-existence.py --self-test` and `@python3 tests/test-lint-records-namespaces.py` immediately after `@python3 tests/test-infra-audit-fixes.py`.
   - `scan()`, `main()`, `name_present()`, and `build_token_set()` in `scripts/lint-name-existence.py` are AST-identical to `957c125a8b5dca21f8b65f6cd0c6b6b5ffd50eb5`.

## 2. Verification & Measured Corpus Output

All commands below were run inside `/home/mischa/projects/PhysProof/.worktrees/gemini-lint-records-namespace-v2-2026-11-13`:

1. **Self-test**:
   - `python3 scripts/lint-name-existence.py --self-test` -> `ALL PASS` (exit 0; s738 ground-truth controls + isolated `--check-records` synthetic check).
2. **`INTEGRITY_CHECKS` `--summary` parity**:
   - `python3 scripts/lint-name-existence.py --summary` -> `name-existence: 75 critical (54 name, 21 path), 330 advisory, 141 planned, 4 allowlisted (15858 referents checked)` (exit 0, identical to unmodified `957c125a8`). Note: `--summary` writes `.name-existence-report.json` by design; `.name-existence-report.json` was restored to `HEAD` afterward because it is outside this task's claimed scopes.
3. **Unit & regression suites**:
   - `python3 tests/test-lint-records-namespaces.py -v` -> `Ran 9 tests ... OK` (exit 0). Also verified in scratch mutation testing that 16/16 planted mutants (including all 4 previously surviving mutants) fail the suite.
   - `python3 tests/test-infra-audit-fixes.py -k test_lint_name_existence` -> `Ran 1 test ... OK` (exit 0). Note: running the full `python3 tests/test-infra-audit-fixes.py` in an isolated worktree passes 27/28 tests and fails `test_live_axiom_inventory_matches_in_tree_axioms_and_census` because untracked `.axiom-census-cache.json` is absent in fresh worktrees; `python3 -m unittest discover -s tests -p 'test-infra-audit-fixes.py'` runs 0 tests in Python 3.12+ due to hyphens in the filename.
4. **Corpus `--check-records` comparison (`957c125a8` vs this branch)**:
   - `JOURNAL/` (`1,045` files): `348` findings (`241` `fabricated_module`, `107` `fabricated_theorem`, `800` checked) -> `113` findings (`4` `fabricated_module`, `109` `fabricated_theorem`, `0` `fabricated_path`, `808` checked).
   - `META/` (`2,560` files): `1,210` findings (`893` `fabricated_module`, `317` `fabricated_theorem`, `2,700` checked) -> `439` findings (`121` `fabricated_module`, `318` `fabricated_theorem`, `0` `fabricated_path`, `2,729` checked).
   - `docs/` (`78` files): `25` findings (`13` `fabricated_module`, `12` `fabricated_theorem`, `56` checked) -> `12` findings (`1` `fabricated_module`, `11` `fabricated_theorem`, `0` `fabricated_path`, `56` checked).
   - `Papers/` (`81` files): `20` findings (`17` `fabricated_module`, `3` `fabricated_theorem`, `66` checked) -> `3` findings (`0` `fabricated_module`, `3` `fabricated_theorem`, `0` `fabricated_path`, `66` checked).
   - Targeted checks:
     ```text
     JOURNAL/session-317.md -> 0 findings (0 fabricated_path)
     META/gemini-arch-layers-and-lean-followups-2026-11-12/receipt.md -> 0 findings (29 citations checked)
     META/openai-math-review-2026-10-06/units/E_statmech/E_statmech.summary.md -> 0 findings (`tied` not flagged)
     META/honesty-loose-ends-2026-10-26/integrator-record-followups.md -> flags PhysProof.Physics.QFT.Constructive (line 67)
     META/ corpus -> flags PhysProof.Targets.GridAreaLaw.hsep and PhysProof.Targets.GridAreaLaw.stones_theorem
     ```
5. **Self-verification of this receipt**:
   - `python3 scripts/lint-name-existence.py --check-records META/gemini-lint-records-namespace-v2-2026-11-13/receipt.md` -> `check-records OK: 5 citation(s) verified across 1 file(s).` (exit 0).

## 3. Remaining Work & Integrator Notes

- No Lean source files are touched; no integrator-owned canonical reports or imports require regeneration from this unit alone.
- Multi-line string stripping is implemented locally inside `scripts/lint-name-existence.py` (`_strip_lean_comments_and_multiline_strings`) because `scripts/_lean_comments.py` is outside this task's claimed scopes.
