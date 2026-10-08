# s920 structure census: `LocallyTrivialPrincipalBundle`

Defined at `PhysProof/Geometry/FiberBundle/LocalTriviality.lean:593`. Its charts are
`PrincipalBundle.LocalTrivialization` (same file, :298), and its parent is
`PrincipalBundle` (`PrincipalBundle.lean:265`). Author: Claude Opus 5.5 (census worker), session 920, 2026-10-06.
Read-only on tracked files. Probes compiled with `META/s920-wall-reverify/probe.sh`.

## What the structure says

`LocallyTrivialPrincipalBundle G P M ι` extends `PrincipalBundle G P M` with four fields:

- `baseSet : ι → Set M`
- `open_baseSet`
- `cover : ⋃ i, baseSet i = univ`
- `triv i : LocalTrivialization (baseSet i)`

Each chart is in the total-function shape: `toFun : P → M × G` and `invFun : M × G → P`, with
`proj_toFun`, `proj_invFun`, `left_inv` and `right_inv` holding on the source/target, `ContinuousOn` on
`proj⁻¹ U` and on `U ×ˢ univ`, and LEFT equivariance `toFun (g • p) = (proj p, g * (toFun p).2)`.

Read against Kobayashi–Nomizu I.5 and Husemoller Ch. 4 (mirrored to a left action), this is the textbook
definition. On the source the chart is a genuine homeomorphism `π⁻¹ U ≅ U × G`: both directions are
continuous, the inverse laws hold, the chart lands in the right set (`proj_toFun`/`proj_invFun`), and it
is G-equivariant. `π⁻¹ U` is open because `proj` is continuous.

## Findings (appended as probes compile)
