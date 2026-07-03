# Session 028 — 2026-03-16

## Goal
Batch resolve 9 easy/trivial sorrys across condensed matter and lattice gauge theory files. Fix tooling bugs in start-session.sh, end-session.sh, and next-target.py.

## What we proved
- `BravaisLattice.position` — lattice site position as `∑ i, (n i : ℝ) • L.basis i`
- `hasIndirectBandGap` — indirect band gap as `0 < Δ ∧ ∀ k₁ k₂, E_{n+1}(k₁) - E_n(k₂) ≥ Δ`
- `sshModel` — SSH model with alternating hoppings t1/t2 and full hermiticity proof via `propext Or.comm` + `Nat.min_comm` + `Complex.conj_ofReal`
- `TightBindingHamiltonian.matrix_isHermitian` — via `star_add`, `H.hermitian`, `by_cases` on diagonal, `if_neg` for off-diagonal
- `TightBindingHamiltonian.toCLM` — `Matrix.toEuclideanLin` + `continuous_of_finiteDimensional`
- `TightBindingHamiltonian.toUnboundedOperator` — `UnboundedOperator.ofContinuousLinearMap H.toCLM`
- `plaquetteVariable` — product of 4 link variables U_{x,μ} · U_{x+μ̂,ν} · U_{x+ν̂,μ}⁻¹ · U_{x,ν}⁻¹ with lattice shift helper
- `wilsonLoop` — `tr (loop.foldl (· * config ·) 1)`

## What we advanced but didn't complete
- `wilsonAction_gauge_invariant` — fixed the type-position sorry in the hypothesis (replaced `sorry : Fin L → Fin d → ℤ` with the actual shifted site function), but body proof remains sorry'd because `wilsonAction` itself is still sorry'd

## Formalization insights
Here's something that would surprise most people: proving that a matrix is "Hermitian" (symmetric under conjugate-transpose) is genuinely tricky in a proof assistant — even though physicists do it on napkins.

The SSH model is a 1D chain of atoms with alternating bond strengths: strong-weak-strong-weak. Its Hamiltonian is a matrix where `H[i][j] = t1` if atoms i,j share a strong bond, `t2` for a weak bond, and `0` otherwise. Dead simple, right?

But to prove `H = H*` (Hermitian), you need to show that the pattern of bonds is symmetric: if there's a strong bond from atom 3 to atom 4, there's also one from 4 to 3. The bond type depends on `min(i,j) mod 2` — whether the smaller-numbered atom sits at an even or odd position. And `min(i,j) = min(j,i)` is literally the statement that "it doesn't matter which direction you look at a bond from."

The proof came down to two facts: `Or.comm` (the logical tautology "A or B iff B or A" — adjacency is symmetric) and `Nat.min_comm` (minimum is commutative — bond type doesn't depend on direction). Two commutativity lemmas, one from logic, one from arithmetic, combining to prove a fact about quantum mechanics. Math is all one thing.

## In plain language
Picture a beaded necklace where the beads are joined by alternating thick and thin threads (thick-thin-thick-thin) — that's the SSH chain of atoms with strong and weak bonds. To prove the necklace is balanced (the physicist's word is Hermitian), you only need to notice that the thread between bead 3 and bead 4 is the very same thread whether you call it '3-to-4' or '4-to-3' — a knot doesn't care which end you started tying from. This session pinned down plain, checkable recipes for a handful of such objects: where each bead sits (add up the basis steps), the necklace's alternating bond pattern, and — on the grid side — walking a test marker once around a closed loop of a wire mesh, multiplying the little turn-instruction on each wire segment together, and reading off one summary number (the Wilson loop).
Analogy confidence: 80/100

## How this connects to the mass gap
The SSH model is the simplest system with a spectral gap — a "band gap" between its valence and conduction energy bands. When the two hopping amplitudes t1 and t2 differ, the gap is exactly `2|t1 - t2|`. This band gap IS a mass gap: it's the same `HasMassGap` predicate applied to the tight-binding Hamiltonian wrapped as an `UnboundedOperator`.

Today we built the full pipeline: `sshModel` → `toMatrix` → `toCLM` → `toUnboundedOperator`. A 2N-site crystal chain now lives in the same type-theoretic universe as the Yang-Mills Hamiltonian. The spectral gap framework doesn't care whether your operator acts on a 4-dimensional vector space or an infinite-dimensional Fock space — `HasMassGap` is `HasMassGap`.

The Wilson loop we defined (`wilsonLoop`) does the same thing from the gauge theory side: it computes the trace of a path-ordered product of group elements around a closed loop on a lattice. When `⟨W(C)⟩ ~ exp(-σ · Area(C))`, that's confinement — and confinement implies a mass gap. Two roads to the same destination.

## It from Bit
The Wilson loop is pure information theory wearing a physics costume. Given a gauge configuration (a database of group elements assigned to edges), the Wilson loop is a query: "what happens to a test charge transported around this closed path?" The answer is a single group element — and its trace is a single complex number.

Confinement — the mass gap in QCD — reduces to a statistical question about these numbers: does the average shrink exponentially with the area of the loop? The entire Yang-Mills mass gap problem can be restated as: for large random loops on a lattice with group-valued edge weights drawn from the Wilson measure, does the expected trace decay exponentially?

A million-dollar question about the universe, encoded as a statistics problem about random matrices on a graph. It from Bit.

## Files modified
- `PhysProof/Physics/CondensedMatter/CrystalLattice.lean` — filled `position`
- `PhysProof/Physics/CondensedMatter/BlochTheory.lean` — filled `hasIndirectBandGap`
- `PhysProof/Physics/CondensedMatter/TightBinding.lean` — filled `sshModel`, `matrix_isHermitian`, `toCLM`, `toUnboundedOperator`; added `import Mathlib.Analysis.CStarAlgebra.Matrix`
- `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean` — filled `plaquetteVariable`, `wilsonLoop`; fixed type-position sorry in `wilsonAction_gauge_invariant`
- `scripts/end-session.sh` — git commit errors no longer swallowed
- `scripts/start-session.sh` — sorry-scan stderr to file; hardcoded audit replaced with dynamic generation; added batch targets table
- `scripts/next-target.py` — +5 scoring bonus for definition/structure/class/instance sorrys

## Sorry status changes
- `BravaisLattice.position` open → done
- `hasIndirectBandGap` open → done
- `sshModel` open → done
- `matrix_isHermitian` open → done
- `toCLM` open → done
- `toUnboundedOperator` open → done
- `plaquetteVariable` open → done
- `wilsonLoop` open → done
- `wilsonAction_gauge_invariant` type-position sorry fixed (body still open)
- Net: 186 → 178 open, 71 → 79 done

## What worked / what didn't
- **Worked:** `propext Or.comm` + `Nat.min_comm` to unify branching structure in `sshModel` hermiticity — after `simp only` with these, `split_ifs <;> simp` closes all goals.
- **Worked:** `by_cases` + `if_neg` + `Ne.symm` for `matrix_isHermitian` — cleaner than `split_ifs` which produces awkwardly-named hypotheses.
- **Didn't work:** `Matrix.toEuclideanCLM H.toMatrix` — `StarAlgEquiv` coercion didn't fire without explicit type arguments. Used `toEuclideanLin` + `continuous_of_finiteDimensional` instead.
- **Didn't work:** `split_ifs with h1 h2` for 4-way case split — hypothesis naming was unpredictable.

## What should happen next
1. Fill `wilsonAction` (medium) — unblocks `wilsonAction_gauge_invariant` body proof
2. Continue batch easy sorrys: `maxwellAction` (trivial), `creation`/`annihilation` in FockSpace (trivial)
3. Begin PVMBridge `boundedTransform` using Mathlib's `CFC.rpow` (critical path)
4. Unify dual `hasMassGap` definitions (eigenvalue-based → spectral/PVM-based)
