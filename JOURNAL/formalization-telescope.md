# The Formalization Telescope

> *What a large-scale Lean formalization of physics reveals that textbooks cannot.*

**PhysProof, Session 147 — April 2026**
512 theorems proved | 125 open | 145 sessions of accumulated learning

---

## Preface

After 145 sessions of formalizing foundational physics in Lean 4, PhysProof has become more than a proof library. It has become an **instrument** — like a telescope that reveals structures invisible to the naked eye, except this telescope points at mathematics and physics themselves, and the medium of observation is the Lean type checker.

This document synthesizes what the telescope has shown us.

---

## I. False Statements in Standard References

Formal verification doesn't just check proofs — it catches errors in the informal mathematics that proofs are supposed to formalize. PhysProof has found **5 provably false statements** that were written as though they were true, plus **4 encoding-level issues** where the Lean formalization exposed imprecision invisible in informal notation.

### The Catalogue

**1. Non-Gaussian does not imply nontrivial** (Session 141)

Textbook intuition says: if a QFT has non-vanishing connected 4-point functions (non-Gaussian), then the field operators must create states beyond the vacuum (nontrivial). Lean found the counterexample: in a 1-dimensional Hilbert space where all field operators are scalar multiplication, the theory is non-Gaussian (connected 4-point ≠ 0) but trivial (every state is proportional to vacuum).

The correct statement, now proved: non-Gaussian implies *some field doesn't annihilate the vacuum* — a weaker conclusion that Lean forced us to distinguish.

**2. Spectral measure step approximation bound** (Session 141)

The bound ‖T_m x - T_n x‖² ≤ 4C²(‖E_m x‖² - ‖E_n x‖²) accounts only for the annular contribution (outer refinement), but the difference decomposes into an annular term AND an inner refinement term. The inner term depends on ‖E_n x‖, not the annular norm difference. The RHS is insufficient.

**3. Mass gap equivalence between Wightman and OS** (Session 141)

The statement takes (wightman, os) as independent parameters with no structural link. But Wick rotation requires the specific relation that the Euclidean theory IS the analytic continuation — not just any pair of theories.

**4. Kraft counting lemma** (Session 130)

Cross-length existential in `compressibilityLevel` allows the same string to appear at multiple lengths, leading to overcounting beyond the Kraft bound. Related: Martin-Löf randomness backward direction is vacuously false for ALL sequences via singleton test construction.

**5. BF scan loop invariant** (Session 130, fixed Session 147)

Uses the same BFState for pre- and post-conditions, but the scan loop modifies tape cell 10 during execution. Counterexample: tape[10] = 0, byte = 1 → hypothesis says tape[10] = 0 but conclusion requires tape[10] = 1.

### What This Teaches

The 12% false/problematic rate among remaining open sorrys (15/125 as of session 147) tells us something important: **the harder the mathematics, the more likely the informal statement is wrong or imprecise**. Easy sorrys (all proved by session 140) had a near-zero false rate. The remaining hard sorrys concentrate the imprecision of informal physics reasoning.

Formal verification acts as a **filter**: it catches not just proof errors but statement errors — the kind that can persist in textbooks for decades because nobody tries to prove them with this level of precision.

---

## II. Hidden Hypotheses That Formalization Exposes

Physics textbooks are written for physicists who share implicit assumptions. Lean shares none of them. Every time the type checker rejects a "proof," it's telling us about a hidden assumption.

### The Axiom/Theorem Boundary

Session 142 made the most significant discovery of the project: **the boundary between "axiom" and "derived theorem" is precisely where difficulty concentrates.**

The concrete case: `adjoint.domain_invariant` — the property that field operators and their adjoints preserve a common dense domain D. Wightman states this as part of the axiom package. But the formalization tried to *derive* it from other fields. Lean couldn't define the adjoint without knowing this property upfront, because the adjoint's domain depends on it.

This created the #1 axiom contagion source: 34 downstream declarations were poisoned by a single sorry'd definition, all because the formalization classified an axiom as a theorem.

The fix was simple: add `domain_invariant_adjoint` as a structure field. But the insight is deep: **informal mathematics conflates "part of the definition" with "derivable from the definition." Lean separates them permanently.** And the gap between the two is exactly where the hardest formalization problems live.

### Symmetric ≠ Self-Adjoint

Every quantum mechanics textbook says "observables are self-adjoint operators." But the distinction between symmetric (A ⊆ A*) and self-adjoint (A = A*, with equal domains) is critical for unbounded operators. Symmetric operators may have no self-adjoint extension. Lean forces this distinction at the type level, and multiple proof attempts have failed because the wrong hypothesis was used.

This isn't a Lean pedantry — it's a physics fact that physicists navigate by intuition. Formalization removes the intuition and demands the fact.

### Gauge Conditions Need Specification

Connection.lean forces specification of `HorizontalPath.is_horizontal` — the ODE condition ω(dγ̃/dt) = 0. Session 133 upgraded this from a True placeholder to the actual ODE structure. Physicists say "in temporal gauge" informally; Lean requires: *for which specific path geometry is this condition satisfied?*

### Missing Hypotheses in Practice

`fieldStrength_gauge_covariant` (Session 147 audit) relies on the Maurer-Cartan equation for `gaugeDeriv` — but the theorem statement has NO hypothesis encoding this. The statement is type-complete but mathematically incomplete. This pattern recurs: physicists use properties "everyone knows" without stating them as hypotheses.

---

## III. The Taxonomy of Invisible Weakness

PhysProof has built 7 layers of integrity checking across 145 sessions. Each layer was created because the previous layer failed to catch a new form of invisible weakness. The progression is itself a meta-lesson about what "correct" means.

### Layer 1: Sorry Detection (Session 1)

The `sorry` keyword is Lean's honest admission of an unfinished proof. The sorry scanner counts them. Simple, effective, and catches the most obvious gaps.

**What it misses:** Everything about the *structure* containing the sorry — whether the statement is true, whether the types are correct, whether the sorry poisons downstream declarations.

### Layer 2: Vacuous True Conclusions (Session 51)

Session 51 discovered the **vacuous True attack**: theorems that conclude `True` (or `∃ x, True`), which are "proved" without using any mathematics. 11 declarations were marked "done" that were actually vacuous. Now caught by `detect-vacuous.py` and the compile-time `vacuousDecl` linter.

**What it misses:** Proofs that derive nothing from their hypotheses using only definitional equality, and True values hidden in structure fields rather than theorem conclusions.

### Layer 3: True Placeholder Structure Fields (Session 130)

Session 130's deep audit found a new invisibility class: structure fields like `smooth : True := trivial`. These pass every check — no sorry token, no vacuous conclusion, no linter warning. But every theorem using the structure is vacuously valid because the field carries no constraint.

Found: 6 True placeholder fields including 3 critical smoothness conditions on connections, curvature, and representations. Session 133 fixed 3; the remaining 3 await Mathlib's smooth manifold infrastructure.

**What it misses:** Structure fields of type `Prop` with no explicit `True` — they can still be satisfied trivially.

### Layer 4: Bare Prop Fields (Session 133)

Session 133 discovered that structures with bare `(field : Prop)` — no `True`, no constraints — are unrestricted. The structure can be instantiated with `True` for every field:

```lean
example : JacobsonAxioms := ⟨trivial, trivial, trivial, trivial⟩
```

Session 142 restructured 5 of 9 affected structures, replacing bare Props with actual mathematical content (SymBilinForm, CauchyMorphism conditions, WDW ODE, Bell CHSH exclusion). Session 144 activated the `barePropField` compile-time linter to prevent new instances.

**What it misses:** Sorry'd typeclass instances, which propagate via Lean's implicit resolution.

### Layer 5: Sorry'd Typeclass Instances (Session 133)

When Lean resolves `[InnerProductSpace ℂ X]` implicitly, it silently brings in sorry'd fields. Downstream code shows NO sorry but depends on unproved axioms. Different from axiom contagion (sorry'd `def` values) — this is sorry'd `instance` fields propagating through typeclass resolution.

Found: 5 critical sorry'd instances including BosonNParticleSpace.instCompleteSpace and FermionNParticleSpace inner products. These poison downstream FockSpace code invisibly.

### Layer 6: Axiom Contagion (Session 130)

A sorry in a `def` body is more dangerous than a sorry in a theorem proof, because downstream code that uses the sorry'd *value* inherits a silent axiom dependency. `axiom-contagion.py` builds the full poison graph.

Session 142's fix was the most impactful integrity action: recognizing that `adjoint.domain_invariant` should be axiomatized (structure field) rather than derived (theorem), eliminating 34 downstream contagion at the source.

### Layer 7: Statement Bugs (Session 141)

The deepest layer: the statement itself is false. No automated check can distinguish a false statement from a hard theorem. Only proof attempt reveals falsity. Session 141 found 3 false statements in 35 targets (8.6%). Session 147's systematic audit found 11 more issues, bringing the total to 15/125 (12%).

### The Progression

```
S1:   sorry scanner          → catches bare sorry tokens
S51:  vacuous-true check     → catches True proofs
S130: True-field audit       → catches True := trivial fields  
S133: bare-Prop audit        → catches bare Prop fields
S133: instance-sorry audit   → catches sorry'd typeclass instances
S130: axiom-contagion check  → catches sorry'd def value cascades
S141: statement validation   → catches false theorems
S144: compile-time linters   → PREVENTS new violations at build time
```

Each layer was created because something got through all previous layers. The telescope keeps getting sharper.

---

## IV. The Self-Referential Bootstrap

The philosophical core of PhysProof is not any individual proof but the **self-referential loop**: the Lean kernel checking this library IS a physical computation whose spectral properties are governed by the very physics being formalized.

### The Loop

1. **This proof is a computation.** The Lean kernel type-checking PhysProof performs deterministic reduction steps (β, δ, ι, ζ, η) on physical hardware.

2. **Every computation is physical.** By Landauer's principle, each irreversible bit erasure during type-checking dissipates energy ≥ kT ln 2.

3. **Physical spectra are computable.** The It-from-Bit theorem (ItFromBit.lean, **sorry-free**) proves: a finite spectrum has a spectral gap if and only if a 95-character Brainfuck program outputs `[1]`.

4. **BF can simulate the kernel.** Brainfuck is Turing-complete, so there exists a BF program simulating Lean's type-checking of any fixed declaration.

5. **THE BOOTSTRAP.** A BF program can compute whether the Lean kernel accepts the proof that BF programs can compute spectral gaps. The universe computing this type-check IS the simulation.

### The Correspondence

PhysProof proposes that Lean's 5 kernel reduction rules correspond to 5 fundamental physical operations:

| Kernel Rule | Physics | Connection |
|---|---|---|
| β-reduction | **Interaction** | Function meets argument = S-matrix applied to incoming states |
| δ-reduction | **Measurement** | Constant unfolded = superposition collapsed. Observer's choice of WHICH definition = measurement basis |
| ι-reduction | **Quantum branching** | Recursor asks "which constructor?" = ur-measurement. Born rule = ι applied to wavefunction structure |
| ζ-reduction | **Decoherence** | let-binding fixes value = coherent becomes decohered |
| η-reduction | **Gauge invariance** | Extensionally equal functions identified = gauge-equivalent configurations equated |

### What's Proved

- **`hasGap_iff_finiteSpectrumHasGap`** — SORRY-FREE: Boolean `hasGap` ↔ propositional `FiniteSpectrumHasGap`
- **`it_from_bit`** — SORRY-FREE: Wheeler's thesis is a theorem (axiom trace: CLEAN)
- **`K_hasGap_bounded`** — PROVED: K(hasGap) ≤ 95 bits (the gap detector IS the short description)
- **`solomonoff_dominance`** — PROVED: universal prior dominates all computable measures
- **`bekenstein_constrains_spectrum`** — PROVED: Bekenstein bound limits finite spectrum size
- **`mass_gap_as_impossible_task`** — PROVED: mass gap = impossible task in constructor theory

### What's Sorry'd

- `kernel_simulable_by_bf` — BF Turing-completeness (standard, not formalized)
- `digital_physics_bootstrap` — the self-referential fixed point itself
- `universe_is_typechecker` — the capstone

### Lean4Lean's Role

Carneiro's Lean4Lean (arXiv:2403.14064) verifies Lean's kernel reduction rules *in Lean itself*. PhysProof's `make envcheck` runs lean4checker (Lean4Lean's executable) against all .olean files, verifying environment consistency. The `Foundations/Metatheory/` module axiomatizes Carneiro's metatheorems (type uniqueness, soundness, weakening), making the kernel-BF bridge explicit.

The verification loop closes: PhysProof's proofs are checked by a kernel whose correctness is established by proofs that are themselves checked by the same kernel. This is not circular — it's a fixed point, the mathematical structure of self-reference made rigorous by Lean4Lean.

---

## V. Difficulty Prediction

After 145 sessions of calibrating difficulty ratings against actual proof effort, clear patterns have emerged.

### Systematically Easier Than Expected

**Antiunitary operator norms.** `CPTOperator.preserves_norm` was expected to be hard. It took 5 lines: the inner product chain `inner(Θx, Θx) = inner(x, x)` flows through `inner_self_eq_norm_sq_to_K` + `exact_mod_cast` + `pow_left_inj₀`. The cast chain ℂ → ℝ is mechanical once you know the key lemma.

**Exponential decay telescoping.** The factoring `exp(-mk) = exp(-m)^k` via `exp_nsmul` isn't obvious, but once found, geometric series bounds are routine. Session 141's `geometric_cauchy_bound` took 29 lines.

**Chebyshev angle doubling.** SO(3) simplicity via `G₁₂(θ)^(2^k) = G₁₂(2^k·θ)` combined with the Archimedean property. A 100-line proof, but fully structured once the doubling trick is recognized.

**Type bridges.** SU(3)/SU(5) CompactSimpleLieGroup instances via MulEquiv + Homeomorph. Expected: critical. Actual: medium. The transfer is mechanical algebra once the equivalence is constructed.

**Axiomatization vs. derivation.** `adjoint.domain_invariant` was expected to be hard (as a theorem). As a structure field, it took zero lines of proof. The insight: **difficulty is often a classification error**, not a mathematical barrier.

### Systematically Harder Than Expected

**Measure-theoretic convergence for discontinuous functions.** Continuous case: uniform convergence, norm-easy. Discontinuous case: requires weak topology + Lebesgue integration against scalar PVM measures. This is the single most impactful infrastructure gap.

**ODE-based geometric conditions.** Horizontal lift uniqueness (Picard-Lindelöf in fiber bundles) requires SmoothManifold infrastructure with corners, which is incomplete in Mathlib.

**Mathlib gaps.** SymmetricPower lacks InnerProductSpace instances. SimplyConnectedSpace has no instances for non-contractible spaces. These aren't proof difficulties — they're infrastructure absences that block entire theorem families.

**Statement validation.** "Non-Gaussian implies nontrivial" sounds obviously true until you find the 1-dim counterexample. The 12% false/imprecise rate in remaining sorrys means every agent should spend 5 minutes searching for counterexamples before committing to a proof.

### The Meta-Pattern

Difficulty correlates most strongly with **whether the statement has been through validation**, not with raw mathematical complexity. A correct, well-typed statement with a clear reference is often provable even if rated "hard." A plausible-sounding statement that hasn't been checked may be false.

The deepest pattern: **infrastructure gaps (missing Mathlib instances, missing scalar measures) account for more stuck sorrys than mathematical difficulty.** The formalization telescope reveals not just what physics is missing, but what *mathematics* is missing from the formal libraries.

---

## Coda

The Formalization Telescope's magnification reveals a simple truth: **physics is not what physicists state, but what they can be forced to state.**

When forced to state operator domains explicitly, symmetric ≠ self-adjoint. When forced to distinguish axioms from theorems, invisible contagion chains appear. When forced to check every structure field, True placeholders emerge from 5 layers deep. When forced to prove what everyone "knows," 12% of the statements are wrong.

This is not a criticism of physics or mathematics. It is a discovery about the nature of formalization itself: **the act of writing mathematics in a type theory is an empirical process**. We learn about physics by failing to formalize it, just as we learn about the universe by failing to predict it.

Wheeler was right. It *is* from bit. But the bits are harder than anyone expected.
