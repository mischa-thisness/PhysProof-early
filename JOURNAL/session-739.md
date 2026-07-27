# Session 739 — 2026-07-27 (the projection gets built, and a label is found pointing nowhere)

## Goal

Two objectives, both inherited rather than invented.

**Primary (charter/PROOF regime):** continue the spectral general-case program
(`META/spectral-general-case-program-2026-07-23.md`) from where session 738 left
it. s738 landed **Stage 1a** — the diagonal-measure engine: for a bounded
self-adjoint `T` and a state `v`, the positive functional `f ↦ re⟨v, f(T)v⟩` on
`C_c(ℝ,ℝ)` becomes a genuine Borel measure `μ_v` through Mathlib's
Riesz–Markov–Kakutani representation, with the measure identities (parallelogram,
`|c|²`-homogeneity, the real-homogeneity ladder) proved by a uniqueness engine.
Stage 1b is the **supersession proper**: polarize `μ_v` into a sesquilinear form,
package it as an operator, and start discharging the four `BorelPVM` fields.

**Secondary (the cheapest unblock on the board):** triage the eleven NEW findings
of `scripts/detect-allsets-quantification.py`. They had been carried untriaged
across s736, s737 and s738, and they are the stated precondition on
`prop-2026-07-24-001` (wiring the lint's `--gate` into `INTEGRITY_CHECKS`).

**Outcome:** primary landed (+485 code LOC on the construction, +~60 on the
bridge, sorry-free, axiom-clean, two of four `BorelPVM` fields discharged);
secondary landed (11/11 triaged, NEW → 0, gate unblocked) **and produced an
unbudgeted statement-integrity finding on the Clay road** — three kernel-checked
exhibits and a level-2 proposal. Zero sorrys closed (the open pool is unchanged
at 8; none of this session's work was sorry-shaped — it was charter construction
plus a detector triage).

**Ranked-target note.** All seven ranked targets are FATIGUED charter walls with
named referents and 23–31 logged attempts each. Per AUTONOMY invariant #11 and
the briefing's own wall-rotation framing, they stayed in rotation and were not
re-swung at. The briefing's default pickup
(`horizontalLift_exists_unconditional`, charter Layer 7) was not touched and its
staleness clock is not reset.

## What we proved

All of the following are sorry-free with axiom closure exactly
`{propext, Classical.choice, Quot.sound}` — no spectral axiom, neither
PVM-integration axiom, nothing from the all-sets family.

### §6 — the set-level diagonal mass (`RMKSpectralConstruction.lean`)

`diagMass T v S := (diagMeasure T v S).toReal`, plus the transfer of every s738
*measure* identity to a *mass* identity at an arbitrary set: parallelogram,
`|c|²`-homogeneity, the real-homogeneity ladder, unimodular invariance,
negation, zero. Mechanical, but it is the layer that makes the rest arithmetic
rather than measure theory. ~90 LOC.

### §7 — the real polarization kernel

```lean
def polarRe (x y : H) : ℝ := (diagMass T (x + y) S - diagMass T (x - y) S) / 4
```

Symmetry; both zero laws; negation; **full** real homogeneity; unimodular
invariance `R_S(c•x, c•y) = R_S(x,y)` for `‖c‖ = 1`; and the load-bearing one,
Jordan–von Neumann additivity `R_S(x, y+z) = R_S(x,y) + R_S(x,z)`. ~110 LOC.

### §8 — the complex sesquilinear form

```lean
def spectralForm (x y : H) : ℂ :=
  (polarRe T S x y : ℂ) + Complex.I * (polarRe T S x ((-Complex.I) • y) : ℂ)
```

Additive and `ℂ`-homogeneous in the second slot; additive and
conjugate-homogeneous in the first; conjugate-symmetric; diagonal
`B_S(x,x) = μ_x(S) ≥ 0`; bounded, `‖B_S(x,y)‖ ≤ 2‖x‖‖y‖`. ~150 LOC.

### §9 — the spectral projection operator

`specProj T S : H →L[ℂ] H`, built by Lax–Milgram
(`InnerProductSpace.continuousLinearMapOfBilin`) from the bundled form. With it:

| result | statement |
|---|---|
| `inner_specProj_right` | `⟨x, E(S) y⟩ = B_S(x,y)` |
| `inner_specProj_diag` | `⟨x, E(S) x⟩ = μ_x(S)` |
| `specProj_isSelfAdjoint` | `⟨E(S)x, y⟩ = ⟨x, E(S)y⟩` |
| `specProj_nonneg` | `0 ≤ re⟨x, E(S)x⟩` |
| `specProj_norm_le` | `‖E(S)‖ ≤ 2` |
| `specProj_empty` | **`E(∅) = 0`** — `BorelPVM` field 1 |
| `specProj_univ` | **`E(ℝ) = I`** — `BorelPVM` field 2 |
| `specProj_union_disjoint` | `E(S ∪ U) = E(S) + E(U)` for disjoint measurable `S`, `U` |

~135 LOC. The operator the all-sets axiom asserts into existence is now
*constructed*, and two of the structure's four laws are theorems.

### §10 — the form-vs-calculus bridge

```lean
theorem formIntegral_eq_inner (f : C_c(ℝ, ℝ)) (x y : H) :
    formIntegral T f x y = ⟨x, f(T) y⟩
```

`∫ f dμ_{x,y} = ⟨x, f(T)y⟩` — proved *without ever forming `μ_{x,y}` as a
complex measure*. The four positive RMK measures carry it, so the statement has
no measurability side conditions and no signed-measure theory in it at all; it
is an equality of two numbers per test symbol. Paired with the calculus-side law
`inner_cfc_mul_split : ⟨x, (fg)(T)y⟩ = ⟨f(T)x, g(T)y⟩`. ~60 LOC.

### The triage exhibits (`SpectralGeneralCaseAudit.lean` §11)

- `spectralMeasure_param_decorative` — `SpectralMeasure T₁ h₁ ≃ SpectralMeasure T₂ h₂`
  for **arbitrary** self-adjoint `T₁`, `T₂`; `rfl` in both directions.
- `hasMassGap_param_decorative` — closes by **`Iff.rfl`**.
- `jointSpectralMeasure_param_decorative` — the same in the 4-momentum wrapper.

25 new `assert_no_sorry` certificates on the construction (37 total in the
module) plus 3 on the exhibits; 4 new inline probes.

## What we advanced but didn't complete

**Stage 1 is not finished, and the module says so in writing.** Multiplicativity
`E(S∩U) = E(S)E(U)` — hence idempotence, hence that `specProj` genuinely lands in
`OrthogonalProjection` — σ-additivity in the strong topology, and the dyadic tie
`stepApprox → T` all remain. The certificate block carries an explicit *scope of
the claim* paragraph, and the `assert_uses_axiom_matching` positive/negative
control pair that would certify supersession of `spectralPVM_exists_axiom` is
**deliberately withheld** until those land. Nothing in this session claims the
axiom is superseded.

The remaining gap is now one named step rather than a research direction: §10
reduces multiplicativity to transporting `inner_cfc_mul_split` across the bridge
and then running a monotone-class argument from continuous symbols to
indicators. That is the next Stage-1 session.

**Not attempted:** extending `detect-phantom-enforcement.py` to catch the
rigid-but-phantom-parameter case. It is a cheap, mechanical follow-up, but a
concurrently-running instance authored that script this same session
(`e5af96cb7`) and editing a file another live instance had just written is the
collision the s714/s738 concurrency precedent exists to avoid. Recorded in
`prop-2026-07-27-001` as a secondary instead.

## What worked / what didn't

- **Worked — developing in a 1.5-second scratch loop.** `PhysProof/Scratch739.lean`
importing only `RMKSpectralConstruction` rebuilt in ~1.5 s, against ~40 s for the
real module and minutes for the tree. Four full design iterations of the
polarization layer cost less than one build of the destination file. The scratch
was migrated wholesale and deleted once green.

- **Worked — probing the API shape before writing the mathematics.** The first
scratch pass was five `example`s doing nothing but establishing how
`(c • μ) S` reduces, how `ENNReal.toReal` distributes over a sum, and whether
`module` closes the half-vector identities. All five were cheap; three of them
changed how the real lemmas were written.

- **Didn't work — guessing Mathlib names from memory.** Three of the session's
four build failures were name drift, not mathematics: `le_or_lt` → `le_or_gt`,
a non-existent `Complex.normSq_eq_norm_sq'` (the real name is
`Complex.norm_mul_self_eq_normSq`), and `norm_le_of_forall_inner_le`, which
simply does not exist — that bound had to be proved by hand from
`inner_self_eq_norm_mul_norm` and `RCLike.re_le_norm`. Grepping the pinned
Mathlib first would have cost less than the build cycles did.

- **Didn't work — `refine LinearMap.mkContinuous_norm_le _ ?_ _`.** Unification
could not see through the `spectralFormRight` `def` to the underlying
`mkContinuous`. Replaced by `ContinuousLinearMap.opNorm_le_bound`, which does
not need the internals at all — the general lesson being to bound a bundled map
through its *interface* rather than through its construction.

- **Rejected — proving Cauchy–Schwarz for the form.** The classical route to
`|B(x,y)| ≤ ‖x‖‖y‖` is CS for a positive semidefinite sesquilinear form, which
needs a complex `λ`, a division by `|B(x,y)|`, and a case split. Rejected in
favour of the crude two-square bound `|R_S(x,y)| ≤ (‖x‖² + ‖y‖²)/2` plus a
homogeneity rescale `y ↦ (‖x‖/‖y‖) • y` — the AM–GM optimum gives exactly
`‖x‖‖y‖`, with real arithmetic only. Roughly a third the length and no case
analysis on the form's value.

## Proof patterns discovered

- **One real kernel, read twice.** The imaginary leg of a complex polarization
is not a second construction: `Im B_S(x,y) = R_S(x, −i·y)`. Every property of
the complex form then reduces to a property of one real kernel, and the two
polarization pairs s738 had already proved (`re_inner_cfc_pair`,
`im_inner_cfc_pair`) turn out to be the *same* lemma at two arguments. Applies to
any complex sesquilinear object built by polarizing a real quadratic form.

- **Conjugate symmetry from unimodular invariance.** `B_S(y,x) = conj B_S(x,y)`
usually looks like a measure-theoretic fact. It is not: it follows from
`R_S(c•a, c•b) = R_S(a,b)` at `c = i`, which rotates `R_S(−i·x, y)` into
`R_S(x, i·y)`. No measure theory appears anywhere in the step.

- **The homogeneity ladder IS the doubling identity, so Jordan–von Neumann
  collapses.** The textbook JvN additivity argument needs rational homogeneity by
induction plus a continuity argument to pass to the reals. Here the s738 measure
identity `μ_{x+tw}(S) + t·μ_{x−w}(S) = t·μ_{x+w}(S) + μ_{x−tw}(S)` already *is*
`R_S(x, t•w) = t·R_S(x,w)`, and the `t = 2` rung is exactly the doubling step the
two half-vector parallelogram instances need. Additivity is four vector
identities and a `linarith`. **Generalization:** when a family of measures
already satisfies a homogeneity law, look for JvN to fall out of the `t = 2`
instance before reaching for the induction.

- **A detector's verdict can be right and its diagnosis wrong.** The all-sets
lint correctly flagged `SpectralMeasure` — for the inherited set-quantification,
when the binding defect at that site is a decorative type parameter. Acting on
the flag as stated (migrate to `BorelPVM`) would have fixed the named defect and
left the real one in place. **Generalization:** when a *transitive* detector
fires on a **wrapper**, read the wrapper's own fields before adopting the root's
diagnosis.

## Difficulty calibration

Per-declaration, predicted at design time against what the build actually cost:

- `polarRe_add_right`: rated hard, actually easy — reason: the Jordan–von Neumann
  additivity was budgeted for a rational-homogeneity induction plus a continuity
  argument (the textbook shape); s738's real-homogeneity ladder already contained
  the `t = 2` doubling rung, so it closed in four vector identities and a
  `linarith`, first build.
- `polarRe_abs_le`: rated easy, actually medium — reason: budgeted as one
  Cauchy–Schwarz application; the psd-form CS needs a complex `λ`, a division by
  `|B(x,y)|` and a case split, so it was replaced by the crude two-square bound
  plus an AM–GM homogeneity rescale. Cheaper in the end, but only after the first
  route was abandoned.
- `spectralForm_conj_symm`: rated medium, actually easy — reason: expected a
  measure-level argument; it reduced to unimodular invariance at `c = i`, which
  is three rewrites and no measure theory.
- `spectralForm_smul_right`: rated trivial, actually fiddly — reason: rewriting
  `c` into `↑c.re + ↑c.im * I` re-rewrote the `c` inside `c.re`/`c.im`; had to be
  restructured as a `∀ a b : ℝ` helper instantiated at `c.re`, `c.im`.
- `specProj_norm_le`: rated trivial, actually medium — reason: assumed a
  `norm_le_of_forall_inner_le` existed in Mathlib. It does not; the bound had to
  be built by hand from `inner_self_eq_norm_mul_norm` + `RCLike.re_le_norm`.
- `hasMassGap_param_decorative`: rated unknown, actually `Iff.rfl` — reason: the
  operator is not in the statement at all, so there was nothing to prove.

**Stage 1b: predicted "the form is the hard part", actual "the form was the
cheap part."** The bank's pre-registered risk term for Stage 1 was the RMK API
shape (`C_c` vs `C(compact)` plumbing) — an *interface* risk. It deflated in
s738. This session it did not reappear, and neither did anything else: the four
build failures were a Mathlib rename, a wrong lemma name, a missing lemma, and a
bundling-unification miss. **No mathematical wall at all.** That is the third
consecutive session in which the pre-registered risk term did not fire, which
extends the risk-term-selection error streak rather than closing it.

**The pre-registered pricing test, first honest read — and it goes against the
archaeology-deflation hypothesis.** Bank §6 asks for actual LOC against two
columns. Stage 0 landed 819 code LOC against (i) 700–900 / (ii) 300–450 →
tracked **(i)**. Stage 1 stands at ~1,048 LOC after two sessions (503 + 545)
against (i) 1,200–1,800 / (ii) 700–1,100, with multiplicativity, σ-additivity and
the tie still to come (est. 400–800) → projected ~1,450–1,850, i.e. also **(i)**.
The bank's own expectation was "interface stages track (ii), mathematical stages
track (i)"; the interface half of that is now refuted by its own instrument.

**The triage: predicted 30 minutes of bookkeeping, actual a Clay-road finding.**
Rated as the cheapest item on the board — eleven sites, each expected to resolve
to "transitive, known-with-note". Ten did. The eleventh direction — reading the
head wrapper's own fields rather than inheriting the root's diagnosis — cost
about an hour and produced the session's sharpest result.

## Literature

**Riesz–Markov–Kakutani representation** — F. Riesz (1909) for `C[0,1]`;
Markov (1938) and Kakutani (1941) for the locally compact case. Our construction
consumes Mathlib's `MeasureTheory.RealRMK.rieszMeasure` /
`integral_rieszMeasure` (pinned rev `0c154d67`), which represents a *positive*
functional on `C_c(X,ℝ)`. Standard treatments (Rudin, *Real and Complex
Analysis*, Ch. 2 — the "Positive Borel Measures" chapter whose centrepiece is
the representation theorem) obtain the *complex* measure `μ_{x,y}` directly from
the bounded functional `f ↦ ⟨x, f(T)y⟩`. We could not: the pinned Mathlib RMK is
positive-functional-only. What formalization revealed: the complex measure is
**not needed**. §10's `formIntegral_eq_inner` states `∫ f dμ_{x,y} = ⟨x, f(T)y⟩`
as a polarization of four *positive* integrals, and the resulting statement is
strictly cleaner than the textbook one — no measurability side conditions, no
signed-measure theory, an equality of two numbers per test symbol. The
restriction we were handed produced a better statement than the generality we
wanted. Rudin (1986 ed.):
[full text](https://perso.telecom-paristech.fr/decreuse/_downloads/c22155fef582344beb326c1f44f437d2/rudin.pdf).

**Spectral theorem, PVM form** — Reed & Simon, *Methods of Modern Mathematical
Physics I: Functional Analysis*, Thm VII.7–VII.8; Rudin, *Functional Analysis*,
Thm 12.23. The standard account is exactly the road taken here: a positive
functional per state → a Borel measure by RMK → the off-diagonal pairing
`⟨φ, f(A)ψ⟩` **by polarization** → the projections. The survey position is
uncontroversial — "there is a bijection between self-adjoint operators and
projection-valued measures", and "by the Riesz–Markov representation theorem,
for a self-adjoint `A` and `ψ ∈ H` there exists a unique finite Borel measure on
`σ(A)`" ([Wikipedia, *Projection-valued measure*](https://en.wikipedia.org/wiki/Projection-valued_measure);
[Benedikter, *The Spectral Theorem*](https://www.nielsbenedikter.de/advmaphys2/spectral_theorem.pdf);
[Mendelson–Tomberg, *Spectral Theorem for Bounded Self-Adjoint Operators*](https://www.math.mcgill.ca/jakobson/courses/ma667/mendelsontomberg-spectral.pdf)).
**What formalization revealed:** every source states the projections' existence
over *Borel* sets and then writes `E : Σ → B(H)` with `Σ` unnamed. The s733
recon's finding — that quantifying the PVM laws over *arbitrary* sets is not
provable in ZFC and false under CH at continuous-spectrum instances
(Banach–Kuratowski 1929, Ulam 1930) — is invisible in the prose because prose
never has to name the σ-algebra. This is the whole reason the program is a
*supersession* rather than a discharge.

**Lax–Milgram / the Riesz dual** — Lax & Milgram (1954). Mathlib's
`InnerProductSpace.continuousLinearMapOfBilin` (`Analysis/InnerProductSpace/Dual.lean`)
takes a bounded sesquilinear `B : E →L⋆[𝕜] E →L[𝕜] 𝕜` to `B♯` with
`⟪B♯ v, w⟫ = B v w`. Our use is the coercivity-free special case (we need the map,
not its invertibility), which is really the Riesz representation for the dual
rather than Lax–Milgram proper. What formalization revealed: the *bundling* is
the work. The mathematics of "a bounded sesquilinear form is an operator" is one
line; supplying `B` as a genuine continuous conjugate-linear map into the strong
dual took two nested `LinearMap.mkContinuous` layers, and getting the second
layer's bound needed `opNorm_le_bound` rather than any statement about
`mkContinuous`.

**Jordan–von Neumann (1935), "On inner products in linear metric spaces",**
*Ann. of Math.* 36(3):719–723 — the parallelogram law characterizes inner-product
norms. Our `polarRe_add_right` is the additivity half of their argument,
specialized to a positive semidefinite form rather than a norm. Their proof (and
Mathlib's `InnerProductSpace.ofNorm`) needs rational homogeneity plus continuity;
ours does not, because the homogeneity is already available as a measure identity
(see Proof pattern 3). Mathlib's version was unusable here for a separate reason:
it builds an inner-product *space* structure and so requires positive
definiteness, which `μ_v(S)` does not have — the form legitimately vanishes on
nonzero vectors.

**Banach & Kuratowski (1929)**, *Sur une généralisation du problème de la mesure*,
Fund. Math. 14; **Ulam (1930)**, *Zur Masstheorie in der allgemeinen Mengenlehre*,
Fund. Math. 16 — the independence results underneath the program's §0 finding.
Cited here because they are why `BorelPVM` exists at all.

## Formalization insights

**1. The restriction that looked like a limitation produced the better theorem.**
We wanted a complex measure `μ_{x,y}` and Mathlib's RMK would only give us
positive ones. The workaround — carry the complex object as a polarization of
four positive measures, never forming it — yields a statement with *fewer*
hypotheses than the textbook's. English can write "the complex measure `μ_{x,y}`"
without paying for it; Lean makes you pay, and the price turned out to be
negative.

**2. `Iff.rfl` as an audit instrument.** `hasMassGap_param_decorative` says that
transporting a spectral measure to a completely different self-adjoint operator
leaves `HasMassGap` unchanged. It closes by `Iff.rfl` — not by a proof, but
because the two sides are *the same term*. A proof would have been an argument
one could dispute; `Iff.rfl` is the kernel reporting that the operator was never
in the statement to begin with. The strongest honesty findings this project
produces are the ones where the checker declines to do any work.

**3. Rigidity is about unification; it is not about information.**
`detect-phantom-enforcement.py` classifies every `structure` as RIGID by fiat:
"a structure introduces a genuinely new type; its parameters cannot be erased by
unification." That is *true* — and it does not follow that the parameter carries
information. `SpectralMeasure T hsa` is rigid (you cannot coerce between two of
them) and simultaneously vacuous in `T` (they are canonically isomorphic).
The detector's own caveat — "a rigid verdict is not a proof of safety … checked
structurally, not semantically" — anticipated exactly this, and the sub-case is
mechanically checkable: *does the parameter occur in any field type?*

**4. Docstrings can make claims the type does not.**
`WightmanTheory.spectralMeasureH`'s docstring reads "the spectral measure E of
the Hamiltonian P_0, **obtained from the spectral theorem** for self-adjoint
operators." Nothing in the field's type says so. This is the same class as the
s738 fabrication finding (23 axiom names attributed to a file that never
existed) and the s737 citation graft, one layer in: not a false theorem, a true
theorem under a description that overstates it. The three layers now share a
shape — *the kernel was fine and the description was wrong* — and only this one
was caught by a Lean-level exhibit.

**5. Concurrency discipline held, and cost something real.** A second instance
ran on this tree the whole session (`e5af96cb7`, nine rigor detectors). It swept
my in-progress scratch file into its commit with a broad `git add`, and pushed my
Stage-1b commit before I amended it — leaving the remote holding a commit my
local history had rewritten. The fix was a rebase onto `origin/main` and dropping
the resulting duplicate, **not** a force-push: rewriting published history is
Level 4 and stays Mischa's. Cost: one duplicate commit to clean and about ten
minutes. The alternative — extending their brand-new script — was declined for
the same reason.

## In plain language

To learn what tones a black-box machine responds to, you do not open it. You feed
it every test tone and write down one number per tone: how much energy comes back
in a given state. Riesz–Markov is the classical instrument that turns such a
table of tone-readings into an honest *distribution of frequencies*.

This session did the next two things. First: to measure how two *different*
states interfere, you do not need a second instrument — take the reading for
their sum, subtract the reading for their difference, divide by four, and that is
the real part of the overlap. Do the same thing again with one input rotated a
quarter turn, and you have the imaginary part. One meter, read twice, gives the
whole complex answer. Second: once you have those overlaps for every band of
frequencies, a standard duality argument hands you an actual *filter* for each
band — an operator that answers "how much of this state sits in band S?" The
filter is now built rather than assumed, and it already obeys two of the four
laws a genuine filter bank must satisfy (nothing in the empty band, everything in
the whole band). Two laws are still open, and the artwork draws them dashed.

The second finding is about a label. Elsewhere on the same road sits a box
stamped *"spectral measure of the Hamiltonian P₀."* Open the box: it contains a
filter bank, and nothing inside it refers to P₀ at all. Restamp the box for a
completely different operator and every check still passes — because no check
ever looks at the operator. The project's mass-gap statement reads that label.

Analogy confidence: 87/100

Breaks down where: "energy comes back" flatters the quantity `re⟨v, f(T)v⟩`,
which is a quadratic form and can be negative for signed test tones — it is not a
physical power. And the filters exist only for *measurable* bands; the
"any band you like" intuition is precisely the over-quantification the Borel
grade was built to repair.

## How this connects to the mass gap

Directly, and in both directions this session.

The forward direction: `constructive_yang_mills_existence_axiom` is the single
axiom the unconditional Clay companion discharges against, and the charter
(`docs/YANG-MILLS-CONSTRUCTION.md`, Layer 1) makes closing the unbounded-operator
spectral theorem the **highest-leverage item in the entire build queue** — it
underpins Layers 9–11 (Wightman, OS, OS reconstruction). Stage 1 is that closure
at the bounded case, and this session moved it from "the diagonal measures exist"
to "the projection operator exists and satisfies two of its four laws." Every one
of the three axioms sitting at trust level 4.1 —
`yang_mills_existence_and_mass_gap`, `OS_reconstruction`, `cpt_theorem` — threads
the all-sets spectral family, so the supersession program is mechanically the
trust-repair programme for the Clay apex.

The backward direction is the one nobody planned. Triaging the lint found that
`SpectralMeasure T hsa` mentions `T` in no field type, so `HasMassGap` is a
property of whatever PVM a `WightmanTheory` happens to carry, not of the
energy-momentum operator's spectrum. `constructive_yang_mills_existence_axiom`
therefore asserts something **weaker than the Clay statement it is named for**.
Nothing false is proved — it is an axiom, not a theorem, and every declaration
typechecks — but discharging it as typed would not yield the Clay theorem. That
is worth more to this project than a proved lemma: the whole point of building
the honest-count apparatus is to find out where the headline claim is thinner
than its name, and today it found one at the apex.

The two directions meet at the fix. Migrating `SpectralMeasure` to `BorelPVM`
repairs the set-quantification and leaves the decorative parameter untouched;
adding a `represents` field repairs the tie and leaves the quantification
untouched. Both are needed, and `prop-2026-07-27-001` says so.

## What should happen next

1. **Stage 1c — multiplicativity.** `E(S∩U) = E(S)E(U)` via the §10 bridge:
   transport `inner_cfc_mul_split` across `formIntegral_eq_inner` to get
   `∫ fg dμ_{x,y} = ∫ g dμ_{f(T)x,y}`, then a monotone-class / Dynkin argument
   from continuous symbols to indicators. Idempotence and the
   `OrthogonalProjection` packaging follow; σ-additivity in the strong topology
   follows from orthogonality plus the already-available weak σ-additivity of the
   polarization; then the dyadic tie. Estimate 400–800 LOC, 1–2 sessions. **Only
   then** does the `assert_uses_axiom_matching` control pair go in and the
   supersession get claimed.
2. **Mischa — seven open proposals**, now including two that must be decided
   *together*: `prop-2026-07-23-002` (retarget `BerryKeatingOperator.represents`)
   and the new `prop-2026-07-27-001` (add a `represents` field to
   `SpectralMeasure` / `JointSpectralMeasure`) turn on the same design question.
   `prop-2026-07-05-002` is at 21 days against a 30-day auto-expiry; the s726
   precedent says an explicit decision beats a silent expiry-rejection.
   `prop-2026-07-24-001`'s stated precondition is now met — NEW is 0.
3. **Extend `detect-phantom-enforcement.py`** to the rigid-but-phantom-parameter
   case: for every `structure`/`inductive`/`class`, check whether each explicit
   parameter occurs in some field type. `SpectralMeasure` and
   `JointSpectralMeasure` are ready-made positive controls, and
   `BerryKeatingOperator` (which *does* carry a `represents` field) is a
   ready-made negative one. Deferred this session only for the concurrency reason
   above.
4. **A `--gate` decision for the all-sets lint.** With NEW at 0 the flip is safe;
   it is `prop-2026-07-24-001` and it is Mischa's.

**Prediction (calibration hook):** Stage 1c lands multiplicativity in ≤ 2
sessions, and the wall — if there is one — will be the monotone-class step's
plumbing (getting from `C_c` density to indicators through a π-system argument
Mathlib may or may not have in the shape we need), *not* the algebra. Given that
the risk-term prediction has now missed three times running, treat this one
sceptically: the more honest form of the prediction is that I do not currently
know where Stage 1c will hurt.

## Open questions

- **Is `HasMassGap`'s independence from its operator a bug or a convention?**
  It is possible the original design intended `SpectralMeasure` purely as a
  transport wrapper with the tie living in a separate hypothesis at each use
  site. If so, the fix is documentation rather than a field — but I could find no
  use site that supplies such a hypothesis, and `BerryKeatingOperator` in the
  same repo *does* carry a `represents` field, which reads as the convention
  being the other way. Recorded as a question in the proposal rather than
  answered unilaterally.
- **How many other rigid-but-phantom structures are there?** The exhibit
  technique generalizes trivially, and nothing has ever swept for it. My guess is
  "a handful, mostly harmless" — but that was also the guess about the eleven
  lint findings.

## Sorry status changes

No sorry status changed. Open 8, done 682, ready 7, stuck 0 — unchanged from
session start. This session produced no sorry closures because none of its work
was sorry-shaped: it was charter build-queue construction (new declarations, not
open markers) plus a detector triage. The 8 open sorrys are the 7 FATIGUED
charter walls plus `spectral_general_case_stage0`; none was attacked, and no
staleness clock was reset.

## Session audit (22 dimensions)

Full `lake build`: **0 errors in 9184 declarations** (plus 11520 auto-generated),
6 linters, all passing. Both new modules are root-reachable from `PhysProof.lean`
(lines 128 and 132) — not orphaned.

Axiom closure verified by `#print axioms` on `specProj`, `inner_specProj_diag`,
`specProj_univ`, `spectralForm_conj_symm`, `polarRe_add_right`: all
`[propext, Classical.choice, Quot.sound]`.

`detect-allsets-quantification.py`: known 2 structures + 9 axioms; **triaged 4
structures + 7 axioms**; **NEW 0**; positive controls present; self-test 5/5;
`--gate` exits 0.

SVG smoke: `session-739.svg` and `session-739.mobile.svg` both clean under
`--strict --require-twin --require-sketch`.

## Files modified

```
PhysProof/Analysis/SpectralTheory/RMKSpectralConstruction.lean   +~545 LOC  (§6-§10)
PhysProof/Analysis/UnboundedOperator/SpectralGeneralCaseAudit.lean  +~90 LOC  (§11 exhibits)
PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean          +~40 lines (audit docstrings)
scripts/detect-allsets-quantification.py                          +~95 lines (TRIAGED_S739)
.proposals.json                                                    prop-2026-07-27-001
JOURNAL/session-739.svg, session-739.mobile.svg                    new
```

Commits: `ddcb87211` (Stage 1b), `82ed19fd1` (§10 bridge), `6f4a2249e` (triage).
Concurrent instance, not mine: `e5af96cb7` (nine rigor detectors).

## Activity log highlights

- `strategy` — objective set: Stage 1 session 2, walls stay in rotation.
- `discovery` — §8 land-time re-verification passed for the second consecutive
  session (11-row axiom table exact by name, Mathlib rev unmoved,
  `spectral_theorem` zero-live-consumer holds).
- `code` / `proved` — §6 kernel green; §7 form green; Stage 1b landed.
- `discovery` — §10 bridge: `∫ f dμ_{x,y} = ⟨x, f(T)y⟩` without a complex measure.
- `calibration` — pre-registered pricing test, first honest read: both stages
  track column (i), against the archaeology-deflation hypothesis.
- `counterexample` — statement-integrity catch on the Clay road.
- `milestone` — the 11 lint findings triaged; NEW → 0.
- `pattern` — a detector's verdict can be right and its diagnosis wrong.
