# An explicit compact-simple witness for actual Spin(10)

`spin10_compactSimple` assembles all seven fields of the existing `CompactSimpleLieGroup` class for the actual `EuclideanSpin.Spin 10` carrier, group law and topology. Its new mathematical step is `spin_connected_closed_normal_eq_bot_or_top`: in dimensions n≥3 with n≠4, every connected closed normal subgroup of actual Spin(n) is bottom or top. The result uses the proved continuous surjection to SO and its actual finite sign kernel. It does not claim abstract-group simplicity.

This leaf does not add a global compact-simple instance, import Spin10Model, modify the original `Spin10.instCompactSimpleLieGroup` axiom, or edit SOConnectivity. An exact-signature axiom replacement is a separate integration task with its own ownership and validation checks.

The exact 187-line source passed the targeted wrapper build: 8,303 jobs, new leaf 33 seconds, nine standard-only guards and four axiom prints containing only `propext`, `Classical.choice` and `Quot.sound`. These prints include `PhysProof.SOSimple`, the actual Spin normal-subgroup dichotomy, the seven-field witness and the proper-kernel control. There are no leaf warnings or compiler panics; 465 inherited warnings are separately recorded. Source SHA-256: `df267f1efea64da5baead8350daff23c96f016f2524f40ed12f61844e9a53783`. Fifteen predecessor/protected sources match the approved base; eight scoped honesty scans report zero findings within their disclosed limits.

## Continuity and the normal-subgroup argument

`continuous_actionMatrix` proves continuity entrywise. Each matrix entry evaluates the already continuous operator action on a fixed coordinate basis vector and then evaluates one coordinate of the resulting vector. `continuous_toSpecialOrthogonal` puts that continuous matrix into the already earned determinant-one orthogonal subtype. No local section, covering theorem, new norm or replacement topology is assumed.

For a connected closed normal subgroup N, the actual SO image is normal because the action homomorphism is surjective. The continuous image is connected. N is compact because it is closed in the already proved compact Spin carrier, so its image is compact and therefore closed in the Hausdorff SO group. The existing proved `SOSimple n hn h4` theorem applies to precisely these hypotheses and gives two cases.

If the image is bottom, N lies in the two-element action kernel. A nonidentity element of N together with one would make N a nontrivial preconnected subset of a T1 space, which Mathlib proves infinite. This contradicts containment in the actual finite kernel, so N is bottom.

If the image is top, `spin_quotient_finite_of_image_eq_top` proves finiteness of Spin/N by an explicit surjection from the action kernel. For any g, surjectivity of N's image gives a∈N with the same SO action. Then a⁻¹g lies in the kernel and represents the same quotient element as g, because a maps to quotient identity. The proof constructs this representative rather than assuming finite index or quotient finiteness.

The quotient inherits connectedness as a continuous quotient of the actual connected Spin group. Closedness of N gives its T1 topology. Mathlib derives discreteness from finiteness and T1; this is a theorem about the existing quotient topology, not a chosen discrete topology. A preconnected discrete space is a singleton, so the quotient is trivial and N is top. The proof uses `QuotientGroup.subgroup_eq_top_of_subsingleton` to finish. It does not infer N=top merely from surjectivity of its SO image.

## Original fields and controls

The explicit witness supplies `topGroup` from `spinTopologicalGroup`, `compact` from `spinCompactSpace`, `connected` from `spin_connected_of_two_le`, `t2` from `spinT2Space`, `non_abelian` from `spin10_not_commutative`, `simple` from the new dichotomy, and `noSmallSubgroups` from `spin10_noSmallSubgroups`. The original class field strengths are preserved.

The new controls prove that the actual Spin(10) vector-action kernel is exactly `{1, minusOne 0}`, is neither bottom nor top, and is not connected in its existing topology. Nontriviality uses the distinct actual minus-one element. Properness uses the already proved Spin(10) noncommutativity: a group consisting only of the two scalar signs would commute. The disconnectedness proof uses its actual finite set and distinct endpoints. Thus this construction explicitly retains the counterexample to abstract simplicity, while demonstrating why the connectedness premise of the exact class field matters.

Both bottom and top subgroups are shown to satisfy the actual closedness and connectedness premises. These are nonvacuity controls for the normal-subgroup statement. An inline example also obtains the noncommutativity field from the assembled witness. The theorem's n≥3 and n≠4 restrictions are inherited from the earned SO result; it makes no false Spin(2) or Spin(4) compact-simple assertion. Spin(0) and Spin(1) controls from predecessors remain unchanged.

The two-element action kernel is not a full-center classification. Spin(10) remains the unquotiented even Clifford group. Its volume-element center calculation, GUT embeddings and representations are separate statements; none is silently inferred from the new witness. A genuine covering theorem is also still separate, though continuity here supplies one of its prerequisites.

## Fixed SO dependency and circularity audit

The only SOConnectivity source used is the fixed dependency with SHA-256 `5836853b0eb3a8d633d2c426178fc9459db12b5bdf8fb8614a659b12f6204d51`. That hash was checked before compilation and is retained in the receipt. No moving foreign branch supplies code. The fixed SO source has a 28-module PhysProof import closure with no Spin module, so importing it from this new Spin leaf is acyclic. The original Spin10Model is absent from the new source closure.

`SOSimple` is a proved instance, not an axiom. It uses the concrete SO(3) theorem and the actual higher-dimensional normal-subgroup reduction; the historical name `son_simple_axiom` now denotes a proved theorem. The earlier source-bound G2 construction log was independently hash-checked during the audit: it actually built this identical SOConnectivity source in 191 seconds and completed successfully. That historical evidence includes its named standard-only guards. The new leaf additionally guards and prints `PhysProof.SOSimple` directly alongside the Spin results, so final validation checks the named proof dependency rather than inferring purity from an import list.

The SO import environment contains unrelated explicit axioms, including the exceptional-group assumptions and classification placeholders. Importing the file is not a claim that its entire environment is axiom-free. The decisive claims are the transitive, named `assert_pure_kernel` checks for `SOSimple`, the actual Spin dichotomy and the explicit seven-field witness. None may depend on a project axiom or `sorryAx`.

## Ownership and validation

This is task `euclidean-spin-simple-2026-10-25`, assigned session 1015, dependent on `euclidean-spin-nss-2026-10-25` at exact reviewed base `90650182137e32a27b0c32428e922d44706db1cb`. The managed worktree is `/home/mischa/.codex/worktrees/euclidean-spin-simple/PhysProof`, branch `codex/euclidean-spin-simple-2026-10-25`. Fresh live seats and registry inspection found no overlap before the exact atomic claim of only this new leaf and its matching META directory. The foreign SOConnectivity claim remains protected, and all original sources are preserved.

Every build uses the targeted wrapper with two Lean threads, explicit worker identity, assigned session 1015 and `LAKE_NO_EMIT=1`. The writable `.lake` is a private reflink of the fixed NSS worktree; copied dependency artifacts are reused. Source-bound receipts, attempts, compact compiler diagnostics and scoped scanner limits are recorded in `validation.json`. Local targeted validation, independent clean kernel replay, combined integration and publication are distinct stages. No lifecycle or canonical publication commands are run by this worker.

Build 01 proved continuity, finite quotient and all controls, but the complete target failed because the final dichotomy needed an explicit SO Hausdorff instance, an explicit subgroup argument to `map_eq_bot_iff`, and explicit quotient connectedness transport. Build 02 supplied those existing facts and passed the unchanged statements. The earlier source snapshot and both full logs remain private with hashes; compact diagnostics are committed. No compiler or kernel limits, linter suppressions or statement strengths were changed.

Authored reflection: the action forgets a finite sign choice, so it cannot prove abstract simplicity. Connected closed normal subgroups are different: an invisible one is finite, while a fully visible one leaves only a finite quotient. Connectedness removes the nontrivial finite possibility on the appropriate side in each case. In plain language, the sign ambiguity survives in the group but cannot create a continuous intermediate normal symmetry. Confidence in this explanation: 98/100.
