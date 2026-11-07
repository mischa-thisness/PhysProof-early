/- @dashboard
id: lattice_limit
label: Lattice Mass Gap Limit
phase: 4
difficulty: very_hard
blocks: ym_mass_gap
blockedBy: lattice, continuum, thermo_limit
desc: The lattice mass gap survives the continuum limit a → 0.
relevance: The central technical challenge of the constructive QFT approach to Yang-Mills:
  proving that the spectral gap of the transfer matrix persists as the lattice spacing
  vanishes. This connects the computable lattice theory (where gap existence can be
  numerically verified) to the continuum Wightman theory (where the Millennium Prize lives).
links:
  - Mosaffa 2025: A Constructive Proof of Existence and Mass Gap for Pure SU(3) Yang-Mills in 4D | https://arxiv.org/abs/2506.00284 | paper
  - Magnen-Rivasseau-Senorh 2014: Renormalized Four Dimensional Gauge Invariant Quantum Yang-Mills Theory and Mass Gap | https://arxiv.org/abs/1406.4177 | paper
ref: Wilson 1974, Confinement of Quarks (Phys. Rev. D 10, 2445); Osterwalder & Seiler 1978, Gauge field theories on a lattice (Ann. Phys. 110, 440)
---
# Lattice Mass Gap Survives the Continuum Limit

This file states and develops the key theorem connecting finite-lattice
mass gap bounds to the continuum Yang-Mills mass gap.

## Main definitions

- `latticeGapSurvivesContinuumLimit` : the mass gap persists as a → 0

## Physics context

On a finite lattice with spacing `a`, the transfer matrix has a discrete
spectrum with a computable gap `Δ(a)`. The question is whether
`lim_{a→0} Δ(a) > 0` — i.e., whether the gap survives the continuum limit.

This requires:
1. Uniform lower bounds on `Δ(a)` independent of `a` (from cluster expansion)
2. The thermodynamic limit `L → ∞` commutes with `a → 0`
3. Osterwalder-Schrader reconstruction gives a Wightman theory with gap ≥ Δ

## Connection to Yang-Mills

This is the primary strategy for the Millennium Prize: establish the mass gap
on the lattice (computable, finite-dimensional), then take the limit.
-/

/- NARRATIVE
The lattice-to-continuum limit is the central technical challenge of the constructive
QFT approach to Yang-Mills: proving that the spectral gap of the transfer matrix
persists as the lattice spacing a vanishes. On a finite lattice, the transfer matrix
has discrete spectrum with a computable gap Delta(a). The question is whether
lim_{a->0} Delta(a) > 0. This requires uniform lower bounds on Delta(a) independent
of a (from cluster expansion), commutativity of the thermodynamic limit L -> infinity
with a -> 0, and Osterwalder-Schrader reconstruction giving a Wightman theory with
gap >= Delta. This file states the key theorem connecting lattice gap bounds to the
continuum Yang-Mills mass gap, formalizing the primary Millennium Prize strategy.
-/

/- PLAIN
Imagine zooming in on a photo with finer and finer pixels and asking whether a thin gap between two objects stays visible or smears away to nothing. Here the two horizontal lines are two energy levels of a quantum gauge transfer matrix, the green bracket is the **mass gap** between them, and the columns are spacetime cells that grow ever finer as the lattice spacing shrinks toward zero. The file easily proves the bookkeeping step — if every zoom level keeps the gap at least some fixed green floor, the gap never reaches zero. But the real promise, that the gap truly holds a fixed size no matter how fine the grid gets, is the amber dashed continuation left as an honest blank that the file deliberately refuses to fill with a fake answer.
confidence: 70
breaks: The picture can't show that the amber open continuation is a roughly 1500-page Balaban RG plus cluster-expansion problem, not merely a sharper photo.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="10" y1="58" x2="72" y2="58" stroke="var(--text2)"/>
  <line x1="10" y1="30" x2="58" y2="30" stroke="var(--text2)"/>
  <line x1="16" y1="32" x2="16" y2="56" stroke="var(--text2)" stroke-width="1"/>
  <line x1="26" y1="32" x2="26" y2="56" stroke="var(--text2)" stroke-width="1"/>
  <line x1="35" y1="32" x2="35" y2="56" stroke="var(--text2)" stroke-width="1"/>
  <line x1="43" y1="32" x2="43" y2="56" stroke="var(--text2)" stroke-width="1"/>
  <line x1="50" y1="32" x2="50" y2="56" stroke="var(--text2)" stroke-width="1"/>
  <line x1="10" y1="30" x2="10" y2="58" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="7" y1="30" x2="13" y2="30" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="7" y1="58" x2="13" y2="58" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="58,30 66,36 72,42" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <circle cx="72" cy="42" r="3" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
PAPER: Glimm & Jaffe, Quantum Physics: A Functional Integral Point of View, Ch. 19
  url: https://doi.org/10.1007/978-1-4612-4728-9
  doi: 10.1007/978-1-4612-4728-9
  cited_by: 2400
  "Definitive treatment of constructive QFT continuum limits"

PAPER: Balaban, "Ultraviolet Stability in Field Theory", Commun. Math. Phys. 95 (1984) 17
  url: https://doi.org/10.1007/BF01215223
  doi: 10.1007/BF01215223
  cited_by: 180
  "First paper in the Balaban program for rigorous 4D YM UV stability"

PAPER: Jaffe & Witten, "Quantum Yang-Mills Theory", Clay Prize Problem Statement (2000)
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  cited_by: 500
  "Official statement of the mass gap problem requiring continuum limit existence"
-/

import PhysProof.Physics.QFT.Constructive.LatticeGaugeTheory
import PhysProof.Physics.QFT.Constructive.ContinuumLimit

set_option autoImplicit false
set_option relaxedAutoImplicit false

namespace PhysProof

/-- The lattice mass gap survives the continuum limit.

Given a family of lattice gauge theories indexed by lattice spacing `a > 0`,
each with a mass gap `Δ(a) > 0`, and given that the continuum limit exists
(Schwinger functions converge), the limiting Wightman theory has a mass gap
`Δ ≥ lim inf_{a→0} Δ(a) > 0`.

This is the central technical result needed for the constructive approach
to the Yang-Mills mass gap problem. -/
theorem latticeGapSurvivesContinuumLimit
    (gapBound : ℝ) (hbound : 0 < gapBound)
    (latticeGap : ℝ → ℝ)
    (huniform : ∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) :
    ∀ (a : ℝ), 0 < a → 0 < latticeGap a := by
  -- NOTE: The uniform bound gives positivity immediately via linarith.
  -- The HARD part (not yet stated) is proving the uniform bound itself
  -- from cluster expansion + RG analysis.
  -- DIFFICULTY: The statement above is trivial from huniform. The real
  -- content is in the hypotheses — proving huniform is the Millennium Prize.
  -- STRATEGY: First prove the easy consequence, then strengthen the hypotheses
  -- to connect to actual lattice gauge theory definitions.
  -- REFERENCE: Glimm & Jaffe, "Quantum Physics", Ch. 19-20
  intro a ha
  linarith [huniform a ha]

-- Smoke test (CLAUDE.md principle 6): the conditional theorem instantiated on a
-- concrete uniformly-bounded gap function. With gapBound = 1 and latticeGap a = 1 + a,
-- the uniform bound 1 ≤ 1 + a holds for a > 0, so positivity follows.
example : ∀ (a : ℝ), 0 < a → 0 < (fun a => 1 + a) a :=
  latticeGapSurvivesContinuumLimit 1 (by norm_num) (fun a => 1 + a)
    (fun a ha => by linarith)

/-- **UNCONDITIONAL lattice-gap-survives-continuum-limit — OPEN.**

    For pure Yang-Mills with a compact gauge group `G`, there exists a
    uniform positive lower bound `gapBound > 0` on the lattice mass gap
    `LatticeMassGap` arising from the transfer-matrix spectrum of the
    Wilson action, valid across *all* lattice spacings `a > 0`.

    ⚠ STATEMENT-LEVEL VACUITY (flagged s579): the conclusion as *currently
    written below* quantifies over an ABSTRACT `latticeGap : ℝ → ℝ`, so it is
    gameable by the constant witness `gapBound := 1, latticeGap := fun _ => 1`
    (`0 < 1`, `1 ≤ 1`, `0 < 1` all hold) — it carries no Yang-Mills content.
    The `sorry` here is the honest response to a gameable statement, NOT a lift
    of the conditional theorem's content (the proof-body NOTE says the same).

    The INTENDED honest, non-vacuous form replaces the abstract
    `latticeGap : ℝ → ℝ` with the concrete `LatticeMassGap ev₀(a) ev₁(a) a`
    derived from Wilson-action transfer-matrix eigenvalues — i.e. demand the
    bound for the *defined* lattice gauge theory, not for *some* function. That
    restatement is blocked on `TransferMatrix.lean` exporting defined
    (non-existential) eigenvalue functions `transferEv₀/transferEv₁` (a
    YM-charter in-house construction obligation, not a textbook gap), so it
    cannot be made build-safe yet. Until that export lands, the current
    existential + preserved `sorry` + this flag is the honest holding pattern.
    (Superseded, see the next two paragraphs: the export exists, for 2-D only,
    and a restatement over defined eigenvalues at fixed coupling is not the
    honest form either.)

    **s797 re-verification — the export LANDED, and this blocker is stale for
    the 2-D window.** `TransferMatrix.lean` now carries `transferEv0`,
    `transferEv1`, `transferEv_ordered`, `latticeMassGap_transferEv_eq` and
    `latticeGapSurvives_2D_SUN_export` — all defined (non-existential), all
    proved, no axiom and no `sorry`, for the 2-D SU(N) exactly-solvable
    subclass, with `gapBound = g²N/2` achieved with equality at every `a > 0`.
    That is precisely the closure shape this paragraph asks for. (s920
    caveat, recorded 2026-11-07: that 2-D pair is a closed-form exponential
    family written as a `def`, and a source grep that day finds no in-tree
    link to an operator; at `(g, N) = (1, 2)` its ratio is the s573 gaming
    witness (`LatticeLimitStatementAudit.ratio_2D_family`).)

    So the blocker as written — *the restatement is blocked on an export that
    has not landed* — is **half true**, and the true half is a different
    sentence: the export exists for **2-D SU(N)**, and what remains open is the
    **4-D general case**. (Corrected 2026-11-07, from s919/s920: the 4-D case
    does not need the Mathlib-debt axiom `transferMatrix_spectral_square_root_exists`.
    That axiom is degenerate (scope note in `TransferMatrix.lean`): it asks only
    for a bare-function square root and supplies no eigenvalues. A defined,
    axiom-free 4-D pair already exists, `transferMatrix_largestEigenvalue` /
    `transferMatrix_secondEigenvalue` in `Targets/MassGapFromLattice.lean`
    (`sSup` over a point spectrum; its nonemptiness, boundedness and the
    simplicity of the top eigenvalue are unproved). Restating over it at a
    fixed coupling is false for all spacings (`lattice_massGap_uniform_hbound_unsatisfiable`)
    and one-number positivity near the continuum (`targets_near_continuum_iff`,
    namespace `LatticeLimitStatementAudit`, Targets/LatticeGapStatementAuditTargets.lean).
    What is missing is a coupling map `β(a)` fixed without the gap, a
    volume-uniform or infinite-volume rate, and the asymptotic-scaling bound,
    which needs Balaban RG and the cluster expansion.)

    `TransferMatrix.lean`'s own section docstring already says *"this brick does
    NOT touch the LatticeLimit.lean sorry"* — so the file that is right knew,
    and nothing propagated it here. The `sorry` below is still correct; the
    reason recorded for it was not.

    **Closure requires** Balaban's multi-scale RG (1984-1989) for UV
    stability + Glimm-Jaffe-Spencer cluster expansion to control the
    infrared, establishing that the spectral gap of the lattice
    transfer matrix is bounded below uniformly in lattice spacing.
    Approximately 1500 pages of constructive QFT.

    The type signature is parameterised over a compact gauge group `G`
    but the predicate `∃ gapBound > 0, ∀ a > 0, gapBound ≤ ...` is
    independent of `G`'s concrete realisation. A stronger formulation
    would tie the existence claim to a specific `WilsonAction`-derived
    transfer-matrix spectrum, but that requires the infinite-volume
    limit infrastructure (`ThermodynamicLimit.lean`) to be coupled
    in. (Corrected 2026-11-07: the current statement is not a weakest
    honest form of anything. With the gap function existential it is
    equivalent to `∃ x : ℝ, 0 < x`
    (`LatticeLimitStatementAudit.targetConclusion_iff_exists_pos`), so it
    carries no lattice content; that is why it is a registered statement
    bug and keeps its `sorry`.)

    Companion to conditional-form `latticeGapSurvivesContinuumLimit`
    above (session 468, witness-depth lift per s247 template). -/
theorem latticeGapSurvivesContinuumLimit_unconditional
    (_G : Type*) [Group _G] [TopologicalSpace _G] [CompactSpace _G] :
    ∃ (gapBound : ℝ), 0 < gapBound ∧
      ∃ (latticeGap : ℝ → ℝ),
        (∀ (a : ℝ), 0 < a → gapBound ≤ latticeGap a) ∧
        (∀ (a : ℝ), 0 < a → 0 < latticeGap a) := by
  sorry
  -- REFUSED escape, DO NOT CLOSE as typed (.refused-escapes.json binding; NOTEs below).
  -- NOTE (s856, DECISION): prop-2026-08-20-001 (restate at rung 3 over defined
  --   transfer eigenvalues) is RESOLVED REJECTED in favour of its own stated
  --   alternative: the statement-bug tag STANDS (applied to .sorry-db s856)
  --   and this sorry remains the honest holding pattern. Reason: rung 3
  --   requires a DEFINED 4-D eigenvalue pair and none exists — constructing
  --   ev₀/ev₁ for the 4-D Wilson transfer operator needs the spectral
  --   theorem / Mercer machinery that today lives only in the Mathlib-debt
  --   axiom `transferMatrix_spectral_square_root_exists`, and quantifying
  --   this statement over that axiom's output would inject the axiom into
  --   the STATEMENT (type-level contagion), which is worse than the sorry.
  --   The 2-D subclass is already at rung 3 (`latticeGapSurvives_2D_SUN_export`,
  --   s797, closed-form spectrum, genuine theorem). Named referent for the
  --   4-D restatement: define the Wilson transfer operator and its top two
  --   eigenvalues in-house (charter Layers 11/14 + the Mercer debt item),
  --   then restate this target over those defs, exactly as 2-D is stated.
  --   Full evidence: LatticeLimitStatementAudit.lean (s855, rungs 1–3
  --   measured, both arms at rung 3).
  -- CORRECTION (2026-11-07, from s920, META/s920-wall-reverify/VERDICTS.md:516):
  --   the s856 decision (reject, keep this sorry) STANDS and the constant-
  --   witness close stays REFUSED; its reason and remedy are stale. (1) A
  --   defined, axiom-free 4-D pair exists (`transferMatrix_largestEigenvalue`/
  --   `_secondEigenvalue`, Targets/MassGapFromLattice.lean; pure-kernel guards
  --   in Targets/LatticeGapStatementAuditTargets.lean), spectral facts unproved. (2) The
  --   remedy "restate exactly as 2-D is stated" (and the s573 "ONLY
  --   non-vacuous form" below) is FALSE at fixed beta for all spacings
  --   (`lattice_massGap_uniform_hbound_unsatisfiable`, `fixed_all_spacings_false`)
  --   and one-number positivity near the continuum (`targets_near_continuum_iff`).
  --   (3) Missing: a gap-independent beta(a) (`existential_coupling_iff`,
  --   `gap_renormalised_trap`), a volume-uniform or infinite-volume rate, and
  --   the asymptotic-scaling bound (objects defined in LatticeGapRung4Objects.lean;
  --   rung-4 shape asserted there for no N >= 2, degenerate theorem at N <= 1).
  -- NOTE: honest companion added session 468 (witness-depth fix per s247 template).
  -- Closure requires: (a) Wilson-action transfer-matrix spectrum
  --   construction, (b) Balaban UV stability (~1500 pages), (c) cluster
  --   expansion for infinite-volume gap control. Constant-witness escape
  --   (e.g., `latticeGap a := 1`) is REFUSED here: the intent of the
  --   theorem is that the lattice gap derived from the *physical* Wilson
  --   action admits the bound, not that some arbitrary function does.
  --   Discharging with a constant function would re-introduce the same
  --   tautological character that the conditional-form variant exhibits.
  --
  -- STATEMENT-VERIFICATION FINDING (s573): the previously-planned
  --   strengthening "tie `latticeGap` to the `LatticeMassGap` formula"
  --   does NOT close the vacuity trap. Replacing `∃ latticeGap : ℝ → ℝ`
  --   with `∃ ev₀ ev₁ : ℝ → ℝ, (0 < ev₁ a) ∧ (ev₁ a < ev₀ a) ∧
  --   gapBound ≤ LatticeMassGap (ev₀ a) (ev₁ a) a` is STILL vacuously
  --   closable: take `gapBound := 1`, `ev₀ a := Real.exp (-a)`,
  --   `ev₁ a := Real.exp (-2*a)`. Then `ev₁ a < ev₀ a` (since `a > 0`),
  --   `0 < ev₁ a`, and `LatticeMassGap (ev₀ a)(ev₁ a) a =
  --   -log(exp(-2a)/exp(-a))/a = -log(exp(-a))/a = 1 ≥ gapBound`.
  --   The spectral-ordering + physical-formula constraints are satisfied
  --   by hand-chosen eigenvalues, so the existential is gamed.
  --   CONCLUSION: any *existential* over the gap-defining data is gameable.
  --   The ONLY non-vacuous form makes the eigenvalue functions a *defined
  --   construction* from the Wilson-action transfer matrix (TransferMatrix.lean
  --   must EXPORT `ev₀(a), ev₁(a)` as functions of the gauge theory, not as
  --   existential witnesses), then asserts `∃ gapBound > 0, ∀ a > 0,
  --   gapBound ≤ LatticeMassGap (evDefined₀ a) (evDefined₁ a) a`. That is
  --   the concrete remaining obligation; existential re-statement is a
  --   dead end. The `sorry` is preserved precisely because no honest
  --   *statement* refactor (short of the construction) removes the
  --   tautology — and an honest proof of the gameable form would be the
  --   forbidden vacuous close.

end PhysProof
