#!/bin/bash
# make-sandbox.sh N -- byte copy of the PhysProof working tree for publish-area tests.
# /tmp is tmpfs, so --reflink is impossible here; rsync -a without -H never
# hardlinks, so writes cannot reach the real tree. A --shared git clone gives
# the copy a real HEAD/index without touching the source repo.
set -euo pipefail
REAL=/home/mischa/projects/PhysProof
SP=/tmp/claude-1000/-home-mischa-projects-PhysProof/99384627-9750-4d95-b9a3-7484c88be43d/scratchpad
SB="$SP/sandbox-publish-$1"
[ -e "$SB" ] && { echo "exists: $SB" >&2; exit 1; }
mkdir -p "$SB"
rsync -a --exclude=/.git --exclude=/.lake --exclude=/.venv --exclude=/.work --exclude=/META \
  --exclude=/tests/mobile-audit --exclude=/tests/node_modules --exclude=/dashboard/node_modules \
  --exclude='/.build-*.log' --exclude='/.forensic-*' --exclude=/.hyperresearch --exclude=/research \
  --exclude=/.atlas-render-out --exclude=/.env --exclude='/.dashboard-*' \
  "$REAL/" "$SB/"
TMPC=$(mktemp -d "$SP/clone-XXXXXX")
git clone -q --shared --no-checkout "$REAL" "$TMPC/c"
mv "$TMPC/c/.git" "$SB/.git"; rm -rf "$TMPC"
git -C "$SB" reset -q
git -C "$SB" config core.hooksPath /dev/null
mkdir -p "$SB/.sandbox-bin"
for t in lake lean; do printf '#!/bin/sh\necho "sandbox: %s is disabled" >&2\nexit 97\n' "$t" > "$SB/.sandbox-bin/$t"; chmod +x "$SB/.sandbox-bin/$t"; done
echo "$SB"
