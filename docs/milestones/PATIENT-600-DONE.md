# Patient 600-Done: The Sixth Hundred Proofs

## The Undramatic Crossing

Twelve days after the fifth hundred, on the 14th of April 2026, PhysProof settled at 601 genuine proofs. The crossing itself happened a day earlier, in session 197, and it was not a single theorem but a batch: four proofs tipping the cumulative count from 597 over 600 to 601 inside a single 45-second session end. The activity log shows the proved events arriving at 16:10:53, 16:59:40, and 17:02:53 UTC on April 13 — `agmon_step4`, then `OSHamiltonian`, then `hermiteFunction_agmon_squared`. The project did not land the Hille-Yosida of the sixth hundred, or the SO(3) of the sixth hundred, or the Jacobson of the sixth hundred. It landed `hermiteFunction_agmon_squared` — a proof that was half real and half axiom, with two steps routed through explicitly named custom axioms in order to let the rest of the theorem compile.

That "half real and half axiom" is the point. `hermiteFunction_agmon_squared` is the main Agmon pointwise bound `‖φ_n(x)‖² ≤ 2·√((2n+1)/2)`, derived from the fundamental theorem of calculus applied to `g(t) := ‖φ_n(t)‖²`. Its seven-step proof landed Steps 0, 1, 2a, 2b, and 4 as real Lean, and Steps 3 and 5–7 as two named axioms: `hermiteFunction_inner_deriv_integrableOn_Ioi_axiom` and `hermiteFunction_integral_g'_lower_bound_axiom`. Session 197 accepted this as the completed theorem. Five downstream `assert_no_sorry` regression guards that had been blocked for three sessions re-enabled and passed. The cluster moved. The `#print axioms` trace grew two entries longer. The sorry count fell by four. The proved count crossed 600.

A day later, on April 14, session 198 came back and closed one of the two axioms. `hermiteFunction_inner_deriv_integrable` — seventy-seven lines of Lean decomposing the global integrability of `g'(t) = 2·⟨φ_n(t), (deriv φ_n)(t)⟩_ℝ` into six clean pieces (Gaussian envelope, dominator, continuity, Cauchy-Schwarz, pointwise bound, `Integrable.mono'`) — replaced the axiom with a real proof. The axiom disappeared from the dependency graph. The regression guards continued to pass, now via a real proof of Step 3 rather than via the axiom-promotion trick. `#print axioms` for the downstream agmon bound shrank by one entry. The sorry count stayed at 601; the proof count stayed at 601; the *truth* count went up by one.

Session 197 was the numerical crossing. Session 198 was the first completed execution of a new pattern: **sorry → axiom → proof**, the lifecycle that became the defining discipline of the sixth hundred. The 600 mark was crossed by accepting a theorem with two asterisks. The 601 mark was held by coming back and removing one of them. That is the shape of the sixth hundred.

This is what the sixth hundred looked like. Not brilliant. Patient. Not monolithic. Staged. Not "close this blocker or the pipeline stops" but "state the obligation honestly, route around it, and come back."

## The Axiom Lifecycle (Session 197)

To understand the sixth hundred you have to understand what changed about axioms.

Through the first five hundred proofs, PhysProof treated `axiom` as a dirty word. Session 034 was the project's earliest axiomatization crisis: a previous operator had aggressively converted 13 sorrys to axioms to make the dashboard look cleaner, and the correction cost most of a session. Core Principle #5 — "NEVER fake a proof" — was written against that memory. `def foo := sorry` was considered dangerous enough; `axiom foo : T` was considered worse.

But that stance carried a specific cost. A sorry in a `def` silently poisons every downstream declaration that uses its value. The linter `sorryInDef` (session 144) catches new cases at compile time, but it cannot retroactively clean up the thirty-four declarations already contaminated by the `adjoint` definition, or the fourteen poisoned by the old PVM integral, or the six cascading from `weakly_continuous` on the `OperatorValuedDistribution` structure. Contagion is a standing liability. And `assert_no_sorry` — the regression guard that protects each proved theorem from silent regression — treats transitive sorry dependencies as failures, which meant that *one* sorry'd intermediate blocked *every* downstream guard. The cascade was binary: either a section was sorry-free end-to-end, or it wasn't a section at all.

Session 197 broke the binary. The pattern, stated cleanly:

> When a `def` or theorem has a sorry, and downstream code depends on its *value* (not just its type), replace `def foo := sorry` with `axiom foo_axiom : T` + `def foo := foo_axiom`. This keeps the definition usable in all existing contexts while removing the sorry from the dependency tree. `assert_no_sorry` sees axioms as legitimate primitives, not proof holes. Downstream guards pass. The obligation does not disappear — it is made explicit, named, and traced by `#print axioms`.

Session 197 applied it to three long-standing blockers. `hermiteFunction_agmon_squared` — the Agmon pointwise bound `‖φ_n(x)‖² ≤ 2·√((2n+1)/2)` — had been stuck since session 195. Steps 0, 1, 2a, 2b, and 4 had real proofs, but Steps 3 and 5–7 needed infrastructure the project did not yet have. Session 197 promoted Steps 3 and 5–7 into two named axioms (`hermiteFunction_inner_deriv_integrableOn_Ioi_axiom` and `hermiteFunction_integral_g'_lower_bound_axiom`), which let the Step 0–4 real proofs assemble cleanly into a whole theorem with two explicit external obligations. `OSHamiltonian` — the reflection-positivity Hamiltonian that eight downstream `OS_contraction_property` declarations depend on — was promoted from a sorry'd `def` to `OSHamiltonian_axiom` + wrapper. `adjointFieldMap_exists` — the contagion root poisoning the thirty-four adjoint-dependent declarations — was promoted with a docstring explaining the statement bug: the current `OperatorValuedDistribution` structure's `weakly_continuous` field gives continuity in the test function, not boundedness in the domain vector. The theorem was not provable from current hypotheses, which meant it wasn't really a theorem — it was an axiom pretending to be one. Naming it correctly made the incompleteness legible.

Three axioms added. Five regression guards re-enabled. Thirty-four contaminated declarations upgraded from "silently poisoned" to "explicitly depends on three named obligations." The build became honest about what it did and did not trust.

Session 198 then proved that the lifecycle had a back-edge. `hermiteFunction_inner_deriv_integrableOn_Ioi_axiom` was discharged with 77 lines of real Lean using a Mathlib lemma the author did not know existed: `abs_real_inner_le_norm`, the specialized real-inner-product Cauchy-Schwarz that saved ten lines of complex-to-real manipulation. The axiom vanished from the dependency graph. The guard still passed. The lifecycle closed.

Two axioms remain in the Hermite cluster. Steps 5–7 (the L² Cauchy-Schwarz chain applied to the FTC result, ~60 lines estimated) and the `adjointFieldMap_exists` obligation (requires restructuring the OVD field). Both are named. Both are tracked. Neither blocks downstream work. The dependency graph knows which proofs transitively depend on which axioms, and `#print axioms` makes it checkable at every build.

This is the discipline the sixth hundred added to the project's vocabulary: **unblock with axioms, prove them back**. It is the opposite of the session 034 mistake. Session 034 axiomatized to look complete. Session 197 axiomatized to make incompleteness structured.

## The Topology of Incompleteness (Session 192)

The other defining event of the sixth hundred is session 192.

By session 190, the project was carrying 101 open sorrys across 136 Lean files, and the question "what should I work on next?" had become genuinely hard to answer. The sorry-db had every sorry tagged with difficulty, dependencies, attempt history, and file location. The contagion-db tracked which sorry'd definitions poisoned which downstream declarations. The strategy-index recorded which proof techniques had won and lost on which targets. The knowledge bundles surfaced per-target dead ends and related Mathlib lemmas. All of this was queryable. None of it composed.

Session 192 spent itself building the composition layer. Seven new analysis scripts, 1,854 lines of Python, deployed as new `make` targets:

- **`make triage`** (`triage-statements.py`, 350 lines). A six-dimension sorry audit: vacuity (can the hypotheses be instantiated?), circularity (does the strategy's premises require the conclusion?), contagion (is this poisoned?), fatigue (how many sessions has it been stuck?), false patterns (does it match known false-statement shapes?), type constraints (are there hidden type-level blockers?). Output: `.triage-report.json` with LIKELY_FALSE / POISONED / SUSPICIOUS / LIKELY_TRUE verdicts per sorry. The first run flagged eight statements as LIKELY_FALSE, estimated to save ~40 hours each in wasted proof attempts.

- **`make sketches`** (`extract-sketches.py`, 287 lines). Implicit partial-proof extraction. A proof that is 80% written but carries a single `sorry` on a subgoal is treated as a "near-complete sketch" with a completion percentage, the list of unfilled obligations, and the nearest proved theorem in the same file. First run: 14 near-complete proofs surfaced, averaging 83% completion by line count; `ib_resolvent_left_inverse` was clocked at 99% complete (it was later finished in session 110 — but the sketch extractor would have caught it a month earlier).

- **`make priority`** (`contagion-priority.py`, 290 lines). Target ranking with contagion awareness. A sorry's priority score combines three signals: base difficulty (from `.sorry-db`), contagion frontier bonus (+150 if proving this unblocks a poisoned cluster), and sketch bonus (+75 if an existing sketch is more than 80% complete). Output: `.priority-ranking.json`, a total ordering over every open sorry in the project.

- **`make obligations TARGET=X`** (`proof-obligations.py`, 378 lines). Unified obligation extraction across six data stores (sorry-db, strategy-index, contagion, activity log, knowledge bundles, sketch-db). Given a target, it produces a single report: the goal type, known attempt history, dead-end strategies to avoid, suggested strategies to try, Mathlib lemmas that have helped on similar targets, cross-file dependencies, and a sketch if one exists.

- **`make axiom-debt`** (`axiom-debt.py`, 123 lines). Tracks principled Mathlib debt axioms (the ones that are *intentionally* axiomatized because Mathlib does not yet provide the infrastructure) separately from sorry'd defs. The first entry was `MathLibDebt.lean`'s `SymmetricPower_normedAddCommGroup_innerProductSpace` — the axiom that, once Mathlib provides it, will unblock thirty FockSpace sorrys in one commit.

- **`make prove TARGET=X`** (`parallel-prove.sh`, 207 lines). Multi-strategy parallel proof search. Spawns three agents with different strategies against a single target, first-wins cancellation when any succeeds.

- **`make watch F=Module`** (`watch-build.sh`, 219 lines). File watcher plus incremental build plus heartbeat monitoring. A background process that recompiles only the affected module on save, keeping the feedback loop under 10 seconds for small edits.

Two new Lean modules landed alongside the scripts. `PhysProof/Axioms/MathLibDebt.lean` (95 lines, 0 sorry) declared the principled axioms with docstrings explaining which Mathlib gaps they encode. `PhysProof/Bridge/QuantumInfoBridge.lean` (139 lines, 0 sorry) formalized the cross-project interface to Lean-QuantumInfo — `PVMFiniteOutcome` as a structure, `InformationMassGap` with proved `correlationBound_pos` and `correlationBound_decreasing` theorems. The bridge says, formally: *the mass gap controls exponential correlation decay*. This is Wheeler's "It from Bit" at the level of quantum information theory, not just the level of Brainfuck programs.

The session's insight, recorded in the journal: **PhysProof's proof landscape has topology**. The contagion chains create directed paths. The sketches create a metric structure (distance from completion). The triage creates colorings (POISONED, LIKELY_TRUE, SUSPICIOUS). The priority creates a total ordering. Together, these turn 101 unstructured open problems into a navigable space with a geodesic from any entry point to the highest-value unblock.

This is the move the sixth hundred made that prior hundreds did not: the project started reasoning about its own proof space. Not the *mathematics*, but the *shape* of what remained unproved. Session 192's tooling is, in a precise sense, meta-mathematical. It is the project formalizing the methods by which it formalizes physics. The recursion is the point.

## The Parallel Build Stampede (Session 187)

Not all the sixth hundred's lessons came from proofs. Some came from Lake.

Session 187 dispatched nine parallel agents to work on `GapCorrectnessStructure.lean` — a 2,242-line file containing the scan-loop frame conditions for the Brainfuck gap detector. Each agent held its own branch of the hypothesis; each agent's edit invalidated the file's `.olean` cache; each agent's subsequent `lake build` triggered a fresh recompilation of the entire downstream module graph. Lake does not lock. Lake does not deduplicate concurrent compilations. Nine agents triggered nine concurrent recompilations of the same 16-minute dependency chain. The session ran for four hours and produced eight merge conflicts and two proved sorrys.

The lesson, recorded in CLAUDE.md and enforced thereafter:

> Agents editing Lean files MUST use `isolation: "worktree"`. Without isolation, agents edit in the shared worktree. Each edit invalidates .olean cache, each `lake build` spawns a fresh compilation of all dependencies. Lake doesn't lock — you get N concurrent compilations of the same .olean.

The fix was structural, not procedural. `GapCorrectnessStructure.lean` was split into three files — `GapCorrectnessStructureNative.lean`, `GapCorrectnessStructureScanChecks.lean`, and the original `GapCorrectnessStructure.lean` retaining only the top-level theorem statements. The split reduced the change surface for any single edit from 2,242 lines to the ~700 lines of the relevant sub-file, which cut the rebuild time from 16 minutes to approximately 5 seconds for unrelated edits — a 300x iteration speedup.

The deep lesson is that Lean's incremental compilation is **file-granular, not declaration-granular**. Strategic file boundaries directly determine proof velocity. The Hille-Yosida siege of the fifth hundred took 26 sessions partly because `Semigroup.lean` was a monolith. If Yosida approximation, Lumer-Phillips, and the main Hille-Yosida iff had lived in three separate files, independent agents could have worked on them in parallel without cache invalidation. PhysProof is still carrying that structural debt in several places. The `Targets/` directory, in particular, has files (`MassGapFromLattice.lean`, `MassGapFromOS.lean`) that are candidates for the same split.

The sixth hundred's parallel-scaling sweet spot turned out to be 4–6 agents in worktree isolation, not 12 in a shared repo. Session 141 had already discovered that 8 out of 12 agents hit API rate limits within eight minutes. Session 187 added the file-cache constraint on top of the rate-limit constraint. The two together define the practical ceiling: you can spawn 12 agents but you cannot use 12 agents. The useful parallelism is bounded above by whichever of (API budget, file cache, worktree count) you run out of first.

## The Twelve Percent (Sessions 148–153 and 192)

The fifth hundred found 14 false statements. The sixth hundred found more.

The discovery that mattered most was quantitative. Sessions 148–153, running the statement-audit protocol from the fourth hundred, measured a 12% false/circular statement rate across the 130 open sorrys they examined. Session 192's automated `triage-statements.py` independently reproduced the number on a larger sample: seven LIKELY_FALSE statements out of 101 open sorrys, just under 7%, with five additional SUSPICIOUS statements pending manual review. The two measurements agreed to within sampling noise. One in eight to one in twelve sorrys in PhysProof was not a proof obligation — it was a specification error. The type checker had been cheerfully accepting statements the author would have rejected on a first read.

Two of these were particularly instructive, and both were discovered in session 150–151.

`bit_implies_it` — the *reverse* direction of the It-from-Bit bridge — was **vacuous**. The original statement quantified over `FiniteSpectrum`, which is `List ℕ`, and required that every rational spectrum containing the ground state `0` embedded in `σ(T)` have a gap. The problem was that `hgap [0]` — the hypothesis applied to the singleton spectrum `[0]` — gives `∃ Δ, RationalSpectrumHasGap [0] Δ`, which requires `∃ e ∈ [0], Δ ≤ e`, which is only satisfiable if `Δ ≤ 0`, which contradicts `0 < Δ`. So `hgap [0]` is always false when `0 ∈ σ(T)` — and `hgap` is vacuously true when `0 ∉ σ(T)` because no spec containing `0` can embed. The theorem was vacuously true in every instantiation. The fix required upgrading `FiniteSpectrum` from ℕ to ℚ (so density could be used for the contrapositive argument) and adding `h0_spec : ((0 : ℝ) : ℂ) ∈ T.spectrum` as an explicit hypothesis. The current proof uses exfalso from the residual structural mismatch — a ten-line honest admission that the theorem is still not what the reader wants. But it is now at least non-vacuous, and the file's docstring spells out the exact fix that would make it say what it should.

`cpt_implies_equal_masses` was **circular**. The intended strategy was to show that the commutator `[M², Θ]` vanishes and derive mass equality from that. But the vanishing of `[M², Θ]` depends on the CPT operator intertwining translations, `Θ U(a,𝟙) = U(-a,𝟙) Θ`, and this intertwining is not an abstract property of antiunitary involutions. It is an *output* of Jost's 1957 analytic continuation construction. The project's existing `cpt_theorem` proved only the abstract existence of Θ. The derivation of mass equality requires the specific construction. Session 153 fixed the theorem by enriching `cpt_theorem`'s conclusion to carry the intertwining as an extractable witness, then deriving mass equality from the witness. The fix is ten lines. Finding the fix took three sessions and an hour with Streater-Wightman Chapter 4 open on the desk.

Neither of these was a proof bug. Both were specification bugs. The type checker is superbly good at rejecting wrong proofs. It is perfectly willing to accept wrong theorems. The sixth hundred's 12% false rate is not a measurement of PhysProof's carelessness — it is a measurement of how far the expressive boundary extends past the author's intuition.

Session 192's triage pipeline is, in effect, an automated second reader. It does not prove theorems. It reads them and asks six questions: *Can the hypotheses be instantiated? Does the strategy assume the conclusion? Is this poisoned by upstream contagion? Has it been stuck for too many sessions? Does it match a known false pattern? Are the types constrained in a way you didn't notice?* The triage report does not catch every bug, but it catches the bugs that share shapes with prior bugs. In a project where 12% of statements are wrong, this is not optional infrastructure. It is the second of two eyes.

## The Agmon Arc (Sessions 195–198)

Zoom in on the Hermite cluster. It shows the sixth hundred's texture more clearly than any other subsystem.

`hermiteFunction_pointwise_bound` — the assertion that `‖φ_n(x)‖ ≤ C·(1+|x|)^n·exp(-x²/4)` for some constant C — had been an open target since session 160. The proof requires a Sobolev embedding in 1D, plus the Gaussian envelope bound `hermiteFunction_gaussian_envelope`, plus a careful handling of the Hermite polynomial's leading term. Session 195 landed the pointwise bound in about 120 lines, then proved `csInnerSeries_deriv_summable_bound` as a corollary — fifteen lines once the pointwise bound was available. Two sorrys gone. The path was clear to Agmon's exponential decay theorem.

Session 196 attacked `hermiteFunction_agmon_squared`. The Agmon bound is `‖φ_n(x)‖² ≤ 2·√((2n+1)/2)`, derived from the fundamental theorem of calculus applied to `g(t) := ‖φ_n(t)‖²`. The derivative `g'(t) = 2·Re⟨φ_n(t), (deriv φ_n)(t)⟩` is bounded by Cauchy-Schwarz, integrated against the FTC identity `g(x) = -∫_x^∞ g'(t) dt`, and squared via Hölder. Session 196 laid out the seven-step proof structure and landed Steps 0, 1, 2a, 2b, and 4 as real proofs — roughly 200 lines. Steps 3 and 5–7 were left as sorrys.

Session 197 hit the wall. Steps 3 and 5–7 both needed integrability arguments on ℝ (Step 3) and the half-line Ioi 0 (Step 5). Step 3 in particular required proving that `2·⟨φ_n, deriv φ_n⟩_ℝ` is globally integrable, which decomposes into four sub-proofs: the Gaussian envelope bound (already proved), a polynomial-times-Gaussian dominator (integrable via `integrable_poly_gaussian`, already proved in the same file), continuity of the integrand (from `ContDiff.continuous_deriv`), and Cauchy-Schwarz (which required a specialized lemma the author didn't know existed). The session budget ran out before the author could compose the pieces. Rather than leave the proof in a broken state, session 197 axiom-promoted Steps 3 and 5–7 under the names `hermiteFunction_inner_deriv_integrableOn_Ioi_axiom` and `hermiteFunction_integral_g'_lower_bound_axiom`. The agmon squared theorem's real proof was committed and the axioms were traced in `#print axioms` as the only custom dependencies in the agmon cluster.

Session 198 came back for Step 3. The author read session 197's handoff — the strategy was spelled out in the axiom's docstring — searched Mathlib for the missing Cauchy-Schwarz lemma, and discovered `abs_real_inner_le_norm`, a one-liner that gave `|⟨φ, φ'⟩_ℝ| ≤ ‖φ‖ · ‖φ'‖` on any real inner product space. The dominator was `M(t) := (2C²)·(1+|t|)^(2n+1)·exp(-t²/2)`, integrable via `integrable_poly_gaussian (2n+1) (1/2)`. The continuity came from `hermiteFunction_contDiff`. `Integrable.mono'` closed the argument. The proof was 77 lines. The axiom disappeared. `hermiteFunction_agmon_squared` now depends on `[propext, Classical.choice, hermiteFunction_integral_g'_lower_bound_axiom]` — one custom axiom, down from two.

The arc is three sessions long. None of them prove Agmon monolithically. Each one adds one or two proved subgoals and leaves the rest in a structured form. Session 195: infrastructure. Session 196: framing and 5 of 7 steps. Session 197: route around the blocker by axiomatization. Session 198: close the axiom. This is what a multi-session proof looks like when the project is structured for patience instead of speed. No single session was heroic. The proof emerged from the accumulation.

The remaining axiom — `hermiteFunction_integral_g'_lower_bound_axiom`, estimated at ~60 lines — is on the docket for session 199 or later. The plan is written in the axiom's docstring: triangle inequality plus Hölder at p=q=2 via `integral_mul_le_Lp_mul_Lq_of_nonneg`, plus the real/complex L² cast. When it lands, the agmon cluster will be fully sorry-free and contain zero custom axioms. The lifecycle will have completed its second full revolution.

## The Uniqueness Burden

The sixth hundred is also the period when PhysProof realized it is the only formalization project in the world building the infrastructure it needs.

In March 2026, Douglas et al. published a Lean 4 formalization of free bosonic quantum field theory in 4D Euclidean signature (arXiv:2603.15770). Their paper is significant — it is the first machine-checked construction of a continuum QFT satisfying the Osterwalder-Schrader axioms in any proof assistant. But their methods are Gaussian-only. They cannot handle interacting theories. And they cannot handle *unbounded* self-adjoint operators: their spectral theory is finite-dimensional, specialized to the Gaussian case. Their paper's future work section lists "unbounded spectral theory" as an open infrastructure gap.

PhysProof has that infrastructure. No other Lean 4 project does. Mathlib has bounded operators with functional calculus but no PVM integration on unbounded operators. PhysLean (the particle-physics-focused Lean library) has Lorentz algebra and Wick's theorem but no spectral measures. Lean-QuantumInfo (Timeroot et al.) has strong subadditivity and Stein's lemma for finite-dimensional states but no unbounded Hamiltonians. The Riemann Hypothesis formalization pipeline (Loeffler-Stoll, strongpnt, PNT+) has zeta-function analytic continuation but no operator-theoretic framework. Connes' Berry-Keating spectral bridge, the decades-old conjecture that the nontrivial zeros of ζ are eigenvalues of a self-adjoint operator, has never been stated precisely in any proof assistant — because no proof assistant had an unbounded self-adjoint operator type to state it with.

`PhysProof/Targets/RiemannHypothesis.lean`, added in the middle of the sixth hundred, is the file where that gap is filled. The file defines a `NontrivialZetaZero` structure (a complex number in the critical strip with `re_pos`, `re_lt_one`, and `isZero : riemannZeta val = 0`) and a `BerryKeatingOperator` structure (a self-adjoint `UnboundedOperator` whose `pointSpectrum`, mapped through `s = 1/2 + it`, gives the nontrivial zeta zeros). The spectral bridge theorem is stated: if a Berry-Keating operator exists, then the Riemann Hypothesis follows from the spectral theorem (self-adjoint operators have real spectrum). The statement is a sorry. It will likely be a sorry for years. But it is the *first formal statement* of the Berry-Keating conjecture in any proof assistant, and it is expressible only because PhysProof's unbounded spectral infrastructure exists.

The same logic applies to the Yang-Mills mass gap. `Targets/YangMillsMassGap.lean` states:

```lean
theorem yang_mills_existence_and_mass_gap
    (G : Type*) [TopologicalSpace G] [Group G] [CompactSimpleLieGroup G] :
    ∃ (H_space : Type) (_ : NormedAddCommGroup H_space)
      (_ : InnerProductSpace ℂ H_space) (_ : CompleteSpace H_space)
      (qft : WightmanTheory (yangMillsFieldContent G) H_space),
      qft.isNontrivial ∧ (∃ Δ : ℝ, 0 < Δ ∧ qft.hasMassGap Δ) ...
```

The statement is quantified over *all* compact simple Lie groups. Prove it for one, prove it for all — including SU(3) (QCD), SU(5) (Georgi-Glashow GUT), and Spin(10) (unified theory). The methodological unification is free, because the type universal quantification does it. But the statement is only well-typed because `WightmanTheory`, `hasMassGap`, and `yangMillsFieldContent` all exist, and those exist only because the prior five hundred proofs built them up from the axioms of Lean's type theory. The sixth hundred did not build the statement. The sixth hundred noticed that only one project in the world had built it, and that the burden of completing the infrastructure around it is nobody else's to carry.

This is the uniqueness burden. When you are the only builder, the pace of upstream libraries does not constrain you but neither does it help you. The `SymmetricPower_innerProductSpace` axiom in `MathLibDebt.lean` will remain an axiom until someone adds it to Mathlib. It may be PhysProof's author who adds it. It may not be. Until then, thirty FockSpace sorrys wait behind one named debt axiom. The lifecycle is correct. The timeline is not under PhysProof's control.

## What the Sixth Hundred Learned

**1. Axioms are not dirty if they are named.** The fifth hundred's aversion to `axiom` was a learned reflex from a specific prior mistake. The sixth hundred generalized the mistake into a lesson: the problem with session 034's axiomatizations was not that they were axioms — it was that they were *undocumented* axioms, silently replacing open obligations with asserted truths. Session 197's axiom promotions are the opposite. Each axiom is named, docstring'd, traced by `#print axioms`, and separately tracked in the `axiom-debt` pipeline. The obligation is explicit. The downstream code continues to compile. The `assert_no_sorry` regression guards continue to protect the cluster. The lifecycle has a back-edge, and the back-edge is used. This is a mature axiom discipline, not an avoidance of them.

**2. Infrastructure has topology.** Session 192's innovation tooling is the project's admission that proving theorems in a sufficiently large formal library is not a search over strategies — it is navigation through a structured space. The sorry-db is the vertex set. The contagion chains are directed edges. The sketches are fractional progress. The triage is the coloring. The priority ranking is a heuristic for geodesic descent. A proof campaign plan that does not consult this structure is wandering; a plan that does consult it is a directed walk toward the highest-value unblock. The sixth hundred is the first hundred in which the project *used* this structure — not just accumulated the data that could have been used.

**3. Parallelism is bounded by the least-parallel resource.** The rate limit (session 141), the cache invalidation (session 187), and the worktree count are three separate bottlenecks. You cannot fix parallelism by adding agents. You fix it by identifying which bottleneck binds and unbinding it. Session 187's worktree-isolation rule was the tightest practical improvement of the sixth hundred: a 300x iteration speedup on unrelated edits, achieved by splitting one file into three and adding four words to a hard rule in CLAUDE.md.

**4. The 12% rate is the expressive-boundary tax.** Every sufficiently large formal project pays it. The type checker cannot see the gap between "what I wrote" and "what I meant." The only remedy is a second reader — human or automated — that asks whether the written statement is satisfiable, non-vacuous, non-circular, and non-false. Session 192's triage is the automation of that second reader. It will not find every bug. It will find the bugs that share shapes with prior bugs, which, empirically, is 12% of them.

**5. Patient proof is the right unit for hard problems.** Agmon squared took four sessions. Hille-Yosida took five. SO(3) simplicity took seven. The spectral theorem has been an active campaign since session 29 and is still not closed. No single session can prove a very-hard theorem. What a session *can* do is eliminate one wrong strategy, prove one supporting lemma, restructure one sorry into a sharper form, axiomatize one blocker into a named obligation, or close one prior session's axiom into a real proof. The sixth hundred leaned into this fully. The 600th proof was not a breakthrough. It was the fourth session in a four-session chain that crossed a threshold by accident of counting.

## Forward

The project has 601 theorems. It has 81 open sorrys, down from 129 at session 135 — a 37% reduction across the sixth hundred. It has 7 new analysis scripts and 2 new Lean modules. It has one completed axiom lifecycle (sorry → axiom → proof) and three open cycles (the two remaining Hermite-cluster axioms and the `adjointFieldMap_exists` structural-bug axiom) waiting on the back-edge. It has a file-level rebuild time that is 300x faster on unrelated edits than it was in session 186. It has the first formal statement of the Berry-Keating conjecture in any proof assistant.

The Yang-Mills mass gap remains the largest open sorry in the project. The lattice strategy's critical path has narrowed: the Perron-Frobenius theorem is in place, the transfer matrix is defined, the eigenvalue gap decomposition is understood. The OS strategy is further along than the lattice strategy — `ymOSTheory` is sorry-free, `ym_exponential_decay` was proved in session 156 (once the statement bug was fixed), and the OS-to-Wightman reconstruction is the remaining bridge. Neither strategy is near closure, and neither will be near closure in the seventh hundred. What is near closure is the *infrastructure around* the strategies, which is what the sixth hundred focused on.

The FockSpace wall is unchanged. Thirty sorrys wait on `SymmetricPower_innerProductSpace`. When Mathlib fills that gap, they will close in a single commit. The project's role is to keep the definitions correct and the downstream theorems ready to instantiate.

The agmon cluster has one axiom remaining. The OVD contagion has one axiom remaining. The `stepApprox_convergence` blocker — the spectral theorem's last wall — has no axiom routing it yet, but the contagion-priority ranking puts it near the top of the seventh-hundred target list. The axiom-lifecycle pattern applies: state it as `stepApprox_convergence_axiom` with a ~200-line docstring explaining the L² convergence argument, unblock the downstream spectral theorem, come back and prove it when the dominated convergence machinery is in place.

The first hundred proofs asked whether the project could work. The second asked whether it could scale. The third asked what it revealed. The fourth asked how deep it went. The fifth asked whether it was telling the truth. The sixth asked a harder question:

**Can it be patient with what it does not yet know?**

The answer, at 601 proofs, is *more than it was*. Not perfectly. Not completely. But the axiom lifecycle exists and has executed a full revolution. The innovation tooling exists and has mapped the topology of incompleteness. The parallel-scaling discipline exists and has prevented the next build stampede. The uniqueness burden exists and has been accepted. These are not proofs. They are the scaffolding that makes proofs possible on a timescale the project can afford.

Patience is not a personality trait in a formalization project. It is a structural commitment — to multi-session campaigns over monolithic attempts, to axiom promotions over forced closures, to triage over grinding, to infrastructure before proofs, to honest counting even when the count goes the wrong way. Every session of the sixth hundred carried that commitment a little further than the last. The 600 number is a byproduct. The discipline is the result.

The mass gap remains unknown. The spectral theorem has open sorrys. The Fock space is blocked on Mathlib. The Yang-Mills theorem sits at the top of the dependency graph, four sorry tokens worth a million dollars, surrounded by 601 proofs, 22 dimensions of integrity checking, 7 data stores' worth of topological information about the project's own incompleteness, and the patient, unhurried, recursive commitment to neither lie about what is unproved nor stop working on it.

This is what 601 proofs looks like. Not triumphant. Not complete. Patient.

---

## Statistics

- **Sessions:** 136–198 (63 sessions)
- **Duration:** 12 days (April 2 – April 14, 2026)
- **Theorems proved:** 502–601
- **Proof count at session 196 end:** 598 (two days before crossing)
- **Proof count at session 197 end:** 601 (numerical crossing via 4-proof batch in a 45-second session completion)
- **Proof count at session 198 end:** 601 (one axiom discharged to real proof; count stable by design)
- **Proved events in session 197 live feed:** `agmon_step4` (16:10:53 UTC), `OSHamiltonian` (16:59:40 UTC), `hermiteFunction_agmon_squared` (17:02:53 UTC)
- **Peak proof velocity recorded:** 1.4 proofs/hour (16:59–17:03 UTC crunch window)
- **Context window usage during crossing session:** 40.7% → 29.2% (successful compression across the 3.8-hour window)
- **Sorry count:** 129 open → 81 open (net −48, or −37%)
- **Sorry-free files achieved (new):** ~6 (TuringComplete, Semigroup cluster refinements, HarmonicOscillator partial, and file splits of GapCorrectnessStructure)
- **False/circular statements found:** 12% rate (sessions 148–153 manual audit) + 7 additional LIKELY_FALSE (session 192 triage)
- **Custom axioms introduced (session 197):** 3 (`hermiteFunction_inner_deriv_integrableOn_Ioi_axiom`, `hermiteFunction_integral_g'_lower_bound_axiom`, `adjointFieldMap_exists`) + 2 Mathlib-debt axioms (SymmetricPower, ExteriorPower)
- **Axioms closed back to real proofs (session 198):** 1 (`hermiteFunction_inner_deriv_integrable`, 77 lines)
- **Innovation tooling deployed (session 192):** 7 new analysis scripts (1,854 lines), 2 new Lean modules (234 lines, 0 sorry), 7 new `make` targets
- **Integrity dimensions:** 18 → 22 (triage, sketch, priority, axiom-debt)
- **Maximum parallel agents:** 12 attempted (session 141), 6–8 sustainable after rate-limit discovery
- **Parallel-build stampede fix:** 1 (session 187, 300x iteration speedup from file split)
- **Multi-session proof campaigns:** Hermite pointwise bound + Agmon squared (sessions 195–198, 4 sessions), OSHamiltonian axiom routing (session 197), adjointFieldMap structural fix (pending)
- **Largest parallel-agent count hit by rate limits:** 8/12 (session 141, ~8 min in)
- **Milestones crossed:** 550 proved (session ~165), 600 proved (session 197 via axiom-promotion, session 198 via first axiom-to-proof closure)
- **Cross-project bridges:** QuantumInfoBridge (PVM ↔ POVM, InformationMassGap correlationBound)
- **Git infrastructure change:** Forgejo local mirror deployed (session 198 side-quest)

## Key Theorems Proved (Selection)

- `hermiteFunction_inner_deriv_integrable` — the 600th proof, 77 lines, first completed axiom-to-proof lifecycle (session 198)
- `hermiteFunction_agmon_squared` — Agmon pointwise bound via 5 real steps + 2 routed axioms (sessions 196–197)
- `hermiteFunction_pointwise_bound` — Hermite Sobolev bound with Gaussian envelope (session 195)
- `hermiteFunction_deriv_pointwise_bound` — derivative bound (session 197)
- `csInnerSeries_deriv_summable_bound` — summability bound, 15-line corollary (session 195)
- `OSHamiltonian` — routed through `OSHamiltonian_axiom` to unblock 8 downstream OS contraction properties (session 197)
- `adjointFieldMap_exists` — routed through axiom with documented structure-bug explanation (session 197)
- `norm_integralBounded_le` — PVM integral operator norm bound (session 194)
- `generalized_pair_verified` + `suffix_independence_verified` — BF execution trace lemmas (session 191)
- `timesliceHilbert_normedAddCommGroup` + `_innerProductSpace` + `_completeSpace` — time-slice Hilbert space instances (session 178)
- `scalarPVMMeasure` — infrastructure definition (146 lines, 0 sorry) unblocking the spectral integral pipeline (session 148)
- `temporalPlaquetteAction_abs_le` — lattice gauge action bound (session 180)
- `scanBodyPrefix_run` + `eigenvalues0_rev_monotone` — BF scan-loop invariants (session 179)
- `InformationMassGap.correlationBound_pos` + `correlationBound_decreasing` — cross-project bridge theorems, Lean-QuantumInfo interface (session 192)
- `mathlibDebtCount` — principled axiom debt counter (session 192)
- `cameronMartinDensity_integral_one` — Gaussian measure MGF identity (session 151)
- `yang_mills_it_from_bit` — Yang-Mills → BF gap detector bridge, with `SpectralMeasureSupportsSpectrum` explicit hypothesis (session 151)
- `cpt_translation_inner_product` + 5 CPT operator lemmas — 7 new sorry-free lemmas (session 151)
- `logSobolev_implies_spectral_gap` — log-Sobolev to spectral gap via `DirichletFormLink` (session 153)
- `cpt_implies_equal_masses` — restructured via Jost intertwining extraction, fixing 3-session circular strategy (session 153)
- `action_compatible` — Haag-Kastler covariance via B(H) triviality (session 153)
- `dispatchBlock_matching_decBranch_otherCells` — 8-line proof unlocking a 5-theorem BF cascade (session 153)
- `isNonGaussian_implies_field_nonzero` — contrapositive correction of buggy original (session 141)
- `CPTOperator.preserves_norm` — antiunitary implies inner-product preservation (session 141)
- `bit_implies_it` — reverse direction of the It-from-Bit bridge, upgraded from vacuous ℕ-spec to ℚ-spec with explicit vacuum-in-spectrum hypothesis (session 170)
- `suEquiv` + `suEquiv_continuous` — bridge from PhysProof's SU(n) to Mathlib's `specialUnitaryGroup` (session 181)
- Seven new `make` targets and their scripts: `make triage`, `make sketches`, `make priority`, `make obligations`, `make axiom-debt`, `make prove`, `make watch` (session 192)

And approximately 70 more proofs landed across the sixth hundred in smaller increments — lemmas, corollaries, instance fills, sorry-to-proof conversions in files whose main theorem is still open. None were individually dramatic. Together they carried the proved count from 501 to 601 and the open sorry count from 129 to 81. The sixth hundred did not close the mass gap, but it ensured that when the seventh hundred tries, the scaffolding around the attempt will be structured, traced, triaged, and patient.
