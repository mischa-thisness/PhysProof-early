# Lean 4.36 downstream target repairs

Build64 ran the complete default project target at `313fa34f7597c0f6667aa07c68a3831653e282de`, with all 913 inputs and HEAD unchanged. It finished with exit 1 after 158.189 seconds. Ten direct failing modules are retained in the full log and direct-error inventory. Its successful dependent jobs are local incremental compilation evidence; the entire project did not yet pass.

Build65 passed four root-owned targets: BandGap, NeuralVerification, YangMillsMassGap and QDBiseparableBridge. It completed 18,480 jobs in 31.467 seconds, exit 0, with every source/configuration input and HEAD unchanged throughout.

The BandGap proof uses the current generalized `Matrix.toLpLin_apply` lemma, retaining the same Euclidean matrix action and eigenvector equation. The neural continuity proof uses the renamed `continuous_finsetSum` twice. The Yang-Mills historical contradiction control removes an already-completed `simp only at hlt`; its genuine unbounded-action contradiction and original hypothesis remain. The quantum validation proof removes an already-normalized finite-successor simplification block and retains the same pointwise Boolean cases, amplitudes and measurement bounds. All changes are in proof bodies; no definitions, declarations, options, admissions, physical scope or guards change.

The remaining six modules are assigned to isolated workers: SpectralGapUndecidability, KolmogorovUncomputable, AlphabetRelativity, CertifiedSuperoptimization, WilsonLinkReflectionPositivity and WilsonEvenTorusRectangleTower. No failure is closed by removing an assertion or weakening a target. The complete project build and final repository/replay/dashboard gates remain pending.
