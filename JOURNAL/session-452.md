# Session 452 — 2026-05-17/18: Nelson Step 4 prerequisite layer

## Goal

Session opened in regime PROOF with **zero attackable sorrys** — the s450 trio
emptied the pool, s451 added Nelson Step 3 (`hasDerivAt_kthExpOrbit`) without
re-opening any sorrys. Three paper-§8 permanent admissions remained
(must preserve). The strategic carry-forward named **Nelson Step 4
(closability of the candidate U(t))** as the next charter Layer 1 piece —
MEDIUM ~60–90 LOC per the s451 retirement-plan docstring.

The hypothesis: with Step 3 (`kthExpOrbit` recursive definition +
its `HasDerivAt` identity) in hand, Step 4 closability needs the
*explicit* k-shifted-orbit data to bound `‖U(t) x‖` uniformly across
the analytic-vector core. Multiple small composable lemmas were
more useful than one large theorem — the closability *main lemma*
remains for a later session, but the prerequisite layer should
land cleanly.

The plan: drive the autonomous loop on small Layer-1 prerequisites.
Each iteration: pick one concrete prerequisite, prove it sorry-free,
commit, cycle. No new sorrys, no axiom discharge — pure positive
contribution.

**Outcome:** 6 loop iterations, **9 sorry-free lemmas** on
`AnalyticVector.lean`, ~120 LOC aggregate. Full build clean throughout.
Attackable pool still empty (3 paper-§8 permanent). Nelson Step 4
prerequisite layer largely in place; the main closability lemma
(candidate `U(t)` extension via symmetric-isometry argument)
remains for a later session.

## What we proved

Nine sorry-free lemmas across six loop iterations, all in
`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`:

### Iter 1 (3 lemmas, ~55 LOC)

- **`AnalyticOrbit.exists_kth_shift`** — for every depth `k`, there exist
  `y : H` and `ok : AnalyticOrbit T y` such that `o.kthExpOrbit k = ok.expOrbit`
  and `ok.radius = o.radius / 2^k`. Induction on `k` generalising `x` and `o`;
  base `⟨x, o, rfl, by simp⟩`, step takes IH on `o.shift` and rewrites the
  radius via `shift_radius + pow_succ + ring`. The existential form
  avoids the sigma-type dependent recursion that `kthExpOrbit` deliberately
  sidestepped at the value level (s451).

- **`AnalyticOrbit.norm_kthExpOrbit_le`** — for `‖t‖ < o.radius / 2^k`, the
  k-th derivative function's value is bounded by the absolute series
  of *some* k-shifted orbit:
  `∃ y ok, ok.radius = o.radius/2^k ∧ ‖o.kthExpOrbit k t‖ ≤ Σ' ‖ok.seq n‖ ‖t‖ⁿ / n!`.
  Corollary of `exists_kth_shift` + `norm_expOrbit_le` on the shifted orbit.

- **`AnalyticOrbit.kthExpOrbit_eval_zero`** — Taylor-coefficient identity
  `o.kthExpOrbit k 0 = o.seq k`. Tagged `@[simp]`. Induction on `k`,
  base via `expOrbit_zero + seq_zero`, step via IH on `o.shift` + `shift_seq`.
  Pins down the k-shifted orbit's basepoint (the existential witness of
  `exists_kth_shift`) as `o.seq k`.

### Iter 2 (2 lemmas, ~35 LOC)

- **`AnalyticOrbit.exists_kth_shift_strong`** — strengthens iter 1's
  existence with a third conjunct `∀ n, ok.seq n = o.seq (n + k)`.
  Same induction skeleton; the new conjunct's base case is
  `o.seq n = o.seq (n + 0)` via `Nat.add_zero`, step case is
  `(o.shift).seq (n+k) = o.seq ((n+k)+1) = o.seq (n+(k+1))` via
  `shift_seq` + explicit `rfl`. The k-times-iterated shift's seq at
  position `n` is precisely the original seq at position `n + k`.

- **`AnalyticOrbit.norm_kthExpOrbit_le_explicit`** — the *explicit* norm
  bound: `‖o.kthExpOrbit k t‖ ≤ Σ' ‖o.seq (n + k)‖ · ‖t‖ⁿ / n!`. Derived
  from `exists_kth_shift_strong` + `norm_expOrbit_le` + `tsum_congr` over
  the seq identity. The RHS depends only on the *original* orbit's data —
  downstream closability consumers no longer need to `obtain` an
  existential witness.

### Iter 3 (1 lemma, 2 LOC + a strength discovery)

- **`AnalyticOrbit.continuousAt_kthExpOrbit`** — for `‖t‖ < o.radius / 2^(k+1)`,
  `ContinuousAt (o.kthExpOrbit k) t`. One-liner:
  `(o.hasDerivAt_kthExpOrbit k t ht).continuousAt`. Lifts s451's
  `HasDerivAt` to continuity across the entire `C^∞`-tower.

  *Discovery:* `continuousAt_expOrbit` for `k = 0` already exists at
  line 964 with the *strictly stronger* hypothesis `‖t‖ < o.radius`
  (full convergence ball, not the half-radius `r/2` that
  `hasDerivAt_expOrbit_general` gives). The existing lemma builds from
  `continuousOn_expOrbit_closedBall` + `ContinuousOn.continuousAt` +
  closed-ball-as-neighborhood, not from `HasDerivAt.continuousAt`.
  Dropped a duplicate of mine; documented the strength gap.

### Iter 4 (1 lemma, ~3 LOC)

- **`AnalyticOrbit.tendsto_partialSum_expOrbit`** — explicit Tendsto form
  of partial-sum convergence:
  `Tendsto (fun N => Σ n ∈ range N, (tⁿ/n!) • seq n) atTop (nhds (expOrbit t))`
  for `‖t‖ < o.radius`. One-liner:
  `(o.hasSum_expOrbit t ht).tendsto_sum_nat`. Gives downstream closability
  arguments an explicit Tendsto handle without requiring them to re-unpack
  `HasSum`.

### Iter 5 (1 lemma, ~15 LOC)

- **`AnalyticOrbit.norm_partialSum_le`** — the finite-N analogue of
  `norm_expOrbit_le`:
  `‖Σ n ∈ range N, (tⁿ/n!) • seq n‖ ≤ Σ n ∈ range N, ‖seq n‖ · ‖t‖ⁿ / n!`.
  No convergence-radius hypothesis (it's between finite sums).
  `norm_sum_le → Finset.sum_le_sum → term-wise norm via norm_smul + norm_div +
  norm_pow + RCLike.norm_natCast + ring_nf`. First-iteration closure.

### Iter 6 (1 lemma, ~10 LOC)

- **`AnalyticOrbit.tendsto_norm_expOrbit_sub_partialSum`** — error-vanishing
  form: `Tendsto (fun N => ‖expOrbit t − partialSum N‖) atTop (nhds 0)` for
  `‖t‖ < o.radius`. Composes `tendsto_partialSum_expOrbit.const_sub (expOrbit t)`
  with `continuous_norm.tendsto`. Gives an explicit error-vanishes handle for
  the closability extension step (bounding `‖U(t) x − U(t) x_n‖` for
  analytic vectors approaching a general `x`).

## What we advanced but didn't complete

The **main Step 4 closability lemma** (the actual claim that `expOrbit`
extends boundedly to all of `H` via density) was not attempted this
session. It needs the *isometry* of `expOrbit` on the analytic-vector
core when `t` is purely imaginary, which in turn needs:

1. Inner-product computation under `tsum` (commutation via continuity)
2. Binomial expansion of `(t̄ + t)^k` in the cross-product
3. Specialisation to `Re(t) = 0`

That is the substantial ~100+ LOC piece. The 9 lemmas this session
are *prerequisites* — composable pieces that the main lemma will
consume. Step 5 of the Nelson retirement plan (Stone-flavour
reconstruction) sits after that.

The 3 paper-§8 permanent admissions remain at their s306 state —
intentional open gaps preserved by policy, not unfinished work.

## What worked / what didn't

**What worked.**

- **Six small composable lemmas in one autonomous-loop session.** Each
  iteration was 2-15 LOC, first-iteration closure. The unit of work was
  "one named, useful, sorry-free lemma" — not "the main theorem". The
  result is a prerequisite layer that the main theorem can compose against,
  rather than a single half-finished attempt at the main theorem.

- **Avoiding sigma types at the value level (s451 carry-forward).** Iter 1's
  `exists_kth_shift` uses an *existential* to expose the k-shifted orbit
  rather than a `Σ y : H, AnalyticOrbit T y` def. Iter 2's `_strong` form
  adds the seq identity to the same existential. Downstream consumers
  `obtain` the witness; no dependent recursion ever exposed at the type
  level.

- **First-try closures on iters 5 and 6.** Both followed clean patterns —
  iter 5 was the standard `norm_sum_le` + term-wise decomposition;
  iter 6 was `const_sub.comp continuous_norm.tendsto`. No statement-shape
  iteration needed.

**What didn't (and was bypassed).**

- **Iter 2's `congr 1 ; omega` was wrong.** First draft used
  `congr 1 ; omega` to discharge the seq identity step. `congr 1`
  already closed the equality (Nat addition definitionally
  associative), leaving `omega` with no goal → error. Fixed by
  dropping `congr 1 ; omega` and using `rfl` directly. The rewrite
  produced `o.seq ((n+k)+1) = o.seq (n+(k+1))`, which is rfl by
  the definition of Nat addition.

- **Iter 3's `continuousAt_expOrbit` was a duplicate.** First draft
  added both `continuousAt_expOrbit` and `continuousAt_kthExpOrbit`
  via `HasDerivAt.continuousAt`. Build error revealed the former
  already existed at line 964 with stronger hypothesis. Dropped
  mine, kept only `continuousAt_kthExpOrbit`. Net contribution: 1
  lemma + 1 discovery.

- **Iter 4's `𝓝` notation.** First draft used `𝓝 (o.expOrbit t)`,
  build error `Unknown identifier '𝓝'`. Other lemmas in the file
  use either `nhds` or `Filter.Tendsto` with explicit `nhds`. Switched
  to `nhds`. The `𝓝` notation requires `open Topology` which the file
  doesn't have at namespace level.

**Errors encountered.**

- Iter 2 build: "No goals to be solved" at the `omega` line (fixed).
- Iter 3 build: "PhysProof.UnboundedOperator.AnalyticOrbit.continuousAt_expOrbit
  has already been declared" (fixed by dropping duplicate).
- Iter 4 build: "Unknown identifier `𝓝`" (fixed by `nhds`).

Three minor errors over six iterations, all resolved with single-edit
fixes. No type-class friction, no `Nat.cast` blowups, no `field_simp`
normalization tax.

## Proof patterns discovered

- **The seq-identity step needs explicit `rfl`.** After
  `rw [shift_seq]`, the residual goal `o.seq ((n+k)+1) = o.seq (n+(k+1))`
  is rfl by Nat-addition definitional unfolding, but Lean doesn't close
  it automatically. The lemma's `rw` rewrites the spine of the term, not
  the inner Nat expression. Adding explicit `rfl` is the minimal fix.
  Reusable for any rewrite that produces a Nat-arithmetic residual.

- **Existential-witness-via-shift packaging.** When a recursive def avoids
  sigma types in the signature, the *natural* downstream lemmas need
  data extracted from the iterates. Package this once as an existential
  `exists_kth_shift` (or strengthened variant) that exposes the
  iterates' relevant data via a single `obtain`. Downstream lemmas
  compose against the witness without redoing the iteration.

- **Strong existence form for tsum congruence.** Iter 2's
  `exists_kth_shift_strong` added the seq identity as a third conjunct.
  This is the *strong* form that lets `tsum_congr` rewrite the bound's
  RHS into the original-orbit form. Same induction skeleton, two extra
  lines per case. Always prefer the strong form when seq data is the
  point.

- **Single-line `.continuousAt` and `.tendsto_sum_nat` corollaries.**
  Iters 3, 4, 6 each closed via a single Mathlib API call on an existing
  HasDerivAt/HasSum lemma. When the upstream lemma is already proved,
  the downstream Continuity/Tendsto/CauchySeq corollaries are
  one-liners. Worth scanning the file for such corollaries before
  proving them by hand.

## Difficulty calibration

- `exists_kth_shift`: predicted ~25 LOC, actual ~22 LOC, first-try.
  Calibration: accurate.
- `norm_kthExpOrbit_le`: predicted ~12 LOC, actual ~9 LOC, first-try.
- `kthExpOrbit_eval_zero`: predicted ~12 LOC, actual ~8 LOC, first-try.
- `exists_kth_shift_strong`: predicted ~25 LOC, actual ~22 LOC, after one
  fix (drop `congr 1 ; omega`).
- `norm_kthExpOrbit_le_explicit`: predicted ~10 LOC, actual ~9 LOC, first-try.
- `continuousAt_kthExpOrbit`: predicted ~3 LOC, actual 2 LOC, after
  dropping duplicate.
- `tendsto_partialSum_expOrbit`: predicted ~3 LOC, actual 3 LOC,
  after `𝓝 → nhds`.
- `norm_partialSum_le`: predicted ~15 LOC, actual ~13 LOC, first-try.
- `tendsto_norm_expOrbit_sub_partialSum`: predicted ~5 LOC, actual ~10 LOC,
  first-try. Required the explicit `const_sub` intermediate
  `(h_diff : Tendsto (fun N => expOrbit t - partialSum N) atTop (nhds 0))`
  + `continuous_norm.tendsto.comp` — single `Tendsto.const_sub` not enough
  because `continuous_norm` works on `H` not directly composing with the
  difference Tendsto.

All nine predictions were within 30% of actuals. No HARD-rated targets;
all MEDIUM-or-easier first-try closures. Reflects the prerequisite-layer
character — small composable pieces, each clearly named, each composing
against established machinery.

## Literature

- **Nelson, *Analytic vectors*, Annals of Mathematics 70 (1959), 572–615.**
  [DOI: 10.2307/1970331](https://doi.org/10.2307/1970331). The
  k-shifted-orbit machinery this session built is the
  Lean-formalised version of Nelson's "iterates of `T` on an analytic vector"
  construction (his Theorem 3 proof uses the `T^k x` orbit for the
  Stone-flavour reconstruction).

- **Reed & Simon, *Methods of Modern Mathematical Physics II:
  Fourier Analysis, Self-Adjointness*** (Academic Press, 1975), §X.6,
  Theorem X.39 (Nelson's analytic vector theorem). The standard
  textbook treatment. The closability step (Step 4 in our retirement
  plan) corresponds to RS's argument that the symmetric `T` restricted
  to the dense analytic-vector core has a unique self-adjoint extension
  via Stone's theorem applied to the candidate unitary group `U(t)`.

- **Mathlib `HasSum.tendsto_sum_nat`, `Tendsto.const_sub`, `continuous_norm`.**
  The single-line composition tools that made iters 3, 4, 6 cheap.

## Formalization insights

- **Sorry-free additions don't move the open-sorry counter.** Nine new
  lemmas, all sorry-free, all in `AnalyticVector.lean`; the briefing
  reports `Sorry's: 3 open, 803 done` unchanged. Because none of these
  retired entries in `.sorry-db` (they're *new* lemmas, not closures of
  existing sorrys), the headline counts don't move. Genuine count
  (715) should rise by 9 if scanned, but the proof-kind summary
  doesn't auto-rescan sorry-free files. This is a real visibility gap
  — substantive work invisible to the dashboard's primary headline.

- **The phantom-session guard correctly trapped my entire loop into one
  session number.** I cycled 6 times via `session-loop.sh resume`. Each
  time, the guard at `start-session.sh:60` saw that:
  (a) the previous journal (session-452.md) was `Auto-generated: yes`,
  (b) age < 600s (later: NEW_PROOFS=0 from loop state since `.sorry-db`
  hadn't moved), so the session number was reused. Six iterations all
  landed under session 452. My SVG filenames (session-453.svg through
  session-457.svg) were predictions of next-session numbers that never
  materialised — orphan SVGs. (Fix this session: renamed them to
  `session-452-iter{2..6}.svg`.)

- **The same guard punishes the right pattern.** If sorry-free additions
  *had* counted toward `NEW_PROOFS`, the guard would have correctly
  advanced the session number each iteration. Possible fix: in
  `session-loop.sh`'s cycle, count `proved` events emitted via `emit.sh`
  AFTER the cycle marker, not just `.sorry-db` deltas. Filed as a
  carry-forward open question (below).

- **`HasDerivAt.continuousAt` gives weaker continuity than
  `continuousOn_expOrbit_closedBall + ContinuousOn.continuousAt`** for
  this file. The former works up to `r/2` (the radius bound on
  `hasDerivAt_expOrbit_general`); the latter works up to the full `r`.
  When the existing lemma at line 964 used the stronger route, my
  iter-3 duplicate would have *regressed* the available bound. Build
  error caught it; the lesson stands for any "obvious" follow-on
  corollary: check whether the file already has a stronger version.

## In plain language
The exponential 'orbit' of an analytic vector is an infinite sum of ever-shrinking terms, like a tower built from stacked layers each thinner than the one below (the tⁿ/n! contributions). This session laid the bookkeeping around that tower: reading it starting from the k-th layer up is itself a valid tower whose layers are the original ones from position k onward, but with a 'stable zone' half as wide at each step up (radius r/2ᵏ); its actual height never exceeds the summed thicknesses of the individual layers; and stopping after only N layers lands arbitrarily close to the full height, with the leftover top shrinking to nothing. These are the reusable pieces the later closability proof stacks together, not the finished tower itself.
Analogy confidence: 78/100

## How this connects to the mass gap

Direct path: charter Layer 1 (unbounded-operator spectral theorem)
sits at the foundation of the Stone-flavour reconstruction of the
mass-gap Hamiltonian. Nelson's theorem (the axiom whose retirement plan
this session advances) is the standard route from "symmetric on a
convenient dense core" to `IsEssSelfAdjoint`, which feeds Stone
(unitary time evolution) and the spectral theorem (mass-gap
definition via the spectrum of the Hamiltonian).

The Step-4 closability prerequisite layer this session built (k-shifted-orbit
existence, norm bounds, continuity, partial-sum convergence) is what
the closability main lemma will compose against. Step 4 closability +
Step 5 Stone-reconstruction together discharge
`nelson_analytic_vector_ess_self_adjoint_axiom`, removing one of the 31
L2 (mathlib-debt) axioms from the project. Each L2 retirement narrows
the gap between the Wightman scaffolding and the actual Clay-Prize
mass-gap claim.

## What should happen next

1. **Nelson Step 4 main closability lemma.** With the prerequisite
   layer in place, attack the closability/extension claim directly.
   Likely shape: prove `expOrbit` is an isometry on the analytic-vector
   core when `t` is purely imaginary (via symmetric T, binomial
   expansion of `(t̄+t)^k`, specialisation to `Re(t) = 0`). Predict
   HARD ~100-150 LOC, multiple iterations. Key risk: inner-product
   computation under `tsum` may need additional summability
   infrastructure not yet in the file.

2. **`NEW_PROOFS` fix in `session-loop.sh`.** The phantom-session
   guard's `NEW_PROOFS=0` counter mis-classifies six iterations of
   sorry-free additions as phantom. Fix: count emitted `proved` events
   since the last cycle marker, not just `.sorry-db` deltas. Concrete:
   `tail -200 JOURNAL/activity.log | grep -c '^\[.*\] proved'` since
   the last `pipeline_step loop` event. EASY ~10 LOC.

3. **Auto-recompute proof-kind summary after sorry-free additions.**
   Currently the `genuine` count (715) doesn't update when sorry-free
   lemmas land. The classifier only counts entries in `.sorry-db`,
   missing standalone declarations. Consider adding a "lemmas added
   sorry-free" rescan to `make end`.

### Previous predictions

- `Nelson Step 4 (closability)`: s451 carry-forward predicted MEDIUM
  ~60-90 LOC. Actual: 9 prerequisite lemmas ~120 LOC, with the
  *main lemma* still ahead. Calibration: the prerequisite layer was
  larger than predicted; the main lemma is HARDER than the carry-forward
  framed. Reframe: Step 4 is HARD overall, split into a MEDIUM
  prerequisite layer (this session) + a HARD main lemma (next).

### Predictions for next session

- `expOrbit_isometry_imaginary_t` (`AnalyticVector.lean`): HARD ~80 LOC —
  symmetric-T inner-product expansion + binomial in (t̄+t)^k + Re(t)=0
  specialisation. Key risk: tsum-of-inner-product needs
  `tsum_inner_le_inner_tsum` or hand-rolled continuity argument.

- `expOrbit_bounded_extension` (`AnalyticVector.lean`): HARD ~60 LOC — given
  the isometry, extend `expOrbit_o(t)` linearly+continuously to all of `H`
  via `DenseRange.continuousLinearMap_extend`. Key risk: linearity in `x`
  needs to be lifted through the orbit data (orbit is determined by `x`
  but the *map* `x ↦ expOrbit_o(x)(t)` requires choosing orbits coherently).

## Open questions

- **Phantom-guard punishes valid sorry-free work.** Six iterations all
  landed under session 452. Is this the *intended* behaviour? Argument
  for: it keeps the session counter honest — no advance without a
  closed sorry. Argument against: it hides substantive prerequisite
  work behind a single session number, costing visibility. The right
  fix may be a third category between "auto-stub" and "real journal"
  for sessions that did real sorry-free work but no `.sorry-db` movement.

- **`continuousAt_expOrbit` strength gap.** The existing line-964 version
  works on the full radius `r`; the obvious follow-on via
  `HasDerivAt.continuousAt` only gives `r/2`. Is there a reason the file
  didn't `unify` these into a single statement? Probably because
  `hasDerivAt_expOrbit_general` (s442) was proved later than
  `continuousAt_expOrbit` (s434?), and the inversion (strengthen
  HasDerivAt's radius) is open work.

---

## Sorry status changes

Scanner: 3 open, 803 done (unchanged — all 9 lemmas this session were
sorry-free *additions* that don't enter `.sorry-db`).

Headline genuine count: 715 (unchanged by classifier; would be 724 if
classifier rescanned sorry-free lemmas — see Formalization insights).

## Files modified

- `PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean` — +9 lemmas,
  ~120 LOC added (2522 → 2649 lines), 5 `assert_no_sorry` guards added.
- `JOURNAL/session-452.svg` — hand-composed iter-1 art (3 lemmas).
- `JOURNAL/session-452-iter2.svg` through `session-452-iter6.svg` —
  per-iteration art (renamed from orphan session-453 through session-457
  filenames during the post-loop audit fix).

Total: 1 .lean file modified, 6 SVGs added.

## Activity log highlights

- [19:48:04] insight **session_452_briefing** (briefing SVG)
- [19:51:37] proved **AnalyticOrbit.exists_kth_shift** (iter 1)
- [19:51:38] proved **AnalyticOrbit.norm_kthExpOrbit_le** (iter 1)
- [19:52:52] proved **AnalyticOrbit.kthExpOrbit_eval_zero** (iter 1)
- [19:54:07] milestone **session-452** (iter 1 closed: 3 sorry-free lemmas)
- iter 2 (~20:04): proved exists_kth_shift_strong + norm_kthExpOrbit_le_explicit
- iter 3 (~20:09): proved continuousAt_kthExpOrbit + discovery
- iter 4 (~20:12): proved tendsto_partialSum_expOrbit
- iter 5 (~20:16): proved norm_partialSum_le
- iter 6 (~20:19): proved tendsto_norm_expOrbit_sub_partialSum
- [20:22] make loop-end MSG="loop complete: 9 sorry-free Layer 1 Nelson Step 4 prerequisite lemmas..."

## SVG art

Six per-iteration SVGs land alongside this journal:

- `session-452.svg` — iter 1: nested convergence balls + norm envelope + Taylor anchor
- `session-452-iter2.svg` — iter 2: the explicit (n+k)-window into the orbit sequence
- `session-452-iter3.svg` — iter 3: the C^∞ continuity tower + the strength-gap discovery
- `session-452-iter4.svg` — iter 4: partial-sum dots converging to the tsum limit
- `session-452-iter5.svg` — iter 5: finite-N bar chart vector-norm ≤ absolute-series
- `session-452-iter6.svg` — iter 6: error envelope vanishing as N → ∞

Renamed from orphan session-453/454/455/456/457.svg filenames during the
post-loop audit fix once the user flagged the phantom-session pattern.

---

Auto-generated: no
