# One logical observable, three boundary representations

The same logical quantum observable can act through any two of three physical qutrits. The three physical matrices need not be equal: this proof distinguishes them on a state outside the code, while proving that they agree on every encoded input. It also proves the complementary obstruction: a single physical site can represent only a scalar logical observable.

This is a concrete operator version of the preceding erasure-recovery result. It connects the tensor's finite-field coordinates to a noncommutative logical algebra and makes the role of the code subspace explicit. The result is a finite quantum-code theorem; it supplies a local ingredient for tensor-network reconstruction without claiming a general network or a continuum spacetime duality.

## Actual matrices, actual support

The predecessor's normalized encoder is `V|a⟩ = (1/√3)∑b|b,a+b,a+2b⟩`, with all labels in `ZMod 3`. The three reversible pair decoders identify each surviving pair with a logical qutrit and an auxiliary qutrit. `pairOperator k A` applies `A ⊗ I₃` in those coordinates and returns to the physical pair. `reconstruct k A` tensors that actual pair operator with the identity on the erased site. No correctability assumption enters the construction.

The combined decoder coordinates expose the encoder entry as `δ(logical,a) δ(erased,aux)/√3`. Summing the actual matrix product proves `Rₖ(A)V = VA`. Isometry then gives `V†Rₖ(A)V = A`. The representatives preserve multiplication, addition, complex scaling, adjoints and identity on the full physical carrier. Hermitian logical observables therefore yield Hermitian physical observables. Each representative commutes on the full carrier with every operator on its complementary erased site.

For an arbitrary single-site matrix `B`, direct finite summation gives `V†BₖV = tr(B)/3 · I₃`. If such a matrix implements `A` through the encoder, `A` must be this scalar. The proof is about the entire logical matrix, including coherences, rather than only expectation values on a chosen basis.

## Controls that expose the mechanism

The source defines the Hermitian transition observable `X = |0⟩⟨1| + |1⟩⟨0|` and population observable `Z = diag(1,-1,0)`. These are concrete observables, not the usual qutrit Weyl unitaries. Their logical products have opposite `(0,1)` entries, so they do not commute. `pair_noncommuting_on_code` proves that this noncommutation remains visible after representing `X` and `Z` on any two selected surviving pairs. No single-site matrix can implement `X`, because its nonzero off-diagonal entry contradicts scalar compression.

For any logical `A`, all differences `Rₖ(A)-Rₗ(A)` annihilate the encoder. For `Z`, the three physical matrices are nevertheless pairwise distinct: their diagonal entries at the same physical label `(0,0,1)` are exactly `0`, `-1`, and `1`. `off_code_encoder_zero` proves that this basis vector is orthogonal to every encoder column, so the distinction lies outside the code as claimed.

Finally, `compressed_commutator_single` proves `V†[Rₖ(A),Bₗ]V = 0` for every pair choice `k`, single site `l`, and both arbitrary matrices. This is explicitly a statement about compressed matrix elements. The stronger full-carrier commutation theorem applies when the single site is the complement of the represented pair. Confusing these two statements would hide the mathematical reason redundant reconstruction is possible.

The established quantum-code context is [Harlow, arXiv:1607.03901v2, §2 and Theorem 3.1(2–3)](https://arxiv.org/pdf/1607.03901): logical reconstruction on a surviving subsystem accompanies scalar compression on its erased complement. The local use of an isometry to move operators through a tensor is described in [Pastawski et al., arXiv:1503.06237v2, §5.3](https://arxiv.org/html/1503.06237v2). The contribution here is the explicit formal realization and its positive and negative controls, not a claim to a new quantum code or a proof of those papers' general constructions.

## Validation and boundary

The final unchanged-wrapper build passed **8,318 jobs** in **8.808 seconds**, with private reflink-seeded cache, actual CPU affinity `18,19`, `LEAN_NUM_THREADS=2` and `LAKE_NO_EMIT=1`. All **33 named declarations** have strict `assert_pure_kernel` guards. **Ten complete printed closures** contain only `propext`, `Classical.choice` and `Quot.sound`. The source has no warnings, errors, admissions or trust/resource-option changes. All seven complete attempted sources, raw logs and terminal receipts are retained, including failed simplification and control-proof attempts. Eleven scoped honesty scanners report no findings; their scope and external-symbol limits remain in the retained output.

Dependency replay contains **86 inherited warnings**, including **19 admitted declarations**, and **five cached native-compiler panic lines** from QuantumInfo CPTP. These are retained and do not appear in the inspected closures of the new declarations. This is an incremental targeted wrapper build, not whole-import purity, a clean native-code build, an external-kernel replay or a full repository build.

The exact predecessor is signed submitted erasure-code commit `6274849ca9d43f56f659777484fb5dd2095bf9a1`. All **2,662 initial tracked Lean/configuration files** match both the initial snapshot and that exact commit. The owned change is only `ThreeQutritOperatorReconstruction.lean` and this task's evidence directory. Original interfaces and axioms remain unchanged; no axiom retirement is claimed. No coordinator session was borrowed. Independent review precedes signed worker submission; canonical integration and publication belong to the named integrator.
