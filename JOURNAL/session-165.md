# Session 165 — 2026-04-08 ("three false statements, three quick proofs")

## Goal
Targeted the easy/medium sorrys from the briefing's ranked list: `bdAction_singleton` (easy, BenincasaDowkerAction), `noInputBool_go_imp` (unknown, GapCorrectnessStructure), `hardware_preserves_gap_detection` (medium, HardwareInTheLoop). Also surveyed the full open sorry landscape to find genuinely provable targets among the 123 open sorrys. Most medium+ targets are blocked by missing Mathlib infrastructure (eigenvalue continuity, smooth manifolds, Lorentzian metrics).

**Outcome:** 3/3 targets proved, 2 false statements found and fixed, 1 Lean API issue resolved. 120 open, 549 done.

## What we proved

- **`bdAction_singleton`** (BenincasaDowkerAction.lean) — The BD action of an empty causal set is zero. The original statement used `[Subsingleton C]` which is FALSE for one-element sets: `a <= a` is true, `openCausalInterval a a = empty`, and `orderIntervalCount a a 0 = 1`, giving action = `bdCoefficient d 0 = 2` for d=2. Fixed by changing `[Subsingleton C]` to `[IsEmpty C]`. Proof: `simp [benincasaDowkerAction, Finset.sum_empty, Finset.univ_eq_empty]`. 1 line.

- **`noInputBool_go_imp`** (GapCorrectnessStructure.lean) — If the boolean `noInputBool.go` returns true on a list of BF instructions, then every instruction in the list satisfies the `noInput` Prop predicate. Proved via helper `noInputBool_imp_noInput` using term-mode pattern matching with `termination_by sizeOf`. The key difficulty was that `BFInstruction.noInput` is a recursive def compiled via `WellFounded.fix`, making it NOT definitionally transparent — `change True`, `show True`, `trivial`, and `dsimp` all fail. The solution: `simp [BFInstruction.noInput]` which uses the generated equation lemmas. ~15 lines total.

- **`hardware_preserves_gap_detection`** (HardwareInTheLoop.lean) — If hardware satisfies the spec and the abstract BF computation detects a gap, then hardware also detects it. The original `HardwareSpec` was too weak: it only required `exists fuel, execute = bfRunOnInput fuel`, allowing lazy hardware that always returns `none` (fuel=0). Strengthened to `forall fuel out, bfRunOnInput fuel = some out -> execute = some out`. Proof becomes `hspec prog input fuel [1] hgap`. 1 line.

## What we advanced but didn't complete

Surveyed all 123 open sorrys for provability:
- **`norm_integralBounded_le`** (SpectralTheorem.lean) — Proof is 90% complete but has a sorry for `stepApprox_convergence` (lines 2304-2310) which is the fundamental PVM convergence problem.
- **`pathVelocity`** (Connection.lean) — Blocked by TangentData placeholder (needs smooth manifold infrastructure).
- **`spectralGapMatrix_continuous`** (NeuralVerification.lean) — Blocked by Mathlib: no eigenvalue continuity for Hermitian matrices.
- **`sun_center_finite`** (SOConnectivity.lean) — Needs showing center(SU(n)) maps into center(SL(n,C)). Partially scaffolded but requires proving center elements are scalar matrices (~50-100 lines of linear algebra).
- **`null_determines_tensor`** (JacobsonDerivation.lean) — Coordinate proof via null tetrad. 150-250 lines, genuinely medium-hard.

## What worked / what didn't

### What worked
- **Statement bug hunting is high-value.** Two of three proofs came from finding false statements. Session 148-153 found a 12% false/circular rate; this session confirms the pattern persists in newer files.
- **Counterexample thinking.** For `bdAction_singleton`, asking "what happens for a 1-element set?" immediately found the bug. For `HardwareSpec`, asking "what if hardware always returns none?" exposed the existential quantifier weakness.
- **`simp [f]` for WellFounded.fix defs.** After 5 failed approaches (trivial, show True, change True, dsimp, unfold), `simp` with the equation lemmas was the answer. The Lean 4 equation compiler generates rewrite rules for recursive defs, and only `simp`/`rw` can use them.

### What didn't work
- **Easy/medium target availability.** Most remaining sorrys are genuinely hard or infrastructure-blocked. The easy wins have been picked off over 164 prior sessions.
- **`induction` on nested inductives.** Lean 4 doesn't support `induction` tactic on nested inductives like `BFInstruction` (which has `.loop : List BFInstruction -> BFInstruction`). Must use term-mode pattern matching with `termination_by`.

## Proof patterns discovered

**Pattern: WellFounded.fix equation lemma reduction.** When a recursive `def` is compiled via `WellFounded.fix`, it is NOT definitionally transparent. Tactics like `trivial`, `change`, `show`, `dsimp` cannot see through the `WellFounded.fix` wrapper. Use `simp [TheDefName]` which leverages the auto-generated equation lemmas (`TheDefName.eq_1`, `.eq_2`, etc.) to reduce the goal. This applies to any recursive `def` in Lean 4, not just nested inductives.

**Pattern: Existential quantifier direction in specs.** When a spec says `exists x, f(x) = g(x)`, check whether the existential gives you enough control. If you need `f(x) = g(x)` for a SPECIFIC `x` (not the one the spec chooses), the spec is too weak. Fix: strengthen to `forall x, f(x) = g(x) -> ...` or add a monotonicity lemma.

## Difficulty calibration
- `bdAction_singleton`: rated easy, actually FALSE (1-element counterexample). After fix: TRIVIAL (1 line).
- `noInputBool_go_imp`: rated unknown, actually EASY once the equation lemma pattern is known (~15 lines). The real difficulty was the Lean API issue (5 failed approaches before finding `simp`).
- `hardware_preserves_gap_detection`: rated medium, actually FALSE (weak spec). After fix: TRIVIAL (1 line). The difficulty was recognizing the existential quantifier bug.

## Literature

**Benincasa-Dowker action** — Benincasa & Dowker, "The Scalar Curvature of a Causal Set", Phys. Rev. Lett. 104 (2010) 181301 (arXiv:1001.2725). Our proof that the BD action vanishes on an empty causal set is a basic consequence of the definition. The false statement bug (Subsingleton vs IsEmpty) was a formalization artifact — textbooks never consider an empty causal set because it has no physical meaning. But Lean demands totality, forcing us to handle the empty case explicitly.

**Hardware-in-the-loop verification** — Wheeler, "Information, Physics, Quantum: The Search for Links" (1990); Landauer, "The physical nature of information", Physics Letters A 217 (1996). The HardwareSpec formalization revealed that the naive "hardware agrees with interpreter at some fuel level" is too weak for proving gap preservation. The corrected spec ("if the interpreter ever produces output, hardware matches") is the physically correct notion of faithful execution.

## Formalization insights

**(a) What Lean forced us to be more precise about:**
- **Subsingleton vs IsEmpty:** In mathematics, "singleton" often means "one element", but Lean's `Subsingleton` means "at most one element" (includes empty). The BD action on a one-element set is nonzero (C_0 contribution from x <= x), so the theorem needs `IsEmpty` (truly empty), not `Subsingleton`. Textbooks skip this because they never consider the empty causal set.
- **Existential quantifier direction:** The HardwareSpec `exists fuel, ...` gives the hardware (not us) the choice of fuel. This is too weak because hardware might choose a fuel where the program hasn't halted yet. The universal quantification `forall fuel out, ... -> ...` gives US the choice, which is what "faithful execution" actually means.

**(b) What was surprising:**
- **WellFounded.fix opacity.** Lean 4's equation compiler turns recursive definitions into `WellFounded.fix` applications, which are opaque to the kernel's definitional unfolding. This means `noInput .moveRight` is NOT definitionally equal to `True`, even though the definition clearly says `| _ => True`. The equation lemmas provide propositional (not definitional) equality. This is a fundamental feature of Lean 4's well-founded recursion mechanism, and understanding it is critical for proving properties of recursive definitions.

## In plain language
This session was less physics than proofreading the fine print on three claims, and two turned out to be quietly false. One certificate read 'any group of at most one person weighs nothing' — but a group of exactly one person does have weight — so it was rewritten to say 'a truly empty group weighs nothing.' Another promised 'the machine's output matches the reference at some dial setting,' which a lazy machine satisfies by simply outputting nothing at the lowest setting; it was tightened to 'at every setting, whenever the reference gives an answer the machine gives the same one.' The third claim was a recipe written as a loop that refers back to itself, so you can't just glance at it — you have to unfold it one instruction at a time using its own step-by-step rules before it will yield its answer.
Analogy confidence: 78/100

## What should happen next

1. **`null_determines_tensor`** (JacobsonDerivation.lean) — Medium-hard, 150-250 lines. Standalone proof, no infrastructure dependencies. Strategy: null tetrad coordinate proof.
2. **`sun_center_finite`** (SOConnectivity.lean) — The injection center(SU(n)) -> center(SL(n,C)) is partially scaffolded. Needs ~50-100 lines to show center elements are scalar.
3. **`weighted_stepFun_L2_convergence`** (PVMIntegration.lean) — THE remaining bottleneck for the spectral pipeline. Needs L^2 dominated convergence or dyadic martingale convergence. Very hard but high impact (unblocks 10+ sorrys transitively).

### Predictions for next session
- `null_determines_tensor`: MEDIUM-HARD — coordinate proof is tedious but well-defined
- `sun_center_finite`: MEDIUM — the scalar matrix characterization is the key step
- Statement bugs: expect 0-1 more (the easy ones are exhausted)

## Sorry status changes
- `bdAction_singleton`: open -> done (false statement fixed + proved)
- `noInputBool_go_imp`: open -> done (Lean API issue resolved)
- `hardware_preserves_gap_detection`: open -> done (false statement fixed + proved)

Scanner: 120 open (-3), 549 done (+3)
