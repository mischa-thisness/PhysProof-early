# ST-A3 Progress Memo — Session 498

ST-A3 of the OTS H1 horizon is **Nelson Step 4: Stone reconstruction
of self-adjoint generator** — the long-arc work to formalise Nelson's
analytic-vector theorem in-house per the Yang-Mills construction
charter.

The arc spans many sessions; this memo records only the two
lemmas shipped within session 498 itself, both in the
off-diagonal / binomial-collapse chain. The autopilot's previous-
session commits (`candidateU_LinearMap*`, `diagonal_partialSum_*`,
the `AnalyticOrbit.*` symmetry/diagonal lemmas) are documented in
hb 240–242 of `Claude.Nature.md`; this memo picks up at the
session-498 edge.

## Three lemmas shipped in session 498

| # | Lean declaration | Layer |
|---|---|---|
| 1 | `AnalyticOrbit.offdiagonal_pair_symmetric` | Pointwise pair-swap symmetry of the bilinear form: `(conj(aₙ) · aₘ).re · ⟨x, seq(n+m)⟩.re = (conj(aₘ) · aₙ).re · ⟨x, seq(m+n)⟩.re`. No `T.IsSymmetric` hypothesis needed; this is structural about the bilinear pair-swap. |
| 2 | `AnalyticOrbit.bilinear_sum_swap_invariant` | Sum-level consequence of Artifact 1: the full double sum over `range N × range N` equals its swap. Trivial composition with `Finset.sum_congr` twice. |
| 3 | `AnalyticOrbit.double_sum_diagonal_plus_offdiagonal` | Generic-`ℝ`-valued decomposition: `∑ n, ∑ m, F n m = ∑ n, F n n + ∑ n, ∑ m ∈ erase n, F n m`. 3-line proof via `Finset.add_sum_erase` + `Finset.sum_add_distrib`. |

All three live in `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.

## What this does and doesn't accomplish

**Does:**

- Names and proves the structural symmetry that hb 242 called
  "load-bearing for the binomial-collapse step." For `a n = (it)^n / n!`,
  the binomial-coefficient identity that connects the upper-
  triangle off-diagonal sum to `(t · conj t)^k / k!` requires this
  pair-swap symmetry.

- Exposes the sum-level swap-invariance as a public API: any
  consumer wanting to halve a `range N × range N` sum into
  diagonal + 2 × strict-upper now has the structural lemma to
  rely on.

**Does NOT:**

- Prove the actual diagonal + off-diagonal decomposition lemma.
  That is the natural next artifact: split
  `∑_{n,m ∈ range N} F n m` into `∑_n F n n + ∑_{n ≠ m} F n m`,
  and use Artifact 2 to rewrite the off-diagonal as
  `2 × ∑_{n < m} F n m`. Requires Finset.sum_filter +
  Finset.sum_filter_complement manipulations; not the 1-2 line
  shape that Artifacts 1 and 2 share.

- Close Nelson Step 4 itself. Stone reconstruction of the self-
  adjoint generator from the analytic-vector orbit is many more
  lemmas downstream. The diagonal closed-form (`diagonal_partialSum_sum_eq`,
  shipped pre-s498) gives the diagonal contribution; the off-
  diagonal contribution (s498 Artifact 2 + future decomposition
  lemma) closes the partial-sum norm² → ‖x‖² limit for analytic
  vectors. After that, the unitary candidate `candidateU` must
  be shown to be norm-preserving, then extended to a unitary
  one-parameter group, then differentiated at 0 to recover the
  Hermitian generator. Multi-session arc.

## Future shape (named referents)

1. **ST-A3 next lemma: `partialSum_norm_sq_diagonal_plus_offdiagonal`.**
   The actual decomposition splitting the partial-sum norm² real-
   form expansion into `diagonal_partialSum_sum_eq` value plus
   twice the strict-upper-off-diagonal sum. Requires Finset
   filter-and-partition manipulations.

2. **ST-A3 next-after-that: binomial collapse for the (it)^n / n!
   coefficient sequence.** With the decomposition lemma in hand,
   substitute `a n = (it)^n / n!` and reduce the strict-upper-
   off-diagonal sum to a binomial-style closed form. This is the
   "binomial-coefficient telescoping" hb 242 names as the next
   technical wall.

3. **Eventually: norm preservation of `candidateU`** for analytic
   vectors x and real t. Closes the partial-sum-norm² → ‖x‖² limit;
   gives the isometry result that the Stone construction wraps as
   a unitary one-parameter group.

## Cross-reference

- hb 240, 241, 242 in `Claude.Nature.md` — the autopilot's
  step-by-step narrative of the Step-5 chain in the lead-up to
  session 498.
- hb 245 in `Claude.Nature.md` — session-498 lemma 1
  (`offdiagonal_pair_symmetric`) shipped under the directive's
  "be the loops Claude" framing.
- hb 247 in `Claude.Nature.md` — session-498 lemma 2
  (`bilinear_sum_swap_invariant`) shipped in the saturation
  hour.

---

*Established 2026-05-26 (session 498) as the ST-A3 status memo for
the off-diagonal / binomial-collapse arc. Update at every session
that ships further lemmas in this chain.*
