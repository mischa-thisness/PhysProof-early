# Four SWAPs attain the factor-two geometric boundary bound

Author: Codex swap boundary worker. Investigation:
`codex-grid-swap-boundary-2026-11-03`; no session assigned or borrowed.
The parent assigned fresh fetched main commit
`09c5fa718ec4084b3641f1c70e16c25e1afd5b65` and claimed only the new leaf and
this META directory. No unpublished source dependency was added. The completed
L2 SWAP worker supplied read-only proof guidance and a private cache seed.

Final source: `PhysProof/Targets/GridSwapBoundary.lean`, SHA256
`9c79eaab95fc96ae4248626d311226a47d2e25c9e8b3f3b82b81f6987a9c391d`.

## Result and actual construction

On the 4-by-4 qubit grid, A is the left two columns. Its cardinality is eight
and its geometric boundary is four. The input is a specified normalized
`regionProductState` across A and its complement, so its initial cut entropy
is zero. Each half contains an actual dimension-sixteen maximally entangled
ket pairing its two columns, with amplitude 1/4. The combined input has
amplitude 1/16 on configurations satisfying column0=column1 and
column2=column3.

Four genuine permutation-matrix SWAP unitaries act on the middle horizontal
edges, one per row. Their eight endpoint sites are pairwise disjoint, so the
four gates form one actual `EdgeLayer`. The proof first derives the lifted
matrix action from `coefficientMatrix_liftLocal` and the permutation-matrix
identity, then proves the endpoint gluing and ordered executor action on
arbitrary state vectors. It does not enumerate all quantum configurations.

The resulting vector is exactly the specified `maximalCutState`, with
column0=column2 and column1=column3. There is no pairing reversal. Its
256-dimensional cut coefficient is 1/sqrt(256)=1/16. This actual vector
identity proves normalization and cut entropy `8 * log 2`. Independent finite
geometric calculations prove both selected crossing count and graph boundary
are four. Thus entropy equals both `2 * log 2 * crossingCount` and
`2 * log 2 * boundary`, and is strictly larger than `log 2 * boundary`.

This establishes sharpness of the existing factor-two bounds for one layer
on arbitrary cut-product inputs. This particular input has internal
entanglement in each side; it is not the basis-product input of the separate
coefficient-one theorem. There is no Hamiltonian, gap, general gapped area
law, asymptotic, or two-layer preparation claim.

Controls prove that executing the actual four SWAPs twice restores every
input vector, the zero basis vector is fixed, and an empty layer leaves the
specified cut-product input with zero cut entropy.

## Exact validation and failed attempts

All builds used the required wrapper, explicit worker identity, unset session
and `LAKE_NO_EMIT=1`, with private reflinked dependencies. All four exact source
snapshots, full logs and actual exit sidecars are retained and hash-bound in
`attempts.json`. The full logs are losslessly compressed after review, with
original/stored hashes and byte-identical roundtrip checks. The final target
excerpt stays plain. No heartbeat or diagnostic override was used.

Attempt 1 exited 1 (leaf 14s): subtype membership/inverse simplifications,
dependent endpoint equalities, PiLp coercion congruence and a constant-function
control needed explicit normalization. The geometry already compiled. Attempt
2 exited 1 (10s): all named exports and their guards compiled, but the final
anonymous twice-SWAP control still needed a pair-coordinate involution step;
two flexible-simp warnings remained. Attempt 3 exited 1 (3.2s): that control
was fixed, but a too-narrow endpoint simplification omitted the actual gluing
and swap definitions. Its downstream placeholder guard diagnostics are retained.
These failed runs are not validated packages.

Attempt 4 passed, actual exit **0**, **18,336 jobs**, own leaf **5.2 seconds**,
**zero own diagnostics**. All **12 named transitive kernel guards** (five
definitions and seven theorems) passed. All three printed headline axiom
closures contain only `propext`, `Classical.choice` and `Quot.sound`. The
complete original log SHA256 is
`605ba031a3aa6da80787710a482e65231101c5f59cafda27412223d3fe47b03e`.
All mathematical statements and controls retain their original content.

The parent and both peer reviewers read the source, inspected the final
changes and observed the exact passing log. Their source/log-bound PASS
receipts are in `reviews.json`; no actionable findings remain. This is an
author targeted local incremental build plus independent source reviews with
observed author validation. Historical dependency replay paths and warnings
remain in the logs. This is not independent clean replay, external-kernel
verification, a full integration build, canonical integration or publication.

The routed manuals were checked byte-identical to manuals already read in
this continuous worker session. Declaration/interface searches preceded
writing. The relevant imported source leaves remain identical to the assigned
base; see `imports-and-reading.json`. Cache setup and limitations are in
`setup.json`; exact command, packages, source and results are in
`validation.json`. Only the new leaf and claimed META were authored. Root
imports, existing source, catalogue, lifecycle, registry and mailbox remain
under the parent/integrator's control. Parent verification and submission
follow the fixed signed worker tip.

Signed source commit: `dead855c3f25f552fb09a68828e87e302b6a2e9b`. Normal hooks passed and signature
status is G; the complete output and actual return code are retained in
`source-commit.log` and `source-commit.exit`. The ordinary catalogue-drift
advisory left `.sorry-db` untouched. No hook or signing bypass was used.
The additive evidence commit will be the submitted worker tip.
