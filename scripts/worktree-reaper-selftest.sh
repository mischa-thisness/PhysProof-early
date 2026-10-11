#!/bin/bash
# Exercise the live lifecycle cleanup blocks in isolated Git fixtures.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec python3 "$ROOT/tests/test-coordination-cleanup.py"
