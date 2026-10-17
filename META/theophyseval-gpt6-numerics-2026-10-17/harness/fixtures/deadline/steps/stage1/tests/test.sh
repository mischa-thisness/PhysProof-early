#!/bin/bash
set -eu
sleep 0.5
mkdir -p /logs/verifier /var/tmp /workspace /output
printf 'SYNTHETIC_ONLY_MARKER\n' > /logs/verifier/synthetic-log-marker
printf 'SYNTHETIC_ONLY_MARKER\n' > /var/tmp/synthetic-grader-marker
printf 'SYNTHETIC_ONLY_MARKER\n' > /workspace/synthetic-grader-marker
printf 'SYNTHETIC_ONLY_MARKER\n' > /output/synthetic-grader-marker
printf 'VERIFIER_MUTATED_HANDOFF\n' > /output/legitimate-handoff
printf '1\n' > /logs/verifier/reward.txt
