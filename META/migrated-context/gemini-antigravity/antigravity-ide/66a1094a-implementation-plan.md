# Modification Plan for CLAUDE.md

Based on a detailed analysis of the current `PhysProof` project state compared to [CLAUDE.md](file:///Users/m/projects/PhysProof/CLAUDE.md), I propose the following modifications to ensure the documentation accurately reflects the codebase.

## Proposed Changes

### 1. Update Directory Structure (`CLAUDE.md: 79-161`)
Several modules are marked as `# PLANNED:` in the documentation but have actually been created in the codebase:
- **`Analysis/Distribution/`**: Contains [OperatorValuedDistribution.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean), [SchwartzSpace.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/Distribution/SchwartzSpace.lean), [TemperedDistribution.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/Distribution/TemperedDistribution.lean).
- **`Analysis/FunctionalIntegral/`**: Contains [GaussianMeasure.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean), [ReflectionPositivity.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean).
- **`Geometry/Riemannian/`**: Contains [HodgeStar.lean](file:///Users/m/projects/PhysProof/PhysProof/Geometry/Riemannian/HodgeStar.lean).
- **`Physics/QFT/Constructive/`**: Contains [ContinuumLimit.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/QFT/Constructive/ContinuumLimit.lean), [LatticeGaugeTheory.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean), [TransferMatrix.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/QFT/Constructive/TransferMatrix.lean).

Additionally, there are completely new modules that should be mapped:
- **`Physics/CondensedMatter/`**: Contains [BandGap.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/CondensedMatter/BandGap.lean), [BlochTheory.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/CondensedMatter/BlochTheory.lean), [CrystalLattice.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/CondensedMatter/CrystalLattice.lean), [TightBinding.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/CondensedMatter/TightBinding.lean).
- **`Analysis/SpectralGap/`**: Contains [CorrelationDecay.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/SpectralGap/CorrelationDecay.lean).
- **`Analysis/SpectralTheory/`**: Contains [PVMBridge.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/SpectralTheory/PVMBridge.lean).
- **[Physics/QFT/Axioms/PoincareGroup.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/QFT/Axioms/PoincareGroup.lean)**: Exists but is missing from the tree.

**Action**: I will update the ASCII tree in [CLAUDE.md](file:///Users/m/projects/PhysProof/CLAUDE.md) to include these existing directories and files, removing their `PLANNED` status where applicable.

### 2. Remove References to [lessons-learned.md](file:///Users/m/projects/PhysProof/lessons-learned.md)
As per recent project changes, all references to [lessons-learned.md](file:///Users/m/projects/PhysProof/lessons-learned.md) need to be scrubbed.
- Remove [lessons-learned.md](file:///Users/m/projects/PhysProof/lessons-learned.md) from the `JOURNAL/` directory entry in the tree (Line 88).
- Remove any lingering mentions of it being generated or processed.

### 3. Update Existing Scripts & Tooling Knowledge
The `scripts/` directory contains many new Python and Bash scripts not mentioned previously, and the project Makefile has expanded functionality.
- Mention [update-sorry.py](file:///Users/m/projects/PhysProof/scripts/update-sorry.py), [next-target.py](file:///Users/m/projects/PhysProof/scripts/next-target.py), [lean-oracle.sh](file:///Users/m/projects/PhysProof/scripts/lean-oracle.sh), [bridge-journals.py](file:///Users/m/projects/PhysProof/scripts/bridge-journals.py), and [deploy-dashboard.sh](file:///Users/m/projects/PhysProof/scripts/deploy-dashboard.sh) in the tooling/dashboard section where relevant to ensure the Claude instructions are using the right CLI commands.
- Mention the existence of `dashboard-v2/` alongside `dashboard/`.

### 4. Phase Status Updates
[CLAUDE.md](file:///Users/m/projects/PhysProof/CLAUDE.md) describes Phase 1.5, Phase 2.5, and Phase 2.7 as things we "need to build". However, the files [PVMBridge.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/SpectralTheory/PVMBridge.lean), [PoincareGroup.lean](file:///Users/m/projects/PhysProof/PhysProof/Physics/QFT/Axioms/PoincareGroup.lean), and [OperatorValuedDistribution.lean](file:///Users/m/projects/PhysProof/PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean) are already physically present in the project.
- **Action**: Update the language for these phases to reflect that the files have been created, shifting the focus to implementing their contents (resolving their `sorry`s) rather than creating them from scratch.

## Verification Plan
- **Markdown preview**: Ensure [CLAUDE.md](file:///Users/m/projects/PhysProof/CLAUDE.md) still renders correctly without breaking the ASCII art or sections.
- **Tooling parity**: Ensure that commands updated/referenced still exist in the current project root and Makefile.
- **Accuracy Check**: Ensure that I don't accidentally remove crucial instructions about the dashboard or the "physics-first" mentality.

## User Review Required
Please review these proposed changes. If approved, I will proceed to edit [/Users/m/projects/PhysProof/CLAUDE.md](file:///Users/m/projects/PhysProof/CLAUDE.md).
