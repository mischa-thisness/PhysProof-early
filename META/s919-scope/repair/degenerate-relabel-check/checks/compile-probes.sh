#!/bin/bash
cd /home/mischa/projects/PhysProof || exit 2
C=META/s919-scope/repair/degenerate-relabel-check
A=META/s919-scope/axiom-sweep
for f in $A/lie-gut/ClassificationRecheck.lean $A/lie-gut-verify/ClassificationAdversarial.lean \
  META/s918-scope/ym-closure-audit/scope_csc.lean $A/lie-gut/Spin10Model.lean \
  $A/lie-gut-verify/InclSU5IndependentCheck.lean $A/lie-gut-verify/Spin10InclPSVerify.lean \
  $A/targets-meta/MetatheoryModels.lean $A/targets-meta-verify/TypeCheckSoundIndependent.lean \
  $A/lattice-transfer/TransferSqrtProvable.lean $A/lattice-transfer-verify/TransferSqrtRecheck.lean \
  $A/qft-axioms/ForwardTubeDegenerate.lean $A/qft-axioms-verify/ForwardTubeVerify.lean \
  $A/qft-axioms/OSHamiltonianDegenerate.lean $A/qft-axioms-verify/OSHamiltonianDegenerateRecopy.lean \
  $A/qft-axioms/ThermoLimitCollapse.lean $A/qft-axioms-verify/ThermoClusterRecheck.lean \
  $A/qft-axioms-verify/ThermoTemperednessVerify.lean; do
  b=$(echo $f | tr '/' '_')
  ( s=$(date +%s)
    bash $A/probe.sh -DautoImplicit=false -DrelaxedAutoImplicit=false -DmaxHeartbeats=500000 \
      -DmaxSynthPendingDepth=3 $f > $C/out/probes/$b.out 2>&1
    echo "rc=$? secs=$(( $(date +%s) - s ))" > $C/out/probes/$b.rc ) &
done
wait
echo ALLDONE
