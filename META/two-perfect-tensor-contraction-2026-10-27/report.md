# Actual two-tensor contraction and two entropy/minimum-cut identities

Two copies of the proved four-qutrit perfect tensor are contracted along one qutrit index. The resulting six-qutrit boundary state has entropy `log 3` across the split between its original two triples, and `3 * log 3` across the mixed split `(b,c,d)|(e,f,g)`. Independently, the explicit seven-edge network has minimum cuts 1 and 3 for these regions. The final theorem combines these earned density-operator and graph calculations. It does not define an entropy from a cut.

This is a bounded construction toward the opaque tensor-network interface. It retires no axiom and does not claim an arbitrary-network or all-region Ryu–Takayanagi theorem, a HaPPY tiling, or identification with a six-qubit tensor. The original `TensorNetwork.lean` and all earlier source files are unchanged.

The dependency is the reviewed signed worker commit `1febc388aaad98ae5e5099ca52bc7dd030b1e9a1`, containing `FourQutritPerfectTensor.lean`. This successor adds only `PhysProof/Foundations/Pregeometry/TwoPerfectTensorContraction.lean` and this task's META directory. It uses the same exact dependency pins and build wrapper. Worker submission, canonical integration and publication remain separate.

## Actual amplitudes and reductions

The predecessor tensor has amplitude `1/3` on `(a,b,a+b,a+2*b)` over `ZMod 3`. Here `raw` is the actual sum of the product of both tensor amplitudes over their shared `a`. Its support is

```
e = c - b + 2*b,  f = c - b + d,  g = c - b + 2*d.
```

There are 27 supported boundary words, each with amplitude `1/9`. The proof evaluates the actual sum of squared norms as `1/3`; `boundaryKet` multiplies by `sqrt 3` and proves ket normalization. This bilinear sum corresponds to an unnormalized Bell bra. A normalized Bell bra would contribute another factor `1/sqrt 3`, giving squared norm `1/9` before postselection and the same final normalized boundary ket. That interpretation is a normalization caveat, not a formal Bell-measurement operator theorem in this leaf.

For the mixed cut, the map `(b,c,d) ↦ (b+c,c-b+d,c-b+2*d)` is a genuine finite bijection. Summing the actual amplitudes in the partial traces proves that both reduced density matrices are `I_27/27`; their spectral entropies are `3 * log 3`.

For the original left triple, an explicit invertible local coordinate change sends `(a,b,z)` to `(b,a+b,a+2*b+z)`. In these coordinates the actual reduced matrix factors as the uniform qutrit state on `a` times a pure ancillary pair, uniform in `b` with `z=0`. The leaf proves that adding a pure tensor factor preserves spectral entropy directly from the actual product and pure-state spectrum APIs. The left entropy is therefore `log 3`; equality of the two partial entropies of a pure ket proves the right entropy as well. No product-entropy axiom or assumed Schmidt decomposition is used.

## Independent finite graph calculation and negative control

The graph has interior vertices 0 and 1 and boundary vertices 2 through 7. The seven undirected edges, represented once in increasing order, are

```
(0,1), (0,2), (0,3), (0,4), (1,5), (1,6), (1,7).
```

The source proves that this edge list agrees with its actual `SimpleGraph` adjacency and has no loops or duplicate reverse edges. Boundary assignments are fixed by region membership; only the two interior Boolean labels vary. `capacity` counts crossing edges, and `minCut` is the finite infimum over all four interior placements. A general helper proves this infimum is at most each capacity.

For `leftRegion = {2,3,4}`, the four capacities are `(3,7,1,3)`; for `mixedRegion = {2,3,5}`, they are `(3,5,3,3)`. Kernel evaluation earns minima 1 and 3. `two_cut_entropy_identity` then proves `S = minCut * log 3` for both corresponding actual reductions.

`productBoundary` is an independently normalized product state on the same six boundary sites. Its left entropy is zero and is proved different from the same graph's minimum-cut expression. This controls the distinction between a chosen state and graph geometry alone; it does not claim that this product state arises from the two perfect tensors used above.

## Validation and evidence

The final source has 352 lines, SHA-256 `630dd283b299cb2168d9657ac0ded341b8edc4740d4febed5ca16ef8ce83a15c`. Attempt 08 passed **8,317 jobs** in 8.502 seconds using

```
taskset -c 16,17 bash scripts/lake-build.sh PhysProof.Foundations.Pregeometry.TwoPerfectTensorContraction
```

The worker has a private reflink-seeded cache, two Lean threads, an explicit investigation identity, no assigned session, and `LAKE_NO_EMIT=1`. All 43 named declarations, including the named decidability instances, carry strict guards. Eleven complete printed dependency closures use only `propext`, `Classical.choice`, and `Quot.sound`. There are no new axioms, admissions, trust escapes, or resource-limit changes.

The final raw log contains zero diagnostics attributed to the new source. It replays **86 inherited warnings**, including **19 admission diagnostics**, and **five cached native-compiler PANIC lines** from the pinned QuantumInfo dependencies. These inherited lines are retained and disclosed; the selected guarded proof closures do not use the inherited admissions. This result does not establish admission-free imports or clean native code generation for the dependency library.

All eight full attempted sources, raw logs and terminal receipts are retained as 24 deterministic gzip files, including failed attempts. Attempt 01 exposed ordinary finite-sum simplification errors and an overlarge global finite decision search. The latter was replaced by an algebraic support equivalence and a small bijection check, without increasing recursion limits. Subsequent failures were local API and elaboration corrections; the mathematical density and entropy claims remained unchanged. Attempt 07 passed before explanatory docstrings were added; attempt 08 checks the final documented source.

Eleven scoped scans were run. Ten have zero findings. The construction-tautology scanner retains two high-labelled findings on the finite capacity and minimum-cut controls. Both the statements and added local docstrings explicitly describe what the kernel computes. The scanner's disclosure vocabulary does not recognize this wording. The complete findings and a separate adjudication are preserved; no suppression or scanner change was made. The entropy identities are obtained separately from actual spectral entropy calculations.

All 2,661 baseline source/configuration files match their initial and exact predecessor bytes. Ten dependency checkouts are clean and exactly pinned. Twelve routed manuals, four build/configuration files, selected primary source inputs and relevant compiler artifacts are hash-bound in the validation receipt. Selected inputs and artifacts are a bounded audit, not a complete transitive artifact closure.

This is an incremental targeted local build, with independent full source/API/evidence review to follow. It is not a full repository build, external-kernel replay, canonical integration, dashboard validation or public deployment. The named integrator owns those later gates.

The construction is motivated by the actual perfect-tensor and contraction definitions in [Goyeneche et al., section III.2](https://arxiv.org/html/1506.08857v1) and [Pastawski et al., definition 2](https://arxiv.org/html/1503.06237v2). The finite proof and its restricted scope are supplied by this source, not by treating those references as axioms.
