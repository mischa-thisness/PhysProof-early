# Session 687 — 2026-06-22

> Superdense coding's `2 bits/qubit` maximum went asserted→derived: it is
> now `log₂ 4`, where the `4` is the number of *pairwise-orthogonal* Bell
> states the four local Pauli corrections produce from one shared pair.
> Seven new axiom-clean theorems; full build 8620 clean.

## Goal

Continue the validation-derivation vein (session 686 landed Mermin, Bell
singlet, and AC Josephson). The next F2 quantum-ceilings node is
**superdense coding**: the Bennett–Wiesner `2 bits/qubit` channel maximum,
an asserted `Measurement` literal in `SuperDenseCodingTest.lean`. The goal
was to *derive* it from the same Pauli-Kronecker operator substrate built in
s680–686 — the missing fifth part of the `TestablePrediction` scaffold.

The physics: Alice applies one of four local Pauli corrections to her half
of `|Φ⁺⟩`, rotating the joint state to one of four *orthogonal* Bell states;
Bob's Bell-state measurement resolves `log₂ 4 = 2` bits. The `2` is exactly
`log₂` of the number of distinguishable messages, and distinguishability is
orthogonality.

## What we proved

Seven theorems (+ three Bell-state defs), all reusing the s686
`kron_mulVec_vKron` bridge:

In `Physics/Quantum/MerminGHZ.lean`:
- `bellPhiPlus`, `bellPsiPlus`, `bellPhiMinus` — the Bell basis (with
  `singletState = |Ψ⁻⟩` from s686).
- `sdc_correction_I/X/Z/Y` — the four corrections `{I,X,Y,Z}⊗1 |Φ⁺⟩` map to
  the four Bell states (drop-in `mulVec` + `module`).
- `bell_basis_pairwise_orthogonal` — the six Hermitian inner products
  `(star u) ⬝ᵥ v = 0`, closed by one `simp` over the four-term ℂ⁴ sum.

In `Validation/QuantumInfo/SuperDenseCodingTest.lean`:
- `log2_four_eq_two` — `Real.logb 2 4 = 2`.
- `sdc_quantum_max_matches_derived` — the benchmark literal
  `sdc_quantum_theoretical_maximum.value = 2` equals `log₂ 4`, conjoined with
  the orthogonality so the `4` is genuinely backed.

## How it was built

Probe-first, then commit. The riskiest piece was the Hermitian inner product
over ℂ⁴ (conjugation + a four-element sum), so I probed one orthogonality, one
correction, and the `logb` fact in a scratch file *before* writing the real
theorems. All three probes passed, so the full build went in one pass. The
proofs were written and built inline in `main` (worktree agents can't build —
no oleans).

## What worked

- **The substrate is an engine, not a one-off.** The exact same
  `simp only [..σ-actions, kron_mulVec_vKron, smul_vKron_*]; module` shape
  that closed the GHZ and singlet eigenvectors closed all four superdense
  corrections — different Pauli, different output, identical tactic.
- **Orthogonality fell to one `simp`.** `(star u) ⬝ᵥ v = 0` for real-entry
  Bell vectors reduces, via `dotProduct, Fintype.sum_prod_type,
  Fin.sum_univ_two`, to a four-term arithmetic identity that `simp` closes —
  no `EuclideanSpace`, no inner-product-space instance needed.
- **Empirical falsifiability.** Flipping the literal `value := 2 → 3` breaks
  the build (`sdc_quantum_max_matches_derived` can no longer close `2 = 3`),
  confirming the `2` is load-bearing.

## Difficulty calibration

- `bell_basis_pairwise_orthogonal`: rated MEDIUM (conjugate inner products felt risky), actually EASY once probed — one `simp` with the dotProduct/sum lemmas closes all six pairs at once.
- `sdc_correction_Y`: rated EASY, actually EASY — the `−i` global phase absorbed cleanly via `smul_sub` + `module`, no special handling.
- `log2_four_eq_two`: rated EASY, actually EASY — `Real.log_pow` on `4 = 2²` then `div_self` of `log 2 ≠ 0`; the only wrinkle was the correct import (`Log.Base`, not `Logb`).
- `sdc_quantum_max_matches_derived`: rated EASY, actually EASY — `rw` the value lemma then the logb lemma; the orthogonality conjunct is just the cited physics theorem.

## Proof patterns discovered

- **Hermitian orthogonality on concrete vectors = `star` + `⬝ᵥ` + one `simp`.**
  `(star u) ⬝ᵥ v = ∑ conj(u i) · v i`; for real-entry vectors conj is
  identity and the finite sum computes. This is the reusable idiom for any
  small-dimensional orthonormality / Bell-basis claim.
- **`{I,X,Y,Z}` is a cleaner correction set than `{I,X,Z,XZ}`** — it reuses
  the existing single-Pauli `mulVec` actions and never needs a matrix product
  `σX·σZ` (the σY correction's `−i` phase is harmless for distinguishability).
- **`Real.logb` lives in `Mathlib.Analysis.SpecialFunctions.Log.Base`**, not a
  `Logb` module; `logb b (b^n) = n` is cleanest via `Real.log_pow` + `div_self`.

## Formalization insights

- "Capacity = log₂(distinguishable states)" is the honest bridge from an information-theoretic benchmark to an operator computation: the *number* (4) is the operator content (4 orthogonal states), and the `log₂` is the Shannon/Holevo formula — neither half is asserted.
- Conjoining the capacity equation with the orthogonality theorem makes the wiring non-vacuous: `value = log₂ 4` alone is just `2 = 2`, but `value = log₂ 4 ∧ (the four states are pairwise orthogonal)` ties the `4` to a kernel-checked fact, so the literal cannot drift without the orthogonality also being false.
- The Barreiro `1.63` and linear-optics `log₂ 3` numbers correctly stay rational-literal benchmarks — they are a *measured* value and a *no-go* bound, not the operator maximum, so deriving them would be a category error.

## Validation

- Full `lake build`: **8620 jobs, all linters passed.**
- `#print axioms` on all new theorems: `[propext, Classical.choice,
  Quot.sound]` only — axiom-clean.
- `assert_no_sorry` on every new theorem.
- Empirical falsifiability confirmed (`value := 2 → 3` breaks the build).

## In plain language
Picture a dial that two friends set up together and then split, each keeping one of the matched twins. Alice rotates her dial to one of four labelled notches and hands it back; because the pair was prepared together beforehand, each notch leaves the joint setting in a configuration that cannot be confused with the other three. This session proves those four settings really are mutually unmistakable (pairwise orthogonal) and that cleanly choosing among four options is worth exactly two yes/no answers — log₂ 4 = 2 — so the channel's headline '2 bits per qubit' is computed from the count of distinguishable settings rather than just declared. Flip the '4' or the '2' and the bookkeeping no longer balances, which is how the proof shows the number is load-bearing.
Analogy confidence: 76/100

## How this connects to the mass gap

Same north-star logic as s686: each benchmark moved asserted→derived shrinks
the gap between the dashboard's claimed and proved validation surface. The F2
quantum-ceilings cluster (Mermin, Bell singlet, superdense) is now
substantially derived from one operator substrate, leaving the CHSH `2√2`
ceiling as the lone asserted holdout (it needs the scoped C\*-matrix-norm
instance — the recurring multi-session piece, also on the Wightman/Fock road).

## Session audit

Honest, disciplined single-landing iteration. Did not re-swing the sealed
ranked top-three. The wiring is genuinely non-vacuous (capacity ∧
orthogonality, falsifiability-tested). Honest scope stated: only the
operator *maximum* is derived; the measured and no-go numbers stay literals
by design.

## Sorry status changes

None — seven fresh proved theorems, not sorry closures. Open count stays
**12**. The dry pool remains dry of one-session *sorry*-closes; the honest
road is construction (substrate harvest), which is what this is.

## Literature

- **Bennett & Wiesner, *Communication via One- and Two-Particle Operators on
  Einstein-Podolsky-Rosen States*, PRL 69, 2881 (1992)** — superdense coding:
  entanglement doubles the noiseless-qubit capacity from 1 to 2 bits; the four
  Pauli corrections map `{00,01,10,11}` to the four orthogonal Bell states,
  resolved by a complete Bell-state measurement.
  [PRL](https://doi.org/10.1103/PhysRevLett.69.2881).
- **Lütkenhaus, Calsamiglia & Suominen (1999)** — linear-optics Bell-state
  analyzers distinguish at most 3 of 4 Bell states, capping the linear-optics
  capacity at `log₂ 3 ≈ 1.585`.
- **Barreiro, Wei & Kwiat, *Nature Physics* 4, 282 (2008)** — hyperentanglement
  (polarization + OAM) reaches `1.63 ± 0.02` bits/qubit, beating the
  linear-optics bound. [arXiv:1009.5128](https://arxiv.org/abs/1009.5128).

## What should happen next

- The F2 cluster's last asserted node is CHSH `2√2` — multi-session (scoped
  C\*-matrix-norm). Do not one-shot it.
- Other validation-derivation veins remain (the roadmap F-family map). But the
  difficulty signal is now uninformative on this substrate — every harvest
  built first try — so target selection should lean on the roadmap / recon,
  not the ranker's "attackable" score (see heartbeat 396).
- When the `simp; module` shape finally *stops* closing, that is the honest
  edge of the substrate; stop there rather than manufacturing difficulty.

## Reference

- Files: `Physics/Quantum/MerminGHZ.lean` (Bell basis + corrections +
  orthogonality), `Validation/QuantumInfo/SuperDenseCodingTest.lean` (capacity
  wiring), `META/derive-all-validation-physics-roadmap-2026-06-18.md` (pass 6).
- Predecessor: the s686 `kron_mulVec_vKron` bridge + `singletState` (`|Ψ⁻⟩`).
- Heartbeat 396 ("One bridge, four messages") — the process reflection on
  this harvest.
