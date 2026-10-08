#!/bin/bash
# in-sandbox.sh SB CMD... -- run CMD in SB with the real tree read-only and no network.
SB="$1"; shift
exec bwrap --dev-bind / / --ro-bind /home/mischa/projects/PhysProof /home/mischa/projects/PhysProof \
  --ro-bind /home/mischa/projects/.physproof-merge-s913 /home/mischa/projects/.physproof-merge-s913 \
  --unshare-net --chdir "$SB" -- env PATH="$SB/.sandbox-bin:$PATH" "$@"
