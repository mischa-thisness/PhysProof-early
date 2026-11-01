# One qutrit reveals nothing; two recover everything

The same encoded quantum state looks like uniform noise in each of its three individual shares, yet any two shares recover the entire input and its entanglement with an external reference. This checkpoint proves both facts for an explicit encoder built from the project's four-qutrit perfect tensor. It also proves that no function can recover arbitrary inputs from a single share. Information is accessible through correlations between shares even though every individual share has the same density matrix for every input.

The construction makes a small piece of the project's information-to-geometry direction executable in Lean: a tensor with maximal bipartite entanglement becomes a redundant representation of a logical quantum degree of freedom. This is a finite quantum-code theorem. A spacetime interpretation, an arbitrary tensor network and the original opaque HaPPY specification remain separate obligations.

## The construction that earns the result

All labels lie in `ZMod 3`. The actual matrix `encoder`, obtained by multiplying the one-to-three flattening of the predecessor tensor by `sqrt 3`, sends

\[
|a\rangle\longmapsto\frac1{\sqrt3}\sum_{b=0}^2|b,a+b,a+2b\rangle.
\]

`encoder_isometry` proves `V†V = I`. The mixed-state implementation appends an actual normalized pure ancillary pair and applies the reversible map `(a,b,z) ↦ (b,a+b,a+2b+z)`. `encode_eq_matrix` identifies its density matrix with `V ρ V†`; positivity and trace normalization come from those actual state operations.

After an erasure, the surviving pair has a different coordinate system. The decoders use the erased site's value as their auxiliary output:

| Erased site | Surviving pair | Recovered logical and auxiliary labels |
|---|---|---|
| First | `(c,e)` | `(2c−e,e−c)` |
| Second | `(b,e)` | `(e−2b,e−b)` |
| Third | `(b,c)` | `(c−b,c+b)` |

The source's `decoder` equivalences run in the reverse direction because `MState.relabel` maps new labels to old labels. Each inverse is earned by finite kernel computation. The density-matrix proof then sums the actual erased coordinate and obtains

\[
\rho_{a,a'}\,\delta_{t,t'}/3.
\]

Thus `decoded_eq_prod` gives the full state `ρ ⊗ I₃/3`, and tracing out the auxiliary qutrit gives `recover_erasure`. The same coordinate maps act only on the encoded subsystem when an arbitrary finite reference is present. `decodedReference_eq_prod` proves the joint factorization `τ ⊗ I₃/3` for every joint density matrix `τ`, so `recoverReference_erasure` preserves arbitrary reference correlations, including entanglement. There is no premise assuming correctability.

## The controls make the content visible

`single_share_uniform` computes the complementary partial trace: each single physical output equals `I₃/3` for every input. `no_single_share_decoder` applies a proposed universal decoder to two distinct basis-state inputs. Its input would be identical in both cases, but its required outputs differ. This rules out every function with the advertised recovery property, without requiring an auxiliary assumption about physical implementability.

`recovered_bell_coherence` tests the reference theorem on the actual maximally entangled qutrit ket. The joint density entry between `(0,0)` and `(1,1)` is exactly `1/3` after every erasure and recovery. `independent_noise_no_coherence` proves that the same entry of two independent uniform states is zero. Recovering the individual marginals alone would miss this distinction. Two inline examples instantiate ordinary recovery and the Bell-coherence check.

The quantum code is established mathematics. The corresponding three-qutrit code is displayed in [Pastawski, Yoshida, Harlow and Preskill, Appendix A.2](https://arxiv.org/html/1503.06237v2). Our coordinates match that display after negating the third physical label: `(b,a+b,−a−2b) = (b,b+a,b+2a)` in `ZMod 3`. This coordinate comparison was checked independently; it is a mathematical comparison, not a separately exported Lean equivalence theorem. The contribution here is the concrete formal connection from the previously proved tensor to mixed-state and reference-preserving recovery, plus the complementary secrecy and impossibility results.

## Validation and exact boundary

The final unchanged-wrapper build passed **8,317 jobs** in the private cache with actual CPU affinity `16,17`, `LEAN_NUM_THREADS=2` and `LAKE_NO_EMIT=1`. All **34 named declarations** have strict `assert_pure_kernel` guards. **Ten printed closures** contain only `propext`, `Classical.choice` and `Quot.sound`. There are no new source diagnostics or trust/resource-option changes. Eleven scoped honesty scans found no findings. All eleven complete attempted sources, raw logs and terminal receipts are retained, including the failures.

The dependency replay reports 86 inherited warnings, including 19 admitted declarations, and five cached native-compiler panic lines from QuantumInfo CPTP. Those diagnostics are retained and do not occur in any new theorem's inspected closure. This is an incremental targeted wrapper build; it is not an independent clean build, external-kernel replay, or claim of whole-import purity.

The exact predecessor is signed submitted commit `1febc388aaad98ae5e5099ca52bc7dd030b1e9a1`. All 2,661 initial tracked Lean/configuration inputs match both that commit and their initial bytes. The owned change is the new `ThreeQutritErasureCode.lean` leaf and this task's evidence directory. No original signature or axiom changes. Original TensorNetwork assumptions, arbitrary-network recovery, operator pushing and general HaPPY reconstruction remain open.

Worker author: Codex. No coordinator session was borrowed. This package is prepared for independent review and signed worker submission; canonical integration and publication belong to the named integrator.
