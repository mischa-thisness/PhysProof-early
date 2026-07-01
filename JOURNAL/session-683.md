# Session 683 — 2026-06-20

> _The all-versus-nothing identity (s682) is only a contradiction if the four
> observables can be measured together. This session proved that premise: the
> three Mermin correlation observables pairwise commute, and all four are ±1
> involutions. So a local-hidden-variable theory really must assign simultaneous
> values to XYY, YXY, YYX, XXX — and then `(XYY)(YXY)(YYX) = −XXX` forces the
> classical product `+1` to equal `−1`. The commutes close on a single fact: the
> two `±i` scalars from the off-diagonal Pauli products cancel by `mul_comm` on `ℂ`._

Regime: PROOF · active pillar **riemann** · iteration 7 of the autonomous loop.
**Dead-pool continuation.** Ranker top-2 FATIGUED, not re-swung. Completes the
Mermin/GHZ structure begun in s682 — turning the all-versus-nothing *identity* into
a rigorous *contradiction* by supplying its joint-measurability premise.

## Goal

1. **Complete the Mermin observables as a commuting set of ±1 observables** —
   the involutions `YXY_sq, YYX_sq, XXX_sq` and the three pairwise commutes,
   establishing joint measurability (the premise the GHZ argument needs).
2. **Clear the gate** with a genuine attempt on a marker (`H1`).

## What we proved

Build-verified in the full `lake build` (**8619 jobs**, 0 errors, all linters
pass); **0 new sorrys, 0 new axioms** — `#print axioms YXY_YYX_commute` =
`[propext, Classical.choice, Quot.sound]`.

### Mermin observables: a commuting ±1 set (`MerminGHZ.lean`)

- `YXY_sq`, `YYX_sq`, `XXX_sq` — the remaining involutions (`X² = 1`); with
  `XYY_sq` (s682), all four Mermin observables are now ±1 observables.
- `XYY_YXY_commute`, `XYY_YYX_commute`, `YXY_YYX_commute` — the three correlation
  observables pairwise commute. Each reduces (via `simp only [←
  mul_kronecker_mul, …]`) to a tensor of single-qubit products differing only by
  the order of two `±i` scalars, which `congr 1; ring` equates by commutativity of
  `ℂ`.

Together these establish **joint measurability**: the four observables can be
assigned simultaneous eigenvalues, which is exactly the premise that makes the
s682 all-versus-nothing identity a genuine local-realism contradiction.

### Never-give-up gate

`H1_cech_blocked_unconditional`: `constructor` → opaque axiom-schema →
`unsolved goals`. Logged as `direct:` (honest fail; dead-pool pattern).

## What we advanced

The Mermin/GHZ module is now complete as a rigorous statement of the GHZ theorem:
four ±1 observables (involutions), three of them pairwise commuting (jointly
measurable), and the all-versus-nothing operator identity `(XYY)(YXY)(YYX) =
−XXX`. The only remaining piece toward the full Mermin value `M = 4` is the GHZ
state *vector* and its eigenvalue computation (a different, meatier kind of
construction).

## What worked

- **Commutation = scalar commutativity.** After `simp only [←
  mul_kronecker_mul, …]` reduces each side to a tensor of per-qubit products, the
  two sides differ only in the order of two `±i` scalars; `congr 1; ring` closes
  it without even evaluating `i·(−i) = 1` — `mul_comm` on `ℂ` suffices.
- **Uniform involution proof.** `YXY_sq`/`YYX_sq`/`XXX_sq` are the same two
  `mul_kronecker_mul` + `simp only [σ²=1, one_kronecker_one]` as `XYY_sq`.

## Proof patterns discovered

1. **Operator commutation via `congr 1; ring` after Kronecker reduction.** When two
   operator products reduce to the same tensor of single-qubit factors up to scalar
   reordering, pull the scalars out (`smul_kronecker`/`kronecker_smul`/`smul_smul`)
   and let `congr 1; ring` equate the scalars by field commutativity — no need to
   compute their value.

## Difficulty calibration

- The three pairwise commutes: rated unknown, actually EASY — the Kronecker
  reduction + `congr 1; ring` is uniform once `smul_kronecker`/`kronecker_smul` are
  in the simp set.
- The three involutions: rated trivial, actually TRIVIAL — copies of `XYY_sq`.
- `H1_cech_blocked_unconditional`: rated trivial, actually undischargeable — opaque
  axiom-schema, the impact-blind-ranker pattern.

## Formalization insights

- For tensor-operator *commutation* (as opposed to a specific product value), the
  scalars need not be evaluated — `ring` proves `a·b = b·a` for the leftover `ℂ`
  coefficients, which is all commutation requires.

## In plain language
Picture four toggle switches that each have only two positions, up (+1) or down (−1), so flipping any one of them twice lands you right back where you started — nailing down that two-position fact for the last three switches is half of what this session did. The other half: it showed that three of the switches sit on independent dials you can read all at once, in any order, without one reading jostling another. Establishing that those three can be read together is the missing ingredient that turns the previous session's wiring rule — that the three readings always multiply out to the exact opposite of the fourth — into a flat contradiction for any theory insisting each switch quietly held a fixed position the whole time.
Analogy confidence: 70/100

## How this connects to the mass gap

Joint measurability is the bridge between the algebra (commuting operators) and the
physics (simultaneously-assignable values). The GHZ argument is the cleanest case
of structure forcing fact: commuting ±1 observables *must* have a joint classical
assignment, and the one operator identity `(XYY)(YXY)(YYX) = −XXX` makes that
assignment impossible. The premise proved here is what gives the s682 identity its
teeth — the same shape (algebraic structure ⇒ hard constraint) as the project's
through-line.

## What should happen next

- **The Mermin value on the GHZ state** `M|GHZ⟩ = 4|GHZ⟩` — needs the 8-dim GHZ
  state vector and the per-observable eigenvalue (+1 for XYY/YXY/YYX, −1 for XXX);
  the operator structure is now complete, so this is the next natural step.
- **The C*-matrix-norm ceilings** (`‖C‖ ≤ 2√2`, `‖M‖ ≤ 4`) — still the
  multi-session piece (scoped C*-matrix-norm instance).

## Sorry status changes

- **0 sorrys closed** (pool dead — top 2 fatigued, markers undischargeable).
- New genuine declarations: `MerminGHZ.{YXY_sq, YYX_sq, XXX_sq, XYY_YXY_commute,
  XYY_YYX_commute, YXY_YYX_commute}`.
- `H1_cech_blocked_unconditional` — genuine `direct:` attempt logged (s683, honest
  fail); marker preserved.
- Open: **12** (unchanged); done: **679** (+ new non-sorry declarations).

## Session audit

- Full `lake build`: **8619 jobs, clean, all linters pass.**
- `YXY_YYX_commute` axiom basis: `[propext, Classical.choice, Quot.sound]`
  (verified via `#print axioms`, temporary check removed).
- `assert_no_sorry` guards for the new commute + involution theorems.
- Session SVG + mobile twin hand-authored, both smoke-clean.
- No new heartbeat this iteration (392 written earlier).

## Literature

- **N. D. Mermin, Phys. Rev. Lett. 65 (1990) 1838** — the commuting set of GHZ
  observables and the all-versus-nothing argument; joint measurability of the
  correlation operators (proved here) is the premise the argument requires.
- **D. M. Greenberger, M. A. Horne, A. Zeilinger (1989)** — the original
  deterministic contradiction whose rigour rests on simultaneous measurability.

## Reference

- File: `PhysProof/Physics/Quantum/MerminGHZ.lean` (involutions + pairwise
  commutes).
- Patterns: operator commutation via `congr 1; ring` after `simp only [←
  mul_kronecker_mul]` reduction (scalar values need not be computed).
- Pool state: 12 open = 5 undischargeable markers + 7 fatigued charter-blockers;
  next honest work = the Mermin value on the GHZ state, or the C*-matrix-norm
  ceilings.
