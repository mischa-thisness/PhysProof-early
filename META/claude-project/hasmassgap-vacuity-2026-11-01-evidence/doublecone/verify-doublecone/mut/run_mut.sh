#!/bin/zsh
SP=/home/mischa/projects/PhysProof-scratch/hasmassgap-recon/root/scratchpad
V=$SP/probes/round2/doublecone/verify-doublecone
. $SP/leanenv.sh
BASE="$LEAN_PATH"
F=(-DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false)
L="elan run leanprover/lean4:v4.36.0-rc2 lean"
cd $V/mut/A_sametilt; export LEAN_PATH="$BASE"; timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean $F DCCollar.lean > out.txt 2>&1; echo "A exit=$?" >> ../mut.log
cd $V/mut/B_inplane; timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean $F DCCollar.lean > out.txt 2>&1; echo "B exit=$?" >> ../mut.log
cd $V/mut/E_hullaxis; timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean $F DCCollar.lean > out.txt 2>&1; echo "E exit=$?" >> ../mut.log
cd $V/mut/C_ratiofactor; timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean $F -o DCCollar.olean DCCollar.lean > out1.txt 2>&1; echo "C1 exit=$?" >> ../mut.log
export LEAN_PATH="$V/mut/C_ratiofactor:$V:$BASE"; timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean $F DCFreeNet.lean > out2.txt 2>&1; echo "C2 exit=$?" >> ../mut.log
cd $V/mut/D_rate; export LEAN_PATH="$V:$BASE"; timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean $F DCFreeNet.lean > out.txt 2>&1; echo "D exit=$?" >> ../mut.log
cd $V/mut/F_allpairs; export LEAN_PATH="$V:$BASE"; timeout 900 elan run leanprover/lean4:v4.36.0-rc2 lean $F DCFreeNet.lean > out.txt 2>&1; echo "F exit=$?" >> ../mut.log
echo DONE >> ../mut.log
