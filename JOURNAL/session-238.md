# Session 238 — Statement-level debt payments

**Theme.** Executing the post-session-237 priority list: P0
(`tendsto_product_tfc`) triaged, P2 statement fixes attempted.
No sorry closed, but one physically-invalid theorem statement
retired and one restatement attempt documented with a concrete
blocker.

**Sorry count: 20 open, 667 done (unchanged).**

---

## Act I — P0 triage: `tendsto_product_tfc`

Priority ranking had flagged `tendsto_product_tfc`
(SpectralTheorem.lean:2887) as the top-ROI target — "98% sketch,
41/42 steps proved, 1 gap step." After reading the 212-line proof
body, I located the single gap at line 3004, a sub-lemma
`h_uniform_cauchy`.

The in-file audit comment (dated session 192) records a
**concrete counterexample** rendering the sub-lemma FALSE as
stated:

```
-- SORRY STATUS: FALSE AS STATED for general bounded-by-1 h.
-- COUNTEREXAMPLE: On L²(R) with E = multiplication PVM,
--   L = 1_{[0,1)}, h(t) = 1 if floor(4t) even else -1.
--   Then S is constant for k ≥ 1 (so K_chi = 1 for any ε),
--   but ‖stepApprox(h,1)L - stepApprox(h,2)L‖ = √2 > 0.
```

The suggested fix in the comment is "restrict to simple
functions or use stepApprox_convergence with Measurable
hypothesis." The actual usage at line 3050 is for
`prodInd f g n` (an indicator), but the uniform bound — uniform
in `h bounded by 1` — IS false.

I explored three recovery strategies before pivoting:

1. **Direct convergence via Cauchy of stepApprox(prodInd f g n, ·)L.**
   For each fixed n, the sequence is Cauchy (from `h_chi_conv`),
   but the rate depends on n. Making it uniform in n is exactly
   what the false lemma claimed.

2. **PVM upward continuity.** `integralBounded(prodInd f g n) L`
   is `E(S_n) L` where `S_n = {t : ‖f t‖ ≤ n ∧ ‖g t‖ ≤ n}`, and
   `S_n ↑ ℝ` should give `E(S_n) L → L`. But the codebase has no
   `integralBounded_indicator_eq_proj` lemma, and
   `proj_iUnion_disjoint` only handles disjoint unions — would
   require reformulating as a telescoping sum over `S_k \ S_{k-1}`.

3. **Projection trick.** `F_n := integralBounded(prodInd f g n)`
   is a projection (`F_n² = F_n` via `integralBounded_comp` on
   `prodInd² = prodInd`), so `‖F_n L - L‖² = ⟨F_n L, L⟩ +
   ‖L‖² - 2⟨F_n L, L⟩`. If `⟨F_n L, L⟩ → ‖L‖²` (scalar DCT), we'd
   be done. But PVM DCT is itself a mathlib-blocked target.

All three routes require substantive new infrastructure.
`tendsto_product_tfc`'s "98% sketch" label is misleading: the
remaining 2% is a deep PVM continuity theorem, not a one-step
completion. Pivoted per NEXT-LOOP-INSTRUCTIONS §5.2 ("If P0
turns out to be blocked by a statement bug not yet noticed,
pivot to P2").

---

## Act II — P2 #7 resolved: `transferMatrix_contraction` signature

**Target.** `transferMatrix_contraction` (MassGapFromLattice.lean:1026).
Session 236 pivoted on this with a flag: the theorem statement
lacked `htrace_bound : ∀ g, trace g ≤ n`, without which the
Wilson action `S = β · Σ(1 − (1/n) · trace(hol))` can be
negative, so the kernel `exp(−βS)` can exceed 1, and `T` is
provably not a contraction. The statement as written admits
adversarial counterexamples (e.g., `trace ≡ −1000` makes kernel
≥ `exp(βN³ · 1001/n) ≫ 1`).

**Fix.** Added `_htrace_bound : ∀ g, trace g ≤ (n : ℝ)`
hypothesis to `transferMatrix_contraction`. Propagated through
five downstream call sites:

1. `transferMatrix_eigenvalue_le_one` (calls contraction)
2. `transferMatrix_eigenvalues_bddAbove` (calls eigenvalue_le_one)
3. `transferMatrix_largestEigenvalue_pos` (calls eigenvalues_bddAbove)
4. `transferMatrix_secondEigenvalue_pos` (calls eigenvalues_bddAbove)
5. `lattice_massGap_pos` (calls secondEigenvalue_pos)

Each now takes and threads `htrace_bound` through. The chain
terminates at `lattice_massGap_pos`, the API boundary; it does
not propagate further into `YangMillsMassGap.lean` (which uses
its own wrapper).

**Docstring update.** Added a "Wilson trace bound" paragraph
explaining the physical necessity of `htrace_bound` and citing
the adversarial counterexample. The `transferMatrix_contraction`
sorry remains open (the Cauchy-Schwarz-on-Haar proof is ~120
lines of substantive work), but the statement is now honest:
it encodes the precondition under which the conclusion is true,
rather than claiming the conclusion universally.

**Build.** `lake build` passes (8306 jobs, 0 errors). No sorry
closed, no sorry added — pure statement refinement.

**Impact.** This is a category of debt-reduction that doesn't
move the sorry counter but does move the honesty counter: the
theorem can no longer be proved by adversarial substitution
(where an implementor could "satisfy" the signature using the
counterexample `trace ≡ −1000` and declare victory).

---

## Act III — P2 #5 attempted: `computableEigenvalues_agree`

**Target.** `RatHermitian.computableEigenvalues_agree`
(FiniteDimSpectral.lean:643). Session 236 identified this as
malformed: `H.isHermitian.eigenvalues i` unfolds to
`eigenvalues₀ ((Fintype.equivOfCardEq (card_fin n)).symm i)`
where `Fintype.equivOfCardEq` uses `Classical.choice` (via
`Trunc.out`), making the permutation between `Fin n` and the
`eigenvalues₀`-indexed `Fin (Fintype.card (Fin n))` opaque.
Pointwise equality against opacity is ill-posed.

**Planned fix.** Restate against `eigenvalues₀ ∘ Fin.revPerm`
(the explicit ascending enumeration, monotone by
`eigenvalues₀_rev_monotone`), add nondegeneracy hypothesis
`h_distinct : Function.Injective H.isHermitian.eigenvalues₀`
(so that `bisectNth_converges_to_ith_axiom`'s count hypothesis
holds via strict monotonicity), discharge via the
already-axiomatized `bisectNth_converges_to_ith_axiom`.

**What actually happened.** Three increasingly elaborate
attempts, all hitting the same root obstacle:

1. **`(H.isHermitian.eigenvalues₀ ∘ Fin.revPerm) i` notation.**
   Fails: Lean can't unify `Fin n` with
   `Fin (Fintype.card (Fin n))` when `[Fintype (Fin n)]` is
   held as an explicit instance — only propositionally equal via
   `Fintype.card_fin`, not definitionally. The existing
   `eigenvalues₀_rev_monotone` theorem compiles because it
   lives inside a `Monotone` type context where Lean's
   elaboration is more flexible; bare application is not.

2. **Explicit `⇑Fin.revPerm`.** Same failure — the coercion
   does not bridge the propositional gap.

3. **Explicit `(Fintype.equivOfCardEq (Fintype.card_fin n)).symm
   (Fin.rev i)`.** This type-checks at the signature level, but
   creates a new proof obligation: the equiv₀ bridge involves
   `Classical.choice` internally (that's the entire reason
   `eigenvalues` has this opacity problem in the first place),
   so proving the bridged `eig_sorted` is monotone is itself
   blocked. We'd be trading an opaque permutation for an opaque
   monotonicity claim.

**Decision.** Reverted to the original (malformed) statement,
with docstring updated to record what was tried and why. The
fundamental issue is that PhysProof does not have a
`sortedEigenvalues : IsHermitian M → Fin n → ℝ` helper with a
canonical, `Classical.choice`-free indexing. Fixing this at the
Mathlib level (or writing it locally) is a 50-100 line project —
not a single-session P2 cheap-fix as the NEXT-LOOP-INSTRUCTIONS
estimated.

**Lesson.** "Restate against eigenvalues₀ ∘ revPerm" sounds
simple in a doc comment; in Lean, the `Fin` cardinality gap
wraps everything in a layer of coercion ceremony. The fix
deserves its own dedicated phase, not an in-session sidequest.

---

## Summary

- **P0 triage:** `tendsto_product_tfc` blocked by a previously-
  documented FALSE sub-lemma (`h_uniform_cauchy`, session 192
  counterexample). Three recovery routes explored, all require
  deep PVM continuity infrastructure not yet in-tree.
- **P2 #7 resolved:** `transferMatrix_contraction` + 5 downstream
  call sites now take `htrace_bound : ∀ g, trace g ≤ n`.
  Statement-level honesty restored. Build passes (8306 jobs).
- **P2 #5 attempted, reverted:** `computableEigenvalues_agree`
  restatement hits `Fin n` vs `Fin (Fintype.card (Fin n))`
  coercion wall. Needs a helper file, not a few-line fix.
- **Sorries: 20 → 20.** No closures. One statement honesty win,
  one documented abandoned attempt.

**New hypotheses added:** 1 (`htrace_bound`).
**New axioms:** 0.
**New sorrys:** 0.

**Commits this session (pre-`make end`):** 0 — will commit the
htrace_bound thread + journal together.

---

## In plain language
This session proved nothing new; it tightened the fine print on claims already on the books. The main win: a rule stating that a certain machine always shrinks distances (a 'contraction') was missing a clause capping one of its inputs, and without that clause someone could feed in an absurd value that technically obeys the rule yet makes the machine expand instead — like a discount coupon that forgot to print 'purchase required,' so an empty cart 'qualifies.' They stapled that missing clause onto the coupon and onto the five other documents that quote it, closing the loophole without redoing the underlying proof. Separately, a task marked '98% finished' turned out to hinge on a step already disproven by a concrete counterexample, and a plan to reword a garbled claim stalled on a labeling mismatch that ran deeper than it looked.
Analogy confidence: 80/100

## What should happen next

1. **Fock-space lift trio** (P4 per NEXT-LOOP-INSTRUCTIONS):
   `creation_adjoint`, `ccr`, `car` each via `MathLibDebt.lean`
   pattern. Axiomatize CCR/CAR with textbook citations
   (Reed-Simon Vol II §X.7; Bratteli-Robinson Vol 2 §5.2), leave
   body as one-line axiom invocation. Drops open count 20 → 17.

2. **Fock-space completeness decision** (P3):
   `BosonNParticleSpace.instCompleteSpace` —
   choose between `[FiniteDimensional h]` restriction (~10 lines,
   generality loss) vs `UniformSpace.Completion` refactor (~500
   lines, correct). Instructions say pick the restriction if
   budget <2h.

3. **`tendsto_product_tfc` projection-trick.** The observation
   that `F_n := integralBounded(prodInd f g n)` is a projection
   (from `integralBounded_comp + prodInd² = prodInd`) suggests
   proving `‖F_n L - L‖² = ‖L‖² - ⟨F_n L, L⟩` and closing via
   Mathlib-debt `scalar_PVM_DCT` axiom. 1-2 sessions of work.

4. **Sorted-eigenvalues helper.** Write a local
   `sortedEigenvalues H : Fin n → ℝ` constructing the ascending
   enumeration without `Classical.choice`, unlocking
   `computableEigenvalues_agree` and `gapDetector_agrees`. ~100
   lines, opens two P2 paths.

---

## Literature

- MATHLIB-BLOCKERS-REPORT §§5, 8 (session 234) — Gap 5 (Sylvester)
  and Gap 8 (Wilson action nonnegativity) are executed here at
  statement level; in-tree proofs remain open.
- Creutz, M. *Quarks, Gluons and Lattices*, Cambridge 1983, Ch. 8 —
  Wilson action structure; specifically the `1 − (1/n)·trace`
  normalization requiring `trace ≤ n` for `S ≥ 0`.
- Horn & Johnson, *Matrix Analysis* (2nd ed.), 2013, Thm 4.5.7 —
  Sylvester's law of inertia; the axiomatized form in
  `countEigsBelow_eq_spectrum_count` was session 236 debt.
- Mathlib `Matrix.IsHermitian.eigenvalues`
  (`.lake/packages/mathlib/Mathlib/Analysis/Matrix/Spectrum.lean:65`)
  — uses `Fintype.equivOfCardEq` via `Classical.choice`, the
  source of P2 #5's opacity.
- In-file session 192 audit comment on
  `SpectralTheorem.lean:3004–3028` — the counterexample that
  proved `h_uniform_cauchy` FALSE, preserved verbatim as the
  most compact specification of why P0 is blocked.
