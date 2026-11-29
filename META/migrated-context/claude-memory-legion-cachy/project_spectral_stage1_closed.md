---
name: project_spectral_stage1_closed
description: "s746 — spectral Stage 1 CLOSED via boundedBorelPVM_tie; the exact-identity-then-estimate split, the compact-carrier tail deletion, and the estimate-prices-the-argument-not-the-naming miss"
metadata: 
  node_type: memory
  type: project
  originSessionId: 8c886c31-f862-48d7-908a-b17e87004a5a
  modified: 2026-07-27T22:59:23.390Z
---

**s746 — spectral general-case Stage 1 is CLOSED.** `boundedBorelPVM_tie`
(`RMKSpectralConstruction.lean` §10.15, ~line 3384): for every bounded
self-adjoint `T` there is a `BorelPVM` whose dyadic Riemann sums of the
identity converge strongly to `T`. Sorry-free; axiom closure exactly
`{propext, Classical.choice, Quot.sound}`. 480 landed lines (440 code + 40
certificates). Follows [[project_spectral_borelpvm_constructed]] (s742, the
structure) — the structure alone superseded nothing.

**Supersession, NOT discharge.** `spectralPVM_exists_axiom` quantifies `proj`
over ALL sets, where no such object is provable in ZFC (Banach–Kuratowski
1929, Ulam 1930). What is proved is its Borel-grade analogue. Say it in those
words; the axiom stays for legacy consumers, deletion is a level-2 proposal
at Stage 5.

**The withheld certificate was released.** The `assert_uses_axiom_matching`
pair (SpectralGeneralCaseAudit.lean Group 3) was withheld from s739 to s745
on a stated release condition — "the tie, not the structure" — and s742
building `spectralBorelPVM` did NOT release it. That is the discipline
working. Positive control: `bounded_spectral_theorem` USES the axiom.
Negative: the four replacement declarations use none of the four axioms.

### Three reusable proof patterns

1. **Separate the exact identity from the estimate.** Every plan called this
   "the dyadic L² estimate". `norm_stepApprox_sub_sq` is an *equality* that
   holds for every `n` with NO hypothesis; the spectral-radius condition
   belongs only to the pointwise bound on the integrand. Unconditional
   identity + separate bound is shorter than a conditional estimate and
   leaves a stronger lemma.
2. **Define in the consumer's raw shape; prove the normal form.** `gridPt` is
   defined in `stepApprox`'s exact cast shape `((2^n : ℕ) : ℝ)`, not
   `(2:ℝ)^n`, so `stepApprox_apply` is `rfl`-adjacent; `gridPt_eq` exports
   `k/2^n − n` for downstream. Defining it cleanly and fighting the coercion
   at the unfolding step is the same work in the harder order.
3. **A finite measure carried by a compact set deletes tail arguments.** s743
   and s744 both scheduled a tail `E([−n,n)) → I`. It doesn't exist: the
   estimate is a.e. against `μ_x`, which lives on `closedBall 0 (specRadius T)`,
   so past that radius the grid covers the SUPPORT. When a plan contains a
   tail limit, ask which measure the estimate is against.

### Calibration (the finding worth more than the number)

s744 predicted one session and 200–350 LOC. **Session count HIT** (five of
six builds first-try — the ingredients genuinely were all proved, confirming
s741's already-executed-method vs unexplored-argument distinction). **LOC
MISS by ~37%.** Diagnosis: the estimate priced *the argument* (~90 lines,
almost exactly as sketched) and not *the vocabulary the argument needs* —
~180 lines of `gridPt`/`gridCell`/`gridSymbol`/cover/bounds, because
`stepApprox`'s dyadic indexing had never been given a named API.
**Estimates that price the argument systematically under-price the naming.**
Logged as `pexp-746-02` (`unpriced_vocabulary_lines`, baseline 180, recheck
s750).

Stage 1 aggregate ≈2,837 lines over 8 working sessions vs a priced
1,200–1,800 / 1.5–2.5 — past BOTH columns of the bank's pre-registered
pricing test, a fourth verdict its judgment rule did not offer. The
pre-registered risk term (RMK API shape) never fired in any session.

**Next: Stage 2** (unbounded lift). First thing to get right is the direction
bug in the legacy `pushforwardPVM` — `φ⁻¹` not `ψ⁻¹`, bank §1(d), the root of
the s095/s148 false-statement history.
