#!/bin/bash
# usage: bash make-copies.sh ; builds <kind>-axioms/<File>.lean with #print axioms
# and a docstring-readback for each relabelled axiom / edited consumer.
set -eu
C=/home/mischa/projects/PhysProof/META/s919-scope/repair/degenerate-relabel-check
R=/home/mischa/projects/PhysProof/META/s919-scope/repair/degenerate-relabel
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
for b in "${!P[@]}"; do
  for kind in pristine patched; do
    if [ $kind = patched ]; then src=$C/patched/$b.lean; else src=$R/pristine/$b.lean; fi
    {
      cat "$src"
      printf '\n-- degenerate-relabel-check: closures + docstring readback\n'
      for n in ${P[$b]}; do
        echo "#print axioms $n"
        echo "open Lean Elab Command in"
        echo "run_cmd do"
        echo "  let n := (\`\`$n)"
        echo "  let d? ← liftCoreM (findDocString? (← getEnv) n)"
        echo "  logInfo m!\"DOC {n} :: {((d?.getD \"<none>\").take 70).replace \"\\n\" \" \"}\""
      done
    } > "$C/$kind-axioms/$b.lean"
  done
done
