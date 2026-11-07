#!/bin/bash
# Run the v4.36.0-rc2 toolchain's lake inside a bubblewrap sandbox:
# read-only filesystem except the bridge package directory, no network,
# private /tmp, separate PID namespace.
set -euo pipefail
BRIDGE=/home/mischa/projects/PhysProof-worktrees/claude-uniform-area-law-2026-10-26/META/claude-uniform-area-law-2026-10-26/bridge-436
TC=/home/mischa/.elan/toolchains/leanprover--lean4---v4.36.0-rc2
exec bwrap --ro-bind / / --bind "$BRIDGE" "$BRIDGE" --tmpfs /tmp --dev /dev --proc /proc \
  --unshare-net --unshare-pid --die-with-parent --new-session --chdir "$BRIDGE" \
  --setenv PATH "$TC/bin:/usr/bin:/bin" --setenv ELAN_TOOLCHAIN leanprover/lean4:v4.36.0-rc2 \
  nice -n 5 "$TC/bin/lake" "$@"
