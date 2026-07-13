# Session 720 — 2026-07-13 (autonomous loop iteration 7: the ladder, walked)

## Goal

Loop iteration 7, executing the s719 carry-forward #1 and testing
heartbeat 442's prediction: prove the CPT ladder's missing rung —
*operator symmetry ⟹ spectral-window symmetry* — in the diagonal model,
completing the s711–s716 ladder end-to-end as kernel-checked theorems, in
one session, reusing ≥3 arc lemmas.

**Outcome:** landed — `DiagonalCPTInstance.lean` (~330 LOC, zero sorrys,
standard axioms), three build-fix rounds. Prediction VERIFIED on both
counts (1 session; six-plus arc lemmas reused verbatim). The seven-brick
arc s713–s720 now runs: tetrahedron → antiunitary core → commutation step
→ diagPVM → calculus tie → HasMassGap witness → **the walked ladder**.

## What we proved

- **`coordCLM`** — the coordinate functional `x ↦ (b.repr x)ᵢ` as a
  1-Lipschitz continuous linear map (`lp.norm_apply_le_norm` + the
  isometry).
- **`repr_theta_matrix_eigen`** — the module's key new mathematics:
  ANY antiunitary commuting with a real-symbol diagonal operator is
  **eigen-block-diagonal**. `Θ(T bⱼ) = T(Θ bⱼ)` with `T bⱼ = λⱼ bⱼ`
  gives `λⱼ • Θbⱼ = T(Θbⱼ)` — antilinearity conjugates the eigenvalue
  and reality keeps it — so coordinate `i` of `Θ bⱼ` is annihilated by
  `(λⱼ − λᵢ)` and vanishes whenever the eigenvalues differ.
- **`repr_theta_apply`** — coordinates of `Θx`: the basis expansion
  `HasSum (xⱼ • bⱼ) x` pushed through `Θ.addHom` (`HasSum.map` +
  conjugate-homogeneity), then read by `coordCLM`:
  `(Θx)ᵢ = Σ'ⱼ x̄ⱼ·(Θbⱼ)ᵢ`.
- **`SuppIn` block lemmas** — `E(S)x = x` iff `x` lives in the
  `S`-block; `E(S)` output always in-block; the residual `x − E(S)x` in
  the complement block; `E(S)` kills the complement block.
- **`suppIn_theta`** — block invariance: each term of the coordinate
  tsum dies (same eigenvalue ⟹ the support hypothesis kills `xⱼ`;
  different ⟹ block-diagonality kills the matrix entry).
- **`diagProj_comm_of_operator_comm`** — THE RUNG: `ΘT = TΘ` implies
  `ΘE(S) = E(S)Θ` for every Borel `S`, by splitting along the
  `Θ`-invariant block and complement.
- **`diagPVM_conj_fixed_of_operator_comm`** — fixity via the s714
  bridge, now *derived* where s714 hypothesized it.
- **`diag_window_stability`** — the ladder's conclusion: a commuting
  antiunitary involution maps every `[Δ, Δ+ε]` spectral-window vector to
  a same-window vector of the same norm — the "lightest state is its
  own CPT conjugate" statement, discharged in the model.

## What we advanced but didn't complete

- `cpt_preserves_mass_gap` keeps its honest sorry — a worked instance is
  not the general discharge. Its NOTE now cites the instance and the
  two named remaining ingredients (prop-2026-06-15-002; the spectral
  theorem beyond the diagonal model).

## What worked / what didn't

- **Worked: prediction-as-scaffold, again.** hb-442's falsifier ("needs
  new machinery or spills to a second session") survived: the only new
  machinery was `coordCLM` (12 lines) and the matrix-vanishing lemma;
  everything else was arc reuse (`eq_of_repr_eq`, `diagProj_repr_apply`,
  `indSymbol_*`, `conjPVM_fixed_iff_commutes`, `map_smulc`, `norm_map`).
- **Didn't (then did): a genuine name collision.** My
  `diagOnBasis_apply_basis` already existed verbatim in
  `DiagonalEigenstatesOnHilbertBasis.lean` (which of course it did —
  the eigenstates module owns the eigenvector lemma). The root-import
  build caught it; fixed by importing and deleting the duplicate.
  Lesson: survey the SIBLING modules of your imports, not just the
  imports — the arc's own s717 survey missed a file whose name
  announced the lemma.
- **Pi-coercion goals close by `rfl`**, not `simp [coeFn_*]` — the
  fifth entry in the coercion-normal-form trap family.

## Proof patterns discovered

- **`antiunitary-eigen-block`**: commuting antiunitaries are
  block-diagonal across the eigenspaces of a real-diagonal operator —
  one `congrArg` coordinate read + `(λⱼ−λᵢ)·a = 0`. The antilinear
  sibling of the standard commuting-operator invariance argument, and
  the formal content of "CPT cannot mix energy levels."
- **`hasSum-through-antiunitary`**: `HasSum.map` with `Θ.addHom` +
  `Θ.continuous` pushes basis expansions through antilinear maps;
  compose with any CLM to read coordinates. Turns "Θ has a matrix" from
  an informal picture into three reusable lines.

## Difficulty calibration

- Predicted: 1 session, ≥3 lemmas reused. Actual: 1 session, 3 build
  rounds, 6+ lemmas reused. Session-count predictions now 6-for-6 across
  the arc; the LOC dial stays retired.

## Literature

- Wigner, E., *Group Theory and Its Application* (1959), Ch. 26 —
  antiunitary symmetry operators commuting with the Hamiltonian
  preserve its eigenspaces ([context](https://en.wikipedia.org/wiki/Antiunitary_operator)).
- Streater & Wightman, *PCT, Spin and Statistics*, Thm 4-4 — the
  general-case consumer of exactly this rung.
- Reed & Simon, *Methods I*, VII — commuting operators and spectral
  subspace invariance (the linear sibling of the argument).

## Formalization insights

"Θ has a block-diagonal matrix" sounds like it needs a matrix — an
antilinear map has none in the linear-algebra library sense. The
formalization discovers the honest minimal substitute: the doubly-indexed
family `(b.repr (Θ bⱼ))ᵢ` plus a `HasSum` expansion is all "matrix" ever
meant, and `HasSum.map` is all "multiply the matrix by a vector" ever
meant. The eigenvalue-conjugation step — where antilinearity would flip
a complex eigenvalue and break the argument — is exactly one rewrite
(`Complex.conj_ofReal`), which is the formal residue of "this argument
needs T's spectrum real," i.e. self-adjointness earning its keep.

## In plain language

If a mirror-symmetry commutes with the energy of a system whose levels
are laid out along a labeled basis, we proved the mirror can never mix
different energy levels — its action decomposes level-by-level — and
therefore every energy window is mapped to itself: whatever lives
between Δ and Δ+ε stays there, same size, under the mirror. That is the
full chain of the CPT argument, walked step by kernel-checked step, in
the model system where every energy level is visible. The real Wightman
case still needs its two named beams; the staircase design is now
proven sound.

Analogy confidence: 83/100
Breaks down where: "mirror can never mix levels" is exactly true only
because the levels are real numbers (antilinearity conjugates them —
complex 'levels' WOULD mix); and the model's visible levels are the
luxury the general spectral theorem exists to provide.

## How this connects to the mass gap

`cpt_preserves_mass_gap` — the YM pillar's CPT wall — asserts precisely
`diag_window_stability`'s conclusion in the Wightman setting. Every rung
of its intended proof is now a kernel-checked theorem somewhere: the
reduction (s711), the bridge (s714), the calculus commutation (s716),
and the rung itself (s720, in the model). The wall's residue is
irreducibly the two named ingredients, and the worked instance is the
executable specification of what their arrival must produce.

## What should happen next

1. **The loop has spent seven iterations on one arc** — per the s719
   note, alternate: pass 28 (validation campaign, queued since s712) or
   the briefing's next ranked signal.
2. **The spectral-theorem general case** (the tie law + beyond-diagonal
   construction) — the arc's named continuation, multi-session.
3. **pexp-716-01-style check**: heartbeat 441's delegation-discipline
   hypothesis ("next five delegated bricks each close or produce a named
   witness") — 1 of 5 observed so far (s718's agent); keep counting.
4. **Prediction (calibration hook):** if pass 28 is picked up next, the
   4 M-tier wave-2 builds land in 1 session (they were specified in
   s711); the 98-item verify tranche needs the cache-keying fix first.

## Sorry status changes

- None closed (worked instance; the wall's sorry is preserved by
  design). Scanner: 7 open, 682 done.

## Session audit

Full `lake build` green (8639 jobs) after the name-collision fix. New
module zero sorrys, six guards; the rung, fixity, and window-stability
theorems at propext/choice/quot (verified by `#print axioms`).

## Files modified

`PhysProof/Analysis/UnboundedOperator/DiagonalCPTInstance.lean` (new,
~330 LOC), `PhysProof.lean` (registration),
`PhysProof/Physics/QFT/Axioms/CPTTheorem.lean` (NOTE cites the
instance), `.sorry-db` (attempt).

## Activity log highlights

- `strategy cpt_preserves_mass_gap` — the rung-in-the-model plan
- `proved diag_window_stability` — the ladder, walked
