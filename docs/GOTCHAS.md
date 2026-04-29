# Known Gotchas

Reference document for common pitfalls in Lean4/Mathlib, PhysProof, and physics formalization.
Read when stuck on errors or starting work in an unfamiliar module.

## Lean4/Mathlib Specific

1. **Universe issues:** Physics uses ℝ and ℂ which live in `Type`. Mathlib's category theory uses universe-polymorphic types. Solution: use `ULift` or keep physics in `Type` and category theory in `Type u`.

2. **Sorry in definitions vs. theorems:** A `sorry` in a **theorem proof** is honest. A `sorry` in a **definition body** (`def Foo : Bar := sorry`) is dangerous: downstream code inherits a silent axiom dependency. This is the #1 integrity risk — tracked by `axiom-contagion.py`. Use `opaque` or `axiom` for definitions whose values matter downstream.

3. **Noncomputable:** Almost everything in analysis is `noncomputable` (depends on choice). Mark definitions `noncomputable` proactively.

4. **Coercion hell:** Mathlib uses extensive coercions (Submodule → Set, ContinuousLinearMap → LinearMap → Function). Use `show` or explicit `↑` to force coercions when types don't unify.

5. **Import order:** If you get "unknown identifier" for something you know exists, you need an additional import. Use `import Mathlib` as nuclear option for debugging, then narrow down.

6. **Mathlib blockers:** Before investing time, search Mathlib for key typeclasses/lemmas. Known blockers: `SymmetricPower` lacks `InnerProductSpace` (blocks FockSpace), `SimplyConnectedSpace` missing for non-contractible spaces, fibration long exact sequence missing. Check CFC (17 files in v4.30) for bounded operator alternatives.

7. **Lp-via-def pattern (session 178):** When a type needs L2 structure, define it AS `MeasureTheory.Lp E p mu` — instances become `unfold; exact inferInstance`. Using `def` (not `abbrev`) blocks typeclass synthesis, so explicit instances are needed, but they're trivial once the definition is right. Three "medium" sorrys that survived 177 sessions were actually trivial with this pattern.

8. **Missing hypotheses vs hard proofs (session 180):** A sorry that resists all proof attempts may be protecting a false statement. Check if the type signature is missing physical hypotheses (e.g., `Continuous trace`, `SecondCountableTopology G`) before investing time in proof strategies. An arbitrary `trace : G -> R` could be non-measurable or unbounded.

9. **`norm_sub_le` for |1-x| <= 1+|x| (session 180):** There is no standalone Mathlib lemma for `|a - b| <= |a| + |b|` on reals. Use `norm_sub_le` (normed group) + `Real.norm_eq_abs` + `abs_one`.

10. **Opaque equivalences (session 179):** `equivOfCardEq` uses `Classical.choice` via `Trunc.out`. This makes theorems about the ORDER of `eigenvalues` (vs `eigenvalues0`) unprovable. Use `eigenvalues0` directly.

11. **`native_decide` build cost is per-file, not per-call (session 187).** Even ONE `native_decide` in a file triggers Lean's native code pipeline: generate C for every declaration, compile to .so, dlopen, run. Removing ALL `native_decide` from a file eliminates this pipeline entirely — not proportional reduction, but total elimination. GapCorrectnessStructure went from 25min to 5sec by splitting native_decide proofs into separate stable files. Pattern: put `native_decide` proofs in files that rarely change; keep active proof work in a file with zero `native_decide`.

12. **`Measurement.consistentWith` is a `Set.Subset`, not a tuple (session 270).** `consistentWith m bound` unfolds to `m.interval ⊆ bound`, which is a `∀ x ∈ ...` proposition — not a product of lower/upper witnesses. Attempting `h.1` / `h.2` fails with "projections cannot be used on functions". Use `Measurement.consistentWith_Icc_iff` + `norm_num` / `linarith` for closed-interval bounds, or `Set.mem_Ioi.mpr` for half-open. Same trap applies to any `def _ : Set.Subset _ _ := _` proposition.

13. **Lean comments NEST — `+a/-b` in prose breaks `/- ... -/` blocks (session 348).** Lean's block-comment syntax `/- ... -/` allows arbitrary nesting: `/- /- ... -/ -/` is valid and only the outermost balance terminates the comment. So a literal `/-` substring inside the prose of a comment block opens a nested comment, requiring its own `-/` to close. The trap: asymmetric uncertainty notation like `+0.7/-0.6` or `+0.004/-0.002 M☉` (common in physics measurement reports) contains the `/-` substring. Inside a `/- @dashboard ... -/` YAML block or a `/-- ... -/` docstring, this opens a nested comment that the parser then expects to close, leading to "unterminated comment" at end-of-file. Fix: use spaces (`+0.7 / -0.6`), em-dash (`+0.7 / −0.6`), or symmetric `± 0.7` notation in prose. Symmetric `± 0.7` is the cleanest and most common in physics; only use asymmetric notation outside comment blocks. The same trap affects `(+x/-y)` and any prose-style fraction expression. Detected via `lake build`'s "unterminated comment" error.

## PhysProof-Specific

1. **Sorry'd typeclass instances are the most dangerous sorrys.** Lean resolves `[InnerProductSpace ℂ X]` implicitly, silently bringing in sorry'd fields. Tracked by `instance-sorry-audit.py`.

2. **True placeholder fields are invisible to sorry scanning.** A structure with `smooth : True := trivial` passes all checks. Tracked by `structure-field-audit.py`.

3. **Bare `Prop` fields are invisible to ALL checks.** Unlike `True` placeholders, a `Prop` field can be instantiated with `True` for every field. Tracked by `vacuous-axiom-audit.py`.

4. **FockSpace is the critical path blocker.** Boson/Fermion n-particle spaces need `SymmetricPower`/`ExteriorPower` having `InnerProductSpace` instances, which Mathlib (as of v4.30.0-rc1) still doesn't provide. 9 open sorrys blocked.

5. **Permanent-by-design sorrys are NOT targets.** Three sorrys in `PhysProof/Foundations/Metatheory/HonestGaps.lean` (paper-§8 admissions: `is_implies_ought_gap`, `predicate_extension_gap`, `vagueness_ontological_gap`) are intentional open gaps. Project policy FORBIDS discharging them — the sorry IS the content of the admission. Closing one without corresponding paper revision falsifies the framework. Since session 308, `scripts/_sorry_classify.py` routes them to the briefing's `Permanent admissions` section and `effort-check.py` excludes them from RED/KEEP-TRYING lists. If you see a permanent-by-design sorry in the briefing's ATTACKABLE list, that's a regression — check the classifier.

## Dashboard / JavaScript

1. **Deploy method:** NEVER use `wrangler deploy` from `dashboard/`. It auto-discovers `Papers/` as static assets, overriding the SPA. Always use `make deploy` (Cloudflare API via `deploy-dashboard.sh`).

2. **`minify: true` is load-bearing.** Session 163: changing to `minify: false` in `esbuild.config.mjs` broke the build output format, causing a blank page. The validator enforces this.

3. **Array bracket syntax in data structures.** Session 163: entries added after `],` in a NARRATIVE_CLAIMS evidence array placed them OUTSIDE the array — a JS syntax error invisible at the source level but fatal at runtime. The `validate-dashboard-js.js` bracket balance check catches this.

4. **`new Function(js)` gives false positives.** Do NOT use it for syntax validation. `var x = {}` fails because `{` starts a block statement in Function body context. Use `vm.Script` instead.

5. **Apostrophe escaping.** In `shell.js`, use double quotes for strings containing apostrophes: `"Sorry'd"`. NEVER use `\u0027` in single-quoted strings (esbuild converts to literal `'`, breaking the string). NEVER use `&#39;` (renders as literal text).

6. **Comment separators.** NEVER use standalone `// ===...` before declarations. esbuild strips newlines, turning `// ===\nfunction foo()` into `// ===function foo()` (commenting out the function). Use `// ===// Description` instead.

7. **Incremental deploy.** When adding data to multiple shell.js sections, deploy and smoke test after EACH change. Never batch multiple data changes between deploys.

## Physics-Specific

1. **Inner product convention:** Physics: linear in 2nd argument (⟨φ|ψ⟩). Mathlib: linear in 1st. Use Mathlib's convention in code, document physics convention in comments.

2. **Natural units:** Don't hardcode ℏ = c = 1. Work in general units and specialize via typeclass or parameter.

3. **Operator domains:** The #1 source of bugs in formal QM. Composition domains may be smaller than either individual domain. Track explicitly.

4. **Bra-ket vs. Lean types:** |ψ⟩ is a vector in H. ⟨φ| is H → ℂ. ⟨φ|A|ψ⟩ is ⟨φ, Aψ⟩. Work with Mathlib's inner product and dual spaces directly.
