# Actual Spin embeddings induced by quadratic isometries

The new `EuclideanSpinIsometricEmbedding.lean` constructs

```lean
mapSpin (f : quadraticForm m →qᵢ quadraticForm n) : Spin m →* Spin n
```

Its value is exactly `CliffordAlgebra.map f g.val`. The map is continuous in the
existing real Clifford module topology and Spin subtype topology, is injective,
and intertwines the actual vector actions on every vector in the image of `f`.
No injectivity premise or desired embedding conclusion is assumed.

The proof uses the fixed in-house characterization by even words of genuine unit
vectors. Applying a quadratic isometry preserves unit length and word parity,
so Mathlib's Clifford algebra homomorphism restricts to the actual Spin carrier.
Clifford conjugation commutes with that algebra map by induction on scalars,
vectors, sums and products. This gives vector-action intertwining directly.

Positive definiteness proves `f` injective. If `mapSpin f g = 1`, intertwining
therefore makes the original action of `g` the identity. The earned
`vectorAction_kernel_iff` leaves only scalar values `1` and `-1`. The algebra map
preserves both scalars, and `-1 ≠ 1` in the actual real Clifford algebra, so only
the identity survives. This argument includes dimension zero and does not assume
injectivity of a Clifford algebra map or a quadratic-form-preserving retraction.

## Concrete endpoints and controls

| Export | Content |
|---|---|
| `mapSpin_val` | Exact Clifford algebra-map value. |
| `continuous_mapSpin`, `mapSpin_injective` | Continuity and earned injectivity for every actual quadratic isometry. |
| `mapSpin_vectorAction` | `action(mapSpin f g)(f v) = f(action(g)v)`. |
| `mapSpin_pair` | Ordered pairs of unit vectors map to the corresponding ordered pairs. |
| `mapSpin_minusOne` | The actual scalar minus-one element maps to actual scalar minus one. |
| `leftSpinEmbedding`, `rightSpinEmbedding` | Coordinate inclusions into the first and last blocks, with continuity, injectivity and vector-action formulas. |
| `mapSpin_zero_control` | Every source element in Spin(0) is identity and maps to identity. |
| `gut_block_minusOne_control` | Both Spin(6) and Spin(4) embeddings into Spin(10) preserve its nonidentity minus one. |
| `gut_left_halfTurn_action`, `gut_right_halfTurn_action` | Actual embedded coordinate half-turns reverse their respective first axes. |
| `gut_halfTurns_ne_one` | Both displayed Spin(10) images are nonidentity. |

The coordinate embeddings are `v ↦ Fin.append v 0` and `w ↦ Fin.append 0 w`.
Their quadratic-form equations are proved by the finite sum decomposition.
The controls use actual elements of the fixed carriers, not arbitrary premises
that postulate a nontrivial map.

Pinned Mathlib APIs used include `CliffordAlgebra.map`, `map_apply_ι`, and
`CliffordAlgebra.induction` in `LinearAlgebra/CliffordAlgebra/Basic.lean`,
`QuadraticMap.Isometry` in `QuadraticForm/Isometry.lean`, and
`IsModuleTopology.continuous_of_linearMap`. Existing PhysProof dependencies are
the normalized-word, conjugation and action-kernel constructions.

## Scope and next construction

This supplies the two faithful block factors required for a future map
`Spin 6 × Spin 4 →* Spin 10`. The next proof must establish that their **even**
images commute, derive the product's block action, and prove its exact
diagonal-sign kernel. Odd vectors from the two orthogonal Clifford blocks
anticommute; no ordinary full-Clifford tensor-product embedding is claimed.

The exceptional SU(4)/Spin(6) and SU(2)×SU(2)/Spin(4) identifications, their
central-sign correspondence, and compatibility with the faithful SU(5) lift
remain separate obligations. No Pati–Salam or Spin10Model definition, prose,
interface or retained axiom was modified. This leaf retires no axiom.

## Exact source and validation

Task `euclidean-spin-isometric-embedding-2026-10-25`, assigned worker session
**1015**, uses the explicitly reviewed dependency
`9170c897b23483f20653aa94942ea071290348d4`, task
`pati-salam-hypercharge-candidate-2026-10-25`. The predecessor is preserved but
is not imported by this algebra leaf. The 18-module PhysProof import closure
contains no GUT module.

The sole writing checkout is
`/home/mischa/projects/PhysProof-worktrees/euclidean-spin-isometric-embedding-2026-10-25`,
branch `codex/euclidean-spin-isometric-embedding-2026-10-25`. The atomic claim
covers only the new leaf and this META directory and preceded source writes.
All **2,281** pre-existing tracked Lean files, including **968** under
`PhysProof/`, retain their baseline hashes. These are dependency-snapshot counts.

The final 253-line source has SHA-256
`e8c0120ec40dcb53e92fc74f86cd4aff6ce04a2275c8d29ccd3c3bd734fde1c3`.
With explicit identity, assigned session, `LAKE_NO_EMIT=1`, two Lean threads and
a private writable reflink cache, the final targeted wrapper reported:

```text
bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.EuclideanSpinIsometricEmbedding
Built PhysProof.Algebra.LieGroup.EuclideanSpinIsometricEmbedding (24s)
Build completed successfully (8281 jobs).
```

All **23** strict guards passed, and all four complete actual axiom reports use
only `propext`, `Classical.choice`, and `Quot.sound`. Final diagnostics contain
**zero compiler PANIC occurrences and zero leaf warnings**; dependencies replayed
184 inherited warnings. Eight bounded scanners returned zero findings. Their
single-file corpus lacks the degenerate-witness registry and skips five external
binder-head symbols; the receipt states these limits.

Attempt 1 needed an action rewrite-direction repair and explicit numeric block
dimensions. Attempts 1 and 2 also emitted native-code compiler PANIC diagnostics
at the `mapSpin` definition. Attempt 2 returned exit zero and passed all then
present proof guards, but was not accepted as final validation. Making `mapSpin`
explicitly noncomputable and writing its hom-law arguments explicitly removed
the native-code diagnostic in attempt 3. Attempt 4 checked the final formatted
source with an additional value-identity guard and no warnings. All attempted
sources and full logs are retained privately with hashes in `validation.json`;
compact diagnostic headers and complete axiom prints are tracked here.

Managed creation returned a **transport timeout with no operation ID**, not a
confirmed creation failure. The fallback began after the intended managed path
and matching Git worktrees were observed absent, before app attachment status
was fully resolved. On the coordinator's correction, further setup/edits were
held briefly; the coordinator then designated this claimed fallback as the sole
writing checkout. Its later filtered inventory reported 79 attachments with no
isometric embedding attachment. The uncertainty, timing, observations and
coordination disposition are preserved in `setup.json`. Any late managed duplicate
must remain untouched and be reported. No second fallback or deletion occurred.

This is a local targeted result. No independent kernel replay, full integration
build, canonical landing or publication is claimed. In plain language, the two
smaller Spin groups now have faithful maps into the ten-dimensional carrier;
combining them and proving exactly which pair of signs disappears is the next
step. Confidence 95/100: that gloss reflects the proved maps and their remaining
product-kernel obligation, while suppressing the Clifford formulas.
