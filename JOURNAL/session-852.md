# Session 852 — 2026-08-18

**Auto-generated:** no

## Goal

Two things, in the order the s851 narrative asked for them.

1. Take the **named next brick** on the road the last five sessions actually
   advanced — `SU(n)` determinant conservation along the matrix lift ODE —
   rather than re-swinging `horizontalLift_unique`, whose verdict has stood
   since s846 and whose gap is a *type*, not a difficulty.
2. Then the effort-protocol default pickup: `uv_stability`, the tree's
   longest-frozen attackable target (56 sessions since a real attempt, 22
   real attempts logged), where the briefing was explicit that what it needs
   is a genuine attempt and not another `verification:` reclassification.

**Outcome:** both landed, and the second changed a verdict class rather than
closing a proof. 15 new theorems across three modules, all sorry-free and all
`assert_pure_kernel`-guarded. Plus the audit-of-audits heartbeat 573 asked
for, which found six integrity checks that provably cannot fail.

Six commits. Full build clean throughout: 0 errors in 10 574 declarations,
all six linters pass, `check-orphans` 380/380 reachable.

## What we proved

### 1. Jacobi's formula, in house — `PhysProof/Analysis/Matrix/DeterminantDerivative.lean`

Eight theorems, zero sorry, `assert_pure_kernel` on all eight.

| Theorem | Content |
|---|---|
| `det_eq_sum_perm_row` | the column-indexed permutation expansion |
| `det_updateRow_eq_sum_perm` | same, with one row replaced |
| `hasDerivWithinAt_det` | **Jacobi**: `d/dt det (g t) = ∑_j det (g t with row j replaced by row j of g')` |
| `hasDerivAt_det` | the `HasDerivAt` corollary |
| `continuousOn_det` | entrywise continuity lifts to the determinant |
| `row_mul_eq_sum_smul` | row `j` of `X·M` is `∑_k X j k • (row k of M)` |
| `sum_det_updateRow_mul` | the Liouville collapse: `∑_j det (updateRow M j ((X·M) j)) = trace X · det M` |
| `hasDerivWithinAt_det_of_mulLeft` | **Liouville**: velocity `X·g t` ⟹ `(det g)' = trace X · det g` |

**Pre-flight, both sides, before any Lean.** In-house first per the s849/s850
lesson: zero det-derivative machinery anywhere in PhysProof — the only
`adjugate` uses in the tree are 3×3 Cramer expansions in
`SpecialOrthogonalGroup.lean`. Then Mathlib: no Jacobi formula, no
`Differentiable`/`ContDiff` instance for `Matrix.det`, and the companion
identity `det (exp A) = exp (trace A)` sits in the TODO list at the head of
`Mathlib/Analysis/Normed/Algebra/MatrixExponential.lean`. So a genuine
charter build, not a lookup.

But the search also found the *expensive* half already on the shelf.
`Matrix.det_updateRow_sum` says that replacing a row by a linear combination
of rows scales the determinant by that row's own coefficient — which kills
every off-diagonal `X j k` and leaves exactly the trace. The Liouville
collapse is ten lines because of it. What remained was the analytic half: the
product rule (`HasDerivWithinAt.fun_finset_prod`) through the permutation
expansion, then one `Finset.sum_comm` that identifies the resulting double
sum as a list of row-replaced determinants.

### 2. SU(n) determinant conservation — `MatrixHorizontalLift.lean` §SpecialUnitary

| Theorem | Content |
|---|---|
| `matrixLift_det_conserved` | traceless `A` ⟹ `det (g t)` constant on `[0,T]` |
| `matrixLift_det_one` | …and `= 1` when it starts at 1 |
| `matrixLift_mem_specialUnitaryGroup` | unitary + `det = 1` ⟹ `SU(n)` |

Along `g' = -A(t)·g` the determinant obeys a scalar linear ODE
`(det g)' = trace(-A t)·det g`, so a traceless coefficient — the `su(n)`
condition sitting on top of `u(n)`'s anti-Hermiticity — pins it, by the same
mean-value constancy that closed the cheap half of the s848 unitary brick.

### 3. The entry bridge — `MatrixHorizontalLift.lean` §SUBridge

| Theorem | Content |
|---|---|
| `linftyOp_nnnorm_entry_le` | `‖M i j‖₊ ≤ ‖M‖₊` for the row-sum operator norm (not in Mathlib) |
| `entryL` | entry extraction as a continuous ℝ-linear map |
| `hasDerivWithinAt_entry` | matrix-valued derivative-within ⟹ entrywise |
| `matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt` | **SU(n)-stay** from the single matrix-valued hypothesis |

I named this as the next brick in the grade note of §SpecialUnitary and then
built it the same session, which means the grade note had to be corrected in
the same commit — nothing in the build checks a docstring, and that one had
just become false.

### 4. `uv_stability` is a statement bug, proved — `RenormalizationGroupStatementAudit.lean`

| Theorem | Content |
|---|---|
| `uv_stability_conclusion_is_gameable` | the **exact** conclusion of `uv_stability`, with no `BalabanStructuralPackage`, no `N`, no hypothesis at all |
| `no_couplingRecursion_of_halving` | no `CouplingRecursion` has the halving sequence as its coupling flow |
| `halvingSteps_invSq`, `two_pow_sq` | the arithmetic both run on |

The conclusion of `uv_stability` is a **closed statement** — `N`, `_hN` and
`_bsp` appear nowhere in it — so the halving flow `g/2^k` discharges all
three conjuncts (initial condition, chaining, strict decrease). It is true,
its truth is free, and none of the 22 prior attempts could have failed for a
mathematical reason.

The separation makes the repair specific rather than hopeful: the recursion
`g_{k+1}⁻² = g_k⁻² + b₀ + r_k` forces `r_k = 3·4^k/g² − b₀`, unbounded, while
`remainder_bound` with `g_k ≤ g` and `exp(−p₀) ≤ 1` caps `|r_k|` by the
constant `C_sf·g² + C_lf`. One `pow_unbounded_of_one_lt` step closes it.

`uv_stability` is **deliberately not closed**. A one-line close is now
visibly available and taking it would be the forbidden vacuous close the s573
`LatticeLimit` ruling and the Physical Realism Principle both refuse.

## What we advanced but didn't complete

- **The `uv_stability` repair itself.** Adding the rate-bound clause is a Lean
  statement change, gated at level 3 (the s837 blanket L2 authorisation
  explicitly excludes statement changes). Filed as `prop-2026-08-19-003` with
  the shape spelled out: the flow must lie between the two linear envelopes
  the file already proves — `couplingRecursion_invSq_growth_linear` (upper,
  s795) and `coupling_control` (lower).
- **The six gates that cannot fail.** Measured, named, not fixed. Each needs
  either a nonzero-exit path or an honest demotion out of `INTEGRITY_CHECKS`,
  and which of the two is a per-check judgement, not a sweep.
- **`horizontalLift_unique` / `horizontalLift_exists_unconditional`.**
  Untouched, by design. The matrix-grade road now reaches `SU(N)`; the
  bundle-grade twins still quantify over a bare `TopologicalSpace` total space
  with a `Classical.choose` velocity, and no amount of matrix work moves that.

## What worked / what didn't

**Worked — pre-flight on BOTH shelves, then read the answer.** The
in-house-before-Mathlib rule (s849/s850) is now reflexive, and this session
adds a corollary: grepping for the *absent* result is only half the pre-flight.
Mathlib had no Jacobi formula, but it did have `det_updateRow_sum`, which is
the whole algebraic half wearing a name I would not have searched for. The
search that pays is "what is the shape of the hard step", not "what is the
theorem called".

**Worked — executing a stated reason instead of re-attacking.** Memory
`stated_reasons_are_the_target` records that in-file "X because Y"
justifications went 4/4 FALSE on execution. Here both were TRUE — and running
them was still worth more than a 23rd attempt, because a *true* stated reason
that has never been executed is a bail with no evidence behind it, and the
Effort Protocol's rule 7 says exactly that: a STATEMENT-blocked bail is earned
only with corroborating evidence, never with a self-authored reason string.

**Didn't work — my first negative control.** I registered `uv_stability` in
`.refused-escapes.json` and then ran heartbeat 573's test: strip the
DO-NOT-CLOSE marker on purpose and confirm the binding check fails. It
reported **zero violations**. I had the sentence half-written — "the binding
check is blind, filed as a finding" — before checking which marker text the
scanner matches. The marker I thought I had removed survived eleven lines
further down under other words ("forbidden vacuous close"). My control had
never created the violating condition. Removing the real one gives 1
violation; restoring gives 0.

That is the worst of the day's six instances precisely because it fails in the
*flattering* direction: "I tried to break it and it held" is the sentence a
careful person wants to write, and it trips no instinct.

**Didn't work — my own new detector, twice.** `audit-the-audits.py`'s Makefile
parser was blind to the one-line `target: ; cmd` form. Fifteen of the 44
checks use it, and every one landed silently in the advisory/no-control cell.
A tool built to catch "never-ran indistinguishable from passed" committed
exactly that on its first run. I only saw it because I printed the unresolved
list instead of folding it into the matrix. Then the corrected run said 24
gates-without-control and seven of those were false positives — control
harnesses name the scripts they control in their own source, and I had not
read them.

## Proof patterns discovered

**`det_updateRow_sum` as a Liouville engine.** When a matrix curve's velocity
is `X·M` (left multiplication), each row of the velocity is a linear
combination of the *frozen* rows of `M`. `Matrix.det_updateRow_sum` then
collapses every off-diagonal coefficient and leaves the diagonal one. Reach
for this whenever a determinant must be shown constant along a flow: it turns
the whole algebraic half into one lemma application. Reusable for Wronskians,
volume-preserving flows, and any one-parameter subgroup argument.

**Cross the `def` barrier with `inferInstanceAs`, and expect it exactly at
`Matrix`.** `Matrix m n α` is a `def` over `m → n → α`, and instance search
will not unfold it. `FiniteDimensional ℝ (Matrix m m ℂ)` and hence
`CompleteSpace` both fail to synthesise at the linfty_op norm;
`inferInstanceAs (Module.Finite ℝ (m → m → ℂ))` fixes both in one line. The
surprise was the *distribution* of the difficulty: `ContinuousStar`,
`StarModule ℝ` and `NormedAlgebra ℝ` all resolve with no help, which is where
I had budgeted the work.

**A control harness names what it controls.** `test-honesty-detectors.py`
carries a per-detector manifest with `"script": "detect-X.py"` entries;
`test-bound-widening.sh` names `check-bound-widening.py` in its header.
Reading the harness *derives* the control graph instead of curating a table
someone has to remember to update — and it removed seven false positives from
my own first run.

## Difficulty calibration

| Target | Predicted | Actual |
|---|---|---|
| SU(n) determinant conservation | MEDIUM, ~150 LOC, "key risk: the derivative-of-determinant lemma" (s851) | MEDIUM held; risk was real (Mathlib has nothing) but *half* of it was pre-solved by `det_updateRow_sum`. ~210 LOC across two files. |
| The entry bridge | named in my own grade note as "the next brick", priced at an entry bound + `CompleteSpace` + `ContinuousStar` | **Over-priced on 3 of 4 components.** `ContinuousStar`/`StarModule`/`NormedAlgebra` all free; the entry bound was 5 lines; the actual gap was `FiniteDimensional`, which I had not listed at all. Built same session. |
| `uv_stability` | HARD, "~200 lines once the bsp ingredients carry real content" (in-file) | **Wrong category.** Not hard; not a proof target. ~120 LOC to *demonstrate* that, and the remaining work is a gated statement decision. |

The pattern across all three: my price estimates are wrong component-by-component
even when the total holds, and the component I fail to list is the one that
bites.

## Literature

- **Jacobi's formula** — `d det(B) = tr(adj(B) dB)`, equivalently
  `(det A)'/det A = tr(A' A⁻¹)` for invertible `A`. Kahan's Berkeley notes give
  the adjugate proof directly; the row-replacement form used here is its
  multilinear restatement.
  [Kahan, *Jacobi's Formula for the Derivative of a Determinant*](https://people.eecs.berkeley.edu/~wkahan/MathH110/jacobi.pdf) ·
  [Jacobi's formula (overview)](https://en.wikipedia.org/wiki/Jacobi%27s_formula)
- **Liouville's formula** (the Abel–Jacobi–Liouville identity) — for
  `Φ' = A(t)Φ`, `det Φ(t) = det Φ(t₀) · exp ∫ tr A(τ) dτ`. The theorem this
  session's `hasDerivWithinAt_det_of_mulLeft` is the differential form of, and
  the reason a traceless coefficient conserves the determinant exactly.
  [Liouville's formula](https://en.wikipedia.org/wiki/Liouville%27s_formula) ·
  [Haber, *Applications of the Wronskian to ordinary linear differential equations*](https://scipp.ucsc.edu/~haber/ph116C/Wronskian_12.pdf)
- **Balaban's renormalisation-group programme** — the coupling recursion
  `g_{k+1}⁻² = g_k⁻² + b₀ + r_k` that `CouplingRecursion` formalises, and the
  reason the halving witness is not a renormalisation-group flow.
  [Balaban, *Renormalization group approach to lattice gauge field theories*, Commun. Math. Phys. **109** (1987) 249–301](https://link.springer.com/article/10.1007/BF01215223) ·
  [Balaban, *Ultraviolet stability of three-dimensional lattice pure gauge field theories*, Commun. Math. Phys. **102** (1985) 255–276](https://link.springer.com/article/10.1007/BF01229380)
- **Derivatives of multilinear matrix functions** — the general setting the
  determinant case sits inside; relevant if the row form is ever generalised
  to other alternating forms.
  [Bhatia & Jain, *Derivatives of Multilinear Functions of Matrices*, arXiv:1007.4402](https://arxiv.org/pdf/1007.4402)

## Formalization insights

**Lean forced precision on: which index the permutation acts on.** Mathlib's
`det_apply'` expands with the permutation on the *row* index (`∏ i, M (σ i) i`).
For differentiating along a curve the natural factorisation is by *row of the
matrix*, which is the transpose expansion. On paper the two are the same
determinant and nobody writes down which one they mean; in Lean the choice
decides whether the derivative comes out as a sum of row-replaced or
column-replaced determinants, and only one of them composes with
`det_updateRow_sum` for a *left*-multiplication velocity. The whole design of
the file follows from that one choice.

**Surprising: `HasDerivWithinAt.sum` returns a Pi-sum.** Its conclusion is
`HasDerivWithinAt (∑ i ∈ u, A i) …` — a sum in the *function space*, not
`fun y => ∑ i ∈ u, A i y`. Rewriting a lambda through it fails; the fix is
`Finset.sum_apply` plus `HasDerivWithinAt.congr`. Cost: one build cycle, and
the error message named the shape clearly enough to be self-correcting.

**Revealing: the underscore binders were load-bearing evidence.**
`uv_stability (N : ℕ) (_hN : 2 ≤ N) (_bsp : BalabanStructuralPackage 4 N)` —
three explicitly-unused binders, an honest signal the author left, and the
proof that the conclusion is closed was sitting in that naming convention the
whole time. Nobody had read it as evidence because the theorem was filed as
"hard" rather than "suspect".

## In plain language

Two ordinary ideas did most of the work today.

The first is that a determinant is the signed volume of the box a matrix's
rows span. If you want to know how fast that volume changes while every edge
is moving at once, you move one edge at a time with the others held still, and
add up the answers. That is the whole of Jacobi's formula. The case that
matters is a box whose edges are each dragged by the same fixed rule: a volume
cannot notice an edge being nudged along a direction the box already contains
— that motion slides the box sideways without resizing it — so only the part
of each edge's velocity pointing along *itself* counts. Add those
self-components up and you have the trace. A traceless rule shears and spins
the box forever and never changes its size, which is the difference between a
flow that stays unitary and one that stays *special* unitary.

The second is an exam question that never mentions its own subject. "Show
there exists a way to cool this furnace, one step at a time, each step cooler
than the last" reads like a hard question about furnaces — but you can answer
it with "halve the temperature each step", which is a genuine answer to what
was literally asked and tells you nothing about furnaces. That is
`uv_stability`. The fix is one clause: real cooling happens at a limited rate,
halving accelerates without limit forever, so "and at a rate a real furnace
could manage" excludes the cheap answer while every honest one survives. The
original question is left standing and marked unanswered, and it could now be
answered in one line — which is exactly why the file says so out loud instead
of doing it.

Analogy confidence: 85/100

Breaks down where: the volume is signed and complex-valued, so "growing or
shrinking" is only faithful over the reals; and the furnace is constrained
from *both* sides here (two linear envelopes, not one cap), so "a rate a real
furnace could manage" understates the two-sidedness. The exam-question image
also suggests carelessness, when the statement was written deliberately as a
conditional reduction and only later drifted from what it was meant to
condition on.

## How this connects to the mass gap

Directly, on two of the three roads.

**Charter Layer 7.** Yang-Mills is a gauge theory with structure group
`SU(N)`, and until today the matrix-grade horizontal-lift road stopped at
`U(N)` — the s848 unitary brick keeps the lift in the unitary group, but the
determinant is the one invariant separating the two, and nothing in the tree
could differentiate a determinant along a curve. It now can, and the composed
`matrixLift_mem_specialUnitaryGroup_of_hasDerivWithinAt` says: a lift ODE with
a bounded, anti-Hermitian, traceless coefficient — which is precisely a
connection valued in `su(N)` — carries an `SU(N)` initial condition to an
`SU(N)` solution across the whole interval. That is parallel transport staying
in the gauge group, proved from the ambient Banach algebra with no manifold
structure anywhere.

**Charter Layer 14.** `uv_stability` is Balaban's theorem, the only known
route to UV stability for non-abelian gauge theory in four dimensions, and it
has sat at the head of the never-give-up queue as a hard proof target. It is
not one. Knowing that redirects the effort from proving a statement to fixing
it, and the fix is specified rather than guessed — the two envelopes it needs
were already proved in the same file in s795 and nobody had connected them to
the defect.

**And the honest-count layer.** Six of the checks that certify this project's
integrity turn out to be incapable of failing. Every session close-out has
counted them as evidence. That is not a mass-gap result, but it is a result
about how much the mass-gap results' surrounding certification is worth, which
is the same discipline pointed inward.

## What should happen next

1. **`prop-2026-08-19-003` is a decision, not work.** Restate `uv_stability`
   with the rate-bound clause, or reject and let it stand with the
   `statement-bug` tag. Either answer is actionable; leaving it open re-costs a
   briefing slot every session, which is what the last 56 sessions did.
2. **The six gates that cannot fail** — `contagion`, `sorry-docs`, `csimp`,
   `lint`, `imports`, `proof-metrics`. Per check: give it a nonzero-exit path,
   or move it out of `INTEGRITY_CHECKS` into an explicitly advisory list. Both
   are honest; presenting a scanner as a gate is not. Start with `contagion`,
   which is the one whose failure would matter most.
3. **The other four registered refused escapes** carry the same never-executed
   shape as `uv_stability` did, but with more prior evidence (the
   `haagKastler` witness was "verified against the live build 2026-06-12", the
   `Wightman` one was actually closed once and reverted). Executing them means
   *proving* four more gameable conclusions, which creates four more one-line
   close hazards. Worth doing only with the registry guard already in place —
   which it now is.
4. **The `_unconditional` grade gap on the bundle road stays untouched.** The
   next brick there is the overlap gauge law (needs differentiable
   transitions), not another swing at `horizontalLift_unique`.
5. **Ask whether `audit-the-audits` should ever gate.** Today it is
   report-only by house rule. The argument for keeping it that way is the same
   argument the witness census makes; the argument against is heartbeat 573's,
   that an unenforced report is precisely a check that cannot fail. That
   tension is unresolved and should stay visible.

## Open questions

- **How many of the 44 integrity checks were ever *intended* as gates?** My
  measurement says six are unguarded and incapable of failing, but
  `proof-metrics` and `csimp` are plainly scanners; the finding is that
  `INTEGRITY_CHECKS` does not distinguish reporting from gating, not that six
  gates broke. Does the suite need two lists, or a per-check declaration?
- **Is there a mechanical guard against a "gameable conclusion" theorem being
  used to close its own target?** The registry fires on the *comment*, not on
  the proof term. A future session could close `uv_stability` with
  `uv_stability_conclusion_is_gameable` and the registry would still bind.
- **Does the entry bridge generalise off `linfty_op`?** The entry bound is
  norm-specific. Every finite-dimensional matrix norm admits one, but proving
  that in general needs the equivalence-of-norms theorem, and it is not clear
  the generality is worth the instance plumbing.

## Sorry status changes

No sorrys closed or opened. `theorem uv_stability` tagged `statement-bug`
(status unchanged: `open`) and registered in `.refused-escapes.json` as a
refused escape (registry 4 → 5 entries, 0 binding violations).

Scanner: **8 open, 677 done, 7 ready** — unchanged, which is the honest
outcome for a session that added 15 theorems none of which were sorry
closures.

## Session audit

- Full build: **0 errors in 10 574 declarations**, all 6 linters pass.
- `check-orphans`: **380/380 modules reachable** from `PhysProof.lean` (both
  new modules wired in the same commit that created them).
- `assert_no_sorry` + `assert_pure_kernel` on all 15 new theorems.
- `detect-degenerate-witness`: 0 registry violations, 5 entries, and the
  binding check verified by a *corrected* positive control (the first one
  never negated).
- `audit-the-audits --self-test`: 10 assertions, 3 of them negative controls
  that must flip.
- Emission: 88/100 before the close-out events; one PLG-gate failure traced to
  the auto-generated briefing SVG being emitted as `insight` rather than
  `figure` — a spec/site drift since s614, fixed at
  `mark-briefing-ingested.sh:188`.

## Files modified

```
 PhysProof/Analysis/Matrix/DeterminantDerivative.lean            | new, ~330
 PhysProof/Geometry/FiberBundle/MatrixHorizontalLift.lean        | +~230
 PhysProof/Physics/QFT/Constructive/RenormalizationGroupStatementAudit.lean | new, ~300
 PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean    | +10 (comments only)
 PhysProof.lean                                                  | +2 imports
 scripts/audit-the-audits.py                                     | new
 scripts/mark-briefing-ingested.sh                               | 1 line
 Makefile                                                        | +2 targets
 .refused-escapes.json                                           | +1 entry
```

## Activity log highlights

- `discovery su_det_conservation` — pre-flight measured on both shelves;
  Mathlib's det-of-exponential is an open TODO, but `det_updateRow_sum` is the
  whole algebraic half under a name I would not have searched for.
- `proved MatrixDeterminantDerivative.hasDerivWithinAt_det` — Jacobi in house.
- `proved MatrixHorizontalLift.matrixLift_det_one` — the named next brick.
- `insight matrixLift_mem_specialUnitaryGroup` — the grade note, stated rather
  than papered over.
- `proved …_of_hasDerivWithinAt` — the bridge, built the session it was named;
  three of its four price components were wrong in my favour and the real gap
  was one I had not listed.
- `counterexample uv_stability` — 56 frozen sessions, and the door was unlocked.
- `discovery uv_stability` — and the repair is specific, not hopeful.
- `insight refused_escapes_registry` — the prohibition now fires, and my first
  attempt to test it was itself vacuous.
- `insight emission_plg_gate` — the denominator bug: the gate was failing on a
  photograph of a loaf.
