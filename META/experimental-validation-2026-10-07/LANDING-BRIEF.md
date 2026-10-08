# Landing-agent brief — authoring a `Validation/` node from a ledger finding

You are a Lean-authoring agent for PhysProof, session 921 (coordinator: Claude
Fable). You work in an ISOLATED git worktree (the harness gives you one; run
`bash scripts/setup-worktree.sh` first so `.lake/` is reflinked and `.env` is
present). You own exactly ONE new file under `PhysProof/Validation/<Domain>/`.
Do not edit any other Lean file, do not edit `PhysProof.lean` (the coordinator
adds the root import), do not run `make`, do not touch `data/`.

## Inputs

- Your ledger findings (JSON lines the coordinator pasted into your prompt, all
  `evidence: "value-verified"` or `"source-inspected"` with `resolution:
  "resolved"`). An `unverified` finding is never a `Measurement`.
- The scaffold reference: read `PhysProof/Validation/CosmologyGravity/GW250114RingdownTest.lean`
  end to end (456 lines) and `PhysProof/Validation/SATHardnessTest.lean`'s
  header. Copy the SHAPE, not the text.
- `docs/VALIDATION-AS-PROOF.md` (the five-part scaffold), `docs/GOTCHAS.md`
  items 12–14 (consistentWith is a Subset; `/-` nests; `exponentiation.threshold`),
  `docs/RIGOR-DETECTORS.md` § Physics rigor (dimension tags, hygiene, slack),
  `CLAUDE.md` § Core Principles 5 (honesty) and 6 (inline `#check`/`example`).

## The file, part by part (every part is required)

1. **`/- @dashboard … -/` block** (first thing in the file). Required keys:
   `id` (snake_case, unique — grep `id:` across `Validation/` first), `label`,
   `phase: 10`, `difficulty: easy`, `desc`, plus `blocks:` (empty), `blockedBy:
   testable_prediction, <the in-house node your bound comes from>`,
   `witness_level: intended` if at least one bound is a theorem of the library
   else `stub`, `domain:` one of `particle_physics | quantum_info |
   cosmology_gravity | condensed_matter | information_theory | quantum_gravity |
   other`, `relevance`, `diffRationale`, `ref`, `url`, `links:` (each `title |
   url | paper`), `integrity: 100`, `findings: 0`, `contagion: 0`.
2. **`/- @experiment … -/` YAML list**, one item per `Measurement`: `name`,
   `display_name`, `lean_def` (= the Lean identifier), `value`, `uncertainty`,
   `unit`, `theory_bound` (`"[lo, hi]"` or `"(lo, hi)"`), `theory_bound_name`
   (name the in-house theorem when the bound is derived), `pass: true|false`
   (false ONLY when the file carries a proved negation), `reference`, `doi`,
   `year`, `lab`. The extractor reads this block; it is the dashboard's
   source. Numbers must match the Lean literals exactly.
3. **`/- NARRATIVE … -/`** (one paragraph, what the file proves and does not),
   **`/- PLAIN … -/`** (an everyday analogy, then `confidence: N` 0–100, and
   `breaks:` when N < 60 — see `docs/PLAIN-LANGUAGE-PROTOCOL.md`),
   **`/- REFERENCES … -/`** (one `PAPER:`/`TEXTBOOK:` entry per citation with
   `url`, `doi`, a one-line quote of what it supplies).
4. **Imports and options**: `import PhysProof.Validation.TestablePrediction`,
   `import PhysProof.Validation.Falsifiability`, the in-house module(s) your
   bound is derived from, `import Mathlib.Util.AssertNoSorry`,
   `import PhysProof.Util.AssertPureKernel`; then `set_option autoImplicit false`,
   `set_option relaxedAutoImplicit false`, `set_option linter.style.longLine false`;
   `namespace PhysProof`.
5. **`Measurement` records** (`def NAME : Measurement where …`): `value` and
   `uncertainty` as exact rationals (`12525 / 100`, never a float), the
   transcribed source in the docstring, `dimension := Dimension.<tag>` chosen
   from: `dimensionless length_ mass_ time_ velocity acceleration force energy
   action charge temperature_ frequency power pressure area volume current_
   amount_ luminosity_ momentum angularMomentum` — a dimensionful quantity is
   NEVER tagged `dimensionless` ("in scaled units" is not a reason; the
   s739 lint catches it). `uncertainty := 0` only for a quantity exact by
   definition, with the comment `-- exact-by-definition` on the line above.
6. **Phantom types + instances**: `inductive FooTest : Type`, then
   `noncomputable instance : TestablePrediction FooTest where theoreticalBound
   := Set.Icc lo hi; measurement := foo`. Prefer a bound whose edge is a named
   in-house constant or theorem value.
7. **Consistency theorems**, exactly this shape so the omnibus registers them:
   ```lean
   theorem fooTest_consistent :
       TestablePrediction.isConsistent (alpha := FooTest) := by
     change foo.consistentWith (Set.Icc lo hi)
     apply Measurement.consistentWith_Icc
     · simp [foo]; norm_num
     · simp [foo]; norm_num
   ```
   Keep the statement a single `isConsistent` (no `∧` bundles).
8. **Derived-bound theorem** when the ledger says `bound_derivable_from`:
   `theorem foo_matches_derived : <the edge used in theoreticalBound> =
   <in-house expression> := …` (or `∈`/`≤` when the derivation gives an
   inequality). The name must contain `_matches_derived` — that string is what
   the dashboard's "derived" pill counts. State exactly what is derived; if
   only one edge is a theorem, say so in the docstring.
9. **Falsifier**: either a `TestablePrediction.falsify`-shaped theorem
   (`theorem rival_falsified (T : Prop) (h : T → <rival consistency>) : ¬ T`)
   backed by a proved `¬ m.consistentWith <rival band>` (that negation is what
   the omnibus registers as a refutation — keep its statement exactly
   `¬ m.consistentWith B`, no outer `∧`), or, when nothing in the data refutes
   a rival, a docstring that names the outcome that would and says no such
   outcome is in the file.
10. **Guards**: `assert_no_sorry` on every theorem; `assert_pure_kernel` on
    every theorem whose closure is the kernel three (run `#print axioms` to
    find out; if a derived bound inherits a project axiom, say which and omit
    the pure-kernel guard for that theorem).
11. **Inline checks**: `#check` after definitions, one `example` on a concrete
    number (Core Principle 6).

## Rules

- **Honesty over coverage.** If a value cannot be transcribed exactly from the
  source, leave it out. A bound is tightened only when the in-house theory
  supports the tighter edge; never widen an existing bound (the pre-commit
  gate `check-bound-widening.py` rejects it).
- **No `sorry`, no `True`, no `trivial` closes.** If a theorem will not close,
  drop it and say so in your report; a Validation file with an open sorry is
  not what this wave lands.
- **Build before you report.** `LAKE_QUIET=1 bash scripts/lake-build.sh
  PhysProof.Validation.<Domain>.<File>` from your worktree; iterate to zero
  errors and zero warnings you introduced. Then `bash scripts/dashboard-yaml-lint.sh`
  if present and `python3 scripts/extract-experiment-benchmark.py --stats`
  must still parse (your YAML block is well-formed).
- **Commit in your worktree**: `git add <your file> && git commit -m "agent:
  Validation.<Domain>.<File> — <n> experiments, <k> derived bounds"` (no
  other files; never `git add -A`).
- **Report**: file path, module name, the Measurements landed (value ±
  uncertainty, DOI), which bounds are theorem-derived and from which
  declaration, the axiom closure of each theorem, what you left out and why,
  and your worktree branch name.
