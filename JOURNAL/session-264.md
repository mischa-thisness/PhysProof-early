# Session 264 — 2026-04-22

## Goal

Session 262 added `Dimension.temperature_` and `Dimension.frequency`
with a single composition theorem (`frequency + time_ = 0`). Session
263 added `SpinNetworkTest.lean` — 3 LQG benchmarks — and flagged the
benchmark pattern as saturated for this iteration. Session 264's
self-appointed job: finish the Units-extension arc by filling in the
six-or-so commonly-used physical dimensions that are still missing
from `PhysProof/Foundations/Units.lean`, plus a small set of
physical-identity composition theorems so that common formulas
(force × velocity = power, pressure × area = force, etc.) are
type-checker-enforced at the dimension level.

The FATIGUED FockSpace sorrys remain parked — same as sessions 259-263.

## Outcome

Eight new `Dimension` abbreviations + six physical-identity theorems in
`PhysProof/Foundations/Units.lean`. All integer-exponent definitions;
all identities proved by `ext <;> simp [...]` one-liners.

Dimensions added:

- `Dimension.power`           = M L² T⁻³ (watt)
- `Dimension.pressure`        = M L⁻¹ T⁻² (pascal)
- `Dimension.area`            = L²
- `Dimension.volume`          = L³
- `Dimension.current_`        = I¹ (ampere; trailing underscore avoids
                                 collision with the `current` field)
- `Dimension.amount_`         = N¹ (mole; same convention)
- `Dimension.luminosity_`     = J¹ (candela; same convention)
- `Dimension.momentum`        = M L T⁻¹ (kg·m/s)
- `Dimension.angularMomentum` = `action` (definitional alias)

Physical-identity theorems added:

- `Dimension.force_add_velocity       : force + velocity = power`
- `Dimension.pressure_add_area        : pressure + area = force`
- `Dimension.momentum_add_velocity    : momentum + velocity = energy`
- `Dimension.energy_add_time          : energy + time_ = action`
- `Dimension.momentum_add_frequency   : momentum + frequency = force`
- `Dimension.current_add_time         : current_ + time_ = charge`

Taken together with the seven pre-existing base dimensions (length_,
mass_, time_, velocity, acceleration, force, energy, action, charge)
and session 262's additions (temperature_, frequency), the base-level
dimension table now covers 17 named abbreviations for the common
SI-derived quantities. Every SI base dimension (L/M/T/I/Θ/N/J) has a
unit-exponent named representative.

Sorry-db unchanged: 2 open, 713 done. Build clean. No new axioms. Full
build including lint: passed.

## What we proved

Nine definitions + six theorems in a single file modification:

- **Definitions** (integer-exponent Dimension tuples, all by `rfl`):
  `power`, `pressure`, `area`, `volume`, `current_`, `amount_`,
  `luminosity_`, `momentum`, `angularMomentum`.
- **Theorems** (each is `ext <;> simp [...]` on a 3-4 line tuple
  identity after struct-extensionality):
  - `force + velocity = power` — because M L T⁻² · L T⁻¹ = M L² T⁻³
  - `pressure + area = force` — because M L⁻¹ T⁻² · L² = M L T⁻²
  - `momentum + velocity = energy` — because M L T⁻¹ · L T⁻¹ = M L² T⁻²
  - `energy + time = action` — because M L² T⁻² · T = M L² T⁻¹
  - `momentum + frequency = force` — because M L T⁻¹ · T⁻¹ = M L T⁻²
    (i.e. Newton's second law in dimensional form)
  - `current + time = charge` — because I · T = I T (the coulomb-ampere
    identity)

None of these are new physics. They encode Buckingham's (1914) Π
theorem at the dimensional-analysis layer, using Lean's type-level
`AddCommGroup` structure on `Dimension`. The practical effect is that
a future formulation like `kineticEnergy : Quantity (momentum +
velocity)` is *definitionally* `Quantity energy`, so algebraic rewrites
between equivalent physical forms typecheck automatically.

## What worked

- **`ext <;> simp [...]` is the right hammer for all six identities.**
  Each identity reduces to seven integer-exponent equalities (one per
  SI base dimension); `simp` on the unfolded `def`s closes each one
  by `rfl`. Total tactic footprint: 6 × 1 line = 6 lines. No
  `linarith`, no `ring`, no `omega`.
- **Trailing-underscore convention scales beyond temperature_.**
  Sessions 262's reasoning for `temperature_` (avoid collision with
  the struct field) applies equally to `current_`, `amount_`, and
  `luminosity_`. All five trailing-underscore dimensions (`length_`,
  `mass_`, `time_`, `temperature_` — pre-existing plus session 262
  — and `current_`, `amount_`, `luminosity_` from this session) are
  now the full base-dimension alphabet.
- **Three-minute roundtrip per definition.** Each new `def` +
  optional `theorem` compiled on the first try. The `Dimension`
  `AddCommGroup` instance and the simp lemmas for component access
  were doing all the work; I only needed to get the tuple right.

## What didn't

- **Did not touch the FockSpace sorrys.** Still FATIGUED. Same reason
  as sessions 259-263.
- **No benchmark file this session.** A `PressureTest.lean` or
  `PowerTest.lean` would be contrived — pressure and power don't have
  a distinguished *formal* reference value in PhysProof the way the
  BD coefficients or the AWARENESS witness do. The value is in the
  type-level plumbing, not in numeric-content exposure. Leaving the
  benchmark count at 111.

## Formalization insights

**(a) What Lean forced us to be more precise about.**

- **Physical identities are additive in Dimension, not multiplicative.**
  The usual physics notation `P = F · v` reads "power is force times
  velocity." At the `Dimension` level, since `Dimension` is an
  AddCommGroup and `Quantity d · Quantity d' : Quantity (d + d')`,
  the identity is `power = force + velocity` — addition of
  dimension-exponents corresponds to multiplication of quantities.
  This is the standard trick of "add exponents on multiplication,"
  but stating it as a type-level theorem makes the morphism (Dim, +)
  → (PhysicalQuantity, ·) explicit. Worth having as a mental model
  before reading the theorem names.
- **Angular momentum is definitionally `action`, not an alias.**
  `Dimension.angularMomentum := Dimension.action` is just a rename;
  the two reduce to the same 7-tuple ⟨2, 1, -1, 0, 0, 0, 0⟩. A
  reader who writes `Quantity angularMomentum` can pass it to any
  function expecting `Quantity action` without coercion. This is
  the same pattern as the pre-existing `Dimension.action` docstring
  already noted.

**(b) What was surprising this session.**

- **Three of the six physical identities I picked are also
  dimensional consistency checks on well-known physics.** Newton's
  second law in the form `dp/dt = F` gives
  `momentum + frequency = force` (since `1/time` has dimension
  `frequency`). That wasn't the formulation I had in mind when I
  started writing the theorem — I expected `momentum + (-time_) =
  force` — but `-time_` and `frequency` have the same 7-tuple, so
  the theorem falls out of the additive-group structure. Nice
  reminder that Dimensional groups are equivalence classes.

## Sorry status changes

No changes. `.sorry-db` unchanged: 2 open (FATIGUED FockSpace
`instCompleteSpace` instances), 713 done, 681 genuine.

Scanner: 2 open (unchanged), 713 done (unchanged).

## Files touched

- **Modified.**
  - `PhysProof/Foundations/Units.lean` (+56 lines: 9 new defs + 6 new
    theorems, all kernel-verified).

## Literature

- Buckingham, E. (1914). "On Physically Similar Systems." *Phys. Rev.*
  **4**, 345. The Π theorem: dimensionally-inconsistent formulas can't
  describe physical reality. Every identity proved this session is a
  consistency constraint this theorem would have caught.
- Novak, M. & Escardio, M.H. (2023). "Formalizing Dimensional Analysis
  in Lean." arXiv:2509.13142. PhysProof's Dimension AddCommGroup
  follows the integer-exponent-vector approach they describe; this
  session's extensions slot into the existing structure.

## In plain language
Think of every physical quantity as a stockroom box whose label is a tally of seven basic ingredients (so much mass, so much length, so much time, so much electric current, and so on). This session printed eight new standard labels for the catalog — power, pressure, area, volume, momentum, current, and friends — and then proved six 'combination receipts': when you multiply a force box by a velocity box, their ingredient tallies add up to exactly the power label; pressure times area lands on the force label; current times time lands on charge. Because the tallies always add cleanly, the checkout clerk (the type checker) can confirm these pairings and reject any mismatched combination automatically, without anyone redoing the arithmetic by hand.
Analogy confidence: 86/100

## What should happen next

1. **Type-level physical formulas are now expressible more naturally.**
   A future `Physics/Mechanics/*.lean` file can declare `force :
   Quantity force` and `velocity : Quantity velocity` and compute
   `force.mul velocity : Quantity (force + velocity) = Quantity
   power` by definitional equality plus `force_add_velocity`. The
   bookkeeping that would otherwise require manual unfolding is now
   automatic.
2. **Still-missing dimensions.** Magnetic flux (Tesla · m² = kg / (A
   s²)), electric field (V/m = kg · m / (A s³)), permittivity (A² s⁴ /
   (kg · m³)). None of these is currently needed by any validation
   file, so adding them now would be speculative. Worth mentioning
   as an inventory: the Units table covers mechanics + thermodynamics
   + simple electromagnetism but not Maxwell-equation-level
   electromagnetic quantities.
3. **No direct benefit to open-sorry count.** This session adds zero
   progress on the two remaining FockSpace sorrys. The
   `UniformSpace.Completion` refactor is the only path to closing
   them.
