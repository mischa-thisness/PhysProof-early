#!/bin/bash
# Build <kind>-axioms/<File>.lean = <kind>/<File>.lean + appended #print axioms lines.
set -eu
D=/home/mischa/projects/PhysProof/META/s919-scope/repair/degenerate-relabel
declare -A P
P[CompactSimple]="PhysProof.compact_simple_classification PhysProof.lieDim"
P[Spin10Model]="PhysProof.inclSU5_Spin10 PhysProof.inclPS_Spin10 PhysProof.baez_huerta_commutative_axiom PhysProof.baez_huerta_commutative"
P[GrandUnification]="PhysProof.grand_unified_proof_spin10 PhysProof.grand_unified_proof_spin10_unconditional"
P[Soundness]="PhysProof.Metatheory.typeCheck_sound"
P[TransferMatrix]="PhysProof.Constructive.transferMatrix_spectral_square_root_exists PhysProof.Constructive.TransferMatrixSquareRootProperty PhysProof.Constructive.transferMatrix_positive_unconditional"
P[CPTTheorem]="PhysProof.wightman_forward_tube_analyticity_axiom PhysProof.WightmanForwardTubeProperty PhysProof.jost_cpt_theorem PhysProof.cpt_theorem_unconditional PhysProof.cpt_implies_equal_masses_unconditional"
P[ReflectionPositivity]="PhysProof.ReflPos.OSHamiltonian_axiom PhysProof.ReflPos.OSHamiltonian"
P[Reconstruction]="PhysProof.OS_Hamiltonian"
P[ThermodynamicLimit]="PhysProof.Constructive.mathlib_debt_limit_cluster_decomposition PhysProof.Constructive.mathlib_debt_limit_temperedness PhysProof.Constructive.constructInfiniteVolumeLimit PhysProof.Constructive.thermodynamic_limit_exists_unconditional PhysProof.Constructive.thermodynamic_limit_preserves_OS_unconditional PhysProof.Constructive.thermodynamic_limit_preserves_gap_unconditional"
mkdir -p "$D/pristine-axioms" "$D/patched-axioms"
for b in "${!P[@]}"; do
  for kind in pristine patched; do
    {
      cat "$D/$kind/$b.lean"
      printf '\n-- s919 degenerate-relabel: closures of the relabelled axioms and edited consumers\n'
      for n in ${P[$b]}; do echo "#print axioms $n"; done
    } > "$D/$kind-axioms/$b.lean"
  done
done
