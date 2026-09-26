# Session 900 — 2026-08-31

## Goal

Autonomous loop, iteration 5. The briefing's ranked #1 was
`horizontalLift_unique` with `horizontalLift_exists_unconditional` as the wall
rotation — but `DIRECTIVES.md` s840 records that both were *deliberately* given
honest open statements when the jointly-inconsistent `horizontalLift_ode_*`
axiom pair was deleted, so neither is an attackable target. The real objective
was the one `CLAUDE.md` and `make road-next` both name: **road-002
`U6b-general-c1`**, the last open unit of the holonomy-identification road.

**Outcome: road-002 COMPLETE (17/17).** The target claim is proved for every C1
planar connection, pure kernel. Then, with the road closed, road-001's open unit
was picked up, found under-priced exactly as its own note warned, and re-priced
with a refutation. Three commits, all pushed. Full build clean throughout.

## What we proved

### `generalC1_identification` — road-002's target claim (`GeneralC1Assembly.lean`)

For **every** `PlanarConnectionC1`, the holonomy around `∂([0,ε]²)` based at the
origin is

    ‖plaquette − (1 − ε²•F(0,0))‖ ≤ η·ε²   for every η > 0 and all small ε

with `F = ∂₁A₂ − ∂₂A₁ + ⁅A₁,A₂⁆` — the **full** field strength, derivative half
and commutator half. 13 declarations, 0 sorry, every one `assert_pure_kernel`;
`#print axioms` on the headline reads exactly `propext, Classical.choice,
Quot.sound`, verified independently with `lake env lean`.

The constant case (U6a, s896) closed by an exact exponential identity —
`H·(e^Y e^X) = e^X e^Y` turns `H − 1` into an ordering difference — that has no
analogue here: a general C1 connection's four edges are *transports*, not
exponentials. So every edge had to be expanded by hand and the four-edge
cancellation carried at second order. Every ingredient for that had been landed
across s888–s899; this session was the chaining, and the route needed no unknown
step.

Five error budgets, all driven below `η/5·ε²` by a single `δ`:

1. **the model remainder** — `norm_plaquette_sub_model_le` (U6b-vii) reduces the
   plaquette to `1 + ΣX + (ΣQ + cross)`, with the three-level `prodErr2` budget;
   shown `O(ε³)` on `[0,1]` by a monotone-then-scale argument
   (`prodErr2_mono` → `prodErr2_le_cubic`, three times);
2. **the first-order sum** — `sq_firstOrder_sum` turns `L+U+R+B` into
   `firstOrderTerm ε ε`, which `firstOrderTerm_extraction` (U4) identifies as
   `ε²•(∂₂A₁ − ∂₁A₂)(0,0) + o(ε²)`;
3. **the Dyson sum** — `norm_dysonPair_sub_sq_le` twice, pairing each edge with
   the *opposite* one, gives `ΣQ ≈ L² + U²`;
4. **the bracket** — `secondOrder_model_collapses_star` turns `L²+U²+cross` into
   `⁅R,B⁆` plus leftovers, and `bracket_extraction` (U6b-vi) identifies `⁅R,B⁆`
   as `ε²•⁅A₂,A₁⁆(0,0) + o(ε²)`;
5. **the leftovers** — six terms, each carrying a transverse difference (`L+R`
   or `U+B`), each `o(ε)` against an `O(ε)` partner via `sqLR_small` /
   `sqUB_small`.

The two halves meet *exactly*: `⁅A₂,A₁⁆ = −(A₁A₂ − A₂A₁)` and
`(∂₂A₁ − ∂₁A₂) = −(∂₁A₂ − ∂₂A₁)`, so their sum is `−F` and the target is
`1 − ε²•F`. The whole assembly is one `linear_combination (norm := abel)` over
the collapse identity and that sign fact.

Both non-degeneracy witnesses are now **corollaries of one theorem** rather than
separate proofs: the constant family, and `sqrtShear` — the U6d counterexample
whose `ε^{5/2}` deviation *refutes* the road's original `K·ε³` rate.
`sinShear` could not serve: it is `C^∞`, its deviation is `O(ε⁴)`, and it
satisfies even the refuted form comfortably. A witness that cannot fail is not
evidence.

### `sinShift_no_global_modulus` + `sinShift_window_modulus` — the prerequisite repair

`norm_dysonPair_sub_sq_le`, as landed at s898, demanded its coefficient-
difference bound **globally** (`∀ t`). The `A, A'` a rectangle hands it are the
same component read at two values of the transverse coordinate, and their
difference is small only *on the window*: a bounded, jointly continuous field
need not be uniformly continuous on the line.

Rather than leave that as a docstring reason, it is a theorem. `sinShift s t =
sin(s·t)` is bounded by 1 and jointly continuous, and its slices at `0` and `ε`
differ by the **full amplitude** at `t = π/(2ε)` — for every `ε > 0`, with the
witness running off to infinity exactly as the window shrinks. The companion
`sinShift_window_modulus` shows the *restricted* form is satisfiable for the
same field (`≤ ε²` on `[0,ε]`), so the weakening is shown to be exactly right
rather than merely weaker. Three lemmas took the new hypothesis; they had no
call site outside their own chain.

### `stepApprox_convergence_refuted` — road-001 U3's pricing (`PVMIntegration.lean`)

road-001's U3 note claimed the six `integralBounded`-core headline carriers
"clear when the def clears", *and* that the def "cannot simply re-prove
convergence: the axiom is REFUTED, i.e. measurable-`f` stepApprox convergence is
FALSE in general." The first half was measured. The second was prose.

Now a theorem, from the s800 countermodel one level up. At the Dirac PVM on
`1/3` exactly one grid cell carries mass, so `stepApprox` applied to `1` is
exactly `f` at that cell's left endpoint — `stepApprox_diracPVM_third` states
once the single-surviving-cell argument s800 had inlined. At even levels `2k`
that endpoint is the truncation `θ_{2k}`, and `refutationSymbol` was built to
alternate along `k`, so the sequence reads `0, 1, 0, 1, …` and has no limit.
Stated in hypothesis form and pinned with
`assert_not_axiom … uses weighted_stepFun_L2_convergence`, so the kernel checks
the countermodel instead of inheriting `False` from the environment.

## What we advanced but didn't complete

**road-001 U3a** — split out with the pricing attached, and its *shape
measurement* done so the next session starts from it. Two of the three candidate
repairs are ruled out. The main consumer is `tfc`, the truncated functional
calculus: `tfc f n = fun t => if ‖f t‖ ≤ n then f t else 0` is a **hard
truncation**, discontinuous at the level set even when `f` is continuous — and
the discontinuity is the mechanism of `integralUnbounded`'s domain truncation,
not an incidental choice. So neither `integralBoundedContinuous` (`Continuous f`)
nor `BorelPVM.integralBoundedB` (`UniformContinuous f`, checked at the
definition) can serve it. Only "carry the convergence explicitly" survives, and
that moves the burden to supplying convergence *for* `tfc` — prop-2026-08-08-005's
two multi-session Layer-1 routes. Consumer surface measured too: 76 sites in
`PVMIntegration.lean`, 41 in `SpectralTheorem.lean`, 1 in
`SpectralGeneralCaseAudit.lean` — a two-file migration, materially smaller than
the 53-carrier census suggests, because most carriers are transitive.

**road-003 U4b-iii** — untouched by design. It is blocked on an unanswered
level-3 decision (`prop-2026-08-31-001`: whether `WilsonLoopExpectation` should
carry `β` as a field). Per `AUTONOMY.md` that is propose-and-wait, and nothing
else on that road is blocked by it.

## What worked / what didn't

**Worked — reading `DIRECTIVES.md` against the ranked objective.** The briefing's
#1 and its wall rotation were both declarations that s840 deliberately opened.
Attacking either would have burned the session on a hole that is *supposed* to be
there. The road pointers in `CLAUDE.md` and `make road-next` agreed with each
other and disagreed with the sorry-ranker; the roads were right, because the
ranker only sees sorrys and this work is construction-shaped.

**Worked — auditing the route before writing Lean.** The full sign chain was
checked on paper first, which is how the one genuine obstruction surfaced early:
`norm_dysonPair_sub_sq_le`'s global hypothesis. Had that been discovered
mid-assembly it would have looked like a proof failure rather than a statement
defect.

**Didn't work first time — five mechanical Lean issues**, all cheap: `gcongr`
leaving nonnegativity side goals that needed the *derived* upper bounds in
context; `field_simp` already closing goals a following `ring` then failed on;
`div_le_div_iff` no longer resolving at this Mathlib pin; `hλ` rejected because
`λ` is reserved; and `rw [← hcol]` failing on an association difference that
`linear_combination (norm := abel) -hcol` absorbed. None cost more than one
build cycle.

**Didn't work — the first cast normalisation.** In the refutation, `hN`
(normalising `↑(2^(2k))` at ℝ) fired *before* my grid-point rewrite and changed
the shape the rewrite was matching on, so `hgp` silently stopped applying.
Replacing it with an ℤ-level normalisation `hZ` alongside `hN` fixed it. The
lesson: when two `simp only` rewrites overlap on a subterm, the one that fires
first can invalidate the other's LHS without any error.

## Proof patterns discovered

**Pattern — refute the statement the *definition* binds, not just the axiom.**
Three times on these two roads a docstring reason has stood in for a
countermodel, and each time the reason was load-bearing:
`unconstrained_square_refuted` (s899, hypotheses), `cubic_rate_refuted` (s899,
rate), and now `stepApprox_convergence_refuted` (s900, the convergence a `def`
binds). The move is always the same shape — take the existing countermodel and
instantiate it one level up, in *hypothesis form* with `assert_not_axiom`, so
the kernel checks it rather than inheriting `False`. Reach for it whenever a
note says "X cannot be repaired because Y is false" and Y is not itself a
theorem.

**Pattern — a hypothesis that is unsatisfiable is a statement defect, not a
proof problem.** `norm_dysonPair_sub_sq_le` was *provable* with its global
hypothesis; it was simply unusable, because no ordinary field satisfies it with
a modulus that shrinks. Weakening to the window is the repair, and pairing the
weakening with both a refutation of the global form and a witness for the
restricted form shows it is exactly right rather than merely weaker.

**Pattern — the monotone-then-scale bound for nested error towers.** A budget
built by nesting one step-rule `k` times is bounded by: prove the step rule
monotone in all arguments on nonnegative data, prove it cubic at the *scaled*
shape `(ρε³, με, κε²)`, then alternate `mono` (to put each level's `m` and `q`
into scaled form via `le_of_eq (by ring)`) with the cubic bound. Three lines
per level, and no forty-term polynomial ever appears.

## Difficulty calibration

| Target | Expected | Actual | Note |
|---|---|---|---|
| `generalC1_identification` | hard, multi-session | hard, one session | The road's claim that "the route is entirely composed of landed lemmas; what remains is chaining them" was accurate — but the chaining still needed the `hD` repair, which the road had not seen. |
| `norm_dysonPair_sub_sq_le` window fix | not foreseen | ~30 min | Only surfaced on first *use*, like the road's other two statement defects. |
| `stepApprox_convergence_refuted` | not foreseen | ~1 h, 3 build cycles | Cheap only because s800 had already built `diracPVM`, `refutationSymbol`, `dSeq`, `tv` and every supporting lemma. Without that apparatus this is a session on its own. |
| road-001 U3a shape measurement | assumed a design choice among three | two shapes eliminated by one definition | `tfc`'s hard truncation settles it; the "choice" was mostly illusory. |

## Literature

- **Kobayashi, S. & Nomizu, K.**, *Foundations of Differential Geometry*, Vol. I
  (Interscience, 1963). The classical development of holonomy and curvature for
  principal bundles; the source for the statement this session proved.
- **Ambrose, W. & Singer, I. M.**, *A theorem on holonomy*, Trans. AMS 75 (1953)
  428–443. The holonomy Lie algebra is spanned by the values of the curvature
  form — the structural reason curvature is "infinitesimal holonomy", and the
  qualitative statement of which `generalC1_identification` is the quantitative
  second-order form.
- **Yang, D.**, *Holonomy is Curvature* (course notes, NYU Courant),
  <https://cims.nyu.edu/~yangd/papers/holonomy.pdf>. States the infinitesimal-loop
  expansion directly.
- *Principal Bundles and Gauge Theories*, arXiv:2110.06334. Gives the
  square-loop expansion in the form `W_γ = 1 − ε²F_{12} + o(ε²)` — the same
  sign convention and the same rate this session landed, which is the external
  check on the s899 correction from `K·ε³` down to `o(ε²)`.
- **Glimm, J. & Jaffe, A.**, *Quantum Physics: A Functional Integral Point of
  View*, 2nd ed. (Springer, 1987). The lattice-plaquette side of the same
  object: a Wilson plaquette is a coordinate rectangle and its holonomy
  deviation is the curvature times the cell area.
- On the PVM side: the failure the refutation exhibits is the failure of
  **left-endpoint dyadic Riemann sampling** to compute a Borel integral against
  an atomic measure. The Lebesgue differentiation theorem for finite Borel
  measures on ℝ is what the retired axiom was standing in for; the countermodel
  is a point mass at an irrational whose dyadic approach path the symbol
  oscillates along.

## Formalization insights

**Lean forced precision on:** the difference between a definition's *value* and
its *term*. `integralBounded` and `integralBoundedContinuous` are provably equal
continuous linear maps — they differ only in which convergence proof they feed to
`sesquilinearFormOfBounded`, and proof irrelevance makes the results identical.
Yet `#print axioms` separates them completely, because `collectAxioms` walks the
term. That gap is the whole reason the carrier census is as large as it is: the
axiom is in the *provenance* of these operators, not in their content. Which
also means the repair is a signature change, not a rebuild — `integralBounded`'s
body already factors through `sesquilinearFormOfBounded E f hf_bdd hconv`, and
`integralBounded_eq_pvmIntegralOp` already takes `hconv` explicitly.

**Surprising:** that the *shape* question for U3a was answerable in twenty
minutes by reading one definition. `tfc`'s hard truncation eliminates two of the
three candidate repairs outright, and it had been sitting in plain sight for the
55 sessions the migration went unexecuted. The road framework's value here was
not the decomposition; it was forcing a measurement before a design choice.

**A small trap worth recording:** `λ` is a reserved token in Lean 4, so `hλ` is a
parse error at the point of *use* — reported as `unexpected token 'λ'; expected
command`, which reads like a file-structure problem rather than a naming one.

## In plain language

Walk a closed loop on a curved surface carrying a compass, and you come back to
find the needle has turned. The size of the turn is proportional to the **area**
you enclosed, and the constant of proportionality is the curvature at the spot
you started from. That is the theorem this session proved — for a setting where
the "compass" lives in a non-commutative algebra, so the turn has two separate
sources: how the field *changes* from place to place, and how its components
*fail to commute* with each other. Both halves had been pinned separately in
earlier sessions; this session showed they add up to exactly the curvature and
nothing else.

The second result is a different kind of thing — a proof that a tool the library
had been using is broken. The tool samples a function at the left edge of finer
and finer grid cells and hopes the readings settle down. They don't always: if
all the mass sits at a single point whose position is irrational, the "nearest
left edge" keeps hopping between cells, and a function built to be hot on some
hops and cold on the others makes the readings alternate forever. So the library
had been building an object out of a limit that need not exist.

**Analogy confidence: 82/100.** The compass picture is faithful about the
area-law and about curvature being the local constant, and the two-sources split
is real. It breaks in two places: a compass turn is a single angle, whereas here
the deviation is an algebra element and the commutator half has no
surface analogue at all; and the "hopping fencepost" picture makes the sampling
failure sound generic when in fact it is engineered on a measure-zero set that
any honest integral would ignore — the fault is in the sampling rule, not in
integration.

## How this connects to the mass gap

Directly, and on the road's own terms. A Wilson plaquette *is* a coordinate
rectangle, and the `a²` of the Wilson action is the area of one lattice cell.
`generalC1_identification` is the statement that the plaquette holonomy of a
genuine (non-constant) connection is `1 − area·F + o(area)` — which is what makes
the Wilson action a discretisation of `∫⟨F,F⟩` rather than a formal analogy. The
road's declared consumers are exactly this: `UnitaryBundleLift`'s
subdivision-multiplicativity arc, and the M1/M2 lattice bridge on road-003, where
the Wilson–Gibbs measure is being constructed for the Osterwalder–Seiler
strong-coupling gap (charter Layers 12–13).

The road-001 work connects at the other end of the same stack. `integralBounded`
is charter Layer 1 — the bounded functional calculus that Stone's theorem, the
spectral generator and the OS reconstruction all route through. The refutation
does not repair it, but it settles what repairing it *is*: not a better proof,
a different hypothesis. That converts an approved-but-unexecuted migration
(55 sessions old) from a vague obligation into a scoped two-file construction.

## What should happen next

1. **road-001 U3a**, now that the shape is settled: introduce the
   convergence-parameterised primitive (a signature change — the body already
   factors through it), then land one of prop-005's two Layer-1 convergence
   routes for `tfc`. The averaged-dyadic route via conditional expectation +
   Mathlib's martingale L² convergence is the better-specified of the two.
2. **road-001 U3b** follows mechanically once U3a lands: 41 call sites in
   `SpectralTheorem.lean`, 76 in `PVMIntegration.lean`, member-level measured
   first per the s826 discipline.
3. **road-003 U4b-iii** stays parked until `prop-2026-08-31-001` is answered.
   It is one entry in the proposal queue, not work.
4. A candidate worth considering: `stepApprox_convergence` is now a theorem in
   the tree whose statement is *refuted* in the same file. That is honest as it
   stands (both facts are visible, and the docstring says so), but it is also a
   live inconsistency, and the two-sided gate road-001 U6 describes should
   eventually cover it as well as the two axioms.

**Calibration of the previous session's prediction.** s899 predicted the
leftovers half was "norm bookkeeping over landed lemmas with nothing left to
find." That was right about the mathematics and wrong about the statements: one
landed lemma's hypothesis turned out to be unsatisfiable in the use the road
intended for it. Third time on this road that a defect surfaced on first *use*
and on no re-read.

## Open questions

- Is `stepApprox` convergence recoverable for *truncations of continuous
  functions* — i.e. is `tfc f n` with `f` continuous outside the scope of the
  countermodel? The countermodel needs the symbol to oscillate along the dyadic
  approach path of an atom, which a truncated continuous function cannot do
  freely. If so, the main consumer chain has a route that neither of prop-005's
  two paths names.
- The refutation is about left-endpoint dyadic sampling specifically. Would a
  midpoint or averaged sampling rule converge for all bounded measurable `f`?
  That is the averaged-dyadic route's real question, and the countermodel is the
  right instrument to test any candidate rule against.

## Sorry status changes

No change: open 7, permanent 26, done 657 (genuine 557 + specified 21 +
axiom-discharged 79; excluding 3 vacuous + 13 warrant-empty + 7
inhabitation-only). All work this session was construction-shaped — new
theorems rather than closed sorrys — so the sorry counts are flat by design.
Declarations 11519 → 11520 in the linted count.

Warrant-empty census re-measured this session (fresh `make axiom-carriers`):
53 carriers, 49 actionable, 13 headline. road-001's s887 baseline read 62/60/13;
U2's s888 landing accounts for the drop.

## Session audit (22 dimensions)

- Full `lake build`: **0 errors in 11520 declarations**, all 6 linters pass.
- `assert_pure_kernel` on all 5 new headline declarations in
  `GeneralC1Assembly.lean`; independently confirmed with `#print axioms` via
  `lake env lean` — exactly `propext, Classical.choice, Quot.sound`.
- `assert_no_sorry` on every new declaration.
- `assert_not_axiom stepApprox_convergence_refuted uses
  weighted_stepFun_L2_convergence` — the hypothesis-form discipline holds.
- `road.py validate`: valid. road-002 status COMPLETE.
- Pre-commit gitleaks + bound-widening checks passed on all three commits.

## Files modified

```
 PhysProof.lean                                     |   1 +
 PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean  | 198 ++++++-
 PhysProof/Geometry/FiberBundle/GeneralC1Assembly.lean     | 659 +++++++++++++
 PhysProof/Geometry/FiberBundle/SecondOrderTransport.lean  |  82 ++-
 4 files changed, 925 insertions(+), 15 deletions(-)
```

Plus `.roads.json` (road-002 complete; road-001 U3 split into
`U3-0-pricing-refutation` / `U3a-replace-def` / `U3b-consumer-restatement`,
reverified s900), `.sorry-db`, `.proof-kind-summary.json`.

## Activity log highlights

- `strategy` — objective set against `DIRECTIVES.md` rather than the ranker;
  the ranked #1 is a by-design hole.
- `insight` — the route audit that found `norm_dysonPair_sub_sq_le`'s global
  hypothesis unsatisfiable, before any Lean was written.
- `proved` — `generalC1_identification`; road-002 complete.
- `discovery` — the prerequisite repair as the third instance of one pattern on
  this road.
- `counterexample` — `stepApprox_convergence_refuted`.
- `discovery` — the U3a shape measurement: `tfc`'s hard truncation eliminates
  two of three candidate repairs.
