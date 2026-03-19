# PhysProof Research Synthesis

Deep research findings from 7 parallel agents, compiled 2026-03-18.

## Critical Discovery: Douglas et al. (arXiv:2603.15770)

The most important finding for PhysProof: **Michael Douglas, Sarah Hoback, Anna Mei,
and Ron Nissim have proved all 5 Osterwalder-Schrader axioms for the free massive
bosonic field in 4D Euclidean space in Lean 4 — sorry-free, axiom-free.**

- **Repository:** `mrdouglasny/OSforGFF` (32,000 lines, 0 sorrys, 0 axioms)
- **Dependencies:** `mrdouglasny/bochner` (Minlos' theorem, 8,300 lines, 0 sorrys)
- **Dependencies:** `mrdouglasny/gaussian-field` (nuclear Schwartz spaces, Gaussian measures)
- **License:** Apache 2.0 — we can import or study freely

**Implications for PhysProof:**
1. The OS/Euclidean approach is **proven viable in Lean 4** with current Mathlib
2. Their Schwartz space nuclearity (Hermite basis) could replace our SchwartzSpace.lean approach
3. Their Bochner/Minlos infrastructure is exactly what MassGapFromOS.lean needs
4. Their pipeline: covariance kernel → Minlos → GFF measure → OS axioms is a validated template

## Second Discovery: OS Reconstruction in Lean 4

**Repository:** `xiyin137/OSreconstruction` (72 sorrys remain, 4 axioms)

Contains a **sorry-free spectral theorem via Riesz-Markov-Kakutani** approach:
- `vNA/Spectral/SpectralTheoremViaRMK.lean` — fully proved!
- Alternative to our bounded transform approach
- Also has: Cayley transform, spectral projections, sigma-additivity of PVM
- Stone's theorem with 3 remaining sorrys (further along than PhysProof)
- Tomita-Takesaki modular theory, KMS states

## Recent Rigorous Results on Yang-Mills (2022-2026)

| Result | Authors | Year | What |
|--------|---------|------|------|
| Strong coupling mass gap | Shen-Zhu-Zhu | 2022 | Mass gap for infinite-volume lattice YM at strong coupling |
| Non-abelian scaling limit | Chatterjee | 2024 | First scaling limit of non-abelian lattice YM above 2D |
| Wilson's area law | Cao-Nissim-Sheffield | 2025 | Confinement in 't Hooft regime |
| Mass gap + infinite volume | Nissim | 2025 | Mass gap for U(N) lattice YM in 't Hooft regime |
| Generalized YM | Domurcukgul-Geng-Nguyen-Unsal | 2025 | Interpolation between self-dual and physical YM |

**Status:** The probabilistic approach has emerged as a major new direction since 2018. Rigorous
mass gap results now exist for lattice YM at strong coupling and in the 't Hooft regime. The
physically relevant weak-coupling regime remains open.

## Proof Strategy Recommendations (Updated)

### Priority 1: Bounded Transform → Spectral Theorem

The bounded transform Z_T = T(1+T²)^{-1/2} is confirmed as the cleanest approach:
- Avoids complex analysis (unlike Cayley transform)
- Reduces to bounded operator theory + CFC
- Reference: Budde & Landsman (arXiv:1508.06772)
- Alternative: study OSreconstruction's RMK approach

**Estimated: 600-1000 lines. Unblocks everything downstream.**

### Priority 2: Free Scalar Field Mass Gap

Now informed by Douglas et al.'s success:
- Their pipeline proves OS axioms for the free field
- We can adapt their approach for our ScalarField.lean
- The mass gap = m proof follows from Fock space structure:
  σ(H) = {0} ∪ [m, ∞)

### Priority 3: Finite Lattice Mass Gap (Perron-Frobenius)

Provable and genuinely known:
- Transfer matrix is compact positive on L²(G^edges)
- Perron-Frobenius gives simple leading eigenvalue
- Gap = -(1/a) log(λ₁/λ₀) > 0
- Reference: Seiler (1982), Osterwalder-Seiler (1978)

### Priority 4: OS Axiom Verification

Validated template from Douglas et al.:
1. Covariance kernel → momentum-space bounds
2. Characteristic functional on nuclear Schwartz space
3. Minlos' theorem → Gaussian measure
4. Verify each OS axiom (E0-E4)

### The Continuum Limit Remains Open

The hard step (lattice → continuum with uniform gap) is:
- **Not proved for any 4D gauge theory**
- Balaban's UV stability (1984-1989) covers the short-distance part
- The infrared problem (long distances, mass gap uniformity) needs new ideas
- This IS the Millennium Prize

## Formalization Landscape

### What Exists

| Project | System | What | Sorrys |
|---------|--------|------|--------|
| OSforGFF | Lean 4 | Free field OS axioms | 0 |
| OSreconstruction | Lean 4 | OS reconstruction, spectral theorem | 72 |
| PhysLean | Lean 4 | Particle physics phenomenology | many |
| PhysProof | Lean 4 | Yang-Mills mass gap statement + infrastructure | 138 |
| SQIR/QuantumLib | Coq | Quantum computing circuits | 0 |
| Isabelle AFP | Isabelle | Bounded operators, quantum computing | 0 |

### Gaps in All Systems

No proof assistant has:
- A complete interacting QFT in any dimension
- Yang-Mills formalization beyond PhysProof
- Full spectral theorem for unbounded operators (closest: OSreconstruction)
- C₀-semigroups / Hille-Yosida
- Haag-Kastler algebraic QFT

### PhysProof's Unique Position

PhysProof is the only project that:
1. Formally states the Yang-Mills mass gap problem
2. Provides two attack strategies (lattice + OS)
3. Has the "It from Bit" computational bridge
4. Has a comprehensive unbounded operator library
5. Connects classical YM → Wightman axioms → mass gap in one type system

## Key External References

### Must-Read Papers
- Douglas et al., arXiv:2603.15770 — "Formalization of QFT" (Lean 4 OS axioms)
- Budde & Landsman, arXiv:1508.06772 — Bounded transform approach
- Shen-Zhu-Zhu (2022) — Lattice YM mass gap at strong coupling
- Cao-Nissim-Sheffield (2025) — Wilson's area law
- Dedecker & Loreaux, arXiv:2501.15639 — CFC in Lean (Mathlib)

### Must-Study Repositories
- `mrdouglasny/OSforGFF` — import candidates for OS strategy
- `xiyin137/OSreconstruction` — spectral theorem alternative
- `mrdouglasny/bochner` — Minlos' theorem in Lean 4
- Mathlib PR #36520 — compact self-adjoint eigenspace exhaustion
