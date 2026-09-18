# NeuralApproximation census unit — progress (session 904)

DONE:
- Read structure `CertifiedNeuralApprox` (NeuralApproximation.lean:112-131) and all 8 binder sites.
- Found FIVE anonymous witnesses already inside proofs (pre-edit lines 5705, 5721, 5739, 5855, 5952): all one family — zero weights, hiddenDim 1, b2 := constant.
- LIFTED that family to `trivialCertifiedNeuralApprox (n k) (c : Fin k → ℝ) (domain) (ε) (hε) : CertifiedNeuralApprox n k (fun _ => c) domain` + `certifiedNeuralApprox_nonempty` + assert_no_sorry + assert_pure_kernel, inserted right after the structure (lines 133-172). Added `import PhysProof.Util.AssertPureKernel`.
- Build PhysProof.Foundations.ComputableAnalysis.NeuralApproximation: GREEN twice (8298 jobs, 0 error lines); flexible-simp lint tightened to simp only.
- Census --summary re-run: CertifiedNeuralApprox row GONE (42 unwitnessed remain, none this file).
- Axioms (in situ, imported from built olean): [propext, Classical.choice, Quot.sound] for both decls.
- Diff written to NeuralApproximation.diff (58 lines, +40 in one file, uncommitted).

NEXT: nothing — unit complete.
