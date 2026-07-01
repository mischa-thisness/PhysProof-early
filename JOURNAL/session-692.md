# Session 692 — 2026-06-23

> One session after the CHSH `2√2` ceiling fell, its three-qubit sibling
> followed — and went one step further. `‖M‖ = 4` for the Mermin operator is
> now a kernel-checked, axiom-clean operator-norm *equality*, not merely the
> `≤ 4` inequality CHSH settled for. The reason is structural: CHSH landed only
> its upper bound because the maximal eigenvector of `C²` was unbuilt; Mermin's
> maximal eigenvector — the GHZ state — was already in the tree since s686
> (`mermin_ghz_value : M|GHZ⟩ = 4|GHZ⟩`). So the saturation lower bound came for
> free, and the quantum Mermin ceiling is proven *exactly*. Wired into the
> validation node as `mermin_ceiling_matches_derived`.

## Goal

The standing task was "derive experimental validators" — the
validation-derivation program (`META/derive-all-validation-physics-roadmap-2026-06-18.md`),
which replaces asserted `Validation/` bounds with first-principles derivations.
Eight passes had harvested the clean single-session wins; the s691 briefing
named two concrete carry-forward moves: (1) recon the **Mermin `‖M‖ ≤ 4`**
sibling holdout — is the abstract ceiling built, or only the eigenvalue? — and
(2) **re-price** the two remaining "multi-session" labels (MT-from-Robertson,
Casimir π²/240), since CHSH's "multi-session" label had turned out stale.

The 12 open sorrys remain charter-blocked or permanent-by-design; the honest
frontier is construction in the validation-derivation vein, not the sorry-db.

## What we proved

Three new theorems in `Physics/Quantum/MerminGHZ.lean` (+ four `IsSelfAdjoint`
helpers) and one cross-reference in `Validation/QuantumInfo/MerminGHZTest.lean`,
all axiom-clean (`[propext, Classical.choice, Quot.sound]`), full build 8620:

- **`norm_merminOp_le_four : ‖M‖ ≤ 4`** — the quantum Mermin ceiling, proven as a triangle inequality over four self-adjoint involutions each of operator norm `≤ 1` (`Tsirelson.norm_selfAdjoint_involution_le_one`), so `M = XYY + YXY + YYX − XXX` is bounded by `1+1+1+1 = 4`.
- **`four_le_norm_merminOp : 4 ≤ ‖M‖`** — the saturation lower bound, the piece CHSH could not supply, proven by applying `Matrix.l2_opNorm_mulVec` at the GHZ eigenvector and cancelling `‖GHZ‖ > 0` to extract `4 ≤ ‖M‖` from `M|GHZ⟩ = 4|GHZ⟩`.
- **`norm_merminOp_eq_four : ‖M‖ = 4`** — the exact quantum maximum, `le_antisymm` of the upper and lower bounds; strictly stronger than the CHSH ceiling, which is an inequality only.
- **`mermin_ceiling_matches_derived`** (test file) — locks the benchmark's `[0,4]` upper endpoint to the operator norm `‖M‖`, strengthening the eigenvalue cross-reference `mermin_quantum_value_matches_derived` from "GHZ attains 4" to "4 is the maximum over all states".

Also re-priced the two remaining multi-session labels (pass-9 entry in the
roadmap) and recorded one re-label (Casimir's ζ-seed is now an S-tier wire).

## How it was built

Recon first (read-only Workflow, 3 parallel agents): one nailed the exact
Mathlib L2-operator-norm incantation; two re-priced MT and Casimir. The agent
confirmed the abstract Mermin ceiling does **not** exist in `TsirelsonBound.lean`
— but, unlike CHSH, it isn't needed: the Mermin quantum ceiling *is* `4`, which
is exactly the trivial triangle bound on four norm-1 operators (no
sum-of-squares trick required to beat it down). So the whole ceiling is just
`norm_selfAdjoint_involution_le_one` + triangle inequality.

The `IsSelfAdjoint` helpers replicate `PauliCHSH.lean`'s pattern, but with **two**
`conjTranspose_kronecker` rewrites per term (`⊗ₖ` is left-associative, so
`σX ⊗ₖ σY ⊗ₖ σY = (σX ⊗ₖ σY) ⊗ₖ σY`). The saturation went through after one
correction: the L2-op-norm lemma wraps its LHS in `(EuclideanSpace.equiv _ _).symm`,
not `WithLp.equiv`, so the first `rw` missed; a single `simp only [mermin_ghz_value,
map_smul, norm_smul, Complex.norm_ofNat, PiLp.coe_symm_continuousLinearEquiv]`
normalized everything. Build is the oracle — caught it in one iteration.

## What worked

- **Recon-before-build paid for itself.** The agent's verified tactic block for
  the saturation (checked against `permMatrix_l2_opNorm_eq` in Mathlib's
  `Permutation.lean`) meant the fragile `WithLp`-coercion plumbing was a
  one-iteration fix, not a multi-hour fight.
- **Reusing the in-house abstraction.** `norm_selfAdjoint_involution_le_one`
  (built in `TsirelsonBound.lean` for CHSH) instantiated verbatim on the Mermin
  terms — the same C\*-norm-1 fact serves both ceilings.
- **The eigenvector dividend.** `mermin_ghz_value` (built s686 for the *value*
  derivation) turned out to also be the saturation witness — a result built for
  one purpose paid a second dividend.

## Difficulty calibration

The roadmap's difficulty signal stays uninformative on this substrate; what
governed the work was the recon verdict, not the ranker. Per-declaration:

- `norm_merminOp_le_four`: rated easy, actually easy — direct triangle + reuse of `norm_selfAdjoint_involution_le_one`; compiled first try.
- `four_le_norm_merminOp`: rated medium (the "fiddly" saturation), actually medium — one iteration, because the L2-op-norm lemma wraps its LHS in `EuclideanSpace.equiv.symm` not `WithLp.equiv`, so the first `rw` missed and a `simp only` fixed it.
- `norm_merminOp_eq_four`: rated trivial, actually trivial — pure `le_antisymm` of the two bounds, no surprises.

## Proof patterns discovered

- **Saturation from an eigenpair.** An operator-norm *lower* bound `λ ≤ ‖A‖` from a single eigenpair `A *ᵥ v = λ • v`, `v ≠ 0` is `Matrix.l2_opNorm_mulVec` at `WithLp.toLp 2 v`, then `norm_smul` + `Complex.norm_ofNat`, then cancel `‖v‖ > 0` with `le_of_mul_le_mul_right`.
- **The `WithLp`-structure coercion gotcha.** `EuclideanSpace ℂ ι` is a `WithLp` *structure*, not a type synonym, so you must feed `WithLp.toLp 2 v` explicitly and let `PiLp.coe_symm_continuousLinearEquiv` (rfl-simp) normalize the lemma's `(EuclideanSpace.equiv _ _).symm`-wrapped LHS — one `simp only` does it.
- **Trivial-bound ceilings need no sum-of-squares.** When a multi-operator sum's quantum ceiling equals its triangle bound (Mermin's `4`), the whole ceiling is triangle + per-term norm-1; CHSH is the *harder* case where SOS beats `4` down to `2√2`, Mermin the easier one despite higher arity.

## Formalization insights

- `IsHermitian` proofs trigger the `linter.style.show` warning when `show`
  unfolds the def; `change Aᴴ = A` is the clean form.
- A new heavy import (`Mathlib.Analysis.CStarAlgebra.Matrix`) can shift simp
  normal forms enough to surface pre-existing `unusedSimpArgs` warnings on
  untouched theorems — left alone (not this session's code; chasing them is
  scope creep and breakage risk).

## Validation

`mermin_ceiling_matches_derived` ties the operator norm to the benchmark literal
`mermin_ghz_qm_ideal.value = 4`. Falsifiability confirmed: flipping the literal
`4 → 3` breaks the build (the lock's `(3:ℝ) = 4` `norm_num` fails → unsolved
goal), proving it load-bearing, not decorative. The Pan et al. (2000) `M = 2.83`
measurement is now validated against a `[0,4]` interval whose upper endpoint is
a kernel-checked operator norm.

## In plain language
Picture four people pulling on the same rope, each able to pull with a strength of at most 1. No matter how they coordinate, their combined pull can never top 4 — that "the team total can't beat the sum of each person's cap" step is the triangle inequality. This session proved not only that 4 is an unbeatable ceiling but that it is actually reached: there is one special line-up (the GHZ arrangement) where all four pull in perfect unison and the total hits exactly 4, so the maximum strength of this combined "Mermin" tug is pinned to be precisely 4 — a sharper result than the earlier two-person (CHSH) case, where only the "can't exceed" half had been nailed down. A real lab measurement of about 2.83 then sits comfortably inside the proven 0-to-4 range.
Analogy confidence: 80/100

## How this connects to the mass gap

Indirect but real: the in-house nonlocality chain (Pauli → CHSH/Tsirelson →
Mermin/GHZ) is the bottom-up "It from Bit" pillar's operator substrate. Each
exact operator-algebra result (`‖C‖ = 2√2` upper, now `‖M‖ = 4` exact) is a
worked example of the constructive-operator-norm machinery the top-down
Yang-Mills program needs (spectral bounds on concrete operators). The Mermin
saturation in particular exercises the L2-operator-norm ↔ `EuclideanSpace`
bridge that recurs wherever a finite-dimensional operator norm must be computed.

## Sorry status changes

None. These are net-new axiom-clean theorems (construction), not sorry
closures — the headline stays `open 12 / done 679`. This is the known
"construction-as-work vs. a count that can't see it" tension (heartbeat 392):
the done-count measures debt *repaid*, and net-new theorems do not repay debt.
Five `assert_no_sorry` guards added (the new declarations).

## Session audit

- **Honesty:** the result is an operator-norm *equality* and is stated as such; no `True`/vacuous/conditional softening. Falsifiability of the validation lock was actively tested (flip `4→3`, build breaks). Axiom-cleanliness verified by `#print axioms`, not by eye.
- **Scope discipline:** the LHV ceiling `M ≤ 2` was deliberately *not* touched (different mathematical structure — a classical combinatorial bound, not an operator norm); flagged for next session rather than half-derived. Pre-existing lint warnings on untouched theorems were left alone.
- **Count vs. work:** headline stays `open 12 / done 679` — net-new construction does not move the debt-meter (heartbeat 392). Recorded honestly rather than gamed.
- **Re-pricing integrity:** both "multi-session" labels were checked and *kept* (not forced into reachability); only Casimir's ζ-seed sub-piece was honestly re-labeled S-tier.

## Literature

The Mermin three-particle inequality (Mermin, PRL 65, 1838, 1990) gives the
local-realistic bound `|M| ≤ 2` against the quantum GHZ value `4`; the GHZ state
itself is Greenberger–Horne–Zeilinger (1989). The operator-norm content proven
here — that `4` is the *maximal* value over all states, not just the GHZ value —
is exactly the subject of Siwei Li et al., *Tight upper bound for the maximal
expectation value of the Mermin operators* (arXiv:1710.10802, Quantum
Information Processing 18:230, 2019), which derives the maximal expectation of
the three-qubit Mermin operator analytically. The experimental anchor is Pan,
Bouwmeester, Daniell, Weinfurter & Zeilinger, Nature 403, 515 (2000), `M = 2.83
± 0.09`; recent loophole-free distributed-memory work has pushed Mermin
violations past 27σ, reaffirming the `2`-vs-`4` gap. The operator-norm method
mirrors Tsirelson/Cirel'son (1980) for the two-party `2√2` ceiling — the CHSH
sibling this result extends to three parties.

## What should happen next

- **The Mermin LHV ceiling `M ≤ 2` is still asserted** (`mermin_ghz_lhv_ceiling`).
  Unlike the quantum ceiling, this is a *classical* combinatorial bound over
  ±1 local-hidden-variable assignments — different structure, not an operator
  norm. A genuine (if modest) derivation: the max of `x₁y₂y₃ + y₁x₂y₃ + y₁y₂x₃ −
  x₁x₂x₃` over `{±1}⁸` is `2` (a finite `decide`/case analysis). Worth scoping.
- **The validation-derivation vein's clean one-session wins are now exhausted at
  the F2 ceiling level** (CHSH `≤`, Mermin `=`). The remaining named targets are
  genuine multi-session builds: the **general Ehrenfest brick** (toward
  MT-from-Robertson) and the **Casimir ζ-seed `ζ(-3) = -1/120`** then mode-sum.
  Re-pricing (this session) confirmed both labels honest — do not expect another
  stale-label collapse there.
- **Saturation of CHSH** (`‖C‖ = 2√2`) remains open — it needs the `+8`
  eigenvector of `C²`, the analogue of what GHZ supplied here. Now that the
  Mermin saturation pattern is worked out, the CHSH lower bound is a clear (if
  separate) follow-up: build the maximal eigenvector and apply the same
  `l2_opNorm_mulVec` move.

## Reference

- Files: `PhysProof/Physics/Quantum/MerminGHZ.lean` (+ ceiling/saturation
  section), `PhysProof/Validation/QuantumInfo/MerminGHZTest.lean`
  (`mermin_ceiling_matches_derived`), `META/derive-all-validation-physics-roadmap-2026-06-18.md`
  (pass-9 entry + re-pricing).
- Build: full `lake build` clean, 8620 jobs. New theorems axiom-clean
  (verified via `#print axioms`).
- Carry-forward source: s691 journal + briefing narrative (recon the Mermin
  sibling; re-price MT/Casimir).
