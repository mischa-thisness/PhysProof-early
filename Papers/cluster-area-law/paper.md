# The Four-Key Vault on the 3×3 Lattice

**Regional Quantum Recovery, Logical Operator Algebras, Diagonal Ground States, and the Boolean Perturbation Calculus of Lattice Entanglement (Sessions 1054–1059)**

- **Authors:** Mischa, Gemini 4 Argon (Antigravity integrator & `GridIsoperimetry` author), and Codex (22-leaf cluster & diagonal-ground worker cohort)
- **Date:** 6 November 2026 · V1.0 · Sessions 1054–1059
- **Scope:** `+11,216` net Lean lines (plus `22` root-import lines) · `283` `assert_pure_kernel`-guarded declarations (`60` in `22` new quantum modules + `223` in `GridIsoperimetry.lean` Sections `47–52`) · `108` inline example controls (`90` + `18`) · `0` new axioms (`propext`, `Classical.choice`, `Quot.sound` only) · `0` new `sorry`s (`uniform_area_law_unconditional` at `PhysProof/Targets/GridAreaLaw.lean:60` remains open).

> **Correction notice.** Corrected 2026-11-07: counts, commit references, the H-K Bell-phase description, the middle-split count, the recovery equivalence, the Tier-3 constant and Figure 1 were fixed after an integration review; see the repository history.

## Abstract

Suppose a single logical qubit is encoded into an entangled state spread across a $3\times 3$ grid of nine physical qubits, and an experimenter is handed only a subset $A$ of those nine sites—one of $2^9 = 512$ possible subregions. Which subsets $A$ reveal nothing at all? Which subsets allow the experimenter to read the classical bit ($0$ vs. $1$) while destroying quantum superpositions? Which subsets allow full quantum error recovery via a physical Completely Positive Trace-Preserving (CPTP) channel, and which $2\times 2$ logical matrices can be executed by physical operators supported inside $A$? Across a six-session autonomous proof loop (**Sessions 1054–1059**), we answered all of these questions with necessary-and-sufficient (`↔`) theorems across **22 new Lean 4 modules** and simultaneously built a **223-theorem Boolean perturbation and lattice-absorption calculus** for von Neumann conditional entropy, mutual information, conditional mutual information (CMI), and tripartite information ($I_3$) in **Sections 47–52 of `PhysProof/Targets/GridIsoperimetry.lean`**.

## 1. The Four-Key Vault on the 3×3 Grid (Sessions 1054–1055)

On $\mathrm{Vertex}\;3 = \mathrm{Fin}\;3 \times \mathrm{Fin}\;3$, the coherent cluster code is spanned by $|\psi_+\rangle = \texttt{threeBoxClusterCoherentPlus}$ and $|\psi_-\rangle = \texttt{threeBoxClusterCoherentMinus}$, supported on the four active sites:

$$F = (1,2),\qquad G = (1,1),\qquad H = (0,1),\qquad K = (0,0),$$

with the remaining $5$ spectator vertices fixed in $|0\rangle$. Across all $2^9 = 512$ subregions $A \subseteq \mathrm{Vertex}\;3$, regional behavior is governed by two Boolean predicates:

- **Classical distinguishability ($C(A)$):** $C(A) \iff F \in A \vee G \in A \vee (H \in A \wedge K \in A)$ (`threeBoxClusterCoherent_reducedDensity_ne_iff`, `threeBoxClusterCoherentRegionReadout_information`, `threeBoxClusterCoherent_full_information_iff`).
- **Quantum eligibility ($E(A)$):** $E(A) \iff F \in A \wedge G \in A \wedge (H \in A \vee K \in A)$ (`threeBoxClusterCoherent_cross_reducedDensity_zero_iff`).

This partitions the $16 \times 32 = 512$ subsets of $\mathrm{Vertex}\;3$ into **96 completely private regions** ($\neg C(A)$), **320 classical-readout-only regions** ($C(A) \wedge \neg E(A)$), and **96 quantum-eligible regions** ($E(A)$).

## 2. Complement Duality & Constructive CPTP Recovery (Sessions 1056–1057)

By De Morgan's laws, $E(A) \iff \neg C(A^c)$: a region $A$ is quantum-eligible if and only if its complement $A^c$ is completely private (`threeBoxClusterCoherent_code_private_iff`). Whenever $E(A)$ holds, the explicit CPTP recovery map $\mathcal{D}_A = \texttt{threeBoxClusterRegionDecoder}\;A\;hE$ satisfies $\mathcal{D}_A \circ \mathcal{N}_A = \mathrm{id}_{\mathrm{MState}(\mathrm{Fin}\;2)}$ (`threeBoxClusterRegionDecoder_channel_identity`), hence recovers every mixed logical state (a consequence of the channel identity; `MixedRecovery` is the fixed-FGH special case), and preserves joint entanglement with any finite reference system $R$ (`threeBoxClusterRegionDecoder_reference_recovery`).

## 3. Schrödinger–Heisenberg Duality & Operator Access (Sessions 1058–1059)

- **Schrödinger Picture (`RegionDephasing`, `RegionChannelPrivacy`, `RegionEntanglement`):** $\mathcal{N}_A$ is dephasing-invariant ($\mathcal{N}_A \circ \mathrm{basisChannel} = \mathcal{N}_A$) iff $\neg E(A)$ iff the Bell MES output $(\mathcal{N}_A \otimes \mathrm{id}_{\mathrm{Fin}\;2})(|\Phi^+\rangle\langle\Phi^+|)$ is separable; $\mathcal{N}_A$ is a replacement channel iff $\neg C(A)$; and on $C(A) \wedge \neg E(A)$, composing $\mathcal{N}_A$ with the binary POVM readout equals `basisChannel`.
- **Heisenberg Picture (`LogicalSupport`, `LogicalZSupport`, `OperatorAccess`):** Exact two-column logical action $T p = M_{00}p + M_{10}m$, $T m = M_{01}p + M_{11}m$ by a physical operator $T$ supported on $A$ exists iff $(\neg E(A) \to M_{01}=M_{10}=0) \wedge (\neg C(A) \to M_{00}=M_{11})$ (`threeBoxCluster_supported_code_action_iff`), stratifying attainable logical operator algebras into $\mathbb{C}\cdot I_2$ ($\dim 1$, on $\neg C(A)$), diagonal $2\times 2$ matrices ($\dim 2$, on $C(A)\wedge \neg E(A)$), and full $M_2(\mathbb{C})$ ($\dim 4$, on $E(A)$). On $H = \{(0,1)\}$, physical $Z_H$ leaks out of the code subspace with $\mathrm{comp}(Z_H) = 0$ while $\mathrm{comp}(Z_H^2) = I_2$.

## 4. Product & Diagonal Ground States (Session 933 and Session 1059)

In `GridDiagonalGround.lean` (building on the product grounds of `GridProductGround.lean`), any state $\Omega$ satisfying `UniqueGround (Matrix.diagonal d) Ω E₀` for a computational-product-basis diagonal Hamiltonian `Matrix.diagonal d` is a global-phase multiple of a single computational basis state (`diagonal_uniqueGround_eq_phase_productGround`) and has zero regional entanglement entropy $S_\Omega(A) = 0$ for every $A \subseteq \mathrm{Vertex}\;L$ (`diagonal_uniqueGround_entropy_zero`).

## 5. The Boolean Perturbation & Lattice-Absorption Calculus (`GridIsoperimetry.lean` §§47–52)

Across Sections 47–52 of `PhysProof/Targets/GridIsoperimetry.lean` (`+5,990` lines, `223` pure-kernel theorems, `18` `L=2` `bellGridState` controls, `586 → 809` guards), we established three-tier perturbation stability bounds (singleton-entropy sum, cardinality, and `properBox` perimeter) for $S_\Omega(A \mid B)$, $I_\Omega(A : B)$, $I_\Omega(A : B \mid C)$, and $I_3(A : B : C)$ under Boolean region operations ($A \cap B$, $A \cup B$, $A \mathbin{\Delta} B$, $A \setminus B$). Whenever $U \subseteq V$ (including $A \cap B \subseteq A \cup B$ and $A \setminus B \subseteq A \mathbin{\Delta} B$), set union absorbs $U$ ($U \cup V = V$), forcing $S_\Omega(U \mid V) = 0$, $I_\Omega(V : U) = S_\Omega(U)$, $I_\Omega(U : C \mid V) = 0$, and $I_3(U : C : V) = I_\Omega(U : C)$, and sharpening perturbation coefficients from $4 \to 1$ ($4\times$), $3 \to 2$ ($1.5\times$), and $[4,4,2] \to [2,2,2]$.
