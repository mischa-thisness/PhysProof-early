# Session 603 — `σ(N_max) = ℕ` exactly: the spectrum sharpened to its cleanest form

## Goal

Iteration 16. The capstone polish: sharpen `σ(N_max) = closure ℕ` (s602) into
**`σ(N_max) = ℕ`** exactly, by proving the occupation numbers `ℕ ⊂ ℂ` form a
*closed* set. The cleanest possible statement of the headline physical result: the
quantum number operator's energy spectrum is *precisely* the naturals.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+2, axiom-free):

- **`isClosed_range_natCast_complex`** — `Set.range (n ↦ (n : ℂ))` is closed:
  `n ↦ (n : ℂ)` is `Complex.ofReal ∘ (n ↦ (n : ℝ))`, the composite of two **closed
  embeddings** — `Nat.isClosedEmbedding_coe_real` (`ℕ ↪ ℝ`) and
  `Complex.isometry_ofReal.isClosedEmbedding` (the isometry `ℝ ↪ ℂ`, closed since
  `ℝ` is complete) — so its range is closed.
- **`numberOperatorMax_spectrum_eq`** — **`σ(N_max) = ℕ`**: `σ(N_max) = closure ℕ`
  (s602) and `closure ℕ = ℕ` (`IsClosed.closure_eq`).

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` — axiom-free.

## What worked / what didn't

- **Worked:** the closed-embedding composition (`IsClosedEmbedding.comp` +
  `.isClosed_range`) is the clean route — `ℕ ↪ ℝ ↪ ℂ`, each link a closed embedding.
- **Didn't (two fixes):** (1) `IsClosed` in the statement resolved to the
  *operator* `UnboundedOperator.IsClosed` (namespace collision, fourth time this
  session) — needed `_root_.IsClosed`. (2) `Isometry.isClosedEmbedding` takes no
  explicit argument (my first attempt used `.isClosedMap _` with the wrong
  implicit/explicit split); the `.comp` formulation is cleaner.

## Proof patterns discovered

- **Discrete-set closedness via a chain of closed embeddings.** `ℕ ⊂ ℂ` closed
  reduces to `ℕ ↪ ℝ` closed (Mathlib) composed with the isometry `ℝ ↪ ℂ` (closed on
  the complete `ℝ`). `IsClosedEmbedding.comp` chains them; `.isClosed_range`
  finishes. Reusable for any `ℕ`/`ℤ`-indexed eigenvalue set with a real closed
  embedding.

## Difficulty calibration

Predicted a ~15-line one-lemma polish, actual matched, modulo the recurring
`_root_.IsClosed` namespace trap and the `Isometry.isClosedEmbedding` arity.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics II* (1975), X.39 — the
  number operator's spectrum is the (closed) set `{0, 1, 2, …}`; here that
  closedness is what turns `closure ℕ` into `ℕ`.

## In plain language
Picture marbles glued exactly one inch apart along an endless tape measure, and that tape laid flat on a table. Because every marble sits a full inch from its neighbors, no swarm of marbles can ever bunch up against some in-between spot, so the set of marble positions already contains every point that marbles could crowd toward — it is "closed," leaving nothing to add. This session nails that no-bunching fact by fitting three rulers snugly one inside the next — whole numbers inside the real number line inside the flat plane, each fit leak-proof — which lets the earlier hedged answer "the marble spots, plus wherever they might pile up" collapse to just "the marble spots," pinning the number operator's allowed energy levels to precisely 0, 1, 2, 3, and so on.
Analogy confidence: 82/100

## How this connects to the bigger picture

This is the sharpest statement of the arc's physical headline: the self-adjoint
number operator `N_max` — built from first principles over s588→s602 — has spectrum
**exactly `ℕ ⊂ ℂ`**, with ground state `0` and gap `1`. The occupation number is
quantised, its energies are precisely the naturals, and (for the spectrum)
axiom-free. The unbounded-operator arc is now complete in its cleanest form: a
genuinely unbounded, genuinely self-adjoint operator whose complete spectrum is
written down and proved.

## What should happen next

- **Transport to `BoseFockSpace`** once the `Sym[ℂ]^n` sector norms land: the
  physically-anchored Fock number operator inherits this exact spectral theory.
- **The abstract Hilbert-basis multiplication operator** (carry-forward #6): `mulℓ2`
  and the resolvent generalize from `ℓ²(ℕ)` to any separable Hilbert space with an
  orthonormal basis.
- These are genuinely separate builds; the diagonal/number-operator arc is done.

## Open questions

- The arc generalizes in two directions (concrete → Fock, abstract → Hilbert
  basis). Which pays off sooner: the Fock transport (physically anchored, blocked
  on `Sym^n` norms) or the abstract multiplication operator (unblocks both but is
  one more layer of generality)? The abstract version subsumes more, but the Fock
  version is what the field theory actually uses.

## Sorry status changes

None. 2 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+2)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guards on both new theorems.
- `#print axioms`: `σ(N_max) = ℕ` axiom-free.

## Activity log highlights

ℕ ↪ ℝ ↪ ℂ closed-embedding chain → range (n:ℂ) closed → closure ℕ = ℕ →
σ(N_max) = ℕ exactly, axiom-free → full build green. The arc, complete and sharp.
