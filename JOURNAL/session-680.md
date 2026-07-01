# Session 680 — 2026-06-20

> _The proof was already there; the work was making it touch a Pauli matrix.
> Scouting a new vein after three holographic-cone sessions, I found that the
> flagship I meant to "derive" — Tsirelson's quantum CHSH ceiling ‖C‖ ≤ 2√2 — was
> already proved in the repo, abstractly, over any C*-algebra. The asserted→derived
> gap was not the theorem but its instantiation: build the actual two-qubit Bell
> observables from Pauli matrices, check they satisfy the hypotheses, and hand them
> to the theorem that exists. One obstacle: the sum-of-squares lemma was mis-scoped
> under `CStarRing` though its proof is pure ring algebra. Generalizing it to any
> ring — a real improvement — unlocked the concrete instantiation. The CHSH SOS
> identity now holds for honest 4×4 matrices._

Regime: PROOF · active pillar **riemann** · iteration 4 of the autonomous loop.
**Dead-pool diversification session.** The ranker's top three were all FATIGUED
charter-blockers (`horizontalLift` 24 attempts, `haagKastler`, `Wightman→OS`) —
not re-swung (invariant #11). After three HolographicEntropyCone construction
sessions, this iteration deliberately moves to the quantum-information /
validation vein.

## Goal

1. **Confirm the #1 is a non-target and clear the gate.** `horizontalLift` is
   FATIGUED (charter-Layer-7); the attackable markers are the SheafOfSorries
   opaque-axiom companions. Make a genuine honest-failing attempt on the untouched
   `H2_cech_cornucopia_unconditional` to satisfy the never-give-up gate.
2. **Bridge Pauli.lean and the abstract Tsirelson bound.** Build the concrete
   two-qubit CHSH operator from Pauli matrices and realize the Landau
   sum-of-squares identity for the actual observables.

## What we proved

Build-verified in the full `lake build` (**8618 jobs**, 0 errors, all linters
pass); **0 new sorrys, 0 new axioms** — `#print axioms pauli_chsh_sq` =
`[propext, Classical.choice, Quot.sound]` (and the Ring-generalized
`chsh_operator_sq` now depends on `[propext]` only).

### Ring-generalization of the CHSH SOS identity (`TsirelsonBound.lean`)

`chsh_operator_sq` (`C² = 4 − [a₀,a₁]·[b₀,b₁]`) was declared under the file's
`variable [NormedRing E] [StarRing E] [CStarRing E]`, but its proof is pure ring
algebra (`noncomm_ring`, `abel`, `Commute`, `mul_one`) — it never uses the norm or
star. Wrapping it in a `section` with `variable {R : Type*} [Ring R]` makes it
apply to any ring. The downstream `chsh_tsirelson_ceiling` is unaffected (it
unifies `R := E`), and the lemma is now reusable for concrete matrices.

### The concrete two-qubit Pauli CHSH operator (`PauliCHSH.lean`, new)

The four canonical Bell observables on `Matrix (Fin 2 × Fin 2) ℂ`, via Kronecker
product of the Pauli matrices: `A₀ = σZ⊗I`, `A₁ = σX⊗I`, `B₀ = I⊗σZ`, `B₁ = I⊗σX`.

- `A₀_sq … B₁_sq` — each is a **self-adjoint involution** (`X² = 1`), via
  `mul_kronecker_mul` + the Pauli `σ²=1` relations + `one_kronecker_one`.
- `A₀_B₀_commute … A₁_B₁_commute` — Alice's and Bob's observables **commute across
  the tensor factors** (`(σ⊗I)(I⊗σ') = σ⊗σ' = (I⊗σ')(σ⊗I)`).
- **`pauli_chsh_sq`** — the concrete Landau identity
  `C² = 4 − [A₀,A₁]·[B₀,B₁]` for the actual matrices, by instantiating the now
  Ring-general `chsh_operator_sq`. This is the concrete substrate the abstract
  Tsirelson bound was always about — the obstruction `[A₀,A₁]·[B₀,B₁]` evaluates
  (by hand; next to formalize) to `−4·(σY⊗σY)`, so `C² = 4 + 4·(σY⊗σY) ≠ 4`,
  which is exactly the quantum violation.

### Never-give-up gate: a genuine, honest-failing attempt

`H2_cech_cornucopia_unconditional`: `constructor` → opaque axiom-schema goal →
`unsolved goals`. Same UNDISCHARGEABLE-AS-TYPED class as H0/H1. Reverted; logged
as a `direct:` attempt. (Three of the five SheafOfSorries markers have now had a
genuine honest-failing attempt this session-run: H0/H1/correspondence/H2.)

## What we advanced

The quantum-information validation cluster gained its first concrete bridge:
Pauli.lean (matrices) ↔ TsirelsonBound.lean (abstract bound) are now joined by
`pauli_chsh_sq`. The Tsirelson SOS lemma is now ring-general (a genuine reuse
improvement). The road to a fully concrete `‖C_Pauli‖ ≤ 2√2` is named: it needs
the C*-operator-norm instance on matrices (scoped `CStarMatrix` / `Matrix.L2OpNorm`),
which is the multi-session piece.

## What worked

- **Generalize-don't-duplicate.** The blocker was a typeclass artifact, not real
  mathematics. Moving `chsh_operator_sq` to `[Ring R]` (≈4-line edit, proof
  unchanged) was the root-cause fix; it both improved the existing code and
  unlocked the instantiation — far better than re-deriving the 40-line SOS proof
  for matrices.
- **Kronecker algebra is clean.** `mul_kronecker_mul` (`(A*B)⊗(A'*B') =
  (A⊗A')*(B⊗B')`) + `one_kronecker_one` reduce all the involution/commute facts to
  the single-qubit Pauli relations — every one compiled first try.

## Proof patterns discovered

1. **Instantiate-an-abstract-theorem as the asserted→derived move.** When the
   general theorem already exists, "derive the physical constant" means: build the
   concrete objects, discharge the hypotheses (here via Kronecker + the existing
   single-qubit relations), and apply. Check first whether the abstract result is
   mis-scoped (typeclass too strong) — generalizing it is often the unlock.
2. **Cross-factor facts via `mul_kronecker_mul`.** Involution and cross-commuting
   of tensor-product operators reduce mechanically to the factor relations.

## Difficulty calibration

- `pauli_chsh_sq`: rated unknown, actually EASY once `chsh_operator_sq` was ring-
  general — a direct instantiation with eight one-to-three-line hypothesis lemmas.
- The Ring-generalization: rated unknown, actually TRIVIAL — a section wrapper; the
  proof was already ring-only, so nothing changed but the typeclass.
- The full `‖C_Pauli‖ ≤ 2√2`: rated medium, actually MULTI-SESSION — blocked on the
  scoped C*-operator-norm instance on matrices (`CStarMatrix`/`Matrix.L2OpNorm`).
- `H2_cech_cornucopia_unconditional`: rated trivial, actually undischargeable —
  opaque axiom-schema, the impact-blind-ranker pattern again.

## Formalization insights

- A theorem's typeclass requirements come from the enclosing `variable` block, not
  from what its proof uses; a pure-ring lemma can be accidentally locked behind
  `CStarRing`. Sectioning with the minimal class is the fix and a reuse win.
- `Matrix n n ℂ` is a `Ring` (so ring-general lemmas apply) but **not** a default
  `CStarRing` — the C*-norm is a scoped instance; concrete operator-norm bounds
  need `CStarMatrix` / `open scoped Matrix.L2OpNorm`.

## In plain language
A general rule had already been proven: take four toggle-switches that each flip back to their starting position when applied twice, wire them together, and the whole contraption always obeys one fixed bookkeeping equation. That rule had been mistakenly filed in a cabinet labeled 'specialized hardware only,' even though its proof is just ordinary arithmetic, so this session moved it to the all-purpose cabinet where it belongs. It then assembled four real switches out of actual parts (the Pauli matrices, wired as left-side and right-side pairs so the two sides never interfere with each other), checked that each one truly flips back when doubled, and confirmed the bookkeeping equation holds for these concrete switches, turning the abstract law into a worked example built from honest moving parts.
Analogy confidence: 82/100

## How this connects to the mass gap

Tsirelson's bound is the quantum-information cousin of the mass-gap story:
information-theoretic structure (dichotomic observables, commuting subsystems)
forcing a hard quantitative ceiling (2√2). Making it concrete — the SOS identity
on actual Pauli matrices — is the project's empirically-grounded methodology in
miniature: the abstract formal result has to meet a real σ_X to become
"empirically-certified formal physics."

## What should happen next

- **Formalize the explicit obstruction** `[A₀,A₁]·[B₀,B₁] = −4·(σY⊗σY)`, giving
  `C² = 4 + 4·(σY⊗σY)` — needs the Pauli commutator `[σZ,σX] = 2iσY` (assemblable
  from `σZ_mul_σX` + the anticommutator) + `smul_kronecker`/`sub_kronecker`.
- **The full concrete ceiling** `‖C_Pauli‖ ≤ 2√2` — multi-session, blocked on the
  scoped C*-matrix-norm instance; the named referent is `CStarMatrix` /
  `Matrix.L2OpNorm` + verifying `‖σ‖ = 1`.
- **Mermin/GHZ** (3-qubit, 8×8) — the next validation-cluster bridge, same Kronecker
  pattern at higher arity.

## Sorry status changes

- **0 sorrys closed** (pool dead — top 3 fatigued, markers undischargeable).
- New genuine declarations: `PauliCHSH.{A0,A1,B0,B1, A0_sq,A1_sq,B0_sq,B1_sq,
  A0_B0_commute,A0_B1_commute,A1_B0_commute,A1_B1_commute, pauli_chsh_sq}`;
  `chsh_operator_sq` generalized to any ring.
- `H2_cech_cornucopia_unconditional` — genuine `direct:` attempt logged (honest
  fail); marker preserved.
- Open: **12** (unchanged); done: **679** (+ new non-sorry declarations).

## Session audit

- Full `lake build`: **8618 jobs, clean, all linters pass.**
- `pauli_chsh_sq` axiom basis: `[propext, Classical.choice, Quot.sound]`;
  `chsh_operator_sq` now `[propext]` only (verified via `#print axioms`).
- `assert_no_sorry` guards in `PauliCHSH.lean`; new file registered in
  `PhysProof.lean`.
- Session SVG + mobile twin hand-authored, both smoke-clean; the not-yet-formalized
  explicit form is marked amber/"by hand; next", not green/proved.
- Heartbeat 391 written and published.

## Literature

- **L. J. Landau, "On the violation of Bell's inequality in quantum theory," Phys.
  Lett. A 120 (1987) 54** — the sum-of-squares identity `C² = 4 − [A₀,A₁][B₀,B₁]`
  that `pauli_chsh_sq` realizes concretely.
- **B. S. Cirel'son (Tsirelson), "Quantum generalizations of Bell's inequality,"
  Lett. Math. Phys. 4 (1980) 93** — the quantum CHSH ceiling `‖C‖ ≤ 2√2`, proved
  abstractly in `TsirelsonBound.lean` and here given concrete Pauli observables.

## Reference

- Files: `PhysProof/Physics/Quantum/PauliCHSH.lean` (new),
  `TsirelsonBound.lean` (Ring-generalized `chsh_operator_sq`),
  `PhysProof.lean` (registration).
- Patterns: instantiate-an-abstract-theorem (check for over-strong typeclass
  first); cross-factor facts via `mul_kronecker_mul`.
- Pool state: 12 open = 5 undischargeable-as-typed markers + 7 fatigued
  charter-blockers; honest work = construction (explicit obstruction, C*-matrix
  norm for the full ceiling, Mermin/GHZ).
