# Session 899 — 2026-08-31

## Goal

Prove `road-002 U6b-general-c1`, the last unit of the holonomy identification
road. Session 898 closed with the position stated plainly: *"Every coefficient
in `F = ∂₁A₂ − ∂₂A₁ + ⁅A₁,A₂⁆` is now pinned by a theorem, and every estimate
the assembly consumes exists. What is left is one long chaining proof with no
unknown step in it."*

That was true about the assembly. It was not true about the statement. The
first act of using the unit was reading its own `def : Prop`, and it was
false — a fact I had written three sessions earlier, read back at close-out,
journalled about, and drawn into an SVG without once noticing.

## What we proved

**The statement correction (HolonomyIdentification.lean §7).**

- `IsEdgeTransport A L g` — the hypothesis the s896 statement was missing,
  named. `g 0 = 1` and `g' = −(A·g)` across `[0,L]`.
- `GeneralC1Identification P` — corrected: the four maps are pinned to be the
  genuine edge transports, and the rate is `o(ε²)` rather than `K·ε³`.
- `edgeTransports_exist` — non-vacuity, for free, from `exists_rectangleHolonomy`
  (s868).
- `unconstrained_square_refuted` — **the control**: the s896 form is FALSE for
  every nontrivial algebra and every `m ≥ 0`. Two lines: instantiate at `ε = 0`
  with all four maps zero and the sentence reads `‖1‖ ≤ 0`.
- `constPlanarC1_generalC1Identification` — the constant family satisfies the
  corrected form, via s868 uniqueness and U6a's `ε³` bound converted with
  `δ = min 1 (η/(K+1))`.

**The sharpness companion — road-002 U6c (HolonomyRateSharp.lean).**

- `norm_rectHolonomy_quat_sub_one` — `‖rectHolonomy quatI quatJ S T − 1‖
  = 2|sin S||sin T|`, exactly. U6a bounded this quantity above and nothing in
  the tree said the bound was not slack.
- `plaquette_quat_lower_bound` — the deviation is `Θ(area)`: at least
  `(8/π²)·S·T` on `[0,1]²`.
- `norm_constF_quat` — `‖F‖ = ‖⁅i,j⁆‖ = ‖2k‖ = 2`, so the exact `2·S·T` leading
  behaviour *is* `‖F‖·area`. The identification's second-order term is present
  at full size, not at a fraction of it.
- `rectHolonomy_quat_eq_one_iff` — the plaquette is exactly `1` iff a side is a
  multiple of `π`. A global fact no local `O(ε³)` bound can see.

**The rate refutation — road-002 U6d (CubicRateRefuted.lean).**

- `sqrtShear : PlanarConnectionC1 (Quaternion ℝ)` — `A₁ ≡ i`, `A₂(s,t) =
  min(√t,1)·j`. Both partials identically zero; the `√t` lives in the one
  direction the structure never differentiates.
- `sqrtShear_plaquette` — the four edge transports are exact exponentials and
  the composite is `rectHolonomy quatI quatJ ε (∫₀^ε √)`.
- `cubic_rate_refuted` — no `K` bounds the deviation by `K·ε³`.
- `sqrtShear_generalC1Identification` — the *same* connection satisfies the
  corrected `o(ε²)` form. It separates the two rungs exactly.

**The assembly's model half — road-002 U6b-vii (PlaquetteModel.lean).**

- `norm_dysonSecond_le`, `norm_dysonSecondRev_le` — the Dyson term's own size,
  `C²T²`. Every landed Dyson estimate *compares* two terms; none bounded one.
- `norm_plaquette_sub_model_le` — for any four genuine edge transports over an
  `ε`-square, the plaquette is `1 + (L+U+R+B) + ((ΣQ) + cross)` within the
  `prodErr2` budget. First attempt, zero errors.

**The leftovers half's ingredients — road-002 U6b-viii (landed after this
journal's first draft).**

- `secondOrder_model_collapses_star` — the s897 collapse identity read at the
  two *starred* squares. `norm_dysonPair_sub_sq_le` (s898) builds its square out
  of the **reversed** coefficient, so what the pairing actually produces is
  `L²` and `U²`, not the `R² + B²` the s897 identity wanted. Two lemmas written
  one session apart, meant to compose, that did not — and nothing said so until
  something tried to use them together. The fix is exact rather than an
  estimate: `L² − R²` is itself built from the transverse difference `L + R`
  and is absorbed by the same four leftovers.
- `sqLR_small`, `sqUB_small` — the two transverse differences are `o(ε)` under
  **joint continuity alone**. That they need no Lipschitz grade is load-bearing:
  it is the same regularity ceiling U6d's counterexample sits at, seen from the
  provable side.
- `sq_firstOrder_sum` — the four first-order edge terms *are*
  `PlanarConnection.firstOrderTerm ε ε`. An identity, not an estimate.

27 declarations across four modules, 0 sorry, all `assert_pure_kernel`. Full
`lake build` clean, 8730 jobs, linting passed. Road 12/13 → **16/17**: every
lemma the general C1 identification's route names is now landed, and the one
open unit is the chaining itself.

## What we advanced but didn't complete

`U6b-general-c1` itself. The road went 12/13 → 15/16: three new landed units,
and the open one is now half the size it was. What remains is the *leftovers*
half — bound `⁅U+B, R⁆`, `(L+R)(U+B)`, `(L+R)·R`, `(U+B)·B`, each carrying a
transverse difference and therefore `o(area)` by a corner modulus; convert the
`Q`-sum into `R² + B²` with `norm_dysonPair_sub_sq_le` twice; then apply
`secondOrder_model_collapses` and the two corner extractions.

The road's *target claim* was also wrong and is corrected: it had carried
`≤ K·ε³` since s886.

## What worked / what didn't

**Worked: executing the claim instead of re-reading it.** Both statement
defects surfaced within minutes of trying to *use* the def. Neither had
surfaced across three sessions of reading it, writing about it, and drawing
it. This is `pexp-896-01` confirmed a second time, on my own hour-old work
rather than someone else's.

**Worked: commissioning an adversary and letting it disagree with my
reasoning, not just my conclusion.** Nine skeptics could not refute any of the
three claims I sent them — but two built explicit C¹ counterexamples I had not
found, and one pointed out that my *argument* for weakening the rate was
weaker than my *conclusion*. That was the session's most useful sentence.

**Didn't work: `ext <;> simp <;> first | ring | linarith [h]`.** It silently
left a goal that `ext <;> try simp` followed by `all_goals try ring` /
`all_goals try linarith [h]` closed immediately. I do not know the mechanism;
I know the fix.

**Didn't work first time: guessing quaternion product components.** I wrote
the four components of `v u v* u*` by hand and got two signs and one whole
term wrong. Reading them off Lean's residual goals was faster than re-deriving
them, and the third time I just computed the product on paper properly.

## Proof patterns discovered

**The refutation-as-control pattern, applied to a statement.** `sorry` is the
honest answer for work that does not close. But for a statement that is
*wrong*, the honest answer is a theorem that says so. `unconstrained_square_refuted`
and `cubic_rate_refuted` are the same move at two levels: the first refutes the
hypotheses, the second refutes the rate. Both replace a docstring caveat with
something the kernel checks.

**Exactness is what makes refutation possible.** `norm_rectHolonomy_quat_sub_one`
had to land before `cubic_rate_refuted` could. You cannot refute a rate with an
estimate — an upper bound never contradicts an upper bound. The sharpness unit
was not a detour from the refutation; it was its precondition.

**A witness that satisfies and a witness that breaks are the same witness.**
`sqrtShear` refutes `O(ε³)` and witnesses `o(ε²)`. That pairing is what shows
the correction is neither too strong nor too weak — a repair verified from both
sides rather than one.

**The undifferentiated direction is where the counterexample lives.**
`PlanarConnectionC1` names `∂₁A₂` and `∂₂A₁` and constrains nothing else.
Every reflex I had said "make the derivative bad"; the cheapest counterexample
makes *both derivatives identically zero* and puts the roughness in `A₂`'s
`t`-dependence, which the structure never touches. Look at what a structure
does not mention.

## Difficulty calibration

- `unconstrained_square_refuted`: rated hard (a refutation of a published
  statement), actually 6 lines — instantiate at the degenerate point. The
  difficulty was noticing, not proving.
- `norm_rectHolonomy_quat_sub_one`: rated medium, actually medium-hard — the
  closed form is one Mathlib lemma per factor, but the four-factor `normSq`
  needed hand-computed components and my first three were wrong.
- `cubic_rate_refuted`: rated hard, actually hard — but the hard part was
  choosing the witness, not proving it. Both partials zero collapsed most of
  the structure obligations to `hasDerivAt_const`.
- `norm_plaquette_sub_model_le`: rated hard, actually easy — zero errors first
  attempt, because every one of the twelve hypotheses had a landed producer.
  The estimate that made it easy (`norm_dysonSecond_le`) took ten minutes and
  had been missing for two sessions without anyone noticing.
- `sqrtPrim_ge`: rated easy, actually medium — the `√(ε/2) ≥ √ε/2` step needed
  squaring rather than a division lemma, and `div_le_div_iff` has been renamed
  out from under me.

## Literature

- **Hawking & Ellis**, *The Large Scale Structure of Space-Time* (1973), §2.7:
  the holonomy of a connection around an infinitesimal loop is the curvature
  contracted with the loop's area bivector — the classical statement road-002
  formalizes. The rate question this session settles does not appear there,
  because the classical derivation assumes smooth (C^∞) connections throughout.
- **Kobayashi & Nomizu**, *Foundations of Differential Geometry* I (1963),
  Ch. II §9 (Ambrose–Singer): holonomy determines curvature. The theorem is
  stated for `C^∞` bundles; the sharp regularity threshold for the *quantitative*
  version — which this session locates at "Lipschitz derivatives", not "C¹" —
  is not part of the classical statement.
- **Wilson**, *Confinement of quarks*, Phys. Rev. D 10 (1974) 2445: the
  plaquette variable whose small-`a` expansion is `1 − a²F + O(a³)`. Wilson's
  expansion assumes a smooth background field; the counterexample here shows
  the `O(a³)` is a smoothness assumption, not a consequence of the lattice
  construction.
- **Driver**, *Classifications of bundle connection pairs by parallel
  translation and lassos*, J. Funct. Anal. 83 (1989) 185–231: parallel
  transport around small loops with connections of low regularity. The
  `H^1`/`L²` regularity classes there are the right neighbourhood for the
  question this session's counterexample raises.

## Formalization insights

- **Mathlib's `Quaternion.exp_of_re_eq_zero` is the whole of §1.** Every one of
  the four exponentials in a quaternion plaquette closes in one rewrite, at the
  cost of a sign case-split on `sin|S|/|S| · S = sin S` at `S = 0`.
- **`Real.sqrt` is already total.** `Real.sqrt t = 0` for `t < 0`, so
  `min (Real.sqrt t) 1` is continuous on all of `ℝ` with no `|·|` and no
  case-split. That removed an entire layer from the counterexample.
- **`hasDerivAt_exp_smul_const'` gives the left-multiplication form,** which is
  exactly the transport ODE's shape — so the vertical transport's chain rule
  never had to invoke the commutation of `exp` with its own argument. I proved
  the commutation anyway and kept it, labelled as not load-bearing.
- **`div_le_div_iff`, `div_lt_div_iff`, `le_or_lt` are all gone** from the
  Mathlib revision this project pins. `one_div_le_one_div_of_le` survives.
  Where a division comparison is wanted, computing the difference in closed
  form and handing it to `linarith` is more stable than hunting the current name.
- **`assert_pure_kernel` on a refutation is worth stating explicitly.** A
  refutation whose proof leaned on a classical axiom would still be true but
  would sit at a different trust level than the theorems it corrects.

## In plain language

Three sessions ago I wrote down what the last piece of a long construction
would say, without proving it — which is the honest thing to do when you have
not proved it. This session I went to prove it and found the sentence itself
was wrong. It said "take any four functions that are not too big, and their
product is close to this" — but it never said *which* four functions, so
picking four zeros made it claim that one equals zero.

Then I fixed it, and in fixing it I wrote a paragraph explaining why the
original error bound was too ambitious. That paragraph was an argument about
*my* method — "the tools I happen to be using are not sharp enough" — dressed
up as a fact about the mathematics. A sharper tool might have existed. So I
built the thing that settles it: a specific curved surface, perfectly smooth
in the two directions anybody checks, and deliberately rough in the third
direction nobody thought to check, on which the ambitious bound fails outright.

Analogy: a floor inspected for level along its length and its width, passing
both, while the diagonal — which no inspection form has a line for — slopes
away. The inspection was not sloppy. The form was incomplete.

Analogy confidence: 86/100

## How this connects to the mass gap

The Wilson plaquette is the elementary variable of lattice gauge theory, and
the whole continuum-limit programme rests on `plaquette = 1 − a²F + o(a²)`.
Road-002 is that statement, formalized. This session establishes two things
about it that the informal literature does not distinguish:

The coefficient is the *full* field strength at full size — `‖F‖ = 2` on the
`(i,j)` model and the exact deviation is `2·S·T` to leading order, so the
identification is not about a quantity secretly smaller than its stated term.

And the `O(a³)` remainder everyone writes is a *smoothness assumption*, not a
consequence of the construction. On a merely-C¹ connection the remainder can
be `a^{5/2}`. For the lattice-to-continuum argument this matters: the rate at
which a lattice approximates a continuum gauge field depends on regularity the
lattice construction does not itself supply, and any formalized continuum limit
has to carry that regularity as a hypothesis rather than assume it.

## What should happen next

1. **`U6b-general-c1`, the chaining.** The only open unit on the road, and
   after U6b-viii there is nothing left in it to *find* — every lemma is
   landed. Chain: `norm_plaquette_sub_model_le` for the model,
   `sq_firstOrder_sum` + `firstOrderTerm_extraction` for the linear part,
   `norm_dysonPair_sub_sq_le` twice for `ΣQ → L² + U²`,
   `secondOrder_model_collapses_star` for the collapse, `sqLR_small` /
   `sqUB_small` on the six leftovers, and `bracket_extraction` for `⁅R,B⁆`.
   Pure norm bookkeeping — and this time the statement it closes has been
   checked from both sides.
2. **Audit the other `def : Prop` statements the same way.** `ThirdOrderDemand`
   was closed honestly in s896, but the s888 idiom has been used more than
   twice and nothing in the build checks that a `def : Prop` is satisfiable.
   `unconstrained_square_refuted` is the template for what a check would look
   like.
3. **The witness census's wrapper rule** (carried from s896, twice deferred).
   Needs a planted mutation in the fixture.
4. **`road-001 U3a`** — still the named answer to the trust-factor floor,
   unpicked for five sessions.

## Open questions

- Is `o(ε²)` *sharp* for C¹, or is there an intermediate rate keyed to a
  modulus? The skeptic's `h'(t) = 1/log(e + 1/|t|)` example suggests no rate
  `ε^{2+α}` is available at all under C¹ alone, but that is asserted here, not
  proved.
- What is the right structure field to add for the `K·ε³` rate — Lipschitz
  partials alone are *not* enough (witness 2 has both partials identically
  zero), so the field has to reach `A₁`'s `s`-dependence and `A₂`'s
  `t`-dependence, which `PlanarConnectionC1` does not currently name at all.
- How many other `def : Prop` statements in the tree are false rather than
  open? The idiom is honest about being unproved and silent about being
  satisfiable.
- Why did `first | ring | linarith [h]` inside a `<;>` chain fail where
  `all_goals try` succeeded on identical goals?

## Sorry status changes

None. No sorrys opened, none closed. Every declaration this session is
sorry-free and pure-kernel; the 26 permanent-by-design admissions are
untouched.

## Session audit (22 dimensions)

- Honest-count: no new axioms, no conditional-form declarations, no vacuous
  bodies. Two of the session's five headline results are *refutations*, which
  the honest-count framework has no bucket for and which are worth more than
  the theorems they correct.
- Statement verification: two statement-grade defects found and fixed, both in
  my own s896 work, both surfaced by execution rather than review.
- Non-degeneracy: `sqrtShear` has `F(0,0) = 0` deliberately — the refutation
  needs the target to be bare `1`. The *rich* arm is carried by
  `identification_coefficient_ne_zero` and `norm_constF_quat` (`‖F‖ = 2 ≠ 0`).
- Contagion: zero. All new modules are leaves except `PlaquetteModel`, which
  `general_c1_identification` will consume.

## Files modified

- `PhysProof/Geometry/FiberBundle/HolonomyIdentification.lean` — §7 rewritten:
  `IsEdgeTransport`, corrected `GeneralC1Identification`, `edgeTransports_exist`,
  `unconstrained_square_refuted`, `constPlanarC1_generalC1Identification`.
- `PhysProof/Geometry/FiberBundle/HolonomyRateSharp.lean` — NEW, U6c.
- `PhysProof/Geometry/FiberBundle/CubicRateRefuted.lean` — NEW, U6d.
- `PhysProof/Geometry/FiberBundle/PlaquetteModel.lean` — NEW, U6b-vii.
- `PhysProof/Geometry/FiberBundle/SecondOrderTransport.lean` — the two Dyson
  size bounds.
- `PhysProof.lean` — three imports.
- `.roads.json` — target claim rate corrected; U6c, U6d, U6b-vii added;
  U6b-general-c1's statement and verification plan corrected.
- `heartbeats.md` — heartbeat 642.
- `.process-experiments.jsonl` — `pexp-899-01`.

## Activity log highlights

`discovery: GeneralC1Identification` (the road's last unit pointed at a false
proposition) · `proved: unconstrained_square_refuted` · `proved:
edgeTransports_exist` · `strategy: rate-under-C1` · `proved:
norm_rectHolonomy_quat_sub_one` · `discovery: rectHolonomy_quat_eq_one_iff` ·
`proved: cubic_rate_refuted` · `discovery: roads-verify-trap` (the road's own
non-vacuity check could not have detected the failure) · `strategy:
prose-to-theorem` · `proved: norm_plaquette_sub_model_le`.
