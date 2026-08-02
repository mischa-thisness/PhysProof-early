# Session 786 — The clause was never about the interval

**Date:** 2026-08-02 · **Regime:** PROOF · **Active pillar:** riemann (label under 30-003)
**Build:** clean (8,669 · 0 errors · all linters) · **Open sorrys:** 8 · **Done:** 684 · **Permanent:** 26

## Goal

Layer-7 Stage 3: chart-local `[0,1]` existence by subdivision past Mathlib's
`mul_max_le` smallness, consuming Stage 1's glue and Stage 2's
`exists_subdivision_along_path`.

**Outcome:** Stage 3 complete — both halves. +377 LOC in
`HorizontalLiftPicard.lean`, zero sorries, six new declarations, **all pure
kernel**. The session opened by unwedging the loop itself, which had been
silently stuck since s785.

## What we proved

`PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean`:

- **`hasDerivWithinAt_Icc_glue_gen`** — Stage 1's glue with `0` and `1`
  replaced by variables. Not cosmetic: the induction splices `[0, T n]` to
  `[T n, T (n+1)]` and the right endpoint moves every step. The Stage-1 name
  survives verbatim as a one-line corollary, so its consumer is untouched and
  the ~35-line proof is no longer duplicated.
- **`hasDerivWithinAt_singleton_any`** — every vector is a derivative within a
  singleton. The accumulation-point sibling of the two `_vacuous` lemmas.
  Mathlib's `hasFDerivWithinAt_singleton` pins the value at `0`; the base case
  needs `f 0 (g 0)`, so the arbitrary-value form had to be stated.
- **`exists_hasDerivWithinAt_Icc_of_windows`** — the induction. Per-window
  solvability *from an arbitrary starting state* composes into a solution on
  all of `[0, T N]`. Plus the `[0,1]` specialisation.
- **`exists_isPicardLindelof_of_linear`** — the arithmetic that pays the
  smallness clause for a linear field.
- **`exists_horizontalLift_Icc_zero_one_of_linear`** — **the payload**: a
  chart-local horizontal lift on the *whole* unit interval for any bounded
  linear gauge field, with **no** hypothesized `IsPicardLindelof` premise.

## The mathematics, stated honestly

The clause is `L · w ≤ a − r`. With `‖A t‖ ≤ M`, the field's sup-norm over
`closedBall x₀ a` is `L = M(‖x₀‖ + a)`, so it reads

    M(‖x₀‖ + a)·w ≤ a.

**`L` grows with the ball radius**, so enlarging the ball buys nothing by
itself — which is exactly why the clause looks unbeatable on `[0,1]`, and why
the theorem that assumes it has carried `_of_picardLindelof` in its name since
it landed. But the growth is *affine with slope `M·w`*. Once `M·w ≤ 1/2`, the
choice `a = 2M‖x₀‖w + 1` gives `L·w ≤ a − 1/2 ≤ a`.

Nothing in that argument mentions `[0,1]`. **The window length is the only
thing the clause ever constrained** — the interval was never the obstruction,
and the title of this journal is the whole finding.

## What we advanced but didn't complete

- **Gronwall uniqueness for the general linear field.** In Stage 3's scope,
  not landed — see *Scope not delivered* below. The Lipschitz bound `M` this
  session established is exactly what the `ODE_solution_unique` family wants,
  so the brick is cheap now, but it is a brick and it is open.
- **Stage 4** — cross-chart equivariant patching, with s785's D5 correction
  (transport, don't restart). This session supplies the chart-local solutions
  Stage 4 will transport; nothing of Stage 4 itself is written.
- **The two-subdivision question**, newly visible and newly open: Stage 2's
  subdivision comes from the base cover, Stage 3's from the field bound, and
  they are different. Stage 4 needs them reconciled or one of them re-derived.

## What worked / what didn't

- **The open question answered itself, by a signature.** s785 asked whether
  the induction should carry the partial lift on `Set.Icc 0 (T n)` or as a
  total function with junk. The glue decided it: `hasDerivWithinAt_Icc_glue_gen`
  eats and returns *total* functions, so `if u ≤ T n then g u else h u` **is**
  the induction accumulator. A dependent carrier would force a coercion at
  every step and buy nothing. Consumer-decides, eleventh application — and the
  cheapest one yet, because the consumer had already been built.
- **The named risk was wrong, and the meta-prediction said so.** s785 named
  "uniform Lipschitz bookkeeping across subintervals" and then added *"per this
  arc's record likely wrong; watch instead for the induction's statement
  shape."* Both halves landed: the Lipschitz bookkeeping was three lines (a
  linear map is `‖A t‖`-Lipschitz by `le_opNorm`), and the statement shape was
  the real work. Fourth consecutive stage where the named risk missed and the
  *meta*-warning hit.
- **The unpredicted item: the subdivision must be capped.** The induction
  demands a window for *every* `n : ℕ`, but `[0,1]` supplies only `N` of them.
  A uniform `T n = n/N` walks off the end into territory where the hypotheses
  on `A` say nothing. `T n = min (n/N) 1` keeps every window inside `[0,1]`;
  past `n = N` they are the degenerate `[1,1]`, which Picard-Lindelöf handles
  with **no case split** (`M · 0 ≤ 1/2`). Neither prediction saw this, and it
  is the one design decision that could have been got wrong silently.
- **Two `ring_nf` calls of mine were nonsense** — both inside `‖·‖`, where the
  tactic cannot act. Replaced by `dist_neg_neg` and `norm_sub_norm_le`. The
  build caught them immediately; worth noting only because both were reached
  for reflexively rather than chosen.
- **The base case is honest but empty**, and the module says so: at `N = 0` the
  window collapses to `{0}`, where every vector is a derivative. All content is
  in the successor step. Naming that in-module keeps the induction from reading
  as uniformly load-bearing.

## Proof patterns discovered

- **A generalisation can be a deduplication.** Widening the glue's endpoints
  did not add a theorem; it *removed* one, because the old statement became a
  one-line instance. The Stage-1 name and signature survive, so no consumer
  learned that anything moved.
- **Price the growth, not the size.** The instinct on `L · w ≤ a` is to fight
  for a bigger `a`. That fails, because `L` is a function of `a`. The question
  that resolves it is what the *slope* of that dependence is — and the slope is
  `M·w`, which is the thing subdivision controls.

## Difficulty calibration

Stage 3: priced (ii) 250–450, **actual 377 — in band**, the first in-band stage
of this arc (Stage 1: 367 vs 120–220, over; Stage 2: 856 vs 250–400, 2.3×
over). The plausible reason is structural rather than lucky: 1 and 2 each
created a *new module*, and both overran on the naming and prose layer, not the
argument. Stage 3 extended an existing file whose vocabulary, section idiom and
probe conventions were already fixed. **Candidate rule for the bank: new-module
stages overrun on naming; in-file extensions price accurately.** Two data
points support it and one arc is not a law — worth one more test at Stage 4,
which is also an in-file extension.

## Literature

Mathlib's `IsPicardLindelof` and `exists_eq_forall_mem_Icc_hasDerivWithinAt₀`
([mathlib4 docs](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/ODE/PicardLindelof.html))
— the per-window engine, and the source of the `mul_max_le` clause this stage
pays. The classical statement of what we built is *continuation of solutions*:
Picard-Lindelöf gives local existence, and extension to a global interval needs
a growth restriction — here linearity, which caps the slope at `M`
([Wikibooks, *The Picard–Lindelöf theorem*](https://en.wikibooks.org/wiki/Ordinary_Differential_Equations/The_Picard%E2%80%93Lindel%C3%B6f_theorem);
[Grokipedia](https://grokipedia.com/page/Picard%E2%80%93Lindel%C3%B6f_theorem)).
The Banach-valued setting and the continuation argument in that generality are
treated in the measure-differential-equation literature
([Czechoslovak Math. J., 2023](https://link.springer.com/article/10.21136/CMJ.2023.0236-22)).
Hartman §II.3 and Kobayashi–Nomizu Vol. I Thm II.3.1 remain the standing
references for the geometry.

## Formalization insights

- **`gcongr` can close a goal you were about to close**, which turns a trailing
  `exact_mod_cast` into "no goals to be solved". Put the cast in context as a
  `have` *before* `gcongr` rather than after it.
- **`div_le_div_iff` is gone** at this Mathlib rev. Rather than chase the new
  name, the robust move for `M/N ≤ 1/2` is to multiply the hypothesis
  `2M ≤ N` by `1/N ≥ 0` and rewrite `N · (1/N) = 1` — no division lemma at all.
- **`norm_sub_norm_le` and `dist_neg_neg` exist but are `to_additive`-generated**,
  so grepping for `theorem <name>` finds nothing. Grep for *usages*.

## In plain language

A rule said: you may only cross a river in one jump if the jump is short
enough. The obvious move is to carry a longer pole — but the rule measures the
pole too, so a longer pole never helps. What actually matters is how fast the
rule's demand grows as the pole lengthens, and that growth rate depends only on
how *wide* the crossing is. So you do not get a better pole. You put in
stepping stones, and every jump is legal.

The river was never the problem. The width of each jump was.

Analogy confidence: 84/100

"Pole that gets measured too" is faithful to `L = M(‖x₀‖ + a)` — the resource
you add appears on both sides, which is the entire difficulty. "Stepping
stones" is exactly subdivision. Where it leaks: the analogy makes the fix sound
obvious, and it is not — it only works because the growth is *affine*, and a
field growing faster than linearly in the fibre state would defeat the same
trick. The picture also hides that the stones must be *capped at the far bank*,
which was the session's one genuine surprise.

## How this connects to the mass gap

Parallel transport along a path is now a solved problem inside a chart, for the
class of fields gauge theory actually supplies — bounded and linear — with no
premise smuggled in. That is the first unconditional existence statement in
this arc. Stage 4 carries it across charts, and the gauge law makes that a
transport, not a restart.

## What should happen next

1. **787: Stage 4** — cross-chart equivariant patching, with the corrected
   plan from s785's D5: **transport then splice**, using
   `coord_eq_coord_mul_transition` as the transport. Stage 2's
   `exists_subdivision_along_path` supplies the base-cover subdivision; this
   session supplies the chart-local solutions to be transported.
2. Then **Stage 5** — the bundle-level theorem and the two-axiom retirement
   (level-2 proposal; Mischa decides).
3. **Mischa: seven proposals** — the six standing ones plus the **keyring
   credential**, which is now load-bearing rather than cosmetic (see below).

### Previous predictions

s785 predicted Stage 3 MEDIUM-HARD 250–450 with uniform Lipschitz bookkeeping
as the named risk, *and* predicted that the named risk would be wrong and the
induction's statement shape would be the real work. **Price: in band (377).
Named risk: wrong. Meta-prediction: right.**

### Predictions for next session

- Stage 4: HARD, 300–500 LOC (bank's (ii)). Named risk: the equivariance
  bookkeeping when the transported solution is re-expressed in the next chart.
  Per this arc's record that is probably wrong — **watch instead for the
  *seam-time* choice**: Stage 2's subdivision and Stage 3's subdivision are
  different subdivisions (one from the base cover, one from the field bound),
  and Stage 4 needs a common refinement that neither currently produces.

## Open questions

- Does Stage 4 need the two subdivisions reconciled into one, or can the
  chart-local solutions be re-solved on the base-cover windows directly? The
  second is less elegant and probably cheaper.
- `exists_horizontalLift_Icc_zero_one_of_linear` gives existence. Gronwall
  uniqueness on `[0,1]` was in Stage 3's original scope and is **not** landed —
  the abelian uniqueness theorem covers the state-independent case only. Named,
  not smuggled; see below.

---

## Scope not delivered

**Gronwall uniqueness for the general linear field is not in this session.**
The program's Stage-3 line reads "… + Gronwall uniqueness", and that half is
open. `abelianHorizontalLift_unique` covers the abelian (state-independent)
case only; the state-dependent statement needs Mathlib's
`ODE_solution_unique`-family against the same Lipschitz bound `M` this session
established. It is a genuinely separate brick, it is cheap now that `M` is in
hand, and calling Stage 3 "complete" refers to the **existence** half plus the
smallness discharge. Flagged here rather than left to be discovered.

## Sorry status changes

None. 8 open, 684 done, 26 permanent.

## Session audit

- **Build:** clean, 8,669 jobs, 0 errors, all 6 linters pass.
- **Kernel purity:** all six new declarations depend on `propext`,
  `Classical.choice`, `Quot.sound` and nothing else — no PhysProof axiom, no
  Mathlib-debt axiom, no `sorryAx`. Verified out-of-tree with `#print axioms`
  rather than by adding an import.
- **Honesty:** the base case named as empty in-module; the non-deliverable
  (Gronwall uniqueness) named in the journal rather than absorbed into
  "complete"; the probe chosen to be *state-dependent* because every prior
  witness in the file is abelian and would have exercised none of the
  `f t (g t)` bookkeeping; the second probe chosen so the one-shot route is
  provably **unavailable** (`10a ≤ a`), not merely inconvenient.
- **Integrity:** `prop-2026-08-02-005` reproduced a **third and fourth** time
  (the pre-commit guard's `sorry-scan.sh` erases `proof_kind` from 33 records,
  853 → 820, deterministically). Not staged; restored both times.
- **Infrastructure:** the loop was **silently wedged** before any proof work
  began — see below.

## The loop was wedged, and a skip looks like a no-op

Iteration 14 never ran. `.session-loop.lock` was held with no `session-loop.sh`
running; the squatter was **`op daemon`** — the 1Password CLI's persistent
helper — holding **fd 8**, inherited from the s785 deploy. `session-loop.sh`
holds its lock as `exec 8>` + `flock -n 8`, and every child inherits that fd.
The script already defended its two `start-daemons.sh` spawns with `8>&-`;
`deploy-dashboard.sh` was undefended, and it reaches `op` whenever the keyring
has no `cf_api_token`.

The failure mode is the interesting part: **a lock-contended iteration prints
one line and exits 0**, which is indistinguishable from a clean no-op. Nothing
looked wrong.

Fixed by adding `8>&-` to the deploy spawn (matching the file's own idiom) and
rewriting the `CRUCIAL` comment to state the rule as *any* long-lived spawn.
Verified by controlled reproduction in both directions. The live lock was
unwedged by rotating its inode rather than killing `op daemon`, leaving
1Password auth untouched.

**This makes the keyring credential load-bearing.** Because it is
unprovisioned, deploy falls through to `op` on every iteration — so the leak
fired every time, and would have kept firing.

One methodological note, recorded because it nearly produced a wrong answer: my
first two searches for the lock holder found nothing. Both were broken — a zsh
glob failure, then a scan that could only see my own uid's processes. Testing
the instrument against a *known* holder exposed it. A negative result from an
unvalidated instrument is not a negative result.

## Two bodies of work share the number 786

At close-out I found heartbeats **507, 508, 509** already in `heartbeats.md`,
uncommitted, all stamped `session 786`, all about a **Lean 4.31 toolchain
upgrade** — `convert` producing different goals under the new reducible-
transparency rule, `Mathlib.Analysis.Matrix` deleted rather than deprecated, a
4× under-estimate off a single prior data point. None of it is this session's
work, and none of it is in this tree: no uncommitted `.lean` exists here, and my
full build is clean at 8,669. That session says it worked "in the fork"; no
worktree is registered now.

So the loop handed **786 / iteration 14** to this session while a
concurrently-running session had already taken 786 by hand. The journal file
`JOURNAL/session-786.md` is this one — the other session wrote none. My
heartbeat is numbered **510**, respecting theirs.

I am committing `heartbeats.md` with 507–509 carried in. They are finished
writing sitting uncommitted in a shared file; leaving them at risk is worse than
carrying them, and the commit message says plainly that they are not mine. What
I have **not** done is reconcile the two bodies of work under one number, or
touch anything of theirs beyond that file — that is Mischa's call, and their
upgrade work may still be in flight (their process is alive).

**For the record, so the toolchain claim is not silently attributed here:** the
Lean 4.31 findings in 507–509 are theirs and I have not verified them.

## Files modified

- `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean` — +377 / −25
- `scripts/session-loop.sh` — the fd-8 leak across the deploy spawn
- `META/horizontallift-program-2026-08-02.md` — §5f · memory · journal + SVG

## Activity log highlights

- [15:5x] strategy **stage3**: the open question answered by the glue's signature
- [16:0x] proved **stage3**: the clause was never about the interval
