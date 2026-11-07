#!/bin/zsh
B=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
L=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/rebuild
( bash $B/probes/round2/density/compile_all.sh > $L/density.log 2>&1; echo "density exit $?" >> $L/done.txt ) &
( zsh $B/probes/round2/commutation/build.sh > $L/commutation.log 2>&1; echo "commutation exit $?" >> $L/done.txt ) &
( zsh $B/probes/round2/fredenhagen/build.sh > $L/fredenhagen.log 2>&1; echo "fredenhagen exit $?" >> $L/done.txt ) &
( zsh $B/probes/round2/fredenhagen/tie/build.sh > $L/tie.log 2>&1; echo "tie exit $?" >> $L/done.txt ) &
( . $B/leanenv.sh; cd $B/probes/round2/doublecone; export LEAN_PATH="$PWD:$LEAN_PATH"; for f in DCCollar L3_Rate L3FramesCopy DCFreeNet; do timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false -o $f.olean $f.lean > $L/dc-$f.out 2>&1; echo "dc $f exit $?" >> $L/doublecone.log; done; echo "doublecone done" >> $L/done.txt ) &
( zsh $B/verify/run.sh > $L/evidence.log 2>&1; echo "evidence exit $?" >> $L/done.txt ) &
wait
echo ALL-DONE >> $L/done.txt
