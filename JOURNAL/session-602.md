# Session 602 — the full spectrum: `σ(D_max) = closure{λₖ}` (the summit)

## Goal

Iteration 15. The summit of the s588→s602 unbounded-operator arc: the **bounded
resolvent**, giving the spectrum's upper bound `σ(D_max) ⊆ closure{λₖ}`, which with
s600's lower bound is the **full spectrum** `σ(D_max) = closure{λₖ}` — the complete
spectrum of the diagonal operator's self-adjoint realization.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+7, all axiom-free):

- **`diagResolvent`** — `(D_max − z)⁻¹` for `z` outside the eigenvalue closure: the
  bounded operator `mulℓ2(1/(λₖ − z))`, norm `≤ 1/infDist(z, {λₖ})` (positive,
  `infDist_pos_iff_notMem_closure`).
- **`diagResolvent_mem`** — `R z y ∈ maxDomain`: the clean identity
  `λₖ (R z y)ₖ = yₖ + z (R z y)ₖ` (from `(λₖ − z)(R z y)ₖ = yₖ`) writes the
  multiplied vector as a sum of two `ℓ²` vectors (`field_simp`/`Memℓp.add`).
- **`diagResolvent_shiftByScalar`** — `(D_max − z)(R z y) = y` (`field_simp` on
  `(λₖ − z)·yₖ/(λₖ − z) = yₖ`).
- **`diagOpMax_mem_resolventSet`** — `z ∉ closure{λₖ} ⇒ z ∈ ρ(D_max)`: `D_max − z`
  is injective (`(λₖ − z) xₖ = 0 ⇒ xₖ = 0`) and surjective (inverted by the
  resolvent), with the bounded inverse witnessed.
- **`diagOpMax_spectrum_subset`** — `σ(D_max) ⊆ closure{λₖ}` (complement of the
  resolvent set).
- **`diagOpMax_spectrum`** — **`σ(D_max) = closure{λₖ}`** by antisymmetry with s600.
- **`numberOperatorMax_spectrum`** — **`σ(N_max) = closure ℕ`**.

## The footprint (the honest seam, one last time)

`diagOpMax_spectrum` and `numberOperatorMax_spectrum`: `[propext, Classical.choice,
Quot.sound]` — **axiom-free.** The full spectrum carries *no Nelson dependency* —
even though `D_max`'s *self-adjointness* does. The spectrum equality uses only:
`D_max` is *closed* (axiom-free, s596), its point spectrum is `{λₖ}` (axiom-free,
s598), and the resolvent exists for `z` outside (axiom-free, this session). It never
invokes self-adjointness. So the complete energy spectrum of the number operator —
exactly `closure ℕ` — is established with no physics axiom at all; the Nelson axiom
is reserved entirely for the one statement that genuinely needs it, `N_max = N_max*`.

## What worked / what didn't

- **Worked — the recon-built foundation paid off completely.** The resolvent finish
  is ~120 lines, but every piece was a lemma already reconned: `mulℓ2` (s601) is the
  resolvent; `infDist_pos_iff_notMem_closure` + `one_div_le_one_div_of_le` give the
  norm bound; `field_simp` + `diagResolvent_sub_ne` handle the algebra; the
  `diagOpMax_toFun_apply` + `lp.coeFn_sub` chain (used in s588, s595, s596) handles
  the coordinatewise computations; `spectrum_eq_union`/`resolventSet_isOpen` (s600)
  gave the lower bound. The summit was reached on three build-fix cycles.
- **Didn't (three small fixes):** `infDist_pos_iff` was stated `notMem ↔ pos`
  (`.mp`, not `.mpr`); `injective_iff_map_eq_zero` has no `LinearMap.` prefix (it is
  the general additive-hom lemma); one `show` → `change`.

## Proof patterns discovered

- **The resolvent of a diagonal operator is `mulℓ2(1/(λₖ − z))`.** Multiplication by
  the bounded inverse sequence is the resolvent; its image lands back in the maximal
  domain by the *algebraic* identity `λₖ xₖ = yₖ + z xₖ` (no new analysis — the
  sum of two `ℓ²` vectors), and inverts `D_max − z` by `field_simp`. The whole
  upper bound is bounded-multiplication-operator algebra.
- **The spectrum can be axiom-free even when self-adjointness isn't.** The spectrum
  of a *closed* operator with known point spectrum and a constructible resolvent is
  computed without ever invoking self-adjointness. The honest footprint separates
  "what the spectrum needs" (closedness, point spectrum, resolvent — all
  elementary) from "what self-adjointness needs" (Nelson).

## Difficulty calibration

Predicted the hardest, fiddliest rung (~120–150 LOC, resolventSet packaging), actual ~120 LOC, three build-fix cycles — *easier* than feared, because the
fourteen prior iterations had built and debugged every lever it stands on. The
summit was the cheapest possible climb from a foundation this complete.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VII.3,
  Theorem VII.9 (the spectrum of a multiplication operator `M_f` is the essential
  range of `f`; here the closure of the discrete eigenvalue set) and the resolvent
  `(M_f − z)⁻¹ = M_{1/(f−z)}`, bounded for `z` off the essential range.

## In plain language
Picture a mixing board with an endless row of independent volume knobs, each locked to its own fixed gain; the operator just scales every input channel by its own knob. To run the machine backwards after nudging every knob down by a test value z, you divide each channel by (its knob minus z) — a clean, bounded reversal exactly when z stays clear of all the knob settings, but one that blows up the instant z lands on (or even drifts toward) any knob, because that channel's divisor collapses to zero. So the machine's set of trouble values — its spectrum — is precisely the knob settings together with the values they cluster toward, and for the occupation-number version the knobs read 0, 1, 2, 3, …, making the trouble values exactly those whole numbers, lowest at 0 with a clean step of 1 up to the next.
Analogy confidence: 85/100

## How this connects to the bigger picture

This completes the spectral theory of the concrete unbounded diagonal/number
operator, end to end and honestly: point spectrum on the core (s588), the closure
`D̄ = D_max` made explicit (s597), self-adjointness (s597, Nelson), exact point
spectrum (s598), and now the **full spectrum** `σ(D_max) = closure{λₖ}` (s602),
axiom-free. For the number operator: `N_max` is self-adjoint, its energies are
exactly `closure ℕ = {0, 1, 2, …}`, with ground state `0` and gap `1` — the complete,
rigorous, first-principles spectrum of the quantum occupation number. This is the
shape of result the Yang–Mills mass-gap program ultimately needs (a spectral gap in
a self-adjoint Hamiltonian's full spectrum), here carried all the way through on a
worked, genuinely unbounded operator.

## What should happen next

- **Promote `closure ℕ = ℕ`** (the naturals are closed in `ℂ`) to sharpen
  `σ(N_max) = closure ℕ` into `σ(N_max) = ℕ` exactly — a discrete-set-closedness
  lemma, the last cosmetic polish.
- **Transport to `BoseFockSpace`** once the `Sym[ℂ]^n` sector norms land — the
  physically-anchored Fock number operator with this exact spectral theory.
- **Generalize** `mulℓ2` and the resolvent to an arbitrary Hilbert-basis
  multiplication operator (the carry-forward #6 abstraction).

## Open questions

- `σ(N_max) = closure ℕ` vs `= ℕ`: is `Set.range (Nat.cast : ℕ → ℂ)` closed cleanest
  via a discreteness/properness argument, or via `Nat.cast` being a closed embedding
  (transported from `ℝ`)? A one-lemma polish, deferred.

## Sorry status changes

None. 7 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+7: the
  resolvent and the full spectrum)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guards on all new declarations.
- `#print axioms`: the full spectrum is **axiom-free** (no Nelson) — only
  self-adjointness carries the axiom.

## Activity log highlights

diagResolvent (mulℓ2 at 1/(λₖ−z), bounded) → lands in maxDomain + inverts D_max−z
(field_simp) → z∉closure ⇒ z∈ρ (injective + surjective) → σ ⊆ closure → σ(D_max) =
closure{λₖ}, AXIOM-FREE → σ(N_max) = closure ℕ → full build green. The summit.
