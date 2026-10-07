# H_numbertheory_ag: summary (58 families; 23 have Lean)

Tiers: T1 ×2 (003, 013) · T2 ×0 · T3 ×4 (029, 032, 050, 052) · T4 ×52. Per-family JSONL: `H_numbertheory_ag.jsonl`. I did not build anything and did not run comparator. "LEAN-CERTIFIED" therefore means the challenge statement as released (`formalization.yaml` says `review: unchecked`).

## T1, ranked

**1. 003 quasi-RH (with 013 as supporting evidence). Refresh the stale Riemann-pillar docs. L1 doc edits.**
- LEAN-CERTIFIED: `OAI.riemannZeta_ne_zero_of_seven_eighths_lt_re` says `7/8 < s.re → riemannZeta s ≠ 0`, using Mathlib's ζ.
- `DirichletSevenEighths`: the same bound for every `DirichletCharacter ℂ q`, primitive or not, excluding only the case `χ = 1 ∧ s = 1`.
- `HeckeSevenEighths`: here the `LFunction` is *defined inside the challenge file* (built from theta kernels), not taken from Mathlib.
- `SiegelZeros` belongs to **family 003**. It states `c ≤ (1-β) log q` for real zeros of primitive real χ, q ≥ 3. The 7/8 theorem already implies it (take c = log 3/8), but it is a separately proved result.
- Size: DirichletL is 2,926 files and about 487k lines. SiegelZeros is 306 files and about 70k lines. OAI also adds 47 new files into PNT+ through `patches/PrimeNumberTheoremAnd-lean4341.patch`.

Stale sentences, PhysProof text first, then the evidence:
- `docs/FRONTIER-RESEARCH.md:80-86`, "What's NOT Done (Anywhere)":
  - **Hadamard factorization**: done. `hadamard_factorization_of_growth` is in the patched `PrimeNumberTheoremAnd/SiegelZeros/Growth.lean:377`. Its NOTICE credits Cipollina/Kebekus.
  - **Weierstrass products**: only genus-m canonical products (`weierstrassFactor`, `divisorCanonicalProduct`).
  - **Hadamard product over zeros**: done for completed *primitive χ ≠ 1* Dirichlet L-functions (`OAI/.../SiegelZeros/Characters/ConductorCompletedL.lean:309`, with the log-derivative sum over zeros at :325). Not done for ζ/ξ itself.
  - **Explicit formula**: a smoothed version exists for primitive characters (`Ostmann/ZeroDensity/SmoothActualExplicitFormula.lean:13`).
  - **Zero-density estimates**: `Ostmann/ZeroDensity/Density.lean:15`, of the form N ≤ C(Q²H)^{10(1-σ)}log¹¹. The 013 lemmas are internal to the solution tree, not challenges of their own.
  - "Any actual approach to proving RH": a fixed zero-free half-plane is now LEAN-CERTIFIED, though RH itself is not.
- `FRONTIER:78`, "No residue theorem … argument principle", and `STRATEGY.md:157`, "no residue theorem, no contour integration":
  - Still true of Mathlib. PhysProof's own pin (0c154d6, 2026-04-04) has no residue theorem, argument principle or Rouché.
  - Stale for Lean as a whole. PNT+ `ResidueCalcOnRectangles` has `ResidueTheoremOnRectangleWithSimplePole`, and the patched copy adds `RectangleIntegral'_eq_sumResiduesIn` for finitely many simple poles.
  - "No contour integration" was already wrong for Mathlib (`CauchyIntegral.lean:300`, `integral_boundary_rect_eq_zero_of_differentiableOn`).
  - That pin also has Jensen (`MeromorphicOn.circleAverage_log_norm`) and Borel–Carathéodory.
- `FRONTIER:280`: the residue theorem "blocks deeper analytic number theory". This is refuted: about 560k lines of deep analytic number theory went through using rectangle contours only.
- `docs/PILLAR-COMPLETION-CRITERIA.md:113/122/140`:
  - "Mathlib-gated" and "Track A — Mathlib upstream campaign" already contradict the s397 charter.
  - `:115` calls `berryKeatingConjecture_unconditional` "the single existing positioning sorry". It is axiom-discharged (`RiemannHypothesis.lean:61-67,538`).
  - Track A status after the release: residue formula partly available (rectangles, simple poles). Rouché exists only for one specialised rectangle (`OAI/MathematicalPhysics/DefocusingNLS/Certificates/RectangleRouche.lean`, not my family). No argument principle exists anywhere.
- `Papers/riemann/drafts/10.5-mathlib-campaign.tex:33-47` and `01-introduction.tex:153-157` (draft v0.1): the claim that analytic number theory in Lean is "bottlenecked" by missing residue theory should be revised.

**2. Port the Hadamard subtree and residue calculus as the first code in the `Analysis/ComplexAnalysis/` build target (`STRATEGY.md:317-320`). L2: a new subdirectory.**
- The patched PNT+ `SiegelZeros/*` Hadamard subtree is about 6.75k lines and imports **only Mathlib plus its own files**.
- The Mathlib API it uses already exists in PhysProof's pin: `analyticOrderNatAt`, `meromorphicOrderAt`, `locallyFinsupp`, `circleAverage`, `logCounting`, `divisor`. The port cost is roughly six months of Mathlib API drift.
- The rectangle residue theorem is about 1.3k lines, but it needs PNT+'s `HolomorphicOn`/`Rectangle` definitions, which are absent from Mathlib.
- Licence: PNT+ is Apache-2.0. PhysProof is CC0 and already ships `LICENSES/Apache-2.0.txt`, so the notices must be kept.
- Alternatives: adding PNT+ as a dependency is L2, but the OAI-patched version needs v4.34.1, and a toolchain bump is L3. Porting the full quasi-RH proof is not realistic.
- *Unverified idea:* this could give a cheaper route to inhabiting `NontrivialZetaZero`.
  - The docstring at `RiemannHypothesis.lean:188-198` says that needs Hardy or an argument-principle count, "thousands of LOC".
  - Route: `zero_free_polynomial_growth_is_exp_poly`/Hadamard, plus an order-<2 growth bound for ξ, plus a Stirling lower bound on the reals. Together these show ξ is not exp(linear), so ξ has a zero.
  - Gap: OAI has the growth bound only for χ ≠ 1 (`ConductorCompletedL.lean:257-269`), not for ξ.

## Key questions
1. **Berry–Keating:**
   - A zero-free half-plane is not a spectral statement and says nothing about the spectrum of any operator.
   - In PhysProof's encoding (zero = 1/2 + it), quasi-RH puts the complexified ordinates in the strip |Im t| < 3/8. A self-adjoint operator would force Im t = 0.
   - `berry_keating_operator_existence_axiom` asserts RH through its critical-line clause (`:397,:463`). RH implies quasi-RH, so the axiom already entails this result, and the result does not discharge or weaken the axiom.
   - It constructs no operator and does not inhabit `NontrivialZetaZero`. At most it warrants a docstring note.
2. **Stale sentences:** listed under item 1.
   - Not stale: the Hodge "20–40 person-years" estimate (`FRONTIER:123`) and the "parameterized statement only" row (`:15`). Family 032 has no Lean at all.
   - Minor: `FRONTIER:116` lists "complex manifolds" under MISSING, but PhysProof's own Mathlib has `Geometry/Manifold/Complex.lean`, and 052 now has `KahlerMetric` defined in charts.
3. **Port realism:**
   - Full proof: no. It is about 560k lines over 26 git dependencies with OAI patches, on Lean v4.34.1 against PhysProof's v4.30.0-rc1.
   - The Hadamard subtree: yes (item 2).
   - A dependency is L2. A pin bump is L3.
4. **Algebraic geometry vs PhysProof's GUT/gauge/Hodge-star material:** no real contact.
   - The minimal-model-program families (033–036, 056, 066) and the Langlands families (010, 030) share nothing with PhysProof's compact-Lie GUT representation theory or the pointwise linear-algebra `hodgeStar` in `Geometry/Riemannian/HodgeStar.lean:298`.
   - Closest is 050. Griffiths positivity is the sign of a Chern-connection (U(2)) curvature, but OAI encodes it ad hoc for P¹×P¹ charts. PhysProof's `FiberBundle/Curvature.lean:369` framework is more general, and the open `horizontalLift_*` sorries are untouched.
   - 018 (Margulis–Platonov) shares only the words "simply connected almost simple". It cannot touch `su_n_simply_connected_axiom` (`MatrixLieGroup.lean:1245`) or `compact_simple_classification` (`CompactSimple.lean:850`).

## T3
- 029 Artin: manuscript-only uniform Hecke zero-free strip (Re s > 1−10⁻⁶) over cyclotomic fields ⊇ μ₁₂. Family 142 depends on it. No Lean.
- 032 Hodge for CM abelian varieties and products of K3s: manuscript-only, no Lean. An optional one-line note for FRONTIER §3.
- 050 Griffiths counterexample: Lean (QuadricBundles); gauge-curvature link is conceptual only.
- 052 Kähler splitting: Lean (KahlerSplitting/SplitTangentIntegrability); optional nuance for FRONTIER:116.

## T4 (no meaningful PhysProof anchor; batch grep, false positives checked; L = has Lean)
001 Milne · 002 BSD · 005 Catalan (L) · 006 Goldfeld · 007 Chowla/Elliott (L) · 008 Deligne–Drinfeld (L) · 009 Bogomolov–Pop (L) · 010 Fontaine–Mazur · 011 FKL · 012 joint Dickman (L) · 015 torus packets (L) · 016 Zilber–Pink · 017 π exponent (L; trace methodological only) · 018 Margulis–Platonov · 019 section conj. · 020 power-free (L) · 021 Jacobsthal (L) · 022 Duffin–Schaeffer · 023 Patterson (L) · 024 totients (L) · 025 Egyptian (L) · 026 prime gaps (L, corollary only) · 027 Litt · 028 Gaussian moat (L) · 030 IQ modularity · 031 Uchida · 033 log Kodaira (L) · 034 · 035 · 036 · 037 · 038 · 039 Nagata/Seshadri (L) · 040 · 042 · 046 · 047 cancellation (L) · 048 · 049 Abhyankar–Sathaye (L) · 051 · 053 · 054 · 056 · 057 · 058 Kollár–Pardon (L) · 059 · 060 · 063 · 064 · 066 · 067 · 068.
