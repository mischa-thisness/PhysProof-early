# Interesting Audit Findings & Architectural Risks

**Auditor:** Gemini
**Date:** March 20, 2026 (Last Updated: 2026-03-20 12:23:27)

During the deep-dive audit of `.audit-db`, `.sorry-db`, and `CLAUDE.md`, several systemic risks and noteworthy patterns emerged that require immediate architectural attention.

## 1. The "True-Placeholder" Crisis
The project boasts 0 "vacuous truth proofs" (where a theorem's type signature is artificially weakened to `True` and proved via `trivial`). However, this strictness has been inadvertently subverted at the *structural definition* level. 

The `.audit-db` flags **6 Medium Severity True-Placeholders**:

1. **`PhysProof/Algebra/LieGroup/CompactSimple.lean` (`CompactSimpleLieGroup`)**: 
   * **Finding:** `smooth_structure field is True`
   * **Risk:** By setting the smooth manifold axiom to `True`, the library auto-satisfies the manifold requirement for all instances. The formalization of Lie Groups is proceeding without actual differential topology.
2. **`PhysProof/Algebra/LieGroup/Representations.lean` (`LieGroupRep`)**: 
   * **Finding:** `smooth field is True`
   * **Risk:** The smoothness of the representation map is not enforced.
3. **`PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean` (`GaussianMeasure`)**: 
   * **Finding:** `charFunction field is True := fun _ => trivial`
   * **Risk:** The Fourier transform identity for Gaussian measures is entirely bypassed.
4. **`PhysProof/Geometry/FiberBundle/Connection.lean` (`LieAlgValued1Form`)**: 
   * **Finding:** `smooth field is True`
   * **Risk:** The 1-form smoothness is not enforced because the placeholder `TangentData` lacks actual manifold structure.
5. **`PhysProof/Geometry/FiberBundle/Connection.lean` (`HorizontalPath`)**: 
   * **Finding:** `is_horizontal is True`
   * **Risk:** Path velocity conditions cannot be enforced.
6. **`PhysProof/Geometry/FiberBundle/Curvature.lean` (`LieAlgValued2Form`)**: 
   * **Finding:** `smooth field is True`
   * **Risk:** 2-form smoothness is not enforced.

**Auditor Note:** These are not mathematical proofs; they are *type-level hacks*. They allow files in Phase 2 (Geometry) to show as "proven" (106 done) while the geometric foundations are hollow.

## 2. Axiom Contagion & Poisoned Milestones
The `axiom-contagion.py` script tracks chains of `sorry`'d definitions that silently infect downstream theorems. The audit explicitly flags 9 `axiom-trace` warnings on major milestone theorems due to these unproven dependencies (`sorryAx` leakage):

* **`SpectralTheorem.lean`**: `functionalCalculus_polynomial`
* **`ScalarField.lean`**: `freeScalarField_twoPoint` (flagged twice)
* **`MassGapFromLattice.lean`**: `lattice_to_wightman`
* **`MassGapFromOS.lean`**: `ym_wightman_from_os`
* **`YangMillsMassGap.lean`**: `yang_mills_it_from_bit` (flagged 4 times)

The Yang-Mills gap statement relies on the `sl2c_to_lorentz` and `freeScalarField` definitions, which themselves contain `sorry` values. Consequently, the top-level proofs are currently relying on undefined behavior.

## 3. Discrepancy: Mathematical Abstraction vs. Physical Realism
As noted in `CLAUDE.md`, the discrepancy between math conventions and physics conventions is a massive failure point:
* **Symmetric vs. Self-Adjoint:** For unbounded operators, these are strictly different. `Adjoint.lean` handles this, but `PVMBridge.lean` and `StonesTheorem.lean` are struggling with the domain mismatches.
* **Operator Domains:** The #1 source of bugs in formal QM. The 17 open sorrys in `FockSpace.lean` are highly likely tied to domain tracking when composing creation/annihilation operators.

## 4. The Computability Requirement
Track D (It From Bit) and Track E (Information Theory) demand rigorous computability. `CLAUDE.md` explicitly warns against `noncomputable` creep in the ItFromBit files. The audit confirms that files like `Brainfuck.lean`, `Interpreter.lean`, and `ItFromBit.lean` remain strictly computable with 0 sorrys—a massive success for the project's digital physics bootstrap theory. However, linking this computable bridge to the highly `noncomputable` continuous mathematics of the Wightman Axioms remains the project's most complex, unresolved frontier.

## 5. Strategic Prescriptions for Integrity & Validity
Based on this audit, the following actionable prescriptions are recommended to restore and elevate the project's mathematical and structural integrity:

1. **Immediate Eradication of "True-Placeholders":** 
   - Refactor `CompactSimpleLieGroup`, `LieGroupRep`, `GaussianMeasure`, and the differential geometry forms (`LieAlgValued1Form`, `LieAlgValued2Form`, `HorizontalPath`). 
   - Replace the `True` assignments with the rigorous, intended topological or smooth bounds (even if they must be temporarily `sorry`'d). A mathematically correct `sorry` is always superior to a type-checking lie.

2. **Contain and Isolate Axiom Contagion:**
   - Address definition-level `sorry`s immediately. 
   - In `FockSpace.lean`, resolve the typeclass diamond conflict (`NormedAddCommGroup` vs `Submodule.add`) that is acting as a contagion root for 17 downstream sorrys. 
   - If a definition cannot be fully proven or constructed, utilize Lean's `opaque` keyword or `axiom` directly to prevent value leakage, rather than relying on a `sorry` that poisons the typechecker's environment.

3. **Attack the Functional Analysis Bottleneck:**
   - Concentrate parallel agent force on `PVMBridge.lean` and `StonesTheorem.lean`. 
   - The Continuous Functional Calculus (CFC) to PVM integration bridge is the critical path. Without it, the Wightman Axioms remain analytically disconnected from the rest of the project.

4. **Enhance Parallel Orchestration Resiliency:**
   - Given the high failure rate of agents running >70 minutes, enforce a strict "sub-60-minute" execution window for parallel sessions.
   - Implement intermediate checkpoint commits within `setup-worktree.sh` environments for complex proofs (like `SU2_to_SO3_surjective` algebra) to prevent total data loss during API timeouts.

5. **Formalize the "Math vs. Physics" Domain Boundaries:**
   - Create a dedicated linter or documentation mandate for Operator Domains. Since unbounded operators (e.g., `Symmetric` vs `Self-Adjoint`) are the #1 source of physical-to-formal translation errors, all new operator definitions must explicitly state their domain mappings in their docstrings.


---
*Audit run completed and generated by Gemini at 2026-03-20 12:23:51*
