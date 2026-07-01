# Session 605 — the abstract diagonal operator on a Hilbert basis

## Goal

The s588→s604 arc finished the concrete diagonal/number-operator spectral theory on
`ℓ²(ℕ, ℂ)` (closure → self-adjoint → point spectrum → resolvent → full spectrum → mass-gap
gap). The carry-forward and build-queue #1 ("finish the unbounded-operator spectral
theorem") both name the same next move: lift that picture off the one fixed sequence space
to the coordinate-free setting it actually lives in — a Hilbert space `H` with an
orthonormal `HilbertBasis ι ℂ H`. This session lands the **bounded layer** of that lift.

The briefing's ranked #1 target was `horizontalLift_exists_unconditional`; statement
verification (below) showed it is a charter-layer multi-session build with two existing
postmortems recommending against re-attack, so per the Effort-Protocol scope rule the
session redirected to the charter build-queue, which is exactly the spectral-theorem
continuation.

## What we advanced

Two new sorry-free, axiom-clean (`propext`/`Classical.choice`/`Quot.sound` only) modules:

- **`BoundedMultiplication.lean` — `mulLp`** (started pre-`/clear`, finished + built +
  wired this session): for any normed `ℂ`-family `E : ι → Type`, the sector-scaling map
  `(mulLp c x) i = c i • x i` is a `ContinuousLinearMap` on `lp E 2` of operator norm `≤ M`
  when `‖c i‖ ≤ M`. The constant family `E = fun _ => ℂ` recovers s601's `mulℓ2`. Added
  `mulLp_norm_le : ‖mulLp c M hM‖ ≤ M`.
- **`DiagonalOnHilbertBasis.lean` — `diagOnBasis`** (new): the abstract diagonal operator
  on `H`, defined by transporting `mulLp` across the isometry `b.repr : H ≃ₗᵢ ℓ²(ι, ℂ)`:
  `diagOnBasis b c M hM := b.repr.symm ∘ mulLp c M hM ∘ b.repr : H →L[ℂ] H`. Theorems:
  - `diagOnBasis_repr_apply` — `b.repr (diagOnBasis b c M hM x) i = c i * b.repr x i`
    (it is genuinely *diagonal in the basis* — the content, not an opaque bounded map);
  - `diagOnBasis_norm_le` — `‖diagOnBasis b c M hM‖ ≤ M` (the isometry transports the bound);
  - `diagOnBasis_apply` (`rfl`), `diagOnBasis_repr_apply_zero`, + inline `#check`/`example`.

Open pool unchanged at 11; 7 new sorry-free declarations; full build green (8571 jobs).

## What worked / what didn't

- **Worked.** The transport-by-isometry strategy: rather than redo the norm estimate on
  `H`, prove `‖diagOnBasis … x‖ = ‖mulLp … (b.repr x)‖ ≤ M‖b.repr x‖ = M‖x‖` using
  `LinearIsometryEquiv.norm_map` twice. `diagOnBasis_apply` is `rfl` because
  `ContinuousLinearMap.comp` and the equiv→CLM coercions are all definitional.
- **Didn't (and the fixes).** Three build-breaks, all mechanical, none mathematical:
  (1) the untracked `mulLp` file used `assert_no_sorry` without `import Mathlib.Util.AssertNoSorry`;
  (2) `LinearMap.mkContinuous_norm_le` lives in `Mathlib.Analysis.Normed.Operator.Basic`,
  not transitively imported even though `mkContinuous` itself was; (3) the `ℓ²(ι, ℂ)`
  notation does not parse inside a `(… : … →L[ℂ] …)` type ascription — replaced with
  `lp (fun _ : ι => ℂ) 2` / `.toContinuousLinearEquiv.toContinuousLinearMap`.

## Formalization insights

- **Conjugate-by-isometry = transport of all norm facts for free.** A bounded operator
  diagonal w.r.t. an orthonormal basis IS the `b.repr`-conjugate of an `lp` multiplication
  operator; every operator-norm bound passes through `LinearIsometryEquiv.norm_map`
  unchanged. This is the reusable template for the next layer (spectrum, self-adjointness).
- **`rfl` survives the equiv→CLM coercion tower.** `repr.symm.toContinuousLinearEquiv.toContinuousLinearMap.comp (m.comp repr.toContinuousLinearEquiv.toContinuousLinearMap)` applied to `x` is definitionally `repr.symm (m (repr x))` — no coercion lemmas needed in the unfolding lemma.

## Difficulty calibration

Rated EASY → actual EASY (the transport-by-isometry idea collapsed the only estimate I
expected to fight). Predicted a clean ~80-line build, two modules, bounded layer only (spectrum-transport left for next session as the riskier piece), actual exactly that — ~120 lines across two
files, three mechanical import/notation fixes, zero mathematical surprises. The
transport-by-isometry idea made the norm bound a five-line calc rather than a fresh
`lp.norm_mono` estimate. Calibration: accurate; the riskier σ-transport was correctly
deferred rather than rushed into a half-finished sorry.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I: Functional Analysis*,
  §VII.3 — bounded multiplication operators; the basis-diagonalised form of a bounded
  normal operator.
- **J. B. Conway**, *A Course in Functional Analysis*, §IX.2 — diagonalisable operators
  and the multiplication-operator model.
- **Spectral theorem (multiplication form).** A bounded operator on a Hilbert space is
  normal iff it is unitarily equivalent to a multiplication operator; the spectrum of a
  multiplication operator equals the *essential range* of its symbol. This is precisely
  the structure `diagOnBasis` realises, and it tells us the next-session target:
  `σ(diagOnBasis b c …) = closure (range c)` (the essential range of the eigenvalue
  sequence). Refs surveyed this session:
  [Multiplication Operators on Hilbert Spaces (arXiv:2403.12992)](https://arxiv.org/pdf/2403.12992),
  [Spectrum (functional analysis), Wikipedia](https://en.wikipedia.org/wiki/Spectrum_(functional_analysis)),
  [Normal operator, Wikipedia](https://en.wikipedia.org/wiki/Normal_operator).

## In plain language
Think of a graphic equalizer on a stereo. A sound wave doesn't arrive pre-sorted into frequency bands, but the equalizer first splits it into separate channels, lets you turn each channel's own volume knob by its own amount, then reassembles the result. This session builds exactly that operation for an abstract space of vectors: a chosen orthonormal basis is the equalizer that splits any vector into coordinates, each coordinate is scaled by its own factor, and the pieces are recombined. Because the split-and-reassemble step preserves total energy (it is length-preserving), the guarantee 'no single knob is turned past M-fold' automatically caps the whole operation's gain at M — the size limit is carried across for free.
Analogy confidence: 84/100

## How this connects to the mass gap

The Yang–Mills mass-gap target is, at its spectral core, a self-adjoint Hamiltonian whose
spectrum has the shape `{0} ∪ [Δ, ∞)`. The s588→s604 arc built every piece of the
unbounded-operator spectral machinery on one concrete operator (`N_max` on `ℓ²(ℕ)`). But
the machinery the mass-gap program needs is *basis-independent*: the eventual `H_YM` will
not arrive pre-presented as `ℓ²(ℕ)`. `diagOnBasis` is the first brick of that
abstraction — it says "diagonal operator" without naming a coordinate space, by quantifying
over `HilbertBasis ι ℂ H`. It is also the exact shape the **bosonic Fock number operator**
takes once the `Sym[ℂ]^n` sector norms land (`E i` = the `i`-particle sector,
`c i = i`): `diagOnBasis` over the particle-number basis. Bounded layer first; the
unbounded number operator is the diagonal-with-unbounded-symbol extension of the same
transport.

## What should happen next

- **σ-transport (next session, the riskier piece):** `σ(diagOnBasis b c M hM) = σ(mulLp c M hM)`
  via conjugation by the unit `b.repr.toContinuousLinearEquiv`, then
  `σ(mulLp …) = closure (Set.range c)` (essential range of the symbol). Mathlib path to
  scout: `spectrum` invariance under an `AlgEquiv` / `Units.conj`, building the algebra
  iso `(ℓ² →L ℓ²) ≃ₐ (H →L H)` from the `ContinuousLinearEquiv`.
- **Self-adjointness of the abstract diagonal operator** when `c` is real-valued — transports
  from `mulLp`'s adjoint, again by isometry conjugation.
- **The unbounded abstract diagonal operator** (the real `D_max` analogue on a `HilbertBasis`):
  unbounded symbol `c : ι → ℂ`, core = finitely-supported, closure self-adjoint — the
  basis-free version of the s588→s604 arc.

## Open questions

- Spectrum transport across `H ≃L ℓ²` mixes two endomorphism algebras (`End H`, `End ℓ²`).
  Is the cleanest Mathlib lever `AlgEquiv.spectrum_eq` over a conjugation `AlgEquiv`, or a
  direct `spectrum`-preimage argument via the resolvent? The s602 in-house resolvent
  (`diagResolvent`) suggests the latter may reuse existing arc lemmas.
- For the genuine mass-gap continuum (`[Δ, ∞)`), the abstract diagonal operator with a
  *discrete* symbol still gives discrete spectrum. The continuum needs a continuous symbol
  (multiplication by a bounded-below function on `L²`), a separate witness from the
  basis-diagonal family.

## Sorry status changes

None. 7 new sorry-free theorems/defs; open pool unchanged at 11 (done 812, vacuous 1,
stuck 3 — all unchanged).

### Note on the briefing #1 target

`horizontalLift_exists_unconditional` (briefing rank #1) was **not** re-attacked: it carries
two prior postmortems (s573 ultracode recon, s576) establishing it is genuinely-blocked,
NOT vacuous, NOT provable-as-stated — `pathVelocity_coords` is `Classical.choose`-opaque for
non-constant paths, so `is_horizontal` is unreachable; closure needs a charter Layer 7
manifold-valued Picard–Lindelöf build (~900 LOC). The s576 postmortem explicitly recommends
"do not re-attempt until Layer 7 lands." The two fallbacks
(`haagKastler_…_unconditional`, `H0_global_sections_unconditional`) are likewise
charter-layer in-house builds with written postmortems. All three are effectively
`fatigued_blocker`-class despite the briefing labelling them attackable — a classifier
mis-surface worth noting for the priority-ranking tooling.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/BoundedMultiplication.lean` (finish + `mulLp_norm_le` + imports)
- `PhysProof/Analysis/UnboundedOperator/DiagonalOnHilbertBasis.lean` (new, +110)
- `PhysProof.lean` (+2 imports)

## Session audit

- Full build: green (8571 jobs, 0 errors, 6 linters clean).
- `assert_no_sorry` guards on all 7 new declarations.
- `#print axioms`: `[propext, Classical.choice, Quot.sound]` — no PhysProof axioms.
- `detect-vacuous.py`: no vacuous declarations.
- Two atomic commits (`2fe878185` mulLp, `30176ba1e` diagOnBasis).

## Activity log highlights

build-queue #1 (finish the unbounded-operator spectral theorem) → bounded layer lifted off
`ℓ²(ℕ)` to any `HilbertBasis ι ℂ H` via transport-by-isometry → `diagOnBasis` diagonal in
the basis + norm ≤ M, axiom-clean → full build green → next: σ-transport via conjugation.
