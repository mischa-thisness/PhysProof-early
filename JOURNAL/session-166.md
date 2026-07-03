# Session 166 — 2026-04-08 ("Jacobson's algebraic heart: null determines tensor")

## Goal
Prove `null_determines_tensor` — the key algebraic lemma for Jacobson's derivation of Einstein's equations from thermodynamics. This theorem says: if a symmetric bilinear form vanishes on all null vectors, it must be proportional to the Minkowski metric. Also fix the nolint registry from session 165's BenincasaDowker changes.

**Outcome:** 1 sorry proved (null_determines_tensor, 250 lines), 1 cascade (jacobson_einstein_from_thermodynamics now sorry-free). 119 open, 550 done.

## What we proved

- **`null_determines_tensor`** (JacobsonDerivation.lean, ~250 lines) — If a symmetric bilinear form B vanishes on all null vectors (B(k,k)=0 whenever η(k,k)=0), then B = f·η for some scalar f. This is the algebraic heart of Jacobson's 1995 derivation of Einstein's equations from thermodynamics.

  The proof uses coordinate extraction with three families of null vectors:
  1. **Simple null vectors** (1,±1,0,0) etc. — give off-diagonal B₀ᵢ = 0 and diagonal B₁₁ = B₂₂ = B₃₃ = -B₀₀.
  2. **Pythagorean-triple null vectors** (5,3,4,0) etc. — give spatial off-diagonals B₁₂ = B₁₃ = B₂₃ = 0. The key insight: 5² = 3² + 4² avoids all irrational numbers.
  3. **Bilinearity decomposition** — express arbitrary vectors as sums of basis vectors, expand using `smul_left`/`add_left`/etc., substitute B(eᵢ,eⱼ) = f·η(eᵢ,eⱼ), close with `ring`.

  Cascade: **`jacobson_einstein_from_thermodynamics`** was the only downstream sorry depending on `null_determines_tensor`. With the lemma proved, Jacobson's full theorem (Clausius + Unruh + Bekenstein + Raychaudhuri → Einstein) is now sorry-free.

## What we advanced but didn't complete

- **`sun_center_finite`** (SOConnectivity.lean) — Investigated the sorry at line 2484 (showing center(SU(n)) injects into center(SL(n,ℂ))). The key difficulty is proving that center(SU(n)) consists of scalar matrices, which requires either Schur's lemma for irreducible representations or explicit matrix manipulation with diagonal/rotation test matrices. Estimated 100-200 lines. Deferred.

## What worked / what didn't

### What worked
- **Pythagorean triples to avoid irrationals.** The standard proof uses null vectors like (√2, 1, 1, 0) which introduce `Real.sqrt` in Lean. Using Pythagorean triples (5,3,4,0) gives integer null vectors, making all arithmetic closable by `norm_num` and `nlinarith`. This is a general technique for any Lean proof involving null vectors in Minkowski space.
- **Agent delegation for mechanical proofs.** The 250-line coordinate proof is conceptually simple but mechanically tedious (expand bilinearity, substitute components, close with `ring`). Perfect for agent delegation.

### What didn't work
- **Direct injection center(SU(n)) → center(SL(n,ℂ)).** The `sun_center_finite` proof requires showing elements commuting with all of SU(n) must be scalar matrices. This is Schur's lemma territory and needs either representation theory infrastructure or explicit matrix computations, neither of which is quick.

## Proof patterns discovered

**Pattern: Pythagorean-triple null vectors.** When working with null vectors in Minkowski space (signature -,+,+,...), use Pythagorean triples (3,4,5), (5,12,13), (8,15,17) to construct null vectors with integer components. This avoids `Real.sqrt` and keeps all arithmetic in `norm_num`/`nlinarith` territory. Example: k = (5,3,4,0) has η(k,k) = -25+9+16 = 0. For the spatial cross-term B₁₂, this gives 2·3·4·B₁₂ = 0 → B₁₂ = 0.

## Difficulty calibration
- `null_determines_tensor`: rated medium-hard, actually MEDIUM. The Pythagorean triple trick and bilinearity expansion are mechanical. ~250 lines but no conceptual difficulty.
- `sun_center_finite`: rated medium (in session 165 plan), actually HARD. Requires Schur's lemma or explicit matrix computation to show center = scalars.

## Literature

**Null-determines-tensor lemma** — Jacobson, "Thermodynamics of Spacetime: The Einstein Equation of State", Phys. Rev. Lett. 75 (1995) 1260 (DOI: 10.1103/PhysRevLett.75.1260). Also Padmanabhan, Rep. Prog. Phys. 73 (2010) 046901, Section 3.2. The lemma is usually stated as: "if T_μν k^μ k^ν = 0 for all null k, then T = f·g." Our proof follows the standard coordinate approach but uses Pythagorean triples instead of irrational null vectors — a purely formalization-driven improvement.

## Formalization insights

**(a) What Lean forced us to be more precise about:**
- **Bilinearity expansion order matters.** In the step where we express B(u,v) by expanding in the standard basis, `add_right` must be applied before `add_left` to avoid pattern-matching failures. This is because after `add_left`, the second argument contains compound subexpressions that `add_right`'s pattern doesn't match. The textbook writes "by bilinearity" in one step; Lean requires a specific rewrite order.
- **Type annotations for scalar multiplication.** Bare integer literals like `5` in `5 • e₀` are inferred as ℕ, not ℝ. Must use `(5 : ℝ) • e₀` to match `smul_left`'s signature `(a : ℝ) → ...`.

**(b) What was surprising:**
- **Pythagorean triples eliminate the main formalization obstacle.** Textbooks freely use (1/√2)(e₁ + e₂) as a null vector. In Lean, this introduces `Real.sqrt 2`, `Real.sq_sqrt`, and `Real.sqrt_pos` — all correct but adding 10-20 lines of boilerplate per null vector. Pythagorean triples (5,3,4,0) are null by pure arithmetic (25 = 9 + 16), computable by `norm_num`. This is a case where formalization finds a SIMPLER proof than the standard one.

## In plain language
Picture the spacetime metric as a standard master mixing board, with one fader for every pair of directions. Now hand someone an unknown board B and let them test it only by feeding in a handful of special 'light-cone' signals — the directions where the master board reads zero. The theorem proved here says: if every one of those light-cone signals comes out silent on the unknown board too, then all its cross-channel faders must sit at zero and its remaining faders must be locked together, so the whole board can only be the standard one turned up or down by a single master-volume knob (B = f·η). The clever move was choosing test signals with whole-number settings like (5,3,4,0) — since 25 = 9 + 16 — instead of awkward √2 ones, so every check reduces to plain integer arithmetic.
Analogy confidence: 80/100

## What should happen next

1. **`sun_center_finite`** (SOConnectivity.lean) — Now clearly rated HARD. Needs either Schur's lemma or direct scalar characterization of center(SU(n)). ~100-200 lines.
2. **SpectralTheorem pipeline** — `weighted_stepFun_L2_convergence` remains THE bottleneck. Very hard, unblocks 10+ sorrys.
3. **GapCorrectnessStructure** — `bitmap_nonzero_tail_eq_canonical` needs algebraic BF frame conditions. Medium-hard.

### Predictions for next session
- `sun_center_finite`: HARD — Schur's lemma or explicit matrix computation
- SpectralTheorem targets: BLOCKED without convergence infrastructure
- BF targets: MEDIUM-HARD — algebraic approach available but tedious

## Sorry status changes
- `null_determines_tensor`: open → done (coordinate proof with Pythagorean triples, 250 lines)
- `jacobson_einstein_from_thermodynamics`: cascade → sorry-free (only depended on null_determines_tensor)

Scanner: 119 open (-1), 550 done (+1)
