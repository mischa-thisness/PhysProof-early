#!/bin/bash
# ci-proof-evidence.sh — CI wrapper around verify-checkout.py --proof-evidence.
#
# Runs the clean-checkout verification with the selected-kernel manifest and
# proof-evidence preparation, then maps the receipt to a CI job status with
# verify-checkout.ci_artifact_exit():
#
#   raw exit 3 + complete review_required receipt -> job 0, REVIEW_REQUIRED.txt
#   anything else (failures, unknown states, raw 0) -> job non-zero
#
# CI success means this evidence bundle is available for review. The receipt
# keeps exit 3 and publication_admitted=false; this job never publishes and is
# not a release gate. The bundle is written even when the job fails, so a
# failed attempt can be uploaded and inspected too.
#
# Usage: bash scripts/ci-proof-evidence.sh OUT_PARENT
#   Writes OUT_PARENT/verification/ (must not exist yet, outside the checkout)
#   and OUT_PARENT/verification.tar.gz. Run from any directory.

set -uo pipefail

if [ "$#" -ne 1 ] || [ -z "$1" ]; then
    echo "usage: bash scripts/ci-proof-evidence.sh OUT_PARENT" >&2
    exit 64
fi
mkdir -p "$1"
OUT_PARENT="$(cd "$1" && pwd)"
cd "$(dirname "${BASH_SOURCE[0]}")/.."

rc=0
python3 scripts/verify-checkout.py --output "$OUT_PARENT/verification" \
  --kernel-manifest verification/selected-theorems.json --proof-evidence || rc=$?

job_rc=0
python3 - "$rc" "$OUT_PARENT/verification" <<'PYCI' || job_rc=$?
import json, pathlib, sys
sys.path.insert(0, "scripts")
import importlib.util
spec = importlib.util.spec_from_file_location("verify_checkout", "scripts/verify-checkout.py")
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
evidence = pathlib.Path(sys.argv[2])
receipt = json.loads((evidence / "receipt.json").read_text())
print(json.dumps(receipt, indent=2))
code = module.ci_artifact_exit(receipt, int(sys.argv[1]))
if code == 0:
    (evidence / "REVIEW_REQUIRED.txt").write_text("Evidence preparation completed. Semantic review and release admission remain pending. This CI job is not a publication gate.\n")
raise SystemExit(code)
PYCI

# Keep raw declaration/selected exports needed for admission; omit only
# rebuild caches and fixture .lake trees. No second census/replay is run.
tar --exclude=mathlib-cache --exclude=npm-cache --exclude=browser-cache \
  --exclude=verification/selected-kernels/rebuild --exclude='*/.lake' \
  -czf "$OUT_PARENT/verification.tar.gz" -C "$OUT_PARENT" verification || {
    [ "$job_rc" -ne 0 ] || job_rc=1
}
exit "$job_rc"
