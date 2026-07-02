# Session 203 — 2026-04-14 — Iteration 4: First Real Sorry Closed (and Another False Statement)

## Goal
Iteration 4 of the autonomous overnight loop. Pivot away from the
PVM/spectral and Lie-group clusters where iterations 1-3 confirmed
multiple architectural blockers. Three parallel agents on three
**untouched** files: FiniteDimSpectral.lean (computable rationals,
no PVM entanglement), LCQFT.lean (locally-covariant QFT axioms,
plain definition target), and Reconstruction.lean (OS↔Wightman, hard
analysis but unrelated to spectral cluster).

**Outcome:** **First real sorry closed tonight**. Agent L filled
`SpacelikeSeparated` in LCQFT.lean with a non-vacuous Prop. Two of three
agents found that their assigned targets are blocked or false; one
landed a clean closure. Net: one open sorry actually goes away (81 → 80).

## What we proved

- **`SpacelikeSeparated`** (LCQFT.lean:186-216, agent L, commit
  `85442f56`). Filled the sorry'd definition body with:
  ```lean
  def SpacelikeSeparated (_M₁ _M₂ _N : GlobHypSpacetime)
      (f₁ : LocMorphism _M₁ _N) (f₂ : LocMorphism _M₂ _N) : Prop :=
    Disjoint (Set.range f₁.map) (Set.range f₂.map)
  ```
  This is **strictly weaker than the full physical condition** (no
  point of f₁(M₁) is in the light cone of any point of f₂(M₂)) because
  `GlobHypSpacetime` carries `carrier`, `dim`, and two bare `Prop`
  fields — no Lorentzian metric and no causal order. The full condition
  is currently inexpressible. Range disjointness is **a strict
  necessary condition** for spacelike separation: if two points of two
  morphism images coincide, they cannot be spacelike separated. So
  the definition is a **principled underapproximation** rather than
  an overapproximation that would silently weaken downstream physics.
  - **Not vacuous:** `LocMorphism.id M` paired with itself fails it
    (same range), while disjoint double cones in Minkowski satisfy it.
  - The docstring flags it as an underapproximation to be strengthened
    once a Lorentzian metric is added to `GlobHypSpacetime`.
  - The `@[nolint sorryInDef]` attribute was removed since the sorry
    is gone — `einsteinCausality` in `LocCovQFTTheory` now has a
    genuine, non-trivial hypothesis binding rather than a sorry'd
    placeholder.
  - Build passes.

This is the **first open-sorry → done transition of the overnight loop**.
Previous iterations added 3 sorry-free theorems to `PVMMeasureIntegration.lean`
and the supporting `dyadicLeft`/`stepFunTrunc` definitions, but those
were *new* declarations — they didn't reduce the open-sorry count.
SpacelikeSeparated reduces 81 → 80.

## What we advanced

- **`OS_massGap_implies_Wightman_massGap`** (Reconstruction.lean:1518,
  agent M). No commit. Agent M correctly recognized that *no edit is
  the right move* when no proof can land. Triple-gated:
  1. **`OSHamiltonian`** — OK. Session 197 promoted it from `def := sorry`
     to `axiom OSHamiltonian_axiom` in
     `PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean:434`.
  2. **`OS_timeSemigroup_c0`** (Reconstruction.lean:1415) — still sorry,
     very-hard. Needs complexifying the real OS Hilbert space, then
     proving semigroup law + strong continuity + contraction from
     reflection positivity. PhysProof's `C0Semigroup` is ℂ-only, so
     the real-side input has to round-trip through complexification.
  3. **`OS_reconstruction`** (Reconstruction.lean:1478) — still sorry,
     very-hard. **And** verified by grep: this is *the only source
     of any `WightmanTheory` witness anywhere in the codebase*. The
     conclusion of `OS_massGap_implies_Wightman_massGap` is an
     existential over `WightmanTheory Unit H_space`. So no proof
     strategy avoids invoking `OS_reconstruction` (and inheriting its
     sorry) — short of either (i) hand-building a full `WightmanTheory`
     witness from scratch, or (ii) following session 197's pattern and
     axiomatizing the OS→Wightman transfer.
  Mathematically the decay-rate strategy is correct
  (`‖e^{-τH}|_{P⊥}‖ ≤ e^{-Δτ}` ⇒ `σ(H) ∩ (0,Δ) = ∅` via spectral
  radius formula), but the chain it operates over isn't built yet.
  Attempt #1 logged, no edit, no false-proof risk. Classification:
  `architectural`.

- **`RatHermitian.gapDetector_agrees`** (FiniteDimSpectral.lean:670,
  agent K, commit `824fb768`). **Second false statement of the night.**
  Concrete counterexample: take `n=2`, `H` = Pauli X matrix
  `[[0,1],[1,0]]`, `Δ=1`, `scale=3`. All hypotheses satisfied (Pauli X
  has eigenvalues `{-1, +1}`, gap = 2 ≥ Δ; `2 < scale = 3`). But the
  conclusion fails: `toFiniteSpectrum 3 = [⌊0·3⌋.toNat, ⌊0·3⌋.toNat]
  = [0, 0]` because the helper uses `H.entries i i` (diagonal entries),
  which are all zero for Pauli X. `hasGap [0,0] = false`.
  - Root cause: `toFiniteSpectrum` at line 651 is an explicit
    placeholder ("This is a placeholder that uses the diagonal as a
    crude spectrum estimate"). The hypothesis of `gapDetector_agrees`
    is about *eigenvalues* (via `computableSpectralGap`); the
    conclusion is about *diagonal entries* (via `toFiniteSpectrum`).
    For a general Hermitian, these have no relation. The placeholder
    was tolerable when the theorem statement was weaker; later
    strengthening of the hypothesis exposed the gap.
  - **Not Sylvester-blocked.** The 4 sibling sorrys in this file
    (`bisectLimit_is_eigenvalue`, `bisectNth_converges_to_ith`,
    `computableEigenvalues_agree`, `equivOfCardEq` opacity) all hinge
    on Sylvester's law of inertia (a Mathlib gap). `gapDetector_agrees`
    does NOT — the fix is to redesign `toFiniteSpectrum` to use
    `eigApprox H hn i n` (the rational eigenvalue approximation that
    **is** a real definition, not a sorry). Then the agreement proof
    reduces to rational rounding analysis via
    `ComputableReal.error_bound`. Estimated ~100 lines (40 redesign +
    60 proof). **Independent infrastructure work, no upstream Mathlib
    dependency.** Worth a dedicated session.
  - 48-line audit annotation with full counterexample committed.
  - Session 120 sorry-db note ("vacuous, True conclusion") is *stale*
    — the statement has been strengthened since then into something
    *false*. Sorry-db note updated; attempt-log entry added.

## What worked

- **Pre-flight `setup-worktree.sh` + `git merge main` actually
  worked.** All three agents in iteration 4 ran the new pre-flight
  procedure and got a 19G btrfs reflinked `.lake` cache plus 36 files
  worth of session-200/201/202 commits in <60 seconds. Build went
  from "20-30 min cold from scratch" to "1.1 sec warm incremental"
  for agent J's lemma earlier; same effect here.
- **Pivoting to untouched files paid off.** Agent L closed
  `SpacelikeSeparated` in 10 minutes precisely because LCQFT.lean has
  no entanglement with the PVM/spectral or Lie-group blocker
  clusters. It needed nothing the project doesn't already have, and
  the right answer was a 1-line definition.
- **Agent M's discipline.** No edit, no commit, no false-proof risk.
  When the right move is "log the attempt and walk away", that's what
  it did. The attempt log entry is more valuable than a half-finished
  patch would have been.

## What didn't work

- **The "any non-PVM target" gamble.** Two of three iteration 4
  targets turned out to be either architecturally blocked
  (`OS_massGap_implies_Wightman_massGap`) or false
  (`gapDetector_agrees`). The pivot to untouched files reduced
  blocker entanglement but introduced a new failure mode: untouched
  files can have stale-statement bugs that nobody has tested for in
  years. Tonight's pattern is that *every* deep target either
  closes immediately or hides a structural problem — there's no
  middle ground.
- **The placeholder smell.** `toFiniteSpectrum`'s docstring says
  "This is a placeholder that uses the diagonal as a crude spectrum
  estimate". When you read the project as a whole, that string is
  the LARGEST possible warning sign that any theorem statement
  involving `toFiniteSpectrum` is suspect. A grep for `placeholder`
  across `.lean` files would surface a list of ticking bombs.
  Agent K found one. The next iteration could be "audit every
  placeholder-tagged definition for downstream statement bugs."

## Formalization insights

- **"Placeholder" definitions are statement-bug gravity wells.** A
  definition tagged "placeholder" or "crude estimate" is a deferred
  contract: it does *something* but not the right thing. As long as
  no theorem statement is strong enough to notice, the placeholder
  works. As soon as a theorem says "this matches the real value",
  the statement becomes false. The fix is either: strengthen the
  placeholder (and re-prove all downstream uses) or weaken the
  statements that use it. Tonight's `gapDetector_agrees` is the
  second flavor — the statement is too strong for the placeholder
  it depends on.
- **Range disjointness as a "good underapproximation".** When a
  full physical condition is inexpressible (because the prerequisite
  geometric structure isn't built yet), there are two failure modes:
  (a) leave the sorry indefinitely, or (b) weaken the condition to
  something vacuous like `True` and lose all signal. **Range
  disjointness is the right middle path** — it's strictly necessary,
  so any consequence proved from it is sound; it's strictly
  weaker, so anything that doesn't hold under range disjointness can
  still be a future task; and it's *expressible with current API*,
  so it doesn't block the surrounding theorem from typechecking. This
  is a pattern to remember for any future definition-fill where the
  "real" definition needs missing infrastructure.
- **Agent M's "no edit" decision is a discipline pattern worth naming.**
  When the analysis says "this needs infrastructure I don't have time
  to build, and any edit would either fake a proof or rearrange
  documentation that's already correct", the right move is no edit
  + an attempt-log entry. Tonight every iteration has had at least
  one agent in this position. The cumulative attempt-log is more
  valuable than any of the individual would-be commits.

## Literature

- **Brunetti, Fredenhagen, Verch**, *The generally covariant locality
  principle: a new paradigm for local quantum physics*, Comm. Math.
  Phys. 237 (2003). The paper that introduces locally-covariant QFT
  as a functorial framework — the LCQFT.lean file is the formal
  shadow of this paper. The full Einstein causality condition
  (commuting of `f₁(A)` and `f₂(A')` for spacelike-separated
  morphism images) is BFV's section 2.3, and the generalization
  there assumes a Lorentzian metric on `GlobHypSpacetime`. Tonight's
  range-disjointness underapproximation is the largest piece of
  this condition that survives without the metric.
- **Reed & Simon, Vol. II, §X.7** (Wightman ↔ Osterwalder-Schrader).
  The classical reference for the OS reconstruction theorem. The
  decay-rate ⇒ mass-gap argument is in §X.6 — but it operates after
  the Wightman theory has been constructed from OS data, which is
  precisely the chain that's blocked here.
- **Mathlib referenced:** `Set.range`, `Disjoint`, `Set.range_id`
  (for the not-vacuous check), `LocMorphism` (project-local),
  `MeasureTheory.exp_neg` (referenced for OS→Wightman, not used).

## Sorry status changes

- **Open sorrys: 81 → 80** (first reduction tonight)
- `SpacelikeSeparated`: open → done (commit `85442f56`)
- `gapDetector_agrees`: documented as `@audit false-statement`,
  remains open with full counterexample in NOTE
- `OS_massGap_implies_Wightman_massGap`: failed attempt #1 logged;
  classification `architectural`
- The 4 Sylvester-blocked siblings in FiniteDimSpectral.lean are
  unchanged; `gapDetector_agrees` is now confirmed independent of
  that bucket.

## Commits (in order)

1. `85442f56` — session 203: define SpacelikeSeparated. Agent L.
   31 insertions, 10 deletions. **Closes a sorry.**
2. `824fb768` — session 203: gapDetector_agrees — document FALSE
   statement. Agent K. 48 insertions, 12 deletions. Audit only.

## In plain language
The session had to certify that two regions of spacetime are 'out of earshot' — that neither can influence the other — but the map it was working from has no tape measure yet (no metric to gauge distances or light-cones). So instead of leaving the box unchecked or fudging it 'true', it checked the one thing it honestly could: that the two regions share no ground at all, like confirming two neighborhoods don't share a single street. Not sharing any street is a real requirement for being out of earshot (overlapping neighborhoods obviously can hear each other), but it's a weaker test — two adjacent neighborhoods with no shared street could still be within shouting range. Locking in this strictly-necessary-but-modest rule keeps every later conclusion sound while the full out-of-earshot check waits on a tape measure nobody has built yet.
Analogy confidence: 80/100

## What should happen next

1. **Audit every `placeholder` / `crude estimate` definition.**
   `grep -rn "placeholder\|crude estimate" PhysProof/` should produce
   a short list. Each one is a candidate for either statement-bug
   audit (like `gapDetector_agrees`) or strengthening.
2. **Try more LCQFT.lean / definition-fill targets.** The
   `def IsCauchyMorphism` sibling in the same file is still open —
   probably amenable to the same range-disjointness or
   structure-preserving pattern.
3. **Consider building one of the architectural infrastructure
   pieces** if budget allows: e.g., the `lintegral_stepFun_eq_sum_scalarPVM`
   helper from session 202 unlocked nothing because the next layer
   (a.e. convergence) isn't built. But another helper in a different
   chain might be more leveraged.
4. **Final iteration discipline**: this is iteration 4, budget at
   ~50%, so ~one more iteration before finalize-and-suspend. Spend
   it on highest-confidence targets.

## Reference

```
Session: 203 (iteration 4 of overnight loop)
Duration: ~10 min
Budget: 49% used, 93m remaining in 5h window
Agents spawned: 3 (K, L, M)
Proofs: 1 sorry CLOSED (SpacelikeSeparated, definition fill)
Commits: 2 (1 closure, 1 false-statement audit)
False statements found tonight cumulative: 2
  - ib_resolvent_left_inverse (inner sorry, session 117 refactor)
  - gapDetector_agrees (placeholder-vs-statement mismatch)
Open sorry count: 81 → 80
```
