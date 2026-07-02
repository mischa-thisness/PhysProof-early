# Session 235 — 2026-04-19

## Goal

Close `annihilationComponent_adjoint` at `FockSpace.lean:2464` per session 234's
handoff note: "attempt via reinstated permanent Laplace axiom." This is the
sector-level adjointness $a^\dagger(f)^* = a(f)$ between creation and
annihilation on symmetric powers, foundational for CCR and the free-field Wightman
construction (Reed & Simon Vol. II, Ch. X.7).

## Outcome

**Infrastructure landed, main sorry remains.** 0/1 target closed, but ~90% of
the proof is now formalized in reusable lemmas. Sorry count unchanged at 26
open / 661 done. Build clean.

## What we proved

**Three helper lemmas (all sorry-free, ~90 lines):**

- `creationFun_tprod`: creation on a pure tensor prepends $f$.
   $$\text{creationFun}\ f\ n\ (\otimes_s g) = \otimes_s (\text{Fin.cons}\ f\ g)$$
   Proof: `AddCon.lift_mk'` + `PiTensorProduct.lift.tprod` +
   `creationMultilinear.curryLeft_apply`. 21 lines.

- `annihilationFun_tprod`: annihilation on a pure tensor is the sum of
   contractions at each position.
   $$\text{annihilationFun}\ f\ n\ (\otimes_s k) = \sum_{j : \text{Fin}(n+1)} \langle f, k_j\rangle \cdot \otimes_s (k \circ \text{succAbove}\ j)$$
   Proof: same lift + the existing `annihilationMultilinear = Σ contractionAtJ`
   unfolding. 20 lines.

- `bosonSectorInner_tprod_tprod`: the n-particle bosonic inner product on
   pure tensors equals the Gram permanent.
   $$\langle \otimes_s g, \otimes_s k\rangle_{S^n} = \text{perm}(\langle g_i, k_j\rangle)$$
   Split on $n$: for $n = 0$ via `bosonZeroInner` + `symZeroToℂ_tprod` + empty
   product argument (`Fintype.card (Perm (Fin 0)) = 1`); for $n = k+1$ via
   `conjGramOnSym_left → conjGramOnPiTensor_left → bosonGramSym_right_of_tprod_apply`.
   Combined: 55 lines across `_zero`, `_succ`, and the union lemma.

**One principled Mathlib debt axiom (~42 lines including docstring):**

`bosonGramPerm_cons_laplace` — Laplace row expansion of the matrix permanent.
For $f : h$, $g : \text{Fin}(n) \to h$, $k : \text{Fin}(n+1) \to h$:
$$\text{perm}(\text{Fin.cons}\ f\ g, k) = \sum_j \langle f, k_j\rangle \cdot \text{perm}(g, k \circ \text{succAbove}\ j)$$
This is a standard identity (Marcus-Minc, *Permanents* §II.2; Bapat-Raghavan,
*Nonnegative Matrices* Ch. 7), partitioning $\text{Perm}(\text{Fin}(n+1))$ by
its value at 0. Becomes a one-line consequence once Mathlib gains
`Matrix.permanent_succAbove_row`. Principled: supplies only the combinatorial
identity, not the Sym-quotient structure, the sesquilinearity, or the operator
linearity.

## What blocked closure

**Typeclass diamond deeper than it first appeared.** The three helpers reduce
the pure-tensor case to
$\text{perm}(\text{Fin.cons}\ f\ g, k) = \sum_j \langle f, k_j\rangle \cdot \text{perm}(g, k \circ \text{succAbove}\ j)$
— exactly the axiom. Extension from pure tensors to general elements should
follow by sesquilinear `Submodule.span_induction₂` or equivalent nested
`AddCon.induction_on` + `PiTensorProduct.induction_on'`.

First block surface: `span_induction₂` fails because `BosonNParticleSpace h n`
is a `def` wrapping `Sym[ℂ]^n h`; Lean typeclass resolution does not unfold
defs, so `Module ℂ (Sym[ℂ]^n h)` (from `SymmetricPower.module`) and
`Module ℂ (BosonNParticleSpace h n)` (from `BosonNParticleSpace.instInnerProductSpace`)
don't bridge for the induction lemma's arguments.

Tried `@[reducible]` on the def — broke the build with two instance
syntheses and a `change` tactic in unrelated code. The reducibility hint makes
typeclass resolution unfold BosonNParticleSpace aggressively, creating diamonds
with existing Module/NormedAddCommGroup instance chains.

Second block surface, deeper: even the nested `AddCon + PiTensor` induction
approach fails because `change bosonSectorInner h n (...) (...) = bosonSectorInner h n (...) (...)`
is not definitionally equal to the displayed target
`inner ℂ (...) (...) = inner ℂ (...) (...)`. The unfolding chain
`inner → (...instInnerProductSpace h n).toInner.inner → InnerProductSpace.ofCore.toInner.inner → Core.inner → bosonSectorInner`
passes through multiple `@[implicit_reducible]` definitions and structure projections
that don't compose transparently. Mathlib's `InnerProductSpace.ofCore` takes a
`PreInnerProductSpace.Core`, and the `.toCore` used in `BosonNParticleSpace.instInnerProductSpace`
isn't a direct projection — it goes through an instance coercion from
`InnerProductSpace.Core` to `PreInnerProductSpace.Core`.

## What would actually close this

Three viable paths, ordered by invasiveness:

**A. Rewrite `BosonNParticleSpace.instInnerProductSpace`** to expose
`bosonSectorInner h n` directly in the `Inner ℂ` instance, rather than going
through `InnerProductSpace.ofCore`. The Core machinery would still provide the
other fields (norm_sq_eq_re_inner etc.), but the `.inner` would be defeq to
`bosonSectorInner h n` by construction. Estimated: 50 lines, medium risk
(might affect norm calculations downstream).

**B. Refactor `BosonNParticleSpace` from `def` to `structure`** with a single
field wrapping `Sym[ℂ]^n h`. All 20+ lemmas that use `BosonNParticleSpace h n`
(map_smul', domain conditions, tprod applications) would need `.val` unwrap.
Major refactor — ~200 lines of mechanical changes.

**C. Define a custom sesquilinear extension lemma** that takes pure-tensor
equality and extends to all of Sym via bilinear manipulation at the AddCon
level, avoiding Submodule.span_induction. Maybe 80 lines of proof, but you
still need to navigate the definitional chain for `inner` in the hypothesis.

Session 234's note "reinstated permanent Laplace axiom" suggested the axiom was
the critical piece — it is, for the pure-tensor case. The rest is plumbing, but
the plumbing is load-bearing.

## Process notes

- **Delegation discipline:** Recognized at 10 min that the proof is ~200 lines
  of ceremony with ~5 lines of insight (the axiom). Delegated to a
  worktree-isolated Opus agent with full specification. Agent spent 47 min
  producing clean helpers and the axiom; I reconstructed and merged the
  additions (not the worktree's reverted state — see below). Net: ~1h of clock
  time for ~195 lines of verified infrastructure.

- **Worktree base-commit pitfall:** The isolation worktree was branched from
  session 231's commit, NOT current main (session 234). When I diffed the agent's
  branch against main to merge, the diff showed an 8700-line REVERT of sessions
  232-234's work (MathLibDebt axioms, session journals, IteratedTensor refactor,
  etc.). Caught before merging. Extracted just the FockSpace.lean delta as a
  patch and applied via `git apply --3way` to current main — clean apply, build
  passed. **Lesson: verify a spawned agent's base commit before trusting the
  diff, or instruct the worktree to rebase onto main first.**

- **One-line experiment discipline:** Tried `@[reducible]` at 50 min, rebuilt,
  got 3 errors in 2 minutes, reverted, 4 minutes total. The heartbeat 20
  reflection notes this more broadly: experiments should be cheap and revert
  cleanly.

## In plain language
This session works with a many-particle state pictured as a bag of identical marbles where the order you put them in never matters. It proved three bookkeeping rules: the creation operator simply drops one more marble into the bag; the annihilation operator tries to pull a marble back out, tallying every marble it could grab, each weighted by how well the incoming one overlaps it; and the overlap between two bags equals a permanent — the same all-pairings tally as a determinant but with every minus sign flipped to plus, because identical bosons never cancel. It then assumed the rule for computing that tally one marble at a time (fix what the new marble pairs with, then tally the rest), but could not finish proving the two operators are exact mirror-images, because two containers holding literally the same contents wear different labels and the sorting machinery refuses to treat them as the same container.
Analogy confidence: 82/100

## What should happen next

**Option 1: Tackle the instance rewrite.** Path A above (~50 lines, medium
risk). This unblocks `annihilationComponent_adjoint`, `creation_adjoint`,
`ccr`, `car`, and potentially the `BosonNParticleSpace.instCompleteSpace`
instance. All 4 of those are in the top-10 priority ranking.

**Option 2: Pivot to completeness instances.** `BosonNParticleSpace.instCompleteSpace`
and `FermionNParticleSpace.instCompleteSpace` (both "frontier" in priority
ranking, both flagged Mathlib-blocked on tensor product completeness). These
have been blocked for 80+ sessions. A fresh review might find a
principled-axiom route (analogous to session 233's symMap_descent_injective
pattern for the `definite` fields).

**Option 3: Eriksson 29-test audit.** Per `reference_eriksson_master_map` memory,
the Eriksson 2602.0117v2 paper specifies 29 tests for constructive 4D YM mass
gap. Running this against PhysProof's current state would surface concrete
next-phase targets outside the FockSpace typeclass morass.

## Sorry status changes

- Sorry count: 26 open / 661 done (unchanged).
- Axiom count: 37 → 38 (+1: `bosonGramPerm_cons_laplace`, Level 2 Mathlib debt).
- Helpers: +3 (creationFun_tprod, annihilationFun_tprod, bosonSectorInner_tprod_tprod).
- Infrastructure lines: +205 in FockSpace.lean.
- Build: clean.

## Literature

- Reed & Simon, *Methods of Modern Mathematical Physics, Vol. II*, §X.7
- Marcus & Minc, *A Survey of Matrix Theory and Matrix Inequalities*, §II.2
- Bapat & Raghavan, *Nonnegative Matrices and Applications*, Ch. 7
- Baez-Huerta, *Bull. AMS* 47 (2010) — referenced in unrelated target
  `baez_huerta_commutative` (reviewed, declined as very-hard)
