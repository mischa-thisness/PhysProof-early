# No small subgroups of the actual Euclidean Spin carrier

The new leaf proves the exact no-small-subgroups field for every existing `EuclideanSpin.Spin n`, including dimensions zero and one. It uses the actual continuous vector action and the proved value-level kernel classification. No existing source, carrier, topology or theorem signature is changed. The original `Spin10.instCompactSimpleLieGroup` axiom is not retired by this leaf; simplicity remains a separate obligation.

The exact 166-line source passed the targeted wrapper build: 8,286 jobs, new leaf 29 seconds, ten standard-only guards, and three axiom prints containing only `propext`, `Classical.choice` and `Quot.sound`. There are no leaf warnings or compiler panics; 184 inherited dependency warnings are separately recorded. Source SHA-256: `00644966e30ee8379b81d675a0c4f8301ffdf2a64ff9b78273b9d506cc73e2bc`. Fourteen predecessor/protected files match the approved base, and the 23-module PhysProof closure contains no explicit axioms and excludes SOConnectivity and Spin10Model. Eight scoped honesty scanners report zero findings within their disclosed one-file limits.

## Construction and controls

`vectorActionCLM` regards the earned linear action as a monoid homomorphism into continuous real endomorphisms of `Fin n → ℝ`. Mathlib's finite-dimensional `continuous_clm_apply` theorem turns the existing joint continuity into continuity for the operator norm. The norm is the existing norm on finite coordinate space and its endomorphisms; the Clifford carrier keeps its established finite-dimensional module topology. There is no new Clifford norm, and the argument does not require the coordinate sup norm to be invariant under rotations.

The generic real Banach-algebra theorem `RealBanachAlgebra.exists_power_neighborhood`, already proved in `OctonionAutomorphismNSS.lean`, supplies a neighborhood V of the identity operator such that an operator whose every natural power stays in V equals identity. Its proof uses local invertibility of the real exponential, not an assumed Lie group structure. The new neighborhood is the inverse image of V intersected with `{g | g.val ≠ -1}`. The second condition is open by the existing Clifford Hausdorff topology and contains identity because the scalar map from ℝ is injective. This scalar argument works also for n=0, without inventing a coordinate or a minus-one Spin element.

If every power of g lies in this neighborhood, every power of its operator lies in V, so its vector action is identity. The existing kernel theorem gives `g.val = 1 ∨ g.val = -1`; the second neighborhood condition removes the latter. Thus g=1. Every element of a subgroup contained in the neighborhood has all its powers there, proving that subgroup is bottom.

The positive-dimensional kernel control retains the distinct actual `minusOne i`, proves its operator is identity, and proves it lies outside the chosen neighborhood. This explicitly falsifies any attempted faithful-action shortcut. The Spin(0) control preserves the singleton theorem and nonmembership of Clifford −1. The Spin(1) control preserves the actual two-element classification while excluding the nonidentity invisible sign. The Spin(2) half-turn gives a concrete nonidentity operator value. Inline controls retain actual Spin(10) compactness, connectedness and noncommutativity.

## Exact Spin(10) field audit

The protected `Spin10Model.lean` defines `Spin10 := EuclideanSpin.Spin 10`, with reducible inherited group and topology. `CompactSimpleLieGroup` has precisely these seven fields:

| Field | Actual construction at this submission |
|---|---|
| `topGroup` | `EuclideanSpin.spinTopologicalGroup 10` |
| `compact` | `EuclideanSpin.spinCompactSpace 10` |
| `connected` | `EuclideanSpin.spin_connected_of_two_le (by decide)`; also the earned `spin10PathConnectedSpace` instance |
| `t2` | `EuclideanSpin.spinT2Space 10` |
| `non_abelian` | `EuclideanSpin.spin10_not_commutative` |
| `simple` | Still requires the actual connected closed normal subgroup argument described below |
| `noSmallSubgroups` | New `EuclideanSpin.spin10_noSmallSubgroups` |

The exact `simple` field says every **connected closed normal** subgroup is bottom or top. Finite centers are allowed. Spin(10) here is the unquotiented Clifford carrier. The already proved two-element action kernel is not a full-center classification. The usual full-center calculation for dimension ten involves the even volume element, whose square is −1; that calculation and a full-center classification have not been formalized by this submission. Abstract-group simplicity would be false: the existing nontrivial kernel is proper because the action has nonidentity rotations. No quotient convention is silently changed to evade this obstruction.

The protected GUT maps remain separate: `inclSU5_Spin10` and `inclPS_Spin10` are still their original bare homomorphism assumptions, and the latter has the unquotiented SU(4)×SU(2)×SU(2) domain. Its intended embedding requires accounting for the diagonal order-two kernel. NSS does not construct these representations or resolve the original diagram axiom.

## Remaining simplicity and covering routes

There is a potentially short route to the exact simplicity field through the earned surjection to SO(10), rather than construction of a new Spin Lie algebra. The fixed source already contains a proved SO simplicity instance and `so_normal_le_center_or_eq_top` in `SOConnectivity.lean`; its source has standard-only guards. A later audit must inspect its actual kernel closure and confirm the import graph before using it. The general reduction in `SpecialOrthogonalNormal.lean` explicitly requires the SO(3) base theorem, so that input cannot be silently assumed.

For a connected closed normal subgroup N of Spin, its continuous image in SO is connected and normal; compactness of N and the Hausdorff target make the image closed. SO simplicity makes that image bottom or top. In the bottom case N lies in the finite kernel, and its connected T1 topology forces it to be trivial. In the top case the finite action kernel maps surjectively onto Spin/N: for g, choose n∈N with the same action, leaving a kernel representative. Closedness of N gives a T1 quotient, and the quotient is a connected continuous image of Spin. A finite connected T1 quotient must be a singleton, yielding N=top. This finite-quotient step is a proof plan, not an established result here; the alternative is to earn finite index, openness of closed finite-index N, and then use connectedness. Surjectivity of the image by itself is insufficient.

Mathlib's `Algebra/Lie/Classical.lean` defines skew-adjoint matrix Lie algebras and type-D models, while `Weights/IsSimple.lean` provides an irreducible-root-system criterion with its hypotheses. Those files do not by themselves provide the required actual Spin Lie algebra or the correspondence between closed connected normal subgroups and Lie ideals. Building that correspondence is longer than the concrete quotient route.

A genuine covering theorem is also a separate attainable successor. First prove continuity of `toSpecialOrthogonal` entrywise from the actual continuous action. Its already proved surjectivity, compact source and Hausdorff target give a quotient map by Mathlib's `IsQuotientMap.of_surjective_continuous`. The actual finite kernel is discrete in the existing T1 topology. `IsQuotientMap.isQuotientCoveringMap_of_isDiscrete_ker_monoidHom` and `IsQuotientCoveringMap.isCoveringMap` then give the covering. This uses the earned compactness of Spin; it does not infer source compactness from a compact base and finite fibers, or assume a continuous section. The covering theorem is not needed for the present NSS proof.

## Ownership and evidence

The coordinator authorized this dependent leaf at exact fixed connectedness commit `3a4694cb5b680fe2ce69aa8cec82ada34a37c9ea`, dependency `euclidean-spin-connected-2026-10-25`, assigned session 1015. The managed worktree is `/home/mischa/.codex/worktrees/euclidean-spin-nss/PhysProof`, branch `codex/euclidean-spin-nss-2026-10-25`. Fresh live seats and registry inspection found no NSS overlap before the exact atomic claim of this source plus this META directory. The foreign SOConnectivity scope and all predecessor sources remain untouched.

Builds use only the targeted wrapper, a private writable reflink cache, two Lean threads and `LAKE_NO_EMIT=1`. Final source-bound results, attempts, preserved-source hashes, diagnostics and scoped scanner limits are recorded in `validation.json`. Targeted local validation with reused dependency artifacts remains distinct from independent clean replay, combined integration and publication. Those latter stages belong to the named integrator.

The first failed attempt exposed overaggressive extensionality, a preimage membership conversion, a namespace typo and a continuity elaboration timeout. The second repaired the interface errors but retained the timeout. The third supplied an explicitly typed continuous map into the product and then composed it with joint continuity, avoiding elaborator expansion without increasing any limits. All failed source snapshots and logs remain private with hashes in the receipt; compact diagnostics are committed.

Authored reflection: a representation can lose a finite amount of information and still prove that a group has no small subgroups, provided the lost nonidentity kernel values are explicitly excluded by the neighborhood. In plain language, the motion detector misses the sign, so the neighborhood also checks the sign directly. The proof cannot forget that second check, especially for Spin(1), where the detector sees nothing at all. Confidence in this explanation: 98/100.
