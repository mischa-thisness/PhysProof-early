# Formalizing Foundational Physics in Computational Type Theory: Toward a Tractable, Constructive "It from Bit"

**Generated:** 2026-03-18
**Report ID:** `itfrombit01`
**Source:** [Edison Scientific Trajectory](https://platform.edisonscientific.com/trajectories/c0d3c492-adf8-4f40-a758-920f808735af)
**Research directive:** Survey of programs formalizing foundational physics in computational type theory, connecting Wheeler's "it from bit" to constructive proof systems and PhysProof's Lean4 formalization.

## Executive Summary

This report synthesizes the major research programs attempting to formalize foundational physics using computational type theory, constructive mathematics, and explicitly computational models. The central thesis -- Wheeler's "it from bit" doctrine that physical reality derives from binary informational acts -- has evolved from a philosophical stance into multiple concrete mathematical programs. Cohesive homotopy type theory (Schreiber, Shulman) provides a synthetic language for gauge fields, differential cohomology, and prequantum geometry. Linear HoTT extends this to non-perturbative quantization. Topological quantum gates have been certified in cubical Agda (Myers, Sati, Schreiber). Meanwhile, a fundamental tension persists: the spectral theorem for unbounded self-adjoint operators -- central to quantum mechanics and to PhysProof's formalization -- is not constructively demonstrable (Hellman 1993), posing the deepest challenge to any constructive "it from bit" program.

## Source Context

### Research Direction

Wheeler's "it from bit" proposes that every physical entity derives from binary, apparatus-elicited informational answers. The question for PhysProof is: can this vision be given formal, machine-checked precision in a proof assistant? And what are the fundamental mathematical obstacles?

## 1. Wheeler's "It from Bit" and the Computational Turn

Wheeler's formulation identifies the fundamental event as "an elementary device-intermediated act of posing a yes-no physical question and eliciting an answer," producing an "unsplitable bit of information" [wheeler2018informationphysicsquantum]. This implies that standard quantum wavefunctions and probability functionals are continuum idealizations that "conceal the information-theoretic source" from which they stem. Wheeler's delayed-choice experiments illustrate that the observer's measurement choices play a constitutive role in producing physical reality, leading to his slogans of "observer-participancy" and "law without law" [aguirre2015itfrombit, stoica2015thetaoof].

Modern developments seek to make this precise:
- **D'Ariano** explores whether quantum fields are essentially large quantum computations -- "the quantum field... is like a giant quantum computer" -- so that spacetime and Lorentz structure emerge from the causal network of events [dariano2010physicsasquantum].
- **Feldmann** proposes an explicit Bayesian, information-theoretic reconstruction in which the universe is "a gigantic memory" characterized by its storage capacity and entropy [feldmann2020itfrom].

## 2. Computational Type Theory as a Foundation for Physics

### 2.1 The Curry-Howard-Voevodsky Paradigm

The Curry-Howard correspondence identifies propositions with types and proofs with programs. In constructive type theory, existence claims must be backed by actual constructions (algorithms), aligning mathematical existence with physical realizability. This is what makes type theory a natural candidate for formalizing "it from bit": proofs of physical propositions correspond to computational witnesses, and the identity type directly models gauge equivalence [schreiber2014quantizationvialinear].

Homotopy type theory (HoTT) extends this by interpreting types as homotopy types (infinity-groupoids) and identity types as path spaces. The univalence axiom identifies equivalent types, encoding structural invariance. In physics, gauge-equivalent configurations are identified at the foundational level: "Constructive identity types <-> Gauge principle," producing towers of equivalences (gauge, gauge-of-gauge, etc.) naturally encoded as homotopy types [schreiber2014quantizationvialinear].

### 2.2 Cohesive Homotopy Type Theory for Gauge Field Theory

The most developed program is Schreiber and Shulman's cohesive homotopy type theory. By extending HoTT with an adjoint triple of homotopy (co-)modalities (Pi -| flat -| sharp), this framework equips types with cohesive (topological/smooth/supergeometric) structure alongside their higher homotopy structure [schreiber2014quantumgaugefield]. Interpreting type theory internally in categories of smooth spaces yields a synthetic differential geometry perspective.

Key results:
- Gauge fields are represented as cocycles in sheaf hyper-cohomology, with gauge transformations as coboundaries [schreiber2014quantumgaugefield]
- The BRST complex arises naturally: degree-n BRST cohomology corresponds to the nth homotopy group of cohesive types
- The formalism directly encodes differential cohomology, Maurer-Cartan forms, connections, and higher moduli stacks
- Action functionals such as generalized Chern-Simons theories emerge with geometric prequantization
- The modal axioms induce a synthetic formalization of Einstein-Cartan higher gauge prequantum field theory [schreiber2016modernphysicsformalized]
- Parts have been formalized in Coq [schreiber2014quantumgaugefield]

### 2.3 Linear Homotopy Type Theory for Quantization

Schreiber's program extends to quantization through linear homotopy type theory, with semantics in stable infinity-categories of bundles of generalized cohomology theories. This provides "a process of non-perturbative cohomological quantization of local pre-quantum field theory" [schreiber2014quantizationvialinear]. The path integral is identified with a linear homotopy-theoretic refinement of the existential quantifier. Quantum anomalies are obstructions to defining global action functionals on moduli stacks, naturally expressed in twisted differential generalized cohomology [schreiber2014quantizationvialinear].

### 2.4 Topological Quantum Gates in HoTT and Cubical Agda

The most concrete realization: Myers, Sati, and Schreiber encode topological quantum gates -- operating by anyon defect braiding in topologically ordered materials -- in parameterized point-set topology, with "a surprisingly slick formulation" in "modern homotopically typed programming languages, such as cubical Agda" [myers2024topologicalquantumgates]. The su(2)_k monodromy braid representations from Knizhnik-Zamolodchikov connections are encoded as homotopy data types and proven correct within HoTT. Cubical Agda provides computational univalence, enabling executable and certified HoTT developments where programs and proofs coincide.

## 3. Pregeometry, Formal Language, and Constructivist Foundations

Arsiwalla, Elshatlawy, and Rickles argue that pregeometry should be understood as symbolic/linguistic structures lacking pre-assigned geometric attributes, where spatial and algebraic features arise as "derived, compositional routines in a formal language" [arsiwalla2023pregeometryformallanguage]. Every topos carries an internal formal language; languages admissible in toposes are typed and express intuitionistic logic; HoTT extends this to homotopy n-types up to infinity-types.

Many algebraic quantum-gravity structures -- spin networks, causal sets, group field theories, simplicial methods, C*-algebras, tensor networks, matrix models -- can potentially be expressed within the internal formal language of an appropriate higher topos [arsiwalla2023pregeometryformallanguage].

## 4. Digital Physics and the Wolfram Model

Zuse's early proposal conceived the universe as a cellular automaton [zuse1982thecomputinguniverse]. The Wolfram model modernizes this using hypergraph rewriting systems: space is a discrete hypergraph, physical laws are local update rules, and causal structure is a DAG [gorard2020somerelativisticand]. Non-confluent evolution produces multiway systems analogous to linear superposition; Knuth-Bendix completion collapses branches analogously to decoherence [gorard2020somequantummechanical].

Gorard proves that in the continuum limit, the geometry of the multiway evolution graph converges to complex projective Hilbert space with the Fubini-Study metric, and derives analogs of the Einstein field equations, the path integral, and the discrete Schrodinger equation [gorard2020somequantummechanical].

Arsiwalla et al. connect multiway rewriting systems to higher homotopy theory, reporting "an algorithmic construction of higher homotopies on non-deterministic rewriting systems" [arsiwalla2023pregeometryformallanguage].

## 5. The Central Challenge: Constructive Mathematics and the Continuum

### The Spectral Theorem Problem

**This section is directly relevant to PhysProof's formalization program.**

Hellman has shown that key results -- most notably the full spectral theorem for unbounded self-adjoint operators -- are not constructively demonstrable, and that unbounded operators may not even be "legitimately recognizable" from a strict constructivist standpoint [hellman1993constructivemathematicsand]. Most physically relevant operators (position, momentum, Hamiltonians, creation/annihilation) are unbounded [hellman1993constructivemathematicsand].

Myrvold demonstrates that while bounded, effectively determined linear operators preserve computability, unbounded operators can take computable inputs to non-computable outputs [myrvold1995computabilityinquantum]. The spectral theorem as used in physics is not constructively valid because spectral measures can produce probability functions discontinuous at eigenvalues [myrvold1995computabilityinquantum].

**Positive results exist for restricted domains:** Neumann, Pape, and Streicher prove the spectral theorem constructively for *bounded* self-adjoint operators using Daniell-Stone integrals and realizability/topos models [neumann2018computabilityinbasic]. Extension to unbounded operators remains open, with the Cayley transform conjectured as a pathway [neumann2018computabilityinbasic].

### Implications for PhysProof

PhysProof's `Analysis/UnboundedOperator/SpectralTheorem.lean` formalizes the spectral theorem for unbounded self-adjoint operators -- currently with `sorry`. This result sits at the exact boundary of what constructive mathematics can reach. Three possible resolutions:

1. **Synthetic/higher-categorical approaches** (cohesive HoTT) that bypass the classical continuum rather than constructivize it
2. **Discretization at the foundational level** (Wolfram model, lattice gauge theory -- PhysProof's `MassGapFromLattice` strategy)
3. **Novel algebraic reformulations** avoiding unbounded operators entirely

PhysProof's dual-strategy approach (lattice path via `MassGapFromLattice.lean` + Euclidean path via `MassGapFromOS.lean`) is well-positioned: the lattice approach sidesteps unbounded-operator issues via finite-dimensional approximation.

## 6. Comparative Overview of Approaches

| Approach | Key Contributors | Formalism | Tractability |
|----------|-----------------|-----------|-------------|
| **Cohesive HoTT for gauge theory** | Schreiber, Shulman | HoTT + cohesive modalities; partial Coq | High conceptual power, moderate tractability |
| **Linear HoTT for quantization** | Schreiber | Linear/stable infinity-categories | Research program, not yet deployed |
| **Topological quantum gates** | Myers, Sati, Schreiber | HoTT in cubical Agda | **High tractability** for narrow domain |
| **Pregeometry as formal language** | Arsiwalla, Elshatlawy, Rickles | Higher toposes, HoTT, rewriting | Architectural/proposal-level |
| **Wolfram Model** | Wolfram, Gorard | Hypergraph rewriting, multiway systems | Computationally explicit, physically controversial |
| **Constructive QM** | Hellman, Bridges, Neumann, Streicher, Myrvold | Constructive analysis, realizability | Feasible for bounded; unbounded remains open |
| **Wheeler's "it from bit"** | Wheeler, D'Ariano, Feldmann | Information-theoretic reconstruction | Foundationally fertile, not mechanized |
| **Digital physics** | Zuse | Cellular automata | Easy to compute, incomplete physics |

## 7. Connections to PhysProof

- **Spectral theorem formalization**: PhysProof's sorry'd spectral theorem is at the exact boundary identified by Hellman (1993) as non-constructive. The bounded case is constructively provable; PhysProof needs the unbounded case.
- **Gauge field formalization**: PhysProof's `Geometry/FiberBundle/` modules formalize principal bundles, connections, curvature -- the same structures that cohesive HoTT treats synthetically. PhysProof's approach is analytic (Mathlib-based) rather than synthetic.
- **Lattice strategy**: PhysProof's `MassGapFromLattice.lean` aligns with the constructive/discrete approach, avoiding unbounded-operator issues through finite-dimensional Wilson lattice actions.
- **It from Bit bridge**: PhysProof's `Foundations/ItFromBit/` module directly formalizes Wheeler's thesis computationally -- Brainfuck programs that detect spectral gaps, proven Turing-complete.
- **Wightman axioms**: PhysProof's axiomatization (`Physics/QFT/Axioms/WightmanAxioms.lean`) is a classical, non-constructive formalization that would need significant reworking for a constructive "it from bit" foundation.

## 8. Synthesis and Outlook

The pursuit of a tractable, constructive "it from bit" is converging from multiple directions. Type-theoretic approaches provide formal languages where gauge fields, differential cohomology, prequantum geometry, and quantization can be expressed synthetically. Discrete computational approaches provide evidence that physical-like structures emerge from purely computational dynamics. The connection between multiway rewriting and higher homotopy theory suggests these may be different views of the same formal architecture.

The principal remaining challenges are:
1. **Non-constructive unbounded-operator analysis** central to quantum theory
2. **Gap between mathematical expressiveness and practical tractability** for working physics
3. **Rigorous continuum limits** connecting discrete models to phenomenology

The topological quantum gates program demonstrates that certified, machine-checked formalizations of meaningful physics in HoTT are achievable for well-scoped domains -- a proof of concept that a computationally grounded "it from bit" is within reach.

## Recommended Reading

Ranked by relevance to PhysProof:

1. **Constructive mathematics and quantum mechanics: Unbounded operators and the spectral theorem** -- Hellman (1993) -- Directly addresses PhysProof's central sorry
2. **Topological Quantum Gates in Homotopy Type Theory** -- Myers, Sati, Schreiber (2024) -- Closest existing work to machine-verified physics in type theory
3. **Quantum Gauge Field Theory in Cohesive Homotopy Type Theory** -- Schreiber, Shulman (2014) -- Framework for the gauge field formalization PhysProof is building
4. **Pregeometry, Formal Language and Constructivist Foundations of Physics** -- Arsiwalla et al. (2023) -- Meta-framework connecting all approaches
5. **Some Quantum Mechanical Properties of the Wolfram Model** -- Gorard (2020) -- Constructive/discrete approach to quantum structure
6. **Computability in Basic Quantum Mechanics** -- Neumann, Pape, Streicher (2018) -- Constructive spectral theorem for bounded operators
7. **Quantization via Linear homotopy types** -- Schreiber (2014) -- Non-perturbative quantization in type theory

## Report Methodology

This report was compiled from an Edison Scientific research trajectory analyzing 20+ primary sources across computational type theory, constructive mathematics, digital physics, and quantum foundations. Sources were cross-referenced with PhysProof's current formalization state to identify direct connections and blockers.

**Papers analyzed:** 22
**Report generated:** 2026-03-18
