# Sorry Contagion Analysis

> **Resolution (Session 214, 2026-04-15):** Analysis is accurate at the source level (13 defs, 33 downstream). The kernel transitive closure (139 declarations via `collectAxioms`) is now also surfaced by `make contagion`. `constructiveProofChain` (rated critical here) is infrastructure tracking code, not mathematical content — its 17 "downstream" are metadata functions (`chainLength`, `provedStepCount`, etc.), not proofs.

## Overview
A `sorry` in a theorem represents an unproved claim, which is standard in a work-in-progress formalization. However, a `sorry` in a `def`, `instance`, or `abbrev` is computationally toxic. Downstream code that depends on the evaluated value of these definitions inherits a silent, implicit axiom.

The `scripts/axiom-contagion.py` script maps this "contagion" effect across the codebase.

## Contagion Statistics
- **Total Sorry'd Definitions:** 13
- **Downstream Poisoned Declarations:** 33

## Severity Breakdown

### Critical Severity
- **`constructiveProofChain`** (`PhysProof/Targets/ConstructiveProofChain.lean:239`)
  - **Kind:** `def`
  - **Direct Users:** 15
  - **Downstream Poisoned:** 17
  - **Impact:** Used heavily by tracking infrastructure (`chainLength`, `provedStepCount`, `sorryStepCount`).

### High Severity
- **`segalFieldFn`** (`PhysProof/Physics/QFT/FreeField/ScalarField.lean:739`)
  - **Kind:** `def`
  - **Direct Users:** 4
  - **Downstream Poisoned:** 6
  - **Impact:** Directly poisons `freeScalarField` and related lemmas.

### Medium Severity
- **`freeScalarField`** (`PhysProof/Physics/QFT/FreeField/ScalarField.lean:751`)
  - Poisons `free_scalar_has_mass_gap`.
- **`bosonSectorCore`** (`PhysProof/Physics/QFT/FreeField/FockSpace.lean:737`)
  - Blocks Boson particle spaces.
- **`fermionSectorCore`** (`PhysProof/Physics/QFT/FreeField/FockSpace.lean:859`)
  - Blocks Fermion particle spaces.
- **`spectralPVM`** (`PhysProof/Analysis/SpectralTheory/PVMBridge.lean:344`)
  - Blocks `bounded_spectral_theorem`.
- **`sorryStepCount`** (`PhysProof/Targets/ConstructiveProofChain.lean:466`)
- **`checkVacuousConclusion`** & **`checkSorryInDef`** (`PhysProof/Linter.lean`)
- **`bosonSymInner`** (`PhysProof/Physics/QFT/FreeField/FockSpace.lean:602`)

## Milestone Impact
We track contagion against the project's critical path milestones. 

- **POISONED:**
  - `free_scalar_has_mass_gap` (Poisoned by `freeScalarField`, `segalFieldFn`)
- **CLEAN:**
  - `yang_mills_existence_and_mass_gap`
  - `spectral_theorem`
  - `stones_theorem`
  - `it_from_bit`
  - `lattice_to_wightman`
  - `ym_wightman_from_os`
  - `spectral_gap_hierarchy`

## Conclusion
The `free_scalar_has_mass_gap` milestone cannot be considered rigorously verified until `segalFieldFn` and `freeScalarField` are properly implemented. Priority must be placed on eliminating these definition-level sorries to stop the propagation of unverified computational states.
