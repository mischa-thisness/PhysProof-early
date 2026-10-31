/- @dashboard
id: continuum
label: Continuum Limit
phase: 4
difficulty: very-hard
blocks: ym_mass_gap
blockedBy: lattice_gap, os_recon
desc: Taking lattice spacing a -> 0 while preserving the mass gap; requires asymptotic freedom
relevance: THE core technical challenge. Asymptotic freedom means g(a) -> 0 as a -> 0, and the question is whether the mass gap survives.
diffRationale: Requires Balaban's multi-scale RG. ~500 pages of dense analysis.
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
ref: Balaban (1989)
url: https://en.wikipedia.org/wiki/Continuum_limit
links:
  - Continuum limit (Wikipedia) | https://en.wikipedia.org/wiki/Continuum_limit | wiki
  - Renormalization group (Wikipedia) | https://en.wikipedia.org/wiki/Renormalization_group | wiki
  - Asymptotic freedom (Wikipedia) | https://en.wikipedia.org/wiki/Asymptotic_freedom | wiki
  - Balaban, RG approach (1984) | https://link.springer.com/article/10.1007/BF01215223 | paper
  - Jaffe & Witten, Clay Problem Statement | https://www.claymath.org/millennium/yang-mills-the-maths-gap/ | paper
  - Glimm & Jaffe, Quantum Physics | https://doi.org/10.1007/978-1-4612-4728-9 | paper
  - Montvay & Munster, Quantum Fields on a Lattice | https://doi.org/10.1017/CBO9780511470783 | paper
  - Filter.Tendsto (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Order/Filter/Basic.html | mathlib
---
# Continuum Limit of Lattice Gauge Theory

The continuum limit is the process of taking the lattice spacing a -> 0 while
tuning the bare coupling g(a) via the renormalization group to maintain fixed
physical observables. This is where the lattice regularization meets the
continuum theory.

## This IS the Millennium Problem

Proving that the continuum limit of 4D Yang-Mills lattice gauge theory
(a) exists, (b) satisfies the OS axioms (or equivalently Wightman axioms),
and (c) has a positive mass gap Delta > 0 -- this is precisely the Clay
Millennium Prize problem on Yang-Mills existence and mass gap.

The key difficulty is controlling the theory across all length scales
simultaneously. Asymptotic freedom (Gross, Wilczek, Politzer 1973, Nobel
2004) tells us the coupling g(a) -> 0 as a -> 0, which means the UV
behavior is perturbatively tractable. But the mass gap is a fundamentally
non-perturbative phenomenon -- it requires controlling the IR behavior
where the coupling is strong.

Balaban's monumental series of papers (1984-1989) established UV stability
for 4D lattice Yang-Mills using a rigorous multi-scale renormalization group,
but did not complete the mass gap. This remains the frontier.

## Main definitions

* `RGFlow` -- renormalization group flow for the gauge coupling g(a)
* `AsymptoticFreedom` -- g(a) -> 0 as a -> 0+
* `ContinuumLimitExists` -- Schwinger functions converge as a -> 0
* `ContinuumMassGap` -- some arbitrary positive gap function tends to Delta > 0 (equivalent to `0 <
  Delta`)
-/

/- PLAIN
Imagine photographing a fence through a camera whose pixels keep getting finer and finer (the grid ticks crowding together to the right), and asking whether the smallest visible gap in the fence settles on a real, positive width (the green points climbing toward a level line) rather than blurring away to nothing as the pixels vanish. This file sets up exactly that bookkeeping for the **continuum limit** of a grid-based theory of forces: it names the shrinking grid, the gap measured at each grid size, and the demand that those gaps converge to a strictly positive number (the dashed line). But it only writes down the question and a placeholder answer (the open marker at the vanishing-spacing end) — proving the gap truly survives is the famous open million-dollar problem the file leaves untouched.
confidence: 64
breaks: The plot shows gaps converging to a positive line, but hides that the headline theorem only ASSUMES that survival (or fills a constant stand-in gap of 1), proving nothing about the real Yang-Mills gap, and it drops the gauge-theory, asymptotic-freedom, and RG physics entirely.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="62" x2="73" y2="62" stroke="var(--text2)"/>
  <line x1="14" y1="62" x2="14" y2="68" stroke="var(--text2)"/>
  <line x1="30" y1="62" x2="30" y2="68" stroke="var(--text2)"/>
  <line x1="44" y1="62" x2="44" y2="68" stroke="var(--text2)"/>
  <line x1="56" y1="62" x2="56" y2="68" stroke="var(--text2)"/>
  <line x1="66" y1="62" x2="66" y2="68" stroke="var(--text2)"/>
  <line x1="10" y1="32" x2="73" y2="32" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <polyline points="14,48 30,40 44,35 56,33 66,32" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="14" cy="48" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="30" cy="40" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="44" cy="35" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="56" cy="33" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="66" cy="32" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="73" cy="32" r="3" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
PAPER: Balaban 1984-1989 (series)
  url: https://doi.org/10.1007/BF01215223
  doi: 10.1007/BF01215223
  "Renormalization group approach to lattice gauge field theories — multi-scale RG establishing UV stability for 4D Yang-Mills"

PAPER: Gross & Wilczek 1973
  url: https://doi.org/10.1103/PhysRevLett.30.1343
  doi: 10.1103/PhysRevLett.30.1343
  "Ultraviolet behavior of non-abelian gauge theories — discovery of asymptotic freedom"

PAPER: Politzer 1973
  url: https://doi.org/10.1103/PhysRevLett.30.1346
  doi: 10.1103/PhysRevLett.30.1346
  "Reliable perturbative results for strong interactions — independent discovery of asymptotic freedom"

PAPER: Jaffe & Witten 2000
  url: https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf
  doi: 10.1142/9789814350198_0018
  "Clay Millennium Prize problem statement — the continuum limit with mass gap is the core challenge"

TEXTBOOK: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
  "Ch. 18-19: constructive field theory, cluster expansions, and the continuum limit"

TEXTBOOK: Montvay & Munster, Quantum Fields on a Lattice
  url: https://doi.org/10.1017/CBO9780511470783
  doi: 10.1017/cbo9780511470783
  cited_by: 448
  "Ch. 6-7: continuum limit, renormalization group, and asymptotic scaling on the lattice"

PAPER: [Streater & Wightman, PCT, Spin and Statistics, and All That; Haag, Local Quantum Physics](https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that)
  url: https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that
  doi: 10.1515/9781400884230
  cited_by: 89

PAPER: [Jaffe & Witten (2000), Clay Millennium Problem Statement](https://scholar.google.com/scholar?q=Jaffe%20%26%20Witten%20%282000%29%2C%20Clay%20Millennium%20Problem%20Statement)
  url: https://scholar.google.com/scholar?q=Jaffe%20%26%20Witten%20%282000%29%2C%20Clay%20Millennium%20Problem%20Statement
  doi: 10.4172/2090-0902.1000176
-/

/- NARRATIVE
This file formalizes the continuum limit of lattice gauge theory -- the mathematical
heart of the Clay Millennium Prize problem, which asks whether quantum Yang-Mills theory
exists as a rigorous quantum field theory with a positive mass gap. The formalization
follows the lattice-to-continuum strategy outlined in the Jaffe-Witten problem statement
(2000): start with Yang-Mills on a discrete lattice at spacing a, tune the bare coupling
via a renormalization group flow as a tends to zero, and show that both the Schwinger
functions and the spectral mass gap converge to well-defined continuum limits. Asymptotic
freedom -- the 2004 Nobel Prize-winning discovery by Gross, Wilczek, and Politzer that
the coupling vanishes at short distances -- is encoded as a Filter.Tendsto statement in
Mathlib's topological filter library, while ContinuumMassGap asks only that some
existentially quantified gap function (intended to be the lattice gaps, but
unconstrained) converge to a strictly positive limit Delta, so it is equivalent to
0 < Delta. The UV stability half of this program was addressed by Balaban's monumental
multi-scale renormalization group analysis (1984-1989),
and lattice QCD simulations consistently measure a mass gap of roughly 1 GeV for SU(3),
providing strong empirical evidence that the continuum limit should exist with the
desired properties. The two definition-level components -- ContinuumLimitExists and
ContinuumMassGap -- are sorry-free definitions protected by assert_no_sorry guards. The
theorem yang_mills_continuum_limit has no sorry either: it is conditional form
(specification, not proof), taking an arbitrary gap function and its positivity and
convergence as hypotheses, and its conclusion is equivalent to the existence of a
positive real (continuumMassGap_iff_pos). The Millennium Prize problem is not stated in
this file; its resolution would require combining Balaban's UV control with
non-perturbative infrared bounds that no one has yet achieved.
-/

import PhysProof.Physics.QFT.Constructive.TransferMatrix
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

namespace PhysProof.Constructive

/-- The renormalization group (RG) flow for the gauge coupling constant.

The RG flow describes how the effective coupling g(a) changes as the
lattice spacing (UV cutoff) a is varied. The coupling satisfies the RG
equation dg/d(log a) = beta(g) where beta is the beta function. For
Yang-Mills theory, asymptotic freedom means beta(g) < 0 for small g,
so g(a) -> 0 as a -> 0 (the theory becomes free at short distances).

The beta function encodes the running of the coupling with energy scale.
For SU(N) Yang-Mills, the one-loop beta function is
beta(g) = -(11N/48 pi^2) g^3 + O(g^5), discovered independently by
Gross-Wilczek and Politzer (1973, Nobel Prize 2004).

Reference: Gross & Wilczek, Phys. Rev. Lett. 30 (1973);
Politzer, Phys. Rev. Lett. 30 (1973). -/
structure RGFlow where
  coupling : ℝ → ℝ
  coupling_pos : ∀ a, 0 < a → 0 < coupling a
  betaFunction : ℝ → ℝ

/-- **Inhabitation guard (session 905).** The one-loop renormalization-group
    flow with coefficient `β₀ > 0`: running coupling
    `g(a) = 1 / √(2 β₀ log(1/a))` for `a ∈ (0, 1)` (the constant `1` outside
    that interval is a dummy value, irrelevant to the `a → 0⁺` regime) and
    beta function `β(g) = -β₀ g³`. This is the anonymous witness that the
    proof of `asymptotic_freedom_SUN` (`RenormalizationGroup.lean`) has
    always built inline as `⟨coupling, coupling_pos, fun g => -β₀ * g ^ 3⟩`,
    LIFTED here into a named producer so the witness census sees it; it is
    generalized over `β₀` because `betaCoefficient_SUN` lives downstream
    (that module imports this one). The inline copy in
    `asymptotic_freedom_SUN` is left untouched.

    Not degenerate: the coupling is non-constant on `(0, 1)` and the beta
    function is the genuine one-loop form. What it does NOT carry, honestly:
    `RGFlow` has no field relating `coupling` to `betaFunction`, so nothing
    here checks that `g(a)` solves `dg/d(log a) = β(g)` for this `β`;
    asymptotic freedom (`Filter.Tendsto` of the coupling to `0`) is not a
    field of `RGFlow` and is not proved by this def — it is proved for the
    `SU(N)` instance in `asymptotic_freedom_SUN`; and there is nothing
    non-perturbative (no Balaban content). Deliberately a named `def` +
    theorem rather than an `example`, so the census counts a producer. -/
noncomputable def oneLoopRGFlow (β₀ : ℝ) (hβ₀ : 0 < β₀) : RGFlow where
  coupling := fun a =>
    if 0 < a ∧ a < 1 then 1 / Real.sqrt (2 * β₀ * Real.log (a⁻¹)) else 1
  coupling_pos := by
    intro a ha
    split_ifs with h
    · -- Case a ∈ (0,1): need 0 < 1 / √(2β₀ · log(1/a))
      apply div_pos one_pos
      apply Real.sqrt_pos_of_pos
      apply mul_pos (mul_pos (by positivity) hβ₀)
      rw [Real.log_pos_iff (by positivity)]
      exact one_lt_inv_iff₀.mpr ⟨ha, h.2⟩
    · -- Case a ≥ 1 (a ≤ 0 is ruled out by ha): coupling = 1 > 0
      exact one_pos
  betaFunction := fun g => -β₀ * g ^ 3

theorem rgFlow_nonempty : Nonempty RGFlow :=
  ⟨oneLoopRGFlow 1 one_pos⟩

assert_no_sorry rgFlow_nonempty
assert_pure_kernel rgFlow_nonempty

/-- Asymptotic freedom: the gauge coupling g(a) tends to zero as the
lattice spacing a tends to zero from above.

Asymptotic freedom is the defining property of non-abelian gauge theories
(Yang-Mills with gauge groups SU(N), N >= 2). It means the theory is
weakly coupled at short distances (UV), making perturbation theory
reliable for high-energy processes. However, it also means the coupling
grows at long distances (IR), leading to confinement and the mass gap --
phenomena that are inherently non-perturbative.

Asymptotic freedom was discovered by Gross, Wilczek, and Politzer in 1973
(Nobel Prize 2004) and is the reason QCD (SU(3) Yang-Mills coupled to
quarks) is a consistent quantum field theory.

Reference: Gross & Wilczek, Phys. Rev. Lett. 30 (1973);
Politzer, Phys. Rev. Lett. 30 (1973). -/
def AsymptoticFreedom (rg : RGFlow) : Prop :=
  Filter.Tendsto rg.coupling (nhdsWithin 0 (Set.Ioi 0)) (nhds 0)

/-- A family of Schwinger functions indexed by lattice spacing a > 0.

The Schwinger n-point function S_n(x_1,...,x_n; a) at lattice spacing a
is computed from the Euclidean path integral on the lattice. As a -> 0
with coupling tuned by the RG flow, these should converge to continuum
Schwinger functions that define a Euclidean QFT.

We model the Schwinger functions abstractly as real-valued functions
of the lattice spacing (the dependence on the insertion points x_i
is suppressed, as the convergence must hold for each choice of
insertions).

Reference: Jaffe & Witten, Clay Millennium Problem Statement (2000);
Balaban, Commun. Math. Phys. (1984-1989). -/
structure SchwingerFamily where
  /-- Schwinger function value at lattice spacing a -/
  atSpacing : ℝ → ℝ

/-- The continuum limit exists: for a given RG flow and family of lattice
Schwinger functions, the Schwinger functions converge as a -> 0+ with
the coupling tuned by asymptotic freedom.

This definition captures the essential content: asymptotic freedom of
the RG flow guarantees UV controllability, and the Schwinger functions
computed on the lattice must converge in the limit of zero lattice
spacing. -/
def ContinuumLimitExists (rg : RGFlow) (schwinger : SchwingerFamily) : Prop :=
  AsymptoticFreedom rg ∧
  ∃ (S_cont : ℝ),
    Filter.Tendsto schwinger.atSpacing (nhdsWithin 0 (Set.Ioi 0)) (nhds S_cont)
  -- SORRY STATUS: None (this is now a definition, not a proof)
  -- NOTE: no theorem in this file asserts ContinuumLimitExists.
  -- REFERENCE: Jaffe & Witten, Clay Millennium Problem Statement

/-- Positive limit of some gap function: `0 < Delta` and some
`gapAtSpacing : ℝ → ℝ`, positive at every positive spacing, tends to `Delta`
as a -> 0+.

The function `gapAtSpacing` is existentially quantified and arbitrary: it is
not tied to the transfer matrix or the Wilson action, so the predicate is
equivalent to `0 < Delta` (`continuumMassGap_iff_pos`) and does not say that
any continuum theory has a mass gap. The intended reading, with
`gapAtSpacing` the spectral gap of the transfer matrix at spacing a, needs
uniform (in lattice volume and lattice spacing) lower bounds on that gap,
the central technical challenge of the Yang-Mills mass gap problem.

Reference: Jaffe & Witten, Clay Millennium Problem Statement (2000). -/
def ContinuumMassGap (Delta : ℝ) : Prop :=
  0 < Delta ∧
  ∃ (gapAtSpacing : ℝ → ℝ),
    /- gapAtSpacing (intended: the lattice mass gap) is positive at every positive spacing -/
    (∀ a, 0 < a → 0 < gapAtSpacing a) ∧
    /- gapAtSpacing converges to Delta as a -> 0+ -/
    Filter.Tendsto gapAtSpacing (nhdsWithin 0 (Set.Ioi 0)) (nhds Delta)
  -- SORRY STATUS: None (this is now a well-typed definition)
  -- NOTE: yang_mills_continuum_limit does not assert this for Yang-Mills
  --   theory; its gap function is an arbitrary hypothesis.
  -- The gapAtSpacing function is intended to represent the lattice mass gap
  --   Delta(a) = -log(lambda_1/lambda_0)/a from LatticeGaugeTheory.LatticeMassGap.
  -- REFERENCE: Jaffe & Witten, Clay Millennium Problem Statement

/-- **Continuum mass gap from a supplied gap function -- conditional form
(specification, not proof); the conclusion is equivalent to `∃ Δ', 0 < Δ'`.**

The value `Δ` with `hΔ : 0 < Δ`, the function `gap` and its two properties
are hypotheses, and the proof returns them
(`⟨Δ, hΔ, gap, hgap_pos, hgap_tendsto⟩`).
`gap : ℝ → ℝ` is arbitrary: nothing ties it to the Wilson action, a transfer
matrix, or the gauge group `_G`, which the statement does not use. Since
`ContinuumMassGap Δ' ↔ 0 < Δ'` (`continuumMassGap_iff_pos`), the conclusion
holds with no hypotheses (`yang_mills_continuum_limit_unconditional`). This
theorem states nothing about Yang-Mills theory.

Background (not formalized here): the lattice route to the Clay Millennium
Prize problem would show that, for a compact simple gauge group G, lattice
Yang-Mills theory has a continuum limit that satisfies the
Osterwalder-Schrader axioms (and hence, by OS reconstruction, the Wightman
axioms) with a positive mass gap Delta > 0. The strategy is:
1. Start with lattice Yang-Mills at finite spacing a and volume V.
2. Show the mass gap Delta(a, V) > 0 uniformly in V (infinite volume limit).
3. Show Delta(a) has a positive limit as a -> 0 (continuum limit).
4. Show the Schwinger functions converge and satisfy OS axioms.

Balaban's multi-scale RG (1984-1989) addresses step 3 for UV stability.
Cluster expansion methods (Glimm-Jaffe-Spencer) address step 2.
No complete proof combining all steps currently exists.

Reference: Jaffe & Witten, Clay Millennium Problem Statement (2000). -/
theorem yang_mills_continuum_limit
    (_G : Type*) [Group _G] [TopologicalSpace _G] [CompactSpace _G]
    -- Intended reading: `gap` is the family of lattice mass gaps and the
    -- hypotheses are what a completed constructive programme (Balaban's UV
    -- stability plus infrared control no one has achieved) would supply. As stated, `gap` is an
    -- arbitrary function, so these
    -- hypotheses carry no Yang-Mills content.
    (Δ : ℝ) (hΔ : 0 < Δ)
    (gap : ℝ → ℝ)
    (hgap_pos : ∀ a, 0 < a → 0 < gap a)
    (hgap_tendsto :
      Filter.Tendsto gap (nhdsWithin 0 (Set.Ioi 0)) (nhds Δ)) :
    ∃ (Δ' : ℝ), ContinuumMassGap Δ' :=
  -- Given the supplied gap data, `ContinuumMassGap`
  -- follows by unfolding: `Δ' := Δ`, witness function `gap`, positivity
  -- from `hgap_pos`, convergence from `hgap_tendsto`.
  ⟨Δ, hΔ, gap, hgap_pos, hgap_tendsto⟩
  -- SORRY STATUS: conditional form (specification, not proof); the premise is
  --   an arbitrary gap function, not the Millennium-level content.
  -- REFERENCE: Jaffe & Witten (2000), Clay Millennium Problem Statement;
  --   Balaban, Commun. Math. Phys. 95–119 (1984–1989);
  --   Glimm-Jaffe-Spencer (cluster expansion for infinite volume).

/-- **UNCONDITIONAL continuum-mass-gap inhabitation — PROVED (weak form), session 248.**

    The *predicate* `ContinuumMassGap` is inhabited by some real number.
    Discharged with the constant witness `Δ' := 1`, `gapAtSpacing a := 1`:
    positivity is immediate, and the constant function tends to `1`
    trivially.

    **This is the existential-inhabitation form, not the Yang-Mills
    content.** The predicate is parameterised over an *arbitrary* gap
    function, so inhabitation reduces to "∃ positive real converging to
    itself." No Millennium-level claim is stated in this file: the
    conditional-form `yang_mills_continuum_limit` above also takes an
    arbitrary gap function and has this theorem's conclusion. Stating
    that the lattice Yang-Mills mass gap `Δ_YM(a)` arising from the
    Wilson action converges to a positive continuum limit needs
    `gapAtSpacing` derived from the Wilson action (charter Layer 14);
    proving it would need Balaban's UV stability plus non-perturbative
    infrared bounds that no one has achieved.

    The type signature is parameterised over a compact gauge group `_G`
    but the proof ignores it: the inhabitation claim is independent of
    which gauge theory is intended. Strengthening would require tying
    `gapAtSpacing` to a Wilson-action plaquette expectation, not an
    arbitrary function.

    Companion to conditional-form `yang_mills_continuum_limit`
    (session 247), proved session 248. -/
-- degenerate-by-design: constant witness Δ' = 1, gap ≡ 1 — the predicate
-- collapse is PROVED below (`continuumMassGap_iff_pos`, s860). Acknowledged
-- s887 so detector treatment matches its refused siblings (`uv_stability`,
-- `latticeGapSurvivesContinuumLimit_unconditional` — same rung-1 class, s856).
-- The rung-3 repair (Wilson-action `gapAtSpacing`) is charter Layer 14 road work.
theorem yang_mills_continuum_limit_unconditional
    (_G : Type*) [Group _G] [TopologicalSpace _G] [CompactSpace _G] :
    ∃ (Δ' : ℝ), ContinuumMassGap Δ' := by
  -- Constant witness: Δ' = 1, gap(a) = 1. Positive, tends to 1.
  refine ⟨1, one_pos, fun _ => 1, fun _ _ => one_pos, ?_⟩
  exact tendsto_const_nhds

-- ============================================================
-- THE PREDICATE IS POSITIVITY (session 860)
-- ============================================================

/-! ### What `ContinuumMassGap` actually says

The docstring above states, in prose, that the unconditional theorem's
inhabitation claim "reduces to `∃ positive real converging to itself`."
Nothing in the build checks a docstring, and the s858 mode-b join found this
declaration sitting inside the headline `genuine` count for six hundred and
ten sessions on the strength of that sentence.

The sentence is true, and it is provable. `ContinuumMassGap` quantifies over
an **arbitrary** `gapAtSpacing : ℝ → ℝ`, so the existential is discharged by
the constant function at `Delta` and the predicate collapses to its own first
conjunct. `continuumMassGap_iff_pos` below is that collapse as an `iff`.

Three consequences worth having as theorems rather than as a note:

* every positive real satisfies it, so the claim separates nothing;
* the compact gauge group `_G` in the unconditional theorem's signature is a
  phantom — the predicate does not mention it, so no instantiation can
  strengthen or weaken the claim (a fact of the signature, not a theorem; see
  the note below the lemmas);
* the Millennium content is not stated in this file: the conditional-form
  `yang_mills_continuum_limit` takes an arbitrary `gap : ℝ → ℝ` and has the
  same conclusion, so it does not tie `gapAtSpacing` to the Wilson action
  either.

This is rung 1 of the s855 statement ladder, and it is the third member of
that class after `uv_stability` and
`latticeGapSurvivesContinuumLimit_unconditional` (both tagged `statement-bug`
in s856). The difference is that this one is *closed*, so it contributes to
the headline while the other two sit visibly open. Nothing here changes the
existing statements — the repair that would is a restatement at rung 3
(`gapAtSpacing` derived from a Wilson-action plaquette expectation), which
needs Balaban's UV stability and is charter Layer 14. -/

/-- **`ContinuumMassGap Delta` is equivalent to `0 < Delta`.**

Forward is the first conjunct. Backward takes `gapAtSpacing` constant at
`Delta`: positivity is the hypothesis and convergence is
`tendsto_const_nhds`. So the predicate carries no information beyond the
positivity of a real number — the docstring of
`yang_mills_continuum_limit_unconditional`, as a theorem. -/
theorem continuumMassGap_iff_pos (Delta : ℝ) :
    ContinuumMassGap Delta ↔ 0 < Delta := by
  constructor
  · exact fun h => h.1
  · intro hpos
    exact ⟨hpos, fun _ => Delta, fun _ _ => hpos, tendsto_const_nhds⟩

/-- **Every positive real is a continuum mass gap**, so the existential
`yang_mills_continuum_limit_unconditional` proves distinguishes nothing:
`1`, `π`, and `10 ^ 100` all satisfy it. -/
theorem continuumMassGap_of_pos {Delta : ℝ} (hpos : 0 < Delta) :
    ContinuumMassGap Delta :=
  (continuumMassGap_iff_pos Delta).mpr hpos

-- On the phantom gauge group: `yang_mills_continuum_limit_unconditional`
-- binds a compact topological group `_G` whose conclusion never mentions it,
-- so the claim is the same proposition at every gauge theory. That is
-- readable from the signature and there is deliberately NO theorem for it
-- here: `(∃ Δ, ContinuumMassGap Δ) ↔ (∃ Δ, ContinuumMassGap Δ)` at two
-- groups is `Iff.rfl`, a tautology wearing a physics name — the shape
-- `make tautologies` exists to catch. A first draft of this section did
-- write that theorem, with a docstring naming `Unit` and `Bool` that its
-- type did not carry; noting the near-miss because it is the same defect
-- this section exists to record, one hour after building a detector for it.

end PhysProof.Constructive

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof.Constructive
assert_no_sorry ContinuumLimitExists
assert_no_sorry ContinuumMassGap
assert_no_sorry yang_mills_continuum_limit
assert_no_sorry yang_mills_continuum_limit_unconditional
assert_no_sorry continuumMassGap_iff_pos
assert_no_sorry continuumMassGap_of_pos
end PhysProof.Constructive
-- ============================================================

-- ============================================================
-- Pure-kernel guards (session 787).
-- A `collectAxioms` census over the 19 headline anchors measured every
-- theorem in this module as resting on nothing but propext,
-- Classical.choice and Quot.sound. These guards turn that measurement
-- into a build invariant: if a future edit routes any of these through a
-- project axiom, a `sorry`, or a `native_decide` (which discharges via the
-- compiled evaluator and adds a generated axiom), the BUILD fails rather
-- than the docstring quietly going stale. See docs/AXIOM-LEDGER.md.
namespace PhysProof.Constructive
assert_pure_kernel yang_mills_continuum_limit
assert_pure_kernel yang_mills_continuum_limit_unconditional
end PhysProof.Constructive
-- ============================================================
