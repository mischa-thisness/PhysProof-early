# Actual four-site GHZ positive tripartite-information control

The new grid vector is the positive balanced superposition of the all-zero
configuration and the configuration with exactly sites (1,2), (1,1), (0,1),
and (0,0) set to one. Its coefficient is `sqrt(1/2)` and every other site stays
zero. These active sites lie in the accepted F, G, H, and K regions respectively.
The normalization theorem proves unit norm from the distinct basis branches.

For any cut with an active site on each side, the source proves that its actual
coefficient matrix is `r * U * Vᴴ`, with both two-column basis maps earned as
isometries. The actual reduced density matrix is consequently an isometric
embedding of the uniform qubit state. Existing rectangular-isometry entropy
invariance gives entropy `log 2`. This is the concrete two-dimensional mixed
marginal representation; no separate numerical `Matrix.rank = 2` theorem is
claimed. No entropy or marginal-equality conclusion is assumed.

All seven cuts in the tripartite expression—F, G, H, FG, FH, GH, and FGH—therefore
have entropy `log 2`, and the actual `tripartiteInformation` is `log 2 > 0`.
The nonempty K region also has entropy `log 2`. Inline controls prove empty/full
entropy zero and contrast the accepted two-Bell vector's tripartite information
zero. These are actual grid-state calculations, not the abstract `ghzModel`
entropy-vector surrogate. No general three-box bound, local Hamiltonian,
positive gap, preparation depth, or sharpness result is asserted.

## Source and dependency scope

Owned source is only `PhysProof/Targets/GridThreeBoxGHZControls.lean`, with
evidence in this META directory. The exact reviewed and signed predecessor
`ee4da62680c2ebcb2d3b19e5a6ea779c6a7d6079` supplies the accepted Bell-control
F/G/H/K partition. The parent registered the explicit dependency on
`codex-grid-three-box-bell-controls-2026-11-03`. This is an identified dependency
base, not a claim of starting from a fresh unrelated main revision. The cache
was seeded from completed entropy-subadditivity work, but no theorem from that
separate leaf is imported or used here.

The eleven guarded exports are four definitions (`threeBoxGHZActive`,
`threeBoxGHZFlipped`, `threeBoxGHZState`, `threeBoxGHZEmbedding`) and seven
theorems (normalization, embedding isometry, actual reduction, entropy for a
split, seven entropies, exact tripartite information, and its positivity).
Three `#check`s and three explicit axiom reports accompany the source. The
statement-preservation receipt verifies every public header is byte-identical
between the first draft and final source. No admissions, trust extensions or
local budget overrides were added.

All twelve routed manuals matched hashes for manuals fully read earlier in this
continuous session. This verifies unchanged prior reading, not a new full
reread. `imports-and-reading.json` and `cache-setup.json` retain the reading
basis, exact source dependencies and private reflink-cache limitations.

## Attempt boundaries and final validation

Every attempt used `bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxGHZControls`
in the claimed worktree, explicit Codex/task/worker identity, no session ID and
`LAKE_NO_EMIT=1`. Exact source snapshots, full raw logs, actual wrapper exit
sidecars and subprocess metadata are retained for all four attempts.

1. Attempt 1 failed with notation scope, scalar/norm arithmetic, basis-delta
   rewriting and an explicit empty-cut normalization issue. Guards correctly
   rejected the unresolved proof dependencies.
2. Attempt 2 failed on the private complex cast and basis-delta simplification.
3. Attempt 3 failed solely on moving the real square through its complex cast.
4. Attempt 4 passed: actual exit 0, 18,390 jobs, own leaf 2.6 seconds, zero
   own-file warnings/errors, all eleven guards, and three explicit reports
   containing only `propext`, `Classical.choice`, and `Quot.sound`.

The failed attempts have exit sequence 1, 1, 1 and remain failed; later success
does not validate their snapshots. The changes were notation, directed
equivalence rewriting, scalar normalization and endpoint proof fixes, with no
public statement weakening or budget escalation.

Final source SHA-256:
`f8da8fcdbad263ec1d372d751e33285022911fe425efe3b4674495f3ec2f379d`.
Final complete raw log SHA-256:
`bea8671c5fa892c4e410bc82852400af4f83853d5d6b3d38be66bc97e13eb8da`.
All raw logs are preserved losslessly as gzip with hashes, sizes and verified
roundtrips in `log-manifest.json`; their trailing whitespace is untouched.
The target excerpt is readable convenience, not the full-log substitute.

This is author targeted incremental compilation on a private seeded cache.
Replayed dependency messages can retain historical warnings and seed paths;
the final new-leaf compiler invocation is in the claimed worktree. Parent and
two independent peers accepted the exact final source/log. Their source reviews
and observed-author-build checks are distinct from independent clean replay,
external-kernel replay, full integration and publication.

## Handoff

Source commit `6afedec1637a0dc256019f292f68a3ba5fa4fcec` has verified signature status `G`.
Normal source hooks passed; the catalogue guard warned of scan drift and
explicitly left the working-tree catalogue unchanged. No hook bypass or foreign
catalogue edit was used. Reviewed evidence is packaged in a separate normal
signed commit; the final source/evidence tips and remote confirmation are
supplied in the fixed-tip handoff. The parent coordinates worker review, mailbox and
registry submission. The named Gemini integrator alone owns canonical
integration, lifecycle and publication. No existing source, root imports,
canonical geometry, mailbox, registry or lifecycle artifacts were edited.
