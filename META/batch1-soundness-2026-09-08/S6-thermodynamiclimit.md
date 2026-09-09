# S6 patch — FiniteVolumeSchwingerFamily

## Site
PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean:137-142

## Current
```lean
structure FiniteVolumeSchwingerFamily (d : ℕ) where
  /-- The n-point Schwinger function at volume L^d -/
  schwingerAtVolume : ℕ → (n : ℕ) → SchwingerFunction n
  /-- Volume parameter is positive -/
  volume_pos : ∀ L, 0 < L
```

`volume_pos`'s binder carries no type ascription, so Lean defaults it to `ℕ`
and the field asserts `∀ L : ℕ, 0 < L`, false at `L = 0`. The structure is
therefore UNINHABITED, and the nine theorems quantifying over it are vacuous
while being counted `genuine`.

## Why neither of the audit's two suggestions applies
The audit proposed "`∀ L, 0 < volume L` or index volumes from 1". There is no
`volume` field to apply positivity to — `schwingerAtVolume` is indexed by `ℕ`
directly — and re-indexing from 1 would change the type of every downstream
binder without adding content, because the per-theorem hypotheses that actually
need positivity already carry it (`huniform : ∀ (L : ℕ), 0 < L → …`,
`thermodynamic_limit_exists`). The field is not a weakened version of a true
statement; it is a false arithmetic claim about the index type.

## Repair: delete the field, and pin the repair with an inhabitation witness
```lean
structure FiniteVolumeSchwingerFamily (d : ℕ) where
  /-- The n-point Schwinger function at volume L^d. Only `L > 0` is physically
      meaningful; that restriction is carried by the hypotheses of the theorems
      that need it (e.g. `huniform` below), NOT by a field. -/
  schwingerAtVolume : ℕ → (n : ℕ) → SchwingerFunction n
```
plus, immediately after, a guard so the structure can never silently empty again:
```lean
/-- **Inhabitation guard (session 903).** ... -/
example (d : ℕ) : Nonempty (FiniteVolumeSchwingerFamily d) := ⟨⟨fun _ _ => …⟩⟩
```

## Honesty grade
STRENGTHENS. The structure was empty, so every theorem over it was vacuously
true; after the repair each is a contentful claim about a class that is
provably non-empty. No conclusion is weakened; a false premise is removed.

## Blast radius (measured, S6-02 / S6-08)
- `volume_pos` has ZERO use sites anywhere in the tree.
- ZERO construction sites (the structure was empty, so none could exist).
- ZERO `assert_*` guards in PhysProof.lean touch this module.
- The file's own trailing guard block survives unchanged.

## Count impact
Nine `.sorry-db` entries move from vacuous-in-fact to contentful:
thermodynamic_limit_exists, _preserves_OS, _preserves_gap, schwinger_cauchy,
schwinger_limit_tendsto, thermodynamic_limit_full, and the three
`_unconditional` companions. `geometric_cauchy_bound` is unaffected (no family
binder). The published `genuine` count does not move — these were already
counted; what changes is that they now deserve it.
