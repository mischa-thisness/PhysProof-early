# Stone-bridge plan — unblocking `cpt_preserves_mass_gap` and the spectral mass-gap arguments

*Session 659 (2026-06-14). Scoping note + decision request. Companion to
`prop-2026-06-15-002`.*

## The blocker, precisely

`cpt_preserves_mass_gap` (`PhysProof/Physics/QFT/Axioms/CPTTheorem.lean:1808`)
has one honest open conjunct:

```
(qft.spectralMeasureH.pvm.proj (Set.Icc Δ (Δ + ε))).toClm (Θ.toFun v) = Θ.toFun v
```

i.e. the CPT operator `Θ` maps the mass-gap spectral window to itself. This needs
the commutation `Θ ∘ E(S) = E(S) ∘ Θ` for the Hamiltonian's PVM `E = spectralMeasureH`.

The hypothesis available is the **translation intertwining** on `poincareRep`:
`Θ (U(a) v) = U(−a) (Θ v)` where `U = qft.poincareRep`. The physics is standard
(Reed & Simon Vol. I/II; Streater & Wightman Thm 4-4):

> `Θ U(a) Θ⁻¹ = U(−a)` with `U(a) = e^{i a·P}` (Stone) and `Θ` antiunitary
> ⟹ (antilinearity: `Θ i Θ⁻¹ = −i`) `Θ e^{iaP₀} Θ⁻¹ = e^{−iaP₀}` for the
> claimed generator ⟹ `Θ P₀ Θ⁻¹ = P₀` ⟹ `Θ` commutes with `P₀`'s spectral
> projections `E(S)` for every Borel `S` (real indicator functions are fixed by
> the antiunitary conjugation).

## What is NOT the blocker (corrected this session)

The in-house **Stone's theorem is already built** in
`PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean`:
`stones_theorem_forward`, `stones_theorem_reverse`, and `stones_theorem` are
**theorems** (sorry-free); only `stones_theorem_bijection_nontrivial_axiom`
(the bijection's nontriviality in the non-subsingleton case) remains as a
Mathlib-debt axiom. `StronglyContUnitaryGroup` carries a `generator :
UnboundedOperator H`. So "build Stone" is done; the gap is *connecting it to
`WightmanTheory`* plus *one new conjugation lemma*.

## The two genuine gaps

### Gap 1 — structural connection (DECISION REQUIRED, Level 2/3)

`WightmanTheory` (`WightmanAxioms.lean:433`) carries three **independent** fields
with no link between them:
- `poincareRep : PoincareCover → (H →L[ℂ] H)` — the unitaries `U(g)`,
- `energyMomentumOp : Fin 4 → UnboundedOperator H` — the generators `P_μ`,
- `spectralMeasureH : SpectralMeasure (energyMomentumOp 0) …` — `P₀`'s PVM.

Nothing asserts `t ↦ poincareRep (t·e₀, 1)` is a `StronglyContUnitaryGroup`
whose `generator = energyMomentumOp 0` and whose spectral measure is
`spectralMeasureH`. Without that, no derivation can reach `spectralMeasureH`
from `poincareRep`.

**Options:**
- **(A) Named structural property (recommended).** Add a `def
  WightmanStoneConnection (qft) : Prop` asserting the time-translation subgroup
  is a `StronglyContUnitaryGroup` with `generator = energyMomentumOp 0` and
  PVM `= spectralMeasureH`. Mirrors the existing Path-β idiom
  (`StonesBijectionNontrivialProperty`, `WightmanReconstructionAntiunitaryProperty`,
  `OSReconstructionWithMassGapProperty`). **No breaking change** to the
  widely-used `WightmanTheory` structure; consumers take a witness as a
  hypothesis. Level 2.
- **(B) New structure field.** Bake the connection into `WightmanTheory` as a
  field. Cleaner downstream but a **breaking change** to a structure used across
  many files (every instance — `freeScalarField`, etc. — must provide it).
  Level 3.
- **(C) Per-consumer hypothesis.** Each consumer (cpt, mass-gap lemmas) takes
  the connection as an explicit hypothesis. Risks the conditional-form pattern
  unless the hypothesis is genuinely load-bearing.

Recommendation: **(A)** — it matches the established structural-property idiom,
is non-breaking, and keeps the connection an honest named witness.

### Gap 2 — the antiunitary-PVM-conjugation lemma (Level 1, in-house, multi-lemma)

A genuinely new, reusable lemma, independent of `WightmanTheory`:

> For an antiunitary `Θ` and a self-adjoint `A` with `Θ A Θ⁻¹ = A`, the spectral
> projections commute: `Θ E(S) = E(S) Θ` for every Borel `S`.

This is the mathematical heart. **Dependency:** it needs a characterization of
`E(S)` as a (real) Borel function of `A` that conjugation respects — i.e. the
spectral **functional calculus**. In-house, `SpectralTheorem.lean` carries the
functional-calculus content behind `spectral_theorem_axiom` (not yet a
construction), so this lemma is currently **blocked on the functional calculus**,
not just on `WightmanTheory`. The PVM projection algebra landed in s655/s657
(`proj_commute`, `proj_pair_add`, `proj_compl`) is the right substrate but is not
by itself sufficient — the `A`-conjugation-to-`E`-conjugation step needs the
calculus.

## Sequenced plan

1. **(decision)** Mischa chooses (A)/(B)/(C) for Gap 1 — `prop-2026-06-15-002`.
2. **(build, multi-session)** The spectral functional calculus enough to state
   `E(S) = 1_S(A)` and `Θ (f(A)) Θ⁻¹ = f̄(Θ A Θ⁻¹)`; then the
   antiunitary-PVM-conjugation lemma (Gap 2).
3. **(discharge)** With (1)+(2), close `cpt_preserves_mass_gap`'s open conjunct,
   and expose `Θ P₀ Θ⁻¹ = P₀` as a reusable mass-gap-spectral lemma.

## Why this is not a single-iteration win

Gap 1 is a structural decision that is genuinely the project owner's call; Gap 2
depends on the spectral functional calculus (a multi-session in-house build).
Both are real, scoped, and now named — but neither is a clean Level-1 lemma a
loop iteration should close unilaterally. Hence: scope + propose, don't force.
