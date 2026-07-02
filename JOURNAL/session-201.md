# Session 201 — 2026-04-14 — Iteration 2: Mapping the Blockers

## Goal
Iteration 2 of the autonomous overnight loop. Use the bridge lemmas
session 200 produced (`PVMMeasureIntegration.lean`, indicator + simpleFun
base cases) to attempt the two PVM-integration sorrys that converged on
that gap, plus a third unrelated target (`son_simple` in SOConnectivity)
on the side. Three parallel worktree agents.

**Outcome:** Zero sorrys closed. Three commits, all annotation/audit
enrichments. **The night's most valuable finding is that
`scalarMeasure_eq_of_bounded_integrals_agree` has a SECOND blocker
session 200 missed**: PVM axioms don't force uniqueness on non-measurable
sets, so two PVMs can match on every Borel set and still differ on
non-Borel sets — yet the goal quantifies over `Set ℝ`. Session 098 was
partially right; session 200 was partially wrong. Three fix options
documented inline.

## What we proved
Nothing new. This iteration's value is in clearing fog, not in closing
sorrys.

## What we advanced

- **`weighted_stepFun_L2_convergence`** (PVMIntegration.lean:1886) —
  4th attempt audit. Agent F merged the session 200 bridge file into
  its worktree and confirmed that the bridge lemmas are *necessary
  but not sufficient*. Three sub-identities still missing:
  1. **Riemann sum → lintegral identity** (`lintegral_stepFun_eq_sum_scalarPVM`,
     ~30 lines, concrete next step using `lintegral_simpleFun_scalarPVMMeasure`
     plus `ENNReal.ofReal` bookkeeping).
  2. **Left-endpoint vs pointwise refinement** — the step function
     evaluated at level-m left endpoints is NOT pointwise `|f(t) - fₙ(t)|²`;
     needs an `m → ∞` refinement argument before DCT applies.
  3. **`stepFun f n → f` μ_y-a.e.** via `Besicovitch.vitaliFamily` (works
     for any locally finite Borel measure on ℝ) or
     `Submartingale.ae_tendsto_limitProcess`.
  Target Mathlib endpoint: `tendsto_lintegral_of_dominated_convergence`
  in `Mathlib/MeasureTheory/Integral/Lebesgue/DominatedConvergence.lean:46`.
  Commit `7f1e8af0`.

- **`son_simple`** (SOConnectivity.lean:3126) — confirmed mathlib-blocker.
  Mathlib v4.30 has zero hits for `SpecialOrthogonalGroup` (the
  PhysProof subtype), so the bridge from this group to Mathlib's
  Lie-theoretic infrastructure is missing entirely. Four pieces needed:
  (1) `so(n)` as a `LieSubalgebra` of matrices, (2) `LieAlgebra.IsSimple`
  for `so(n)` via `B_k`/`D_k` root-system instantiation, (3) `exp : so(n)
  → SO(n)` surjectivity for compact connected matrix groups, (4)
  closed-normal-subgroup ↔ Lie-ideal correspondence. Sibling lemmas
  `psu_simple` and `sun_simple` (and `sun_center_finite`) reclassified
  to mathlib-blocker in `.sorry-db` — they all share the same upstream
  gap. Commit `3800ad5c`.

- **`scalarMeasure_eq_of_bounded_integrals_agree`** (SpectralTheorem.lean,
  line 2018) — non-measurable-S blocker discovered. Session 098 had
  marked this "NOT PROVABLE from h_agree alone", session 117 fixed
  blocker (1) (the integer-vs-dyadic obstruction) silently, session 200
  spotted that and rewrote the docstring to say "actually provable via
  bridge lemma". Session 201 agent E went looking for the proof and
  found that the hypothesis `h_agree : ∀ S, ∫ stepApprox … = ∫ stepApprox …`
  only ranges over Borel-measurable arguments via `stepApprox`, but the
  goal is `∀ S : Set ℝ, ⟨x, E₁(S)x⟩ = ⟨x, E₂(S)x⟩` over arbitrary
  (possibly non-measurable) S. Two PVMs can match on every Borel set
  and still differ on non-Borel sets. The PVM axioms (`proj_empty/univ
  /inter/iUnion_disjoint`) do not force regularity. Three concrete fix
  options now in the docstring:
  - **(a)** Add a `proj_borel_regular` field to `ProjectionValuedMeasure`,
    forcing `proj` to be determined by its values on Borel sets via outer
    regularity. Cleanest, but changes the structure (downstream rebuild
    cost).
  - **(b)** Restrict `spectralMeasure_unique` to a Borel quotient. The
    sibling sorry `bounded_integrals_agree_of_represents` (line 1957)
    shares the same gap and would also relax accordingly.
  - **(c)** Per-use-site factoring: every concrete PVM in PhysProof goes
    through `stepApprox`'s dyadic Borel intervals by construction, so
    in practice there is no non-Borel `S` to worry about. But this is
    a property of *uses*, not of the *type*, so the universal
    quantification in the theorem statement is genuinely too strong.
  Commit `860c5b34`. Both Agent E (this session) and the docstring are
  now honest about the two-blocker structure.

## What worked

- **Cherry-pick + worktree force-remove + sorry-db tag** is the right
  cleanup pattern. Session 201 ran it three times without incident.
- **The dashboard live feed received agent emit events in real time.**
  Agents G and F both emitted `stuck` events that landed within seconds
  of being generated, including the Mathlib-blocker classification with
  full reasoning. Visible reasoning shipped to viewers.
- **Iteration 1's bridge lemmas, even with iteration 2 unable to close
  any downstream sorry, are not wasted.** They're the foundation a
  future agent or Mathlib upgrade will compose on. The lemma chain
  `lintegral_indicator_one → lintegral_indicator_scalarPVMMeasure →
  lintegral_simpleFun_scalarPVMMeasure` is now sorry-free permanent
  infrastructure. The next iteration's `lintegral_stepFun_eq_sum_scalarPVM`
  (~30 lines, concretely scoped) builds on it.

## What didn't work

- **Single-agent attempts on multi-blocker targets.** All three agents
  in iteration 2 hit blockers that needed *more than one* piece of
  missing infrastructure to clear. The "1 sorry, 1 helper, 1 commit"
  pattern that worked through sessions 1-180 doesn't apply to the
  current frontier — the remaining sorrys are interlocked.
- **Worktree cold-build cost.** Agent F couldn't build the next helper
  because the worktree's `.lake` was empty and a cold build of 2467
  packages would have eaten the entire 15-min budget. **Agent E
  discovered an optimization**: symlink `.lake/packages/*/lake/build`
  from main into the worktree, copy `.lake/build/{lib,ir}` from main,
  turning 30-min cold builds into <60s incrementals. Should be wired
  into `scripts/setup-worktree.sh` — that one fix would unlock helper
  builds in worktrees and let future iteration agents actually compose
  new lemmas.
- **Triage scoring undercounts mathlib-blocker risk.** The contagion
  priority ranker still puts `transferMatrix_secondEigenvalue_pos` at
  rank #4 and `son_simple` reachable, even though both are tagged
  `mathlib-blocker` in `.sorry-db`. Need a triage/priority-ranker pass
  to deweight or filter out `mathlib-blocker`-tagged targets unless
  the iteration is explicitly building Mathlib infrastructure.

## Formalization insights

- **The "stale negative classification" pattern can also stale a positive
  classification.** Session 200's revision of session 098's "NOT PROVABLE"
  was correct in identifying that the dyadic refactor removed the integer
  obstruction. But session 200 then over-corrected by reclassifying the
  whole sorry as "missing infrastructure (bridge lemma)" — when in fact
  there are TWO independent blockers and the bridge lemma only addresses
  one. The lesson: when a docstring says "blocked by X", the claim is
  one direction; "no longer blocked by X" doesn't mean "no longer
  blocked". Each iteration has to re-verify the full obligation, not
  just the previously-named obstruction.
- **PVM uniqueness vs measure uniqueness is subtle in formal mathematics.**
  In informal math, "two PVMs that integrate the same way against
  bounded measurable functions must be equal" is taken for granted via
  the Riesz-Markov-Kakutani uniqueness. In Lean, the structure
  `ProjectionValuedMeasure` has a `proj` field of type `Set ℝ →
  Subtype IsOrthogonalProjection`, which by axiom-listing only constrains
  the projection's behavior on certain set operations — there is
  nothing forcing `proj` to factor through `BorelSpace ℝ`. So two
  inhabitants of the structure can agree on every measurable input
  and still differ on the non-measurable ones. The fix is a regularity
  condition on the structure itself.
- **One sorry can have N independent blockers.** When session 098 said
  "not provable", they meant it after seeing one obstruction; that
  shouldn't be read as "this is the only obstruction". Likewise when
  session 200 said "now provable", that meant after removing one
  obstruction. The honest framing is "blockers known so far: A, B, C"
  with explicit acknowledgement that more may exist. Session 201's
  docstring revision of `scalarMeasure_eq_of_bounded_integrals_agree`
  uses this format.

## Literature

- **Reed & Simon**, *Methods of Modern Mathematical Physics, Vol. I*
  (1972), §IV.5 (Riesz-Markov representation). The standard informal argument
  for PVM uniqueness goes through Riesz-Markov: a positive linear
  functional on `C_c(ℝ)` extends uniquely to a Borel-regular measure.
  In Lean we'd want `MeasureTheory.Measure.regular_iff_outer_measure_eq`
  or similar — but for PVMs the analogous statement requires either a
  regularity field on the structure or a quotient in the uniqueness
  theorem.
- **Folland**, *Real Analysis*, 2nd ed., Thm 7.8 (Riesz representation
  for `C_c(X)`). The exact theorem the PVM uniqueness argument is
  trying to mimic.
- **Hall**, *Lie Groups, Lie Algebras, and Representations*, 2nd ed.,
  §3.4 (simple Lie groups). For `son_simple`, the proof uses
  Corollary 3.47: "every closed connected normal subgroup of a
  connected matrix Lie group corresponds to a closed Lie ideal." The
  ideal correspondence is what's missing in Mathlib for matrix groups.

## Sorry status changes

- Open sorrys: 81 → 81 (no closure)
- `psu_simple`: → `mathlib-blocker`
- `sun_simple`: → `mathlib-blocker`
- `son_simple`: → `mathlib-blocker`
- `sun_center_finite`: → `mathlib-blocker`
- `scalarMeasure_eq_of_bounded_integrals_agree`: triage notes now
  document TWO blockers (bridge lemma + non-measurable S)
- `weighted_stepFun_L2_convergence`: NOTE updated with the 3-step
  refinement plan

## Commits (in order)

1. `7f1e8af0` — session 201 iter2: weighted_stepFun_L2_convergence
   audit with session-200 bridge. Agent F. NOTE-only.
2. `3800ad5c` — Session 201: annotate son_simple as mathlib-blocker.
   Agent G + main. 14 lines of `BLOCKER:` documentation.
3. `860c5b34` — session 201: confirm non-measurable S gap in
   scalarMeasure_eq sorry. Agent E. 36-line docstring with three
   concrete fix options for blocker (2).

## In plain language
This session repaired nothing; its worth was re-inspecting a claim everyone thought was one fix away from done, and finding a second broken part nobody had checked. The claim was that two measuring schemes which give the same reading on every neatly-shaped region must be identical everywhere. But the rulebook only pins down how the schemes behave on tidy regions, so two schemes can match on every well-behaved shape and still disagree on infinitely jagged ones — like two rulers that report the same length for any straight object yet diverge on a fractal edge. The takeaway: calling one obstacle 'removed' does not mean the road is clear, because a single stuck claim can hide several independent broken pieces, and each pass has to re-check the whole requirement rather than just the last-named flaw.
Analogy confidence: 80/100

## What should happen next

1. **Build `lintegral_stepFun_eq_sum_scalarPVM` as a 30-line helper**
   in `PVMMeasureIntegration.lean`. Agent F flagged it as the right
   architectural unit. With the worktree build optimization (symlink
   trick from agent E), this is now actually feasible in a 15-min
   agent budget.
2. **Try a different sorry cluster.** The PVM/spectral cluster is
   blocked on multiple infrastructure problems. The Lie-group cluster
   is mathlib-blocked. What about computability (`FiniteDimSpectral.lean`,
   `BootstrapEnergy.lean`)? Or `NeuralVerification.lean` (the universal
   approximation theorem path)? Or `Reconstruction.lean` (OS↔Wightman)?
3. **Apply the worktree symlink optimization to setup-worktree.sh**
   before the next batch — single highest-leverage infra fix discovered
   tonight.

## Reference

```
Session: 201 (iteration 2 of overnight loop)
Duration: ~46 min
Budget: 41% used, 122m remaining in 5h window
Agents spawned: 3 (E, F, G)
Proofs: 0 sorrys closed
Commits: 3 (all annotation/audit)
Targets reclassified: 4 (Lie-group cluster → mathlib-blocker)
Discoveries: 2 (non-measurable-S gap on scalarMeasure_eq;
              worktree symlink optimization for cold builds)
```
