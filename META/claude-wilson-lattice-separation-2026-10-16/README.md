# claude-wilson-lattice-separation-2026-10-16

Torus sup (ℓ∞) site distance lower-bounds plaquette-graph separation, and the
four-dimensional strong-coupling covariance bounds restated with the exponent
in lattice distance.

- Branch `claude/wilson-lattice-separation`, base `3479d4c7cdfd03d268be539c6ee3ae0a54bd839b`.
- New module: `PhysProof/Physics/QFT/Constructive/WilsonLatticeSeparation.lean`
  (490 lines, 0 sorry, 17 `assert_no_sorry`, 24 `assert_pure_kernel`, no
  `native_decide`). Build exit 0; gzipped log and sha256 in `validation.json`.

## What is proved

| Declaration | Statement |
| --- | --- |
| `cyclicDist a b` | `min (b-a).val (a-b).val` on `ZMod L`; symmetric, zero on the diagonal, `2·cyclicDist ≤ L`, triangle inequality, unit Lipschitz in `b ↦ b + 1` (symmetry and the diagonal for every `L`; the last three for `[NeZero L]`) |
| `siteDistSup x y` | `Finset.sup` of coordinate cyclic distances on `Site d L`; symmetric, triangle, `siteDistSup x (shiftBy y μ 1) ≤ siteDistSup x y + 1` |
| `siteDistSup_plaqEdge_le` | `e ∈ plaqEdges p → siteDistSup e.1 p.1 ≤ 1` |
| `siteDistSup_adj_le` | `(plaqGraph d L).Adj p r → siteDistSup p.1 r.1 ≤ 2` |
| `siteDistSup_le_walk_length` | a walk of length `n` moves the base site by `≤ 2n` |
| `le_edist_of_siteDist` / `edist_ge_siteDistSup` | `2m ≤ siteDistSup p.1 r.1 → (m : ℕ∞) ≤ edist p r`; `siteDistSup p.1 r.1 / 2 ≤ edist p r` — **lower bound only** |
| `separatedAt_of_siteDist` | `(∀ e ∈ S, ∀ f ∈ T, 2n + 2 ≤ siteDistSup e.1 f.1) → SeparatedAt S T n` |
| `abs_covariance_four_exponential_of_siteDist`, `abs_covariance_four_uniform_of_siteDist` | the `d = 4` engine of `WilsonStrongCouplingDecay` with the exponent in lattice separation |
| `siteDistSup_eq_zero_of_L_one`, `not_siteDist_hyp_of_L_one` | at `L = 1` every sup distance is `0`; the bridge hypothesis is unsatisfiable (stated, not hidden behind a `Fact`) |
| controls | `cyclicDist (0 : ZMod 8) 5 = 3`, `cyclicDist 0 4 = 4` (kernel `decide`); `siteDistSup originSite8 fourSite8 = 4` by coordinate reasoning; `SeparatedAt {originLink8} {fourLink8} 1` at `d = 4, L = 8` through the bridge |

The `+2` is the touching offset (1 per side), the factor `2` the per-adjacency
step; both are read off `mem_plaqEdges` and `plaqGraph.Adj`, not assumed.

## What is not claimed

No equality or upper bound for the graph distance; no new decay constant; no
infinite-volume, continuum or mass-gap statement; nothing at `L = 0` beyond
the definition; the `L = 8` control exercises the bridge theorem rather than
enumerating touching sets independently. For nonempty supports the bridge
hypothesis together with `cyclicDist_le_half` forces `4n + 4 ≤ L`, so at side
`L` the exponent `n` of the two corollaries is at most `L / 4 − 1` (stated in
the module docstring, not proved as a lemma).

## Integrator requests

Add `import PhysProof.Physics.QFT.Constructive.WilsonLatticeSeparation` to
`PhysProof.lean` beside the `WilsonStrongCouplingDecay` import. No ledger or
sorry-db change. Freeze `cyclicDist`, `siteDistSup`, `separatedAt_of_siteDist`.
The two `@dashboard` header lines over 100 characters are `desc:` and `ref:`
(file lines 13-14), the same shape as the sibling `WilsonPlaquetteGraph.lean`.

## Polish

A follow-up commit on this branch (docstrings and receipt only; no statement,
proof, pin, `#check` or example changed) adds docstrings to the seven public
declarations that lacked one, stops the `cyclicDist_succ_self_le` docstring
from asserting an unproved exact value, states the `4n + 4 ≤ L` cap in the
module docstring, corrects the header-line lint remark, and regenerates the
build log. Details under `polish` in `validation.json`.
