# Session 318 — 2026-04-24 — "the ladder's first rung"

## Goal

Execute carry-forward §5 from session 317: the *first natural commit*
on the FockSpace Reed-Simon Gram-permanent ladder — `bosonGramPerm_abs_le`,
estimated ~80 lines, self-contained inside `FockSpace.lean`. This is
ladder step 2 of 5 toward closing the two attackable open sorrys
(`creationComponent_bounded`, `annihilationComponent_bounded`). The
named gate has been triangulated to a single Reed-Simon computation
across sessions 314-317; this commit lays the first rung.

**Outcome:** 1 lemma proved (~37 lines), 1 commit, planning-doc updated
with status of the 5-step ladder. Open sorry count unchanged at 7
(structural progress, not closure). Build clean, full project: 8525 jobs.

## What we proved

- `bosonGramPerm_abs_le` (private lemma in `FockSpace.lean:485`) —
  `‖bosonGramPerm h f g‖ ≤ (n.factorial : ℝ) * (∏ i, ‖f i‖) * (∏ i, ‖g i‖)`.
  Proof by triangle inequality on the n! permutation summands,
  Cauchy-Schwarz per inner-product factor, permutation-reindexing
  the second product, and constant-bound sum collapse via
  `Finset.sum_const → Fintype.card_perm → Nat.factorial`. Five-line
  calc block per step. **37 lines total.**

The shape of the proof is the same Cauchy-Schwarz / norm-product /
sum-permutation pattern that prior FockSpace lemmas had built up in
small pieces; what was new this session was assembling them in one
named bound that the rest of the ladder will consume.

## What we advanced but didn't complete

The two attackable sorrys remain open. Closing either requires:

1. **Step 3** — `bosonSectorInner_le`, sesquilinear extension of step 2
   from pure tensors to the symmetric-power quotient. ~150 lines per
   the planning doc; this is the "hard part" because it has to lift
   the bound through `PiTensorProduct.induction_on` and then through
   `AddCon.induction_on` (the symmetric-power quotient).
2. **Step 4** — `annihilationComponent_bounded`, ~60 lines via step 3
   plus `annihilationFun_tprod` (private to FockSpace.lean).
3. **Step 5** — `creationComponent_bounded`, 0 lines: session 315's
   `creation_bounded_of_annihilation_bounded` lifts step 4 directly.

Step 1 (the n=0 base case) is independent of step 2 and could be done
in a separate iteration; it needs `symZeroToℂ_tprod` + `bosonZeroInner`
which are both private inside FockSpace.lean (so the lemma would also
need to live there as either private or public, depending on how
step 4 wants to consume it).

## What worked / what didn't

**Worked:**

- The `calc` form for `hSummand` made each intermediate equality readable.
  `norm_prod` + `Finset.prod_le_prod` + `Finset.prod_mul_distrib` +
  `Fintype.prod_equiv σ _ _ (fun _ => rfl)` is the exact tower the
  lemma needs.
- The constant-bound sum collapse: `rw [Finset.sum_const, Finset.card_univ,
  Fintype.card_perm, Fintype.card_fin, nsmul_eq_mul]; ring` — five
  rewrites in order, no goal-juggling needed.
- Coming in at ~37 lines vs. 80 estimated: the planning doc's estimate
  assumed manual permutation-reindex work; Mathlib's `Fintype.prod_equiv`
  consolidated that into one line. Calibration update: when an estimate
  has "mostly bookkeeping" as its rationale, Mathlib likely has a
  one-liner.

**Didn't (but didn't bite):**

- I almost wrote a proof using `IsAbsoluteValue.abv_prod`. ℂ has the
  modulus-as-absolute-value structure but `norm_prod` (in
  `Mathlib/Analysis/Normed/Ring/Basic.lean:757`) is the cleaner
  upstream API for `[SeminormedCommRing α]`, which ℂ is.

## Proof patterns discovered

**Permutation-sum / per-factor / reindex pattern.** When proving
`‖∑_σ ∏_i term(i, σ(i))‖ ≤ N! * (something independent of σ)`:

1. Triangle inequality on the σ-sum (`norm_sum_le`)
2. Bound each summand uniformly in σ via per-factor inequality
3. Inside the per-factor bound: `norm_prod` to convert `‖∏ ...‖` to
   `∏ ‖...‖`, then `Finset.prod_le_prod` for monotonicity
4. After the bound: `Finset.prod_mul_distrib` separates the product,
   then `Fintype.prod_equiv σ _ _ (fun _ => rfl)` reindexes one of
   the factors to be σ-independent
5. The σ-independent uniform bound + `Finset.sum_const` collapses the
   sum to `(card • c) = (n! : ℝ) * c`

Reusable for any "sum-of-products" bound where the product summands
are each bounded by a pair of factor-norms and the index-permutation
permutes one factor sequence.

## Difficulty calibration

- `bosonGramPerm_abs_le`: rated MEDIUM, actually EASY — planning doc said ~80 lines
  self-contained, actual ~37 lines. Mathlib's `norm_prod` and
  `Fintype.prod_equiv` are stronger than I assumed.

## Literature

**Reed & Simon, *Methods of Modern Mathematical Physics II: Fourier
Analysis, Self-Adjointness* (1975), §X.7 (Bosonic Fock Space).** The
Gram-permanent inner product on the symmetric power is the standard
construction; Reed & Simon present it as the unique normalized
extension of the n-fold inner product on simple tensors that is
permutation-invariant. Our `bosonGramPerm` follows this convention
modulo the 1/n! factor (we keep the unnormalized permanent, as the
docstring at `FockSpace.lean:418-422` notes).

**Marcus & Minc, *A Survey of Matrix Theory and Matrix Inequalities*,
§II.2 (Permanents).** The bound `|perm M| ≤ n! ∏ ‖row_i‖` is folklore
in matrix-permanent theory but doesn't have a named theorem in
Mathlib's `Matrix/Permanent.lean` (Mathlib has only 14 elementary
identities about the permanent, no analytic bounds). What we proved
is the Gram-permanent special case of this bound, where the rows
are inner-product columns.

## Formalization insights

**(a) What Lean forced us to be more precise about than any textbook:**

The textbook bound `|perm G| ≤ n! ∏ ‖f‖ ∏ ‖g‖` for the Gram permanent
is one line in Reed & Simon. In Lean, the same bound takes 37 lines —
and the surplus is *not* fluff. The structural content the formalization
forces visible:

- The triangle inequality is on a *finite* sum over `Equiv.Perm (Fin n)`,
  not "the symmetric group". Mathlib's `norm_sum_le` requires a `Finset`,
  not a group. The conversion is `Finset.univ` + `Fintype.card_perm` —
  three explicit lines that English collapses into "sum over Sₙ".
- The permutation-invariance of `∏ ‖g(σ i)‖ = ∏ ‖g i‖` is a *theorem*,
  not a tautology: it relies on σ being a bijection on the index set.
  Lean's `Fintype.prod_equiv σ _ _` discharges it in one line, but the
  one line is doing real work — the textbook never names this step.
- The constant `n! * (∏ ‖f‖) * (∏ ‖g‖)` collapses three different
  shapes (cardinality, factorial, product-of-products). Each shape
  has its own Lean type (`ℕ`, `ℕ`, `ℝ`) and conversions are explicit.

**(b) What was surprising:**

Mathlib has `Matrix.permanent` but no `Matrix.permanent_abs_le`.
PhysProof's `bosonGramPerm` is structurally identical to
`Matrix.permanent` of the Gram matrix `G_ij = ⟨f_i, g_j⟩`; the bound
proved here would extend trivially to that setting. This is a
candidate Mathlib upstream contribution — a 30-line lemma that
would belong in `Mathlib/LinearAlgebra/Matrix/Permanent.lean`. The
fact that nobody upstreamed it yet is one of those quiet
"infrastructure-not-yet-needed" gaps that a downstream project (this
one) eventually surfaces.

## In plain language
Picture n left gloves and n right gloves. The quantity this session put a ceiling on is a grand total: over every possible way to pair each left glove with a right glove, multiply together how well each pair matches, then add up the results across all pairings, of which there are n-factorial. The lemma proves the total can never exceed the number of pairings (n!) times the combined sizes of every glove, because no single pair matches better than the product of the two gloves' own sizes (Cauchy-Schwarz) and reshuffling who-pairs-with-whom only relabels the same set of sizes.
Analogy confidence: 84/100

## How this connects to the mass gap

This work is on the It-from-Bit / FockSpace continuity path, not the
Yang-Mills critical path directly. But the connection is structural:
PhysProof's full `creationComponent` / `annihilationComponent` are the
building blocks for any free-field theory's number operator and
Hamiltonian. Without these continuous (i.e., bounded), the BosonNParticleSpace
side of the Fock structure can't carry through to defining a Hamiltonian
operator on the full Fock space, which any future free-field mass-gap
construction would need. So while step 2 of the ladder doesn't move
the YM proof, it does move the FockSpace continuity story — which is
the second pillar in the It-from-Bit anchor.

"It from Bit" angle: the bound `‖a*(f) ψ‖² ≤ (n+1) ‖f‖² ‖ψ‖²` is the
*algorithmic* statement that the creation operator on a fixed sector
is *describable* in finitely many bits — its action on any state is
bounded by a polynomial in the input norms. The Reed-Simon bound is
the formal counterpart to "a creation operator's `description length`
is computable from the sector index n and the test function `f`."

## What should happen next

### Predictions for next session

The natural next step is **the dedicated 5-8h block** that has been
projected for several sessions now. With step 2 done, the focused
block starts at step 3:

- `bosonSectorInner_le` (FockSpace.lean): MEDIUM-HARD — the "hard
  part" per the blueprint. ~150 lines. Approach: lift step 2 from
  pure tensors to PiTensorProduct via `PiTensorProduct.induction_on`,
  then to `Sym[ℂ]^n h` via `AddCon.induction_on`. Key risk: linear
  combinations expand the bound by triangle inequality on the inner
  product's sesquilinearity, and the bookkeeping around the
  `addConGen Rel` quotient is the messy part. If stuck, fall back to
  the Hybrid option (expose `creationFun_tprod`, `annihilationFun_tprod`,
  `bosonGramPerm_cons_laplace` in FockSpace.lean and move closure to
  the harness).

- Alternative if the 5-8h block isn't available: do **step 1**
  (`creationComponent_bounded_zero`) in another iteration-sized session.
  Self-contained inside FockSpace.lean (uses `symZeroToℂ_tprod` +
  `bosonZeroInner`), ~40-120 lines depending on whether helpers are
  exposed. Independent of step 2.

### Previous predictions

Session 317's prediction: "First natural commit: `bosonGramPerm_abs_le`
(~80 lines, self-contained)." Held up: landed in 37 lines, self-contained,
build clean. Calibration win — the *shape* of the prediction was right,
the *line count* was overestimated due to underestimating Mathlib's
existing infrastructure.

## Open questions

- **Is `bosonGramPerm_abs_le` Mathlib-upstream-able as
  `Matrix.permanent_abs_le`?** The proof technique transfers cleanly
  to the general `Matrix.permanent` case (replacing `inner f g` with
  matrix entries `M_ij` and the per-factor norm bound with a hypothetical
  `‖M_ij‖ ≤ row_norm i * col_norm j`). Mathlib's `Matrix/Permanent.lean`
  has only 14 trivial identities and no analytic bounds. Sending this
  upstream would give Mathlib its first matrix-permanent inequality and
  let PhysProof shrink the proof to a one-liner. Worth a focused
  upstream-PR session at some point.

- **Does the `n! * ∏ ‖f‖ * ∏ ‖g‖` bound suffice for sector continuity?**
  This bound is *not* tight in any quantum-mechanical sense — the
  physical bound is `√((n+1)!) * ‖f‖^(n+1) * ‖ψ‖`, with combinatorial
  factor `(n+1)!`. The Reed-Simon route consumes the looser bound and
  makes the combinatorial factor part of the operator-norm constant
  rather than tracking it tightly per sector. Whether the tight bound
  ever matters for downstream YM work is an open architectural
  question — probably no for existence proofs, possibly yes for any
  numerical/spectral computation.

---

## Sorry status changes

No status changes. New private lemma added (proved cleanly, no sorry).

Scanner: 7 open, 768 done (unchanged).

## Session audit (23 dimensions)

**11/22 PASS** | 5 warnings | 3 critical | 3 skipped (from briefing
fingerprint, pre-edit). New lemma typechecks; no new sorrys, no new
warnings on lines 471-528 of FockSpace.lean (the new lemma's region).

Manual observation: the build is at 8525 jobs (vs. 8525 prior) — no
new module dependency was introduced.

## Files modified

- `PhysProof/Physics/QFT/FreeField/FockSpace.lean` (+44 lines)
- `.planning/fockspace-mathlib-scope-317.md` (+47 lines, status update)

## Activity log highlights

- `strategy` event: declared the carry-forward §5 plan
- `discovery` event: bound proved, 37 lines, no boundary breach
- `attempt-log.py` entry: partial-progress logged against
  `creationComponent_bounded` with ladder-step rationale

## Reference

- Anchor: `.planning/fockspace-mathlib-scope-317.md` (updated this
  session with step-2 status)
- Commit: `309d998c` — "session 318 step 1: prove
  bosonGramPerm_abs_le (~37 lines, self-contained)"
- Sessions 314-318 form the FockSpace-continuity arc: 314 wired the
  harness, 315 built the bidirectional adjoint reduction, 316 fixed
  the sorry-scan attempt-history bug, 317 wrote the Mathlib scope
  doc, 318 proved the first ladder step. Net result: 5 sessions in,
  the named gate is one Reed-Simon computation away from closure
  and the first 37 lines of that computation are landed.
