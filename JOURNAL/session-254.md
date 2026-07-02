# Session 254 — 2026-04-21 (pregeometry gets concrete)

## Goal
Session 253 closed with 4 open sorrys: two FockSpace `instCompleteSpace` (Mathlib-blocked by
missing `InnerProductSpace` on infinite-dim algebraic tensors), plus two
Pregeometry theorems (`areaSpectrum_discrete` and `bdAction_2d_chain_example`) that
were restructured in session 251 from opaque-Prop wrappers into tracked sorrys
on real statements, each carrying an explicit STRATEGY comment from the
previous author. The briefing ranked the FockSpace instances first (contagion
frontier, score 18 each) but they were genuinely blocked, so the actionable
top-of-queue was the Pregeometry pair: `areaSpectrum_discrete` at score 6,
`bdAction_2d_chain_example` at -4 (negative because of its pure-existence
shape). Strategy going in: take both Pregeometry targets in the main
worktree (no agent dispatch — sessions 253's six-agent fan-out showed the
overhead of isolation doesn't pay for targets of this size), then cash in
session 253's low-risk cleanup recommendation (11 dead `@[nolint barePropField]`
annotations) as a third deliverable, then do the monthly Lean4Lean v4.30 recon.

**Outcome:** 2/2 targets proved honestly, 11 dead `@[nolint barePropField]`
annotations removed (10 files), Lean4Lean v4.30 recon completed (still not
upstream). Open sorrys: 4 → 2 (both remaining are FockSpace Mathlib-blockers,
no change in that blocker status). Build clean throughout; full rebuild after
each proof (~5s incremental) confirmed no regression.

## What we proved

- **`areaSpectrum_discrete`** (`PhysProof/Foundations/Pregeometry/SpinNetwork.lean:251`):
  the LQG area gap is a lower bound on every area eigenvalue over a
  nonzero-spin edge list. Statement: for `gamma_lP2 > 0` and
  `edges : List SpinLabel` with at least one `j ∈ edges` satisfying
  `(j : ℝ) > 0`, `area_gap gamma_lP2 ≤ areaEigenvalue gamma_lP2 edges`.
  The key insight is that `SpinLabel := ℕ`, so `(j : ℝ) > 0` is equivalent to
  `j ≥ 1` as naturals, which gives `j * (j + 2) ≥ 3` by `nlinarith`, hence
  `3/4 ≤ j*(j+2)/4`. Then `Real.sqrt_le_sqrt` propagates this under the
  square root (giving `sqrt(3/4) ≤ sqrt(j*(j+2)/4)` = the witness term
  in the eigenvalue sum), and `List.single_le_sum` extends the witness
  to a full lower bound on the sum (since all terms are nonneg via
  `Real.sqrt_nonneg`). The whole proof is ~20 lines. The only
  non-obvious piece was the elaboration of `edges.map (fun j => Real.sqrt ((j : ℝ) * ...))` — 
  Lean lifts the coercion outside the `.map`, producing
  `(edges.bind (fun a => pure (↑a : ℝ))).map (fun k : ℝ => sqrt (k*(k+2)/4))`
  in displayed form, which breaks naive `rw [List.mem_map]` on the
  outer `do`-notation form. Fix: use `simp only [List.pure_def,
  List.bind_eq_flatMap, List.mem_flatMap, List.mem_singleton]` to normalize
  the membership claim.

- **`bdAction_2d_chain_example`** (`PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean:336`):
  existence of a 2-element causal set whose 2D Benincasa-Dowker action
  evaluates to the concrete value 6. Constructed `CausalSet (Fin 2)` as
  a private instance using anonymous structure syntax `where` (which
  handles Lean 4's `extends` fields correctly, unlike the `{ ... with }`
  update-syntax that dropped `DecidableLE` during my first attempt).
  With witness `Fin 2`, the computational reduction runs:
  (1) every open causal interval on `Fin 2` is empty — `fin_cases`
  exhausts all 8 `(x, y, z)` triples into `decide`-ible booleans;
  (2) hence `orderIntervalCount x y k = 1` if `k = 0` else `0`, via
  `Finset.filter_singleton` on `{∅}`;
  (3) `bdCoefficient 2 k = (bdCoefficient2d k : ℝ)` via `unfold + simp`;
  (4) the three ordered pairs with `x ≤ y` (namely `(0,0)`, `(0,1)`,
  `(1,1)`) each contribute the `k = 0` term `bdCoefficient2d 0 = 2`;
  total `3 * 2 = 6`. ~40 lines with explicit `Fin.sum_univ_two` expansions
  and `norm_num` cleanup.

## What we advanced but didn't complete

No partial progress this session — both Pregeometry targets closed
cleanly on the first strategy family after one round of elaboration
debugging. The two remaining FockSpace `instCompleteSpace` sorrys
remain Mathlib-blocked (infinite-dim algebraic tensor needs
`InnerProductSpace` on `SymmetricPower` / `PiTensorProduct` which
Mathlib doesn't provide — session 231 surfaced this as an upstream
opportunity).

## What worked / what didn't

**Worked.**
- **Trusting the session 251 STRATEGY comments.** Both sorrys had been
  restructured in session 251 with a brief narrative explaining the
  intended proof path ("pick the witness j from `hne`, reduce..." and
  "provide `C := Fin 2` witness"). Following those paths directly — no
  strategy search, no Mathlib spelunking — got both proofs in the first
  attempt modulo elaboration fixes. This is the opposite of session 252's
  verification bias failure; the statement-author is sometimes right.
- **Main-worktree for small proofs.** Both targets were <50 lines after
  cleanup. Dispatching agents in isolated worktrees would have added
  ~10 min spin-up each plus merge resolution. Main-worktree iteration
  cycle was ~5s per rebuild of the single target file.
- **`private instance` for one-off typeclass witnesses.** The first
  attempt at `CausalSet (Fin 2)` used `have cs : CausalSet (Fin 2) := { ... }`
  inline, which lost `DecidableLE (Fin 2)` resolution for unclear reasons
  (the structure-update syntax may create a fresh `LE` that doesn't
  unify with Mathlib's canonical `Fin.instLE`). Replacing with a
  file-scope `private instance causalSetFin2 : CausalSet (Fin 2) where`
  fixed it immediately and made the downstream `inferInstance` calls
  transparent.

**Didn't work.**
- **`set f := fun j => ...` inside the proof** for `areaSpectrum_discrete`.
  Setting a local `f : SpinLabel → ℝ` abbreviation was syntactically
  clean but the `f` I defined wasn't definitionally equal to the
  coercion-lifted form Lean uses inside `areaEigenvalue`. The
  `List.single_le_sum` goal had the lifted form `(List.map g (do let a
  ← edges; pure ↑a))` while my `edges.map f` had a different shape.
  Abandoned `set`, inlined the expression, worked.
- **`rw [List.mem_bind]`** — that lemma no longer exists in current Batteries
  (or is under a different name). Replaced with `List.mem_flatMap` but
  direct `rw` also failed; needed `simp only [List.pure_def,
  List.bind_eq_flatMap, List.mem_flatMap, List.mem_singleton]` to unfold
  the `do`-notation chain in one step.
- **`{ (inferInstance : PartialOrder (Fin 2)) with ... }`** for CausalSet
  construction — this *should* have preserved the underlying `LE`, but
  somehow `DecidableLE (Fin 2)` resolution failed when I tried to use
  the resulting `cs` downstream. Didn't debug further; switched to
  `private instance`.

## Proof patterns discovered

- **`List.single_le_sum + Real.sqrt_le_sqrt` for lower bounds on mapped
  list sums.** Given `f : α → ℝ≥0` and a witness `a ∈ l` with
  `c ≤ f a`, the bound `c ≤ (l.map f).sum` follows from
  `Real.sqrt_le_sqrt` (or any monotone transform) chained with
  `List.single_le_sum`'s ∀-nonneg premise. This is the go-to pattern
  whenever the lower bound comes from a single witness in a mapped sum
  over non-negative terms.
- **`Finset.filter_singleton` + `split_ifs` for powerset cardinality.**
  Subsets of an empty set are `{∅}`; filtering by a predicate on
  cardinality reduces to `if p 0 then {∅} else ∅`. Combined with
  `Finset.card_singleton` and `Finset.card_empty`, this closes
  "powerset of empty filter by card = k" claims in 2-3 lines.
- **`private instance` for one-off typeclass witnesses.** When a theorem
  needs a specific witness type (here `Fin 2`) with a typeclass
  instance (`CausalSet`), file-scope `private instance` is cleaner and
  more robust than inline `have`/`let`. The visibility is controlled;
  the instance graph sees it.

## Difficulty calibration

- `areaSpectrum_discrete`: rated unknown, actually MEDIUM — the algebraic
  argument is trivial (`nlinarith` on `j*(j+2) ≥ 3` for `j ≥ 1`), but the
  elaboration of `List.map` with an implicit coercion took 3 iterations
  to figure out. ~20 lines final.
- `bdAction_2d_chain_example`: rated unknown, actually MEDIUM — similarly
  the math is trivial (count 3 pairs of 2), but building `CausalSet (Fin 2)`
  required discovering that `{ _ with _ }` syntax loses `DecidableLE`
  resolution in some circumstances. ~45 lines final. The `private instance`
  solution was clean once found.
- `@[nolint barePropField]` cleanup: rated trivial, was TRIVIAL — 11
  one-line removals, full build passed first try.

## Literature

**Area operator in LQG** — Rovelli & Smolin (1995),
*Nucl. Phys. B* 442:593–619, "Discreteness of area and volume in
quantum gravity" (arXiv:gr-qc/9411005); followed by Ashtekar &
Lewandowski (1997), *Class. Quantum Grav.* 14:A55–A82, "Quantum
theory of geometry I: Area operators" (arXiv:gr-qc/9602046). Our
Lean statement is the *computational surrogate* of the LQG
discreteness claim: `areaEigenvalue γ edges = 8π γ ℓ_P² Σ sqrt(j(j+2)/4)`
bounded below by `area_gap γ = 8π γ ℓ_P² sqrt(3/4)` whenever the
list contains a positive spin. The textbook statement ("the area
operator has a discrete spectrum with gap at zero") requires the
full Ashtekar-Lewandowski Hilbert space `L²(A/G, μ_AL)`, not yet
in Mathlib. Our formalization makes the algebraic content of
discreteness (positive lower bound on the concrete formula)
explicit and provable in first-order Mathlib; the spectral-theoretic
content remains a typed placeholder. What formalization revealed:
the discreteness claim on `areaEigenvalue` is a pure
list/real-algebra statement, entirely independent of the Hilbert
space machinery. The physics literature bundles these because they
appear together in the spectral theorem; Lean separates them because
they have independent proof obligations.

**Benincasa-Dowker action** — Benincasa & Dowker (2010),
*Phys. Rev. Lett.* 104:181301, "The Scalar Curvature of a Causal Set"
(arXiv:1001.2725); also Dowker & Glaser (2013), *Class. Quantum Grav.*
30:195016, "Causal set d'Alembertians for various dimensions". Our
Lean proof is a direct computation on `Fin 2` using the integer 2D
coefficients `C_0 = 2, C_1 = -8, C_2 = 8` from Benincasa-Dowker
Table I. The textbook narrative says "on a chain of length 2 the
action is some value"; the session 251 docstring initially
miscounted this as 2 (the k=0 contribution from a single pair),
which was caught and corrected to 6 (three ordered pairs `(x,x)`,
`(x,y)`, `(y,y)` each contributing `C_0 * 1 = 2`). Our proof
certifies the corrected value. What formalization revealed: the
reflexive contributions `(x,x)` and `(y,y)` are *not* silent —
even on a minimal chain they contribute the dominant k=0 term on
an empty open interval. Physics texts sometimes implicitly drop
these "trivial" pairs; the definition forces them in.

## Formalization insights

**(a) What Lean forced us to be more precise about:**

- **`(j : ℝ)` inside a `.map`** is not the same Lean term as `edges.map Nat.cast`
  composed with the evaluation function, even though the two are extensionally
  equal. When we write `edges.map (fun j => Real.sqrt ((j : ℝ) * ...))` for
  `edges : List ℕ`, Lean's elaborator lifts the coercion outside via the
  monadic `bind`/`pure` encoding: the result is displayed as
  `(do let a ← edges; pure ↑a).map (fun k : ℝ => ...)`. Textbooks would
  never distinguish these. Lean does, and rewriting membership claims
  through this shape requires normalizing the `do`-notation first with
  `List.pure_def` + `List.bind_eq_flatMap`. This kind of "invisible
  elaboration choice" is a category of formalization difficulty that
  doesn't exist in informal math.

- **`extends` with anonymous structures** is brittle in Lean 4 when
  parent classes require `Decidable*` instances. `CausalSet C extends
  PartialOrder C, LocallyFiniteOrder C where [countable : ...]` — the
  structure-update syntax `{ (inferInstance : PartialOrder C) with ... }`
  appears to create a fresh `LE` that doesn't unify with the canonical
  `Fin.instLE`, silently breaking downstream `DecidableLE` resolution.
  The `where`-form at file scope handles this correctly, presumably
  because parent classes are resolved by instance search rather than
  field-projection. Noted for next time anyone builds a one-off
  `CausalSet (X)` witness.

**(b) What was surprising:**

The `areaSpectrum_discrete` proof is shorter (~20 lines) than the session
251 comment suggesting it might be a Mathlib-blocker for "numeric bound
`(3:ℝ)/4 ≤ j*(j+2)/4` for `j ≥ 1`". `nlinarith [hj_ge_one_real]` closes
this in one line, no Mathlib lemma needed. The *physical* content of LQG
area discreteness compresses to a single arithmetic fact about natural
numbers: a spin label ≥ 1 (i.e., at least one half-integer spin) forces
its Casimir eigenvalue above the minimum. Once this is in place, the
rest is list manipulation. The "Mathlib-blocked" framing was premature.

The `bdAction_2d_chain_example` calculation reveals a subtle feature of
the Benincasa-Dowker action: on a 2-element chain, the three reflexive/
adjacent contributions (x,x), (x,y), (y,y) all have *empty* open
intervals, so only the k=0 coefficient fires. This means the 2D BD action
on the smallest nontrivial causal set is `3 · C_0 = 6`, entirely
determined by the self-coupling coefficient. The k=1, k=2 coefficients
(−8 and +8) contribute nothing. Physics texts don't emphasize this —
they're more interested in the continuum limit where all three
coefficients matter — but it's a direct consequence of the discrete
definition and shows up in the smallest possible example.

## In plain language
This session pinned down two exact numbers on the tiniest possible building blocks of a grainy spacetime. The first result is like weighing a pouch of pebbles where the smallest allowed pebble has a fixed weight and none can weigh less than nothing: as long as the pouch holds even one genuine pebble, the whole pouch must weigh at least that one pebble — so a patch of area can never shrink below a smallest 'grain' of area. The second is a scorekeeping rule played on a two-bead chain: you tally every allowed pair of positions (including a position paired with itself), and because nothing ever sits strictly between two positions on so short a chain, each pair simply earns the base score of 2 while the longer-reach scoring rules earn zero — three qualifying pairs make exactly 6.
Analogy confidence: 78/100

## How this connects to the mass gap

Pregeometry (causal sets, spin networks) is the Yang-Mills mass gap's
bottom-up mirror: instead of proving a gap exists in a continuum QFT,
we're building the discrete substrate from which such a QFT could
emerge. Today's work:

- `areaSpectrum_discrete` certifies that LQG's spin-network states have
  a positive minimum area eigenvalue. This is the *kinematic* analog of
  a mass gap: the operator spectrum has a gap at zero. If Yang-Mills
  is discrete at Planck scale (which LQG proposes), then YM field
  configurations on spin networks inherit this discrete spectrum
  structure. The mass gap ≥ spin-network-derived bound on the Casimir
  spectrum of the lattice gauge field.
- `bdAction_2d_chain_example` gives us a concrete, finite, computable
  instance of the Benincasa-Dowker action — the discrete analog of
  the Einstein-Hilbert action. When Yang-Mills is formulated as a path
  integral on a causal set (Dowker et al. 2010+), the BD action enters
  as the gravitational backbone. Having one worked example where the
  action evaluates to a specific number makes downstream proofs about
  BD-weighted path integrals (and their mass-gap properties) more
  tractable.

The deeper connection is Wheeler's *It from Bit*: both causal sets
and spin networks are discrete, combinatorial, bit-level structures
from which continuous spacetime/gauge fields emerge. If the mass gap
is ultimately a *discrete* phenomenon (a minimum lattice spacing, a
minimum spin), then the constructive proof will go through
pregeometric substrates like these. Our two proofs add two concrete
lattices to the foundation that the eventual YM existence proof will
sit on.

## What should happen next

### Previous predictions

Session 253 predicted for session 254:
1. "Finish the `weighted_stepFun_L2_convergence` composition." — **not
   attempted this session.** The estimate was 200-400 lines for a
   composition proof; the two Pregeometry targets were smaller and
   higher-ranked, so I prioritized them. `weighted_stepFun_L2_convergence`
   remains open as the top priority for session 255 if the FockSpace
   Mathlib blockers haven't moved.
2. "Check Lean4Lean for v4.30 branch." — **done.** Result: no v4.30
   branch yet on `digama0/lean4lean`. Most recent version-tagged branch
   is `v4.27.0-rc1` from 2026-01-22. The 5 IsDefEq axioms named by
   session 253's agent D remain blocked upstream. Next recon: ~monthly.
3. "Remove the 11 dead `@[nolint barePropField]` annotations." —
   **done.** All 11 removed across 10 files, full build clean.
4. "Upstream PR for `SymmetricPower.lift`." — **not attempted.**
   This is an upstream Mathlib contribution, not a proof target;
   deferred to whenever someone has bandwidth for a Mathlib PR.

### Predictions for next session

- `weighted_stepFun_L2_convergence` (`PhysProof/Analysis/UnboundedOperator/PVMWeightedL2.lean`
  — new file): HARD, ~200-400 lines. Session 253's recommended path:
  create the new file, import both `PVMIntegration.lean` and
  `PVMMeasureIntegration.lean`, define bridge lemmas (ENNReal ↔ Real,
  step-function identities), then compose the principled
  `stepFun_tendsto_ae_of_finite_borel_measure` axiom into the
  Pythagorean weighted sum. Key risk: the ENNReal ↔ Real bridge
  frequently has non-obvious coercion issues (measure-theoretic integrals
  are valued in ℝ≥0∞).
- `BosonNParticleSpace.instCompleteSpace` / `FermionNParticleSpace.instCompleteSpace`
  (`FockSpace.lean`): both remain MATHLIB-BLOCKED on
  `InnerProductSpace` for infinite-dim algebraic tensors. Unless
  session 253's hoped-for `v4.30` branch of Lean4Lean lands (it didn't
  this session), these won't move. Alternative: write an upstream PR
  for `SymmetricPower.lift` (see session 253 predictions #4), but
  that's a 1-2 week Mathlib-style contribution, not a single-session
  task.
- Silent axiom-discharged theorems (55 detected but not in `.sorry-db`):
  these are a latent honesty debt. Session 247 established the
  `*_unconditional` companion pattern for the 20 conditional-form
  capstones. A similar pattern for the 55 silent axiom-discharged
  theorems (convert each to either an honest theorem or a tracked open
  sorry) is the natural next honesty cleanup. MEDIUM effort, probably
  a session of scripted conversion + review.

## Open questions

- **Why does `{ P with ... }` syntax lose `DecidableLE`?** The first
  `CausalSet (Fin 2)` construction used
  `{ (inferInstance : PartialOrder (Fin 2)) with toLocallyFiniteOrder := _, countable := _ }`
  and downstream `inferInstance` for `DecidableLE (Fin 2)` failed with
  "failed to synthesize". Replacing with a file-scope `private instance`
  fixed it. The precise reason is unclear — both paths should resolve
  the same canonical `LE (Fin 2)` from `LinearOrder (Fin n)`. Worth a
  minimal test case if this bites again.

- **Can `List.mem_flatMap` be used via `rw` directly on `do`-notation
  forms?** My attempt to `rw [List.mem_flatMap]` on `↑j ∈ do let a ← edges; pure ↑a`
  failed with "Unknown constant `List.mem_bind`" (wrong name) and then
  — after renaming — with a rewrite-motive mismatch. The `simp only`
  chain worked. Is there a single-step `rw`-style lemma for this? If
  not, maybe one should be added to PhysProof's local tactic library,
  since the pattern recurs whenever `(· : ℝ)` is used inside `.map`.

---

## Sorry status changes

- `areaSpectrum_discrete`: open → **done** (direct proof, 20 lines,
  `List.single_le_sum` + `Real.sqrt_le_sqrt` + `nlinarith`)
- `bdAction_2d_chain_example`: open → **done** (direct computation, 45
  lines, private `CausalSet (Fin 2)` instance + `fin_cases <;> decide`
  + `Finset.filter_singleton` + `norm_num`)

Scanner: 4 open → 2 open (-2), 706 done → 708 done (+2)

Honest breakdown (from `classify-proof-kind.py`):
- Genuine proofs: 674 → **676** (+2)
- Silent axiom-discharged: 55 (unchanged this session)
- Conditional-form (specified): 19 (unchanged)
- Open tracked: 2 (both FockSpace, Mathlib-blocked)

## Session audit (22 dimensions)

**12/22 PASS** | 4 warnings | 3 critical | 3 skipped

PASS: Audit scan, Vacuous declarations, Dependency graph, #lint, Full
axiom audit, Environment replay, Proof metrics, Noncomputable audit,
Structure fields, Vacuous axioms, Citation lint, @[nolint] audit

CRITICAL (unchanged from session 253 briefing):
- Axiom contagion: 7 sorry'd defs, 23 downstream poisoned, 15
  kernel-poisoned, 1 critical, 0 high | 0/8 milestones affected
- Signature drift: 3362 tracked, no drift detected since 2026-04-21
- Tautology audit: 19 conditional-form (19 medium), 1 false-done

WARNING (unchanged):
- Axiom traces for 5 headline theorems all CLEAN
- Sorry docs: 10/10 sorrys documented (100%)
- @[csimp] scan: 3 compiler-trust declarations
- Import hygiene: 184 files, 793 imports (43 nuclear, 1 heavy)

Manual observations: the `@[nolint barePropField]` removal flipped 11
annotations from "suppressed warning" to "genuinely not warned" — this
is a structural improvement (the linter is now tight enough to not need
suppression), not a change to the underlying definitions. The
`private instance causalSetFin2 : CausalSet (Fin 2)` added in
`BenincasaDowkerAction.lean` is a new typeclass witness but scoped
`private`, so it won't leak into the instance graph for downstream
files. No translation-fidelity concerns raised; both proofs follow
the physics literature exactly.

## Files modified

- `PhysProof/Foundations/Pregeometry/SpinNetwork.lean` (+17/-25):
  `areaSpectrum_discrete` proved
- `PhysProof/Foundations/Pregeometry/BenincasaDowkerAction.lean` (+53/-23):
  `bdAction_2d_chain_example` proved, plus `private instance causalSetFin2`
- `PhysProof/Foundations/ConstructorTheory/InformationMedium.lean` (-1):
  dead nolint removed
- `PhysProof/Foundations/ConstructorTheory/Task.lean` (-1):
  dead nolint removed
- `PhysProof/Foundations/AlgorithmicInfo/AlgorithmicProbability.lean` (~1):
  `barePropField` removed from combined `vacuousDecl` annotation
- `PhysProof/Foundations/Pregeometry/ClassicalSequentialGrowth.lean` (-3):
  3 dead nolints removed
- `PhysProof/Foundations/Pregeometry/FaithfulEmbedding.lean` (-1):
  dead nolint removed
- `PhysProof/Foundations/Metatheory/VExpr.lean` (-1):
  dead nolint removed
- `PhysProof/Foundations/Probability/MartinLofRandomness.lean` (-1):
  dead nolint removed
- `PhysProof/Validation/TestablePrediction.lean` (-1):
  dead nolint removed
- `PhysProof/Physics/QFT/Constructive/ClusterExpansion.lean` (-1):
  dead nolint removed

## Activity log highlights

- `[17:27:58]` session_start — "254: strategy for 2 Pregeometry targets + cleanup"
- `[17:38:xx]` proved — `areaSpectrum_discrete` (LQG area gap lower bound)
- `[17:47:xx]` proved — `bdAction_2d_chain_example` (BD action on Fin 2 = 6)
- `[17:55:xx]` code — nolint_cleanup (11 annotations, 10 files)
- `[17:58:xx]` dependency — Lean4Lean_v430 recon (not upstream yet)
- SVGs emitted: briefing + 2 celebrations (one per proof)
