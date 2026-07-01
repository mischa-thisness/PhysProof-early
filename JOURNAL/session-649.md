# Session 649 — 2026-06-12 ("Hilbert-Schmidt grows up: the vacuity refund gets repaid")

## Goal

Land the briefing's #1 objective: `hilbertSchmidt_isCompact`
(`PhysProof/Analysis/HilbertSchmidt.lean`), the theorem the 2026-06-11 audit
reopened when `IsHilbertSchmidt` was strengthened from the vacuous
Fintype form (equivalent to finite-dimensionality of H, discriminating
nothing about T) to the genuine `Summable`-over-`HilbertBasis` form. It
matters because HS ⟹ compact is the entry point of the transfer-matrix
spectral chain (HS → compact → spectral decomposition → T = A†A → OS
factorization), and because the old "proof" was exactly the kind of
finite-dimensional shortcut the honest-count discipline exists to retire.
Strategy going in: probe-first per heartbeat 341 (five-minute
disprove-the-estimate before pricing), then the in-file finite-rank
approximation route, proved inline in `main` against the live build with
agents used only for read-only recon (the s649-block-1 lesson: worktree
proof delegation is dead, inline is alive). The session is a continuation
block under the same number as the earlier 2026-06-12 block (phantom-guard
reuse); this journal covers the whole 649 arc.

**Outcome:** 2/2 targets proved across the arc (`BravaisLattice.reciprocalBasis_dual`
block 1, `hilbertSchmidt_isCompact` + bonus `tsum_mul_le_sqrt_mul_sqrt` block 2),
1 degenerately-closable statement flagged with a DO-NOT-CLOSE guard
(`haagKastler_is_lcqft_on_minkowski_unconditional`), and the s648
axiom-discharge backlog closed double-verified (73/73 principled, 0 circular).

## What we proved

- `hilbertSchmidt_isCompact` — every Hilbert-Schmidt operator on a complex
  Hilbert space is compact (Reed & Simon Vol I, Thm VI.22), now at the genuine
  infinite-dimensional generality. Approach: for each finite index set
  `s : Finset ι` of the HS basis, the approximant
  `F s = ∑ n ∈ s, (innerSL ℂ (b n)).smulRight (T (b n))` is compact because
  each rank-one summand factors through the locally compact scalar field
  (`isCompactOperator_of_locallyCompactSpace_rng` on
  `ContinuousLinearMap.toSpanSingleton ℂ (T (b n))`, pre-composed with
  `innerSL` via `IsCompactOperator.comp_clm`), and the finite sum lives in the
  `compactOperator` submodule. The operator-norm tail bound
  `‖T − F s‖ ≤ √(∑'_{n∉s} ‖T(b n)‖²)` comes from expanding
  `T x = ∑' n, b.repr x n • T (b n)` (`HilbertBasis.hasSum_repr` pushed
  through T with `HasSum.mapL`), splitting head from tail with
  `Summable.sum_add_tsum_subtype_compl`, and estimating the tail with
  `norm_tsum_le_tsum_norm` + the new tsum Cauchy-Schwarz + Bessel
  (`Orthonormal.tsum_inner_products_le` on the subtype family, orthonormal
  via `Orthonormal.comp` with `Subtype.val_injective`). The tail vanishes
  along `atTop : Filter (Finset ι)` by `tendsto_tsum_compl_atTop_zero`
  (no summability hypothesis needed — junk-value convention), so
  `isCompactOperator_of_tendsto` (compact operators are operator-norm
  closed, over an arbitrary `NeBot` filter) closes it. ~115 lines, 2 build
  iterations, axiom-clean `[propext, Classical.choice, Quot.sound]`.
- `tsum_mul_le_sqrt_mul_sqrt` — Cauchy-Schwarz for infinite real sums:
  `∑' k, f k * g k ≤ √(∑' k, f k²) · √(∑' k, g k²)` for square-summable
  families, no nonnegativity hypotheses. Lifted from the finite
  `Real.sum_mul_le_sqrt_mul_sqrt` via `tsum_le_of_sum_le'` (every finite
  partial sum obeys the finite bound, whose RHS is monotone in the index
  set; non-summable LHS collapses to 0 ≤ RHS). 14 lines; public, since
  Mathlib carries only the Finset form. Both guarded with `assert_no_sorry`.
- `BravaisLattice.reciprocalBasis_dual` (block 1, commit `875162f01`) —
  reciprocal-basis duality via matrix inverse in
  `Physics/CondensedMatter/CrystalLattice.lean`; cascade unlock recorded
  for bloch_theory / digital_physics / tight_binding. Proved inline in
  `main` after worktree proof-agents were confirmed unable to typecheck
  (no lake/oleans in sandbox) — the design-sources-only harvest pattern.

## What we advanced but didn't complete

- `haagKastler_is_lcqft_on_minkowski_unconditional` (`LCQFT.lean:393`) —
  NOT attempted as a proof, by design: the pre-attempt statement
  verification found the Σ-type conclusion is **degenerately true** — the
  witness `⟨fun _ => PEmpty, fun _ _ _ h => h, fun _ e => e.elim⟩`
  typechecks (verified against the live build). Closing it as stated would
  manufacture a 5th member of the SUSPICIOUS_DEGENERATE companion family
  the block-1 triage catalogued. No non-gameable strengthening is
  expressible at the current layer: `GlobHypSpacetime` carries no
  metric/causal structure (spacelike separation unstateable) and
  `A.algebra M` carries no multiplication (HK locality unstateable —
  `einsteinCausality` is a synTaut placeholder pending that same layer).
  Left open with an in-file ⚠ DO-NOT-CLOSE note at the sorry and an
  attempt-log verification verdict; honest closure waits on the
  Lorentzian-metric + algebra layers, then a restatement against `HKTheory`.
- `cpt_preserves_mass_gap` (`CPTTheorem.lean:1808`) — probed, not attacked:
  the open conjunct needs Θ∘E(S) = E(S)∘Θ derived from translation
  intertwining via Stone's theorem + antiunitary conjugation of the PVM.
  That layer is honestly priced in-file as a build-queue item on the
  Stone/PVM road; starting it cold at session depth would have produced a
  half-finished arc. Statement verified non-degenerate (concrete spectral
  projection, concrete commutation) — it is a genuine future target.

## What worked / what didn't

- **Read-only recon fan-out + inline build worked.** A 4-agent parallel
  workflow grepping Mathlib pinned all 12 ingredient lemmas with exact
  signatures (and two negative findings: no `inner_mul_le_norm_mul_norm`
  in this pin, no `sum_le_tsum` at root — it is protected
  `Summable.sum_le_tsum`). The proof then went down in 2 build iterations.
  This is the worktree-delegation replacement pattern: agents read, the
  session writes against the real oleans.
- **The recon caught suffix traps before they cost a build cycle.** The
  `isCompactOperator_of_locallyCompactSpace_dom`/`_rng` suffixes are
  swapped relative to intuition (`_rng` takes local compactness on the
  *domain*); the recon agent flagged it, the proof used `_rng` correctly
  first try.
- **What didn't: two elaboration potholes.** (1) Stating
  `IsCompactOperator (∑ n ∈ s, …)` let the elaborator coerce summands and
  sum in function space, which later failed to unify under
  `Eventually.of_forall` against the CLM-sum coercion — fixed by
  annotating `⇑(∑ …)` in the `have`. (2) `tendsto_tsum_compl_atTop_zero _`
  with a metavariable family failed higher-order unification under the
  `Finset`-dependent subtype binder — fixed by passing the family
  explicitly.
- **Adversarial double-verification of the 73-finding backlog worked.**
  Block 1 triaged the axiom-discharge report first-hand; block 2
  independently fanned out 10 agents classifying all 73 against a
  SUSPICIOUS-circular bucket. Two methods, same verdict (zero circular)
  — and the second pass still paid rent by finding a docstring drift
  (`son_simple` claimed "via block embedding of SO(3)" over an
  axiom-discharge body) and a live retirement lead (`creation_adjoint_axiom`,
  whose s239 blockers were resolved s328-329).

## Proof patterns discovered

- **Rank-one compactness via the scalar field**: any `c.smulRight v` with
  `c : H →L[𝕜] 𝕜` is compact because it factors as
  `toSpanSingleton 𝕜 v ∘ c` through the locally compact 𝕜 — use
  `isCompactOperator_of_locallyCompactSpace_rng (toSpanSingleton 𝕜 v)`
  then `.comp_clm c`; the two composites are definitionally equal pointwise
  so a `funext + simp` bridge transports the predicate. Finite-rank sums
  then come free from `Submodule.sum_mem (compactOperator (RingHom.id 𝕜) H H)`.
- **Tail-of-expansion estimates over `atTop : Filter (Finset ι)`**: the
  triple `Summable.sum_add_tsum_subtype_compl` (head+tail split) +
  `tendsto_tsum_compl_atTop_zero` (tail → 0, NO summability needed) +
  `isCompactOperator_of_tendsto` (arbitrary NeBot filter) all speak the
  same subtype `{x // x ∉ s}` — they compose with zero glue. This is the
  generic skeleton for any "limit of finite truncations along a basis"
  argument, not just compactness.
- **Lift finite-sum inequalities to tsums with `tsum_le_of_sum_le'`**: when
  the RHS is monotone in the index set (here `√(∑_t f²) ≤ √(∑' f²)` via
  protected `Summable.sum_le_tsum` + `Real.sqrt_le_sqrt`), the junk-value
  convention makes the nonneg-RHS prime version hypothesis-free on the LHS.
- **Summability of `‖cₙ‖·‖vₙ‖` from two ℓ² families without Cauchy-Schwarz**:
  comparison against `(‖cₙ‖² + ‖vₙ‖²)/2` (`nlinarith` on
  `sq_nonneg (a − b)`) — avoids needing the product family summable
  before the CS bound is even stated.
- **Degenerate-witness probe as a pre-attempt gate**: before pricing an
  `_unconditional` companion, try to close it with
  `PEmpty`/`Unit`/constant-function witnesses in a scratch `example`. Five
  minutes of `lake env lean` on a probe file caught a statement that three
  sessions of ranked-#2 "attackable" billing had not.

## Difficulty calibration

- `hilbertSchmidt_isCompact`: rated MEDIUM, actually EASY — the 4-agent recon
  pass turned it into a transcription job; only friction was two elaboration
  potholes (CLM-sum coercion under a binder, explicit family for the tail
  lemma), ~115 lines in one block
- `haagKastler_is_lcqft_on_minkowski_unconditional`: rated unknown (ranked #2
  attackable), actually NOT-A-PROOF-TARGET — the Σ-type conclusion is
  degenerately true (PEmpty witness typechecks), so it is a statement-level
  blocker awaiting the Lorentzian/algebra charter layers, not proof effort
- `BravaisLattice.reciprocalBasis_dual`: rated multi-step build (block 1),
  actually EASY — landed in a single sitting via matrix-inverse duality; the
  over-estimation pattern (hb 341) extends its streak
- `cpt_preserves_mass_gap`: rated MEDIUM pre-probe, actually HARD as stated —
  the open conjunct needs the unbuilt antiunitary-PVM conjugation layer
  (Stone + indicator realness), a build-queue arc rather than a session close

## Literature

**Hilbert-Schmidt operators are compact** — the operator class originates
with Hilbert and E. Schmidt's 1907 work on integral equations with
square-integrable kernels (see the
[Encyclopedia of Mathematics entry](https://encyclopediaofmath.org/wiki/Hilbert-Schmidt_integral_operator));
the abstract Hilbert-space statement we proved is Reed & Simon, *Methods of
Modern Mathematical Physics I*, Thm VI.22
([DOI 10.1016/b978-0-12-585001-8.50004-0](https://doi.org/10.1016/b978-0-12-585001-8.50004-0)),
also Conway, *A Course in Functional Analysis*, Thm II.4.6, and the
[Wikipedia survey](https://en.wikipedia.org/wiki/Hilbert%E2%80%93Schmidt_operator).
Our proof vs. standard: textbooks truncate along ℕ-indexed bases
(`T_N = P_N T`, sequences); the Lean proof works over `atTop` on
`Finset ι` for an *arbitrary* index type — no separability assumption, no
well-ordering of the basis — which is both more general and, in Mathlib's
vocabulary, *less* work, because the `{x // x ∉ s}`-subtype lemma family is
already filter-shaped. What formalization revealed: the textbook inequality
chain silently uses Cauchy-Schwarz on an infinite sum; Mathlib (v4.30 pin)
only carries the Finset form, so the tsum form (`tsum_mul_le_sqrt_mul_sqrt`)
had to be built — a genuinely missing piece now available in-house.
**Cauchy-Schwarz** — Cauchy (1821) for finite sums; the ℓ² form is
Schwarz/Bunyakovsky; our lift follows the standard sup-over-finite-sums
characterization of nonneg tsums.

## Formalization insights

**(a) Lean forced precision on:**
- **Which space the approximant sum lives in.** `IsCompactOperator` is a
  predicate on bare functions; `∑ n ∈ s, Fₙ` elaborates either as a CLM sum
  (then coerced) or a pointwise function sum depending on the expected
  type, and the two are *not* syntactically interchangeable under a binder
  even though they are propositionally equal. The textbook never has to
  decide; Lean demands the choice at every `have`.
- **The filter shape of "N → ∞".** Stating finite-rank convergence over
  `atTop : Filter (Finset ι)` instead of ℕ removes the separability
  assumption every textbook makes silently — and Mathlib's
  `[l.NeBot]`-parameterized closure lemma accepts it without complaint.
  The general statement is *easier* to formalize than the special one.
- **Witness depth is a statement property, not a proof property.** The
  LCQFT companion looks like an open problem and is ranked like one; its
  Σ-type is satisfiable by empty subalgebras. No structural detector fires
  (it is an *open* sorry — there is no proof to scan). The only defense is
  the pre-attempt degenerate-witness probe, which is five minutes of work
  and should be standard for every Type-valued existential companion.

**(b) Surprising:**
- Mathlib has **zero** Hilbert-Schmidt theory — `grep -ri
  'hilbertSchmidt\|Schatten'` over the whole pin returns nothing. The
  "only project with unbounded spectral theory" claim extends further down
  the operator-ideal ladder than expected; HS ⟹ compact is in-house
  charter Layer 1 mathematics, not a Mathlib citation.
- The same `{x // x ∉ s}` subtype threads through head-tail splitting,
  tail vanishing, and Bessel-on-a-subfamily — three lemma families written
  by different authors that compose with literally zero adapter code. The
  filter-first design of Mathlib's infinite-sum library is the reason this
  proof is ~115 lines and not ~400.

## In plain language
Picture a transformation as a giant photograph whose total amount of detail, summed across infinitely many fine features, is finite (that finiteness is the "Hilbert-Schmidt" condition). The session proved that any such transformation can be reproduced to any accuracy you like by keeping only finitely many of its features at a time, because the detail you discard each round — the tail — can always be shrunk toward zero. Since every finite-feature version is simple and well-behaved, and the leftover detail vanishes in the limit, the full transformation inherits that good behavior: it is "compact," essentially as tame as a finite picture. As a side ingredient the session also built the infinite-sum version of the rule that the overlap of two such pictures can't exceed the product of their individual sizes (Cauchy-Schwarz).
Analogy confidence: 82/100

## How this connects to the mass gap

`hilbertSchmidt_isCompact` is the first arrow of the lattice strategy's
spectral chain: the lattice transfer matrix has a continuous kernel
`exp(−βS(U,V))` on the compact configuration space `G^N × G^N`
(`continuousKernel_hilbertSchmidtNorm_finite`, same file), hence is
Hilbert-Schmidt, hence — now genuinely, for the infinite-dimensional
physical Hilbert space rather than via the retired Fintype vacuity —
compact. Compactness yields the discrete spectral decomposition
`T = Σ λₙ |eₙ⟩⟨eₙ|`, whose top two eigenvalues define the lattice mass gap
`−log(λ₁/λ₀)`, and the square-root factorization `T = A†A`
(`positiveSelfAdjoint_sqrtExists`, same file) is the reflection-positivity
seed of the OS reconstruction. The It-from-Bit kernel: the tail bound is an
information statement — finitely many matrix elements `⟪eₘ, Teₙ⟫` carry all
but ε of the operator, which is exactly why the BF gap detector can probe a
transfer matrix with finite reads.

## What should happen next

1. `creation_adjoint_axiom` retirement (`Physics/QFT/FreeField/FockSpace.lean`)
   — the adversarial review found its s239 blockers (sorry'd
   `BosonNParticleSpaceAlg.instInnerProductSpace`, partial
   `annihilationComponent_adjoint`) were resolved by the s328-329 Fock
   refactor; the lp inner-product tsum identity may now be provable.
   MEDIUM, est. 100-200 lines. Highest-leverage: a genuine axiom
   retirement, not just a sorry close.
2. Register the 6 self-described Mathlib-debt axioms missing from
   `mathlibDebtItems` (list + pinned citations in
   `META/axiom-discharge-review-2026-06-12.md`). Mechanical, ~1 hr; makes
   the debt machine-trackable. EASY.
3. `cpt_preserves_mass_gap` (`CPTTheorem.lean:1808`) — build the
   antiunitary-PVM conjugation layer (Θ∘E(S) = E(S)∘Θ from translation
   intertwining via Stone + realness of indicator functions). Sibling of
   the s646 unitary-conjugation transport; the 4-for-4 over-estimation
   record says probe before pricing. HARD as priced, possibly MEDIUM.
4. The four SUSPICIOUS_DEGENERATE companions await `prop-2026-06-12-001`
   approval + the Mischa paper-prose-sync decision (pair 1). Do not touch
   unilaterally.

### Previous predictions

- Briefing objective `hilbertSchmidt_isCompact` (MEDIUM, finite-rank route
  documented in-file): held — proved in one block, route as documented.
- Briefing fallback `haagKastler_…_unconditional` ranked #2 attackable:
  WRONG in an instructive way — not hard, *degenerately true*; the ranking
  pipeline cannot see witness-shallowness on open sorrys.

### Predictions for next session

- `creation_adjoint_axiom` (FockSpace): MEDIUM — lp inner-product tsum
  identity via `lp.inner_eq_tsum` + the s328-329 completion-typed spaces,
  est. 100-200 lines; risk: the completion-extension layer may not expose
  the componentwise adjoint identity cleanly.
- Registry batch: EASY, no proof content, ~6 entries.

## Open questions

- The priority ranker billed a degenerately-true statement as the #2
  attackable target for multiple sessions. Should the ranking pipeline run
  the cheap degenerate-witness probe (PEmpty/Unit/const `example` against
  Type-valued existential conclusions) as a scoring input, the way triage
  already runs vacuity checks on hypotheses? The asymmetry — we probe
  premises for emptiness but not conclusions for trivial inhabitants —
  is exactly where this one hid.

---

## Sorry status changes

- `hilbertSchmidt_isCompact`: open → **done** (genuine finite-rank
  approximation, axiom-clean, guards re-enabled)
- `BravaisLattice.reciprocalBasis_dual`: open → **done** (block 1)
- `haagKastler_is_lcqft_on_minkowski_unconditional`: open → open, now
  carrying an in-file DO-NOT-CLOSE statement-level blocker note +
  attempt-log verification verdict (degenerately closable as stated)

Scanner: 20 open, 812 done (+2 this session across both blocks)

## Session audit (22 dimensions)

From the session-start briefing:

```
**14/22 PASS** | 5 warnings | 1 critical | 2 skipped
PASS: Audit scan, Vacuous declarations, Axiom contagion, Dependency graph,
#lint, Full axiom audit, Environment replay, Proof metrics, Noncomputable
audit, Structure fields, Tautology audit, Instance sorrys, Citation lint,
@[nolint] audit
SKIP: Dashboard YAML, Proof chain

### CRITICAL: Signature drift
Signatures: 5589 tracked, no drift detected since 2026-06-12T11:28 (the
CRITICAL label is the check's banner severity, not a live drift)

### WARNING: Axiom traces — all 5 milestone theorems CLEAN (no sorryAx)
### WARNING: Sorry docs — 12/28 documented; Noncomputable clean
### WARNING: @[csimp] scan — 3 compiler-trust declarations (tracked)
### WARNING: Import hygiene — 46 nuclear imports, 1 heavy, 0 dupes
### WARNING: Vacuous axioms — 1 structure with 3 bare Prop fields
(SheafOfSorriesAgenda, intentional research direction)
```

Manual observations: `#print axioms` on both new theorems returns exactly
`[propext, Classical.choice, Quot.sound]`; full `lake build` clean (8605
jobs) after the proof and after the LCQFT/SOConnectivity edits.

## Files modified

- `PhysProof/Analysis/HilbertSchmidt.lean` — +tsum_mul_le_sqrt_mul_sqrt,
  +hilbertSchmidt_isCompact proof, guards re-enabled, NARRATIVE/@dashboard
  status updated (+207/−64)
- `PhysProof/Physics/QFT/Axioms/LCQFT.lean` — +16-line DO-NOT-CLOSE
  statement-verification note at the companion sorry
- `PhysProof/Algebra/LieGroup/SOConnectivity.lean` — son_simple docstring
  corrected to match its axiom-discharge body
- `PhysProof/Physics/CondensedMatter/CrystalLattice.lean` (block 1) —
  reciprocalBasis_dual proof
- `META/honest-count-triage-2026-06-12.md` (block 1, committed block 2),
  `META/axiom-discharge-review-2026-06-12.md` (block 2),
  `META/review-2026-06-10.md` (committed)

## Activity log highlights

- `strategy` → recon-first plan for hilbertSchmidt_isCompact
- `discovery` → Mathlib has zero HS/Schatten theory; 12 ingredient lemmas
  pinned with exact signatures by 4-agent recon
- `proved` → hilbertSchmidt_isCompact (~115 lines, axiom-clean)
- `counterexample` → haagKastler companion degenerately true as stated
  (PEmpty witness typechecks)
- `milestone` → s648 axiom-discharge backlog closed, double-verified
  (73/73 principled, 0 circular, two independent methods)
