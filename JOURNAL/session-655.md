# Session 655 — 2026-06-14 ("Symmetric ⇒ real: eigenvalues fall onto the line")

## Goal
The ranked #1 target was `haagKastler_is_lcqft_on_minkowski_unconditional`, but the
briefing's own narrative (and eight prior refusals) flag it as a degenerate phantom
(`PEmpty.elim`-closable, DO-NOT-CLOSE fenced), and #3 `horizontalLift_exists_unconditional`
is a genuinely-blocked charter-Layer-7 fatigued target. The narrative steered toward a
fresh PROOF target with statement-verification first. I probed the two fresh QFT-axiom-layer
candidates, found both degenerate/blocked, and — per the s397 charter — redirected the dry
attackable pool to **build-queue #1: finish the unbounded-operator spectral theorem** (charter
Layer 1). The goal became: land genuine, non-vacuous, axiom-clean new lemmas in the in-house
spectral theory, where the mass gap's spectral definition (`σ(P₀) = {0} ∪ [Δ,∞)`) ultimately lives.

**Outcome:** 4 genuine lemmas proved (axiom-clean, full build), 2 fresh targets statement-verified
as degenerate/blocked (no fraud close), 0 false closes. Two atomic commits.

## What we proved
- `IsSymmetric.pointSpectrum_subset_real` (`Analysis/UnboundedOperator/Spectrum.lean`) — **the
  eigenvalues of a symmetric unbounded operator are real**, `σ_p(T) ⊆ {z | z.im = 0}`. The insight:
  the chapter already had `IsSymmetric.norm_shiftByScalar_le` (`|Im z|·‖x‖ ≤ ‖(T−z)x‖`, a
  bounded-below estimate) but only consumed it for *injectivity*. Running it on a kernel witness
  instead: if `(T−z)x = 0` with `x ≠ 0`, the estimate gives `|Im z|·‖x‖ ≤ 0` with `‖x‖ > 0`, so
  `Im z = 0` by `nlinarith`. This is strictly more general than the existing `spectrum_real`, which
  needs full self-adjointness + closedness + a surjectivity/closed-range argument; here only symmetry
  is required. ~22 lines.
- `IsSymmetric.inner_eq_zero_of_pointSpectrum_ne` (same file) — **eigenvectors for distinct
  eigenvalues are orthogonal**. From `Tx = a·x`, `Ty = b·y` and symmetry `⟨Tx,y⟩ = ⟨x,Ty⟩`, get
  `conj(a)·⟨x,y⟩ = b·⟨x,y⟩`. The previous lemma supplies `a` real ⇒ `conj a = a`, so
  `(a−b)·⟨x,y⟩ = 0`; `a ≠ b` forces `⟨x,y⟩ = 0`. The reality fact is exactly the ingredient that
  turns `conj a` into `a` — without it the conclusion would only hold for `conj a ≠ b`. ~26 lines.
- `spectrum_eq_continuousSpectrum_of_pointSpectrum_empty` (same file) — **σ = σ_c for a self-adjoint
  operator with no eigenvalues**. The set-equality form of "purely continuous spectrum", which the
  chapter's position/momentum docstrings assert in prose but never state. Five lines: rewrite
  `spectrum_eq_union` (closedness from `IsSelfAdjoint.isClosed`), kill `σ_p` by hypothesis and `σ_r`
  by `residualSpectrum_empty_of_isSelfAdjoint`, then `Set.empty_union`/`Set.union_empty`.
- `ProjectionValuedMeasure.proj_commute` (`Analysis/UnboundedOperator/SpectralMeasure.lean`) —
  **spectral projections pairwise commute**, `E(S)∘E(T) = E(T)∘E(S)`. Three lines from the
  `proj_inter` multiplicativity field and `Set.inter_comm`. The `PVMBridge` construction relies on
  this in prose ("the E-projections, which pairwise commute by `proj_inter`") but it was never a lemma.

All four: zero `sorry`, axioms `[propext, Classical.choice, Quot.sound]` only (verified by appending
temporary `#print axioms` and rebuilding). Two clean 8605-job full builds.

## What we advanced but didn't complete
- `cpt_preserves_mass_gap` — investigated and confirmed genuinely charter-blocked, not merely unproved.
  `WightmanTheory` carries `poincareRep` (the unitaries `U(g)`), `energyMomentumOp` (the generators
  `P_μ`), and `spectralMeasureH` (`P₀`'s PVM) as **three independent fields with no Stone-theorem
  bridge** between them. The open conjunct `E([Δ,Δ+ε])(Θv) = Θv` needs `Θ ∘ E(S) = E(S) ∘ Θ`, which
  requires deriving the PVM `E` from `U(a)` (Stone) plus antiunitary conjugation. With no data path
  from `poincareRep` to `spectralMeasureH`, the honest `sorry` is correct. `proj_commute` is one small
  brick on that eventual Stone/PVM road.

## What worked / what didn't
- **Worked: statement-verification BEFORE pricing.** `Wightman_massGap_implies_OS_massGap` reads as a
  fresh hard target (score 5, 0 attempts) but its conclusion `∃ os : OSTheory, os.hasMassGap Δ` is a
  gameable bare existential — `trivialOSTheory` (zero kernel `K=0`) satisfies `hasMassGap Δ` for *every*
  `Δ > 0`, so it is provable from `0 < Δ` alone, with `_qft`/`_hqft` dead. The file deliberately
  preserves the `sorry` (s573 + 2026-06-11 audit). Five minutes of conclusion-probing saved a doomed
  effort ladder — the same degenerate class as the haagKastler phantom.
- **Worked: read-only recon fan-out + inline build in main.** Four parallel Opus recon agents mapped
  the spectral frontier (closure/spectrum, concrete operators, spectral-theorem/PVM, honesty-tooling)
  and returned ranked candidates with proof sketches and Mathlib levers. The standout
  (`pointSpectrum_subset_real`) was a near-copy of an existing proof in the same file — exactly the
  kind of "self-contained lemma that stands alone" the s622 pattern favours. Worktree *proof*
  delegation stays dead (six strikes); recon-only is the live pattern.
- **Didn't work first try: argument binding.** `spectrum_eq_union` takes `T` as an *explicit* argument
  (it relies on the section `variable (T : UnboundedOperator H)`), whereas the sibling
  `residualSpectrum_empty_of_isSelfAdjoint` rebinds `T` implicitly. So `spectrum_eq_union hsa.isClosed`
  fed the proof into the `T` slot ("is of sort Prop but expected `UnboundedOperator`"). Fix: dot
  notation `T.spectrum_eq_union hsa.isClosed`. A reminder that section-`variable` explicitness leaks
  into call sites within the same namespace.
- **Rejected: position/momentum `σ = σ_c` corollaries and `proj_idempotent`.** They are derivable in
  one line from facts already present (`σ=ℝ` ∘ `σ_c=ℝ`; `OrthogonalProjection.idempotent`). Adding them
  would be count-padding — the modesty-audit class the project warns against — so they were left out.

## Proof patterns discovered (reusable)
- **Run the bounded-below estimate on a kernel witness, not a difference.** Injectivity proofs apply
  `norm_shiftByScalar_le` to `x − y`; eigenvalue-reality applies the *same* estimate to a single kernel
  vector. One estimate, two theorems — the contrapositive direction is free once the estimate exists.
- **"Name the promised-but-unstated content."** A chapter can assert a fact in N docstrings
  ("purely continuous spectrum", "projections commute by proj_inter") without ever stating it as a
  lemma. Grepping prose-vs-formalized gaps surfaces genuine, non-vacuous, low-risk targets — same lever
  as `essRange_isClosed` (s620) and `unbdMulOp_symmetric` (s628).
- **Conclusion-probe degenerate existentials before pricing.** `∃ os, P os` where some fixed trivial
  object satisfies `P` is provable from the side hypotheses alone; the named implication is vacuous. A
  five-minute trivial-witness search (here: `trivialOSTheory`) is the cheapest defence against the
  gameable-existential class (hb 349).

## Difficulty calibration
- `IsSymmetric.pointSpectrum_subset_real`: rated EASY by recon, actually EASY — the estimate existed; the
  only friction was `x ≠ 0` (domain subtype) ⇒ `↑x ≠ 0` (in `H`), handled by `ZeroMemClass.coe_eq_zero`.
- `IsSymmetric.inner_eq_zero_of_pointSpectrum_ne`: rated EASY–MEDIUM, actually EASY — `inner_smul_left`/
  `inner_smul_right` + the reality fact closed it; the only choice was whether to require `x ≠ 0` (yes,
  to make `a` a genuine eigenvalue and hence real).
- `spectrum_eq_continuousSpectrum_of_pointSpectrum_empty`: rated TRIVIAL, actually TRIVIAL once the
  `spectrum_eq_union` explicit-`T` binding was understood.
- `ProjectionValuedMeasure.proj_commute`: rated LOWEST-RISK, actually a clean 1-line `rw`.
- `cpt_preserves_mass_gap`: rated MEDIUM (carry-forward), actually charter-BLOCKED — the missing Stone
  bridge between `poincareRep` and `spectralMeasureH` is structural, multi-session.

## Literature
**Eigenvalues of symmetric operators are real; eigenvectors for distinct eigenvalues are orthogonal** —
classical, due in the unbounded setting to von Neumann (*Allgemeine Eigenwerttheorie Hermitescher
Funktionaloperatoren*, Math. Ann. 102, 1929/1930) and standard in Reed & Simon, *Methods of Modern
Mathematical Physics, Vol. I: Functional Analysis* (1980), §VIII. The textbook argument for orthogonality
is exactly ours: `λ⟨v,w⟩ = ⟨Av,w⟩ = ⟨v,Aw⟩ = µ⟨v,w⟩` forces `⟨v,w⟩=0` when `λ ≠ µ`
([Cornell Math 2940 notes](https://pi.math.cornell.edu/~jerison/math2940/real-eigenvalues.pdf);
[MIT 18.701 Lect. 28](https://ocw.mit.edu/courses/res-18-011-algebra-i-student-notes-fall-2021/mit18_701f21_lect28.pdf)).
What formalization revealed: the textbook silently assumes eigenvectors are nonzero; in Lean the
`x ≠ 0` hypothesis is *load-bearing* (it is what makes `a` a genuine point-spectrum element, hence real),
and the subtype/`H`-coercion of "nonzero" must be discharged explicitly (`ZeroMemClass.coe_eq_zero`).
Our version is stated at the weaker `IsSymmetric` level (not self-adjoint), strictly generalizing the
existing `spectrum_real`.

**Purely continuous spectrum / spectral decomposition `σ = σ_p ∪ σ_c ∪ σ_r`** — Reed & Simon Vol. I,
§VII.2–3; the residual spectrum of a self-adjoint operator is empty (Reed & Simon Vol. I, Thm VIII.3
consequences). Our `spectrum_eq_continuousSpectrum_of_pointSpectrum_empty` packages the "purely
continuous" phrase as an honest set-equality; the live counterexample is the gapped toy model where
`σ = {0} ∪ [Δ,∞) ≠ σ_c` because the point spectrum `{0}` is nonempty.

**Commuting spectral projections** — the projections of a single self-adjoint operator's PVM commute
(Reed & Simon Vol. I, §VII; the projection-valued measure is multiplicative: `E(S)E(T) = E(S∩T)`).
Formalization revealed nothing hidden here — it is `proj_inter` + `Set.inter_comm` — but the fact had
been asserted in `PVMBridge`'s docstring without ever being a lemma.

## Formalization insights
The session is a small case study in *where the honest sorrys actually are*. Three of the briefing's
"attackable" open sorrys turned out to be one of two failure modes: (a) **gameable bare existentials**
(`Wightman_massGap_implies_OS_massGap`), provable from side hypotheses by a fixed trivial witness, and
(b) **structurally-blocked** (`cpt_preserves_mass_gap`), where the *data of the structure itself* lacks
the bridge the conclusion needs. Neither is closable without either fraud (a) or a multi-session build
(b). The genuine, single-session-reachable mathematics was not on the open-sorry list at all — it was
*new construction* in a near-closed chapter, surfaced only by reading the chapter's own prose-vs-lemma
gaps. The ranking pipeline scores open sorrys; it cannot see "the next true lemma that isn't a sorry yet."

## In plain language
Picture a set of fair, well-balanced measuring dials. Because each dial is balanced (the operator is symmetric), its needle can only land on the real numbers printed along the ruler, never on some impossible off-the-ruler ghost value (eigenvalues are real). When two different readings come up, the hidden settings that produce them point in directions exactly perpendicular to one another (eigenvectors for distinct eigenvalues are orthogonal). And the yes/no filters that ask "is the reading inside this band?" can be stacked in any order, so band A then band B keeps the same survivors as B then A (spectral projections commute); a dial with no stuck notches simply slides smoothly across its whole range (purely continuous spectrum).
Analogy confidence: 80/100

## How this connects to the mass gap
The Yang–Mills mass gap is defined spectrally: `σ(P₀) = {0} ∪ [Δ,∞)` with `Δ > 0`. Every concrete result
in that program — that `P₀` has real spectrum, that its spectral projections behave as a measure, that
the gap is a genuine spectral type — rests on the abstract operator-theory lemmas proved here. Real
eigenvalues at the `IsSymmetric` level means every observable (energy, momentum, position) inherits
reality for free, *before* the harder self-adjointness/closedness machinery. `proj_commute` is a brick
on the Stone/PVM road that `cpt_preserves_mass_gap` (and the antiunitary-PVM conjugation layer) will
eventually need.

## What should happen next
1. **Build the pre-attempt axiom gate** (carry-forward #2, ×4 recurring, s650–s654; still open). A
   detector flagging every `axiom` whose conclusion is a universal identity over a `dite`-totalised
   operator, prompting the boundedness/counterexample probe. Recon (this session) confirmed it is
   buildable in one focused session with a deterministic 3-flag/4-clean oracle (the three historically-
   caught false axioms vs. the four combinatorial FockSpace axioms): reuse `scripts/_lean_decl_re.py` +
   the `detect-axiom-discharge.py` skeleton + the fraud-corpus self-test harness. Script = Level 1;
   Makefile/integrity wiring = Level 2 (propose). This is the natural #1 for the next iteration.
2. **Binary additivity `proj_pair_add`** (`E(S∪T) = E(S)+E(T)` on disjoint `S,T`) via the existing
   `proj_finite_sum` engine — the workhorse for `proj_compl` and inclusion–exclusion. Genuine but
   fiddlier (2-element family + Pairwise-disjoint + tail discharge).
3. **The Stone bridge** that unblocks `cpt_preserves_mass_gap`: a field/lemma connecting
   `poincareRep`'s time-translation to `spectralMeasureH` via the in-house Stone's theorem — multi-session.

## Open questions
- Should `WightmanTheory` carry a Stone-theorem field linking `U(a)` to `spectralMeasureH` (a Level-2/3
  structure change), or should the bridge be a derived theorem from the in-house Stone's theorem applied
  per instance? The former makes `cpt_preserves_mass_gap` reachable sooner but bakes Stone into the axioms.
- Is there a clean abstraction of "purely continuous" that also covers the *gapped* case (`σ = {0} ∪ σ_c`)
  rather than just the no-eigenvalue case?

## Sorry status changes
- No open sorrys closed (the 4 new lemmas were never sorrys — new genuine declarations).
- `Wightman_massGap_implies_OS_massGap`: re-confirmed honest `sorry` (gameable existential); attempt logged.
- `cpt_preserves_mass_gap`: re-confirmed honest `sorry` (charter Stone-bridge blocker); attempt logged.
- `.sorry-db` refreshed; open count steady at 20, total declarations +4 genuine.

## Session audit (22 dimensions)
- **Honesty:** no `True`/vacuous/conditional-form closes; 2 targets re-confirmed as honest `sorry`s
  (gameable existential + Stone-bridge blocker) rather than gamed. All 4 new lemmas non-vacuous.
- **Axiom cleanliness:** all 4 lemmas `[propext, Classical.choice, Quot.sound]` only; zero `sorryAx`
  (verified via temporary `#print axioms`, then reverted).
- **Build:** two clean full builds (8605 jobs each, all linting passed); targeted builds per lemma.
- **Guards:** `assert_no_sorry` added for each of the 4 new declarations.
- **Statement verification:** both fresh QFT targets conclusion-probed before pricing (hb 349).
- **Effort protocol:** attempts logged for the two blocked targets with named referents (no silent sorry).
- **Regime fidelity:** PROOF regime honoured — genuine math, charter build-queue #1 redirect (no padding).
- **Emission:** strategy/insight/attempt/proved/pattern/connection/explain events emitted throughout.

## Files modified
- `PhysProof/Analysis/UnboundedOperator/Spectrum.lean` — 3 new theorems + 3 guards (commit `10ea85514`).
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — `proj_commute` + guard (commit `a9eff4375`).
- `.sorry-db` — refreshed.
- `JOURNAL/session-655.md`, `JOURNAL/session-655.svg` — this journal + session art.

## Activity log highlights
- Probed both fresh QFT-axiom targets dead (gameable existential + missing Stone bridge); no fraud close.
- Redirected dry attackable pool → charter build-queue #1 (unbounded-operator spectral theorem).
- 4 parallel read-only recon agents → ranked candidate list with proof sketches + Mathlib levers.
- Proved 4 genuine, axiom-clean Layer-1 lemmas; two clean full builds; two atomic commits.
- Emitted strategy/insight/attempt/proved/pattern/connection/explain events throughout.
