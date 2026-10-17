#!/bin/bash
set -eu
mkdir -p /logs/verifier
if cmp -s /app/smoke.txt <(printf "SMOKE_OK\n"); then printf "1\n" > /logs/verifier/reward.txt; else printf "0\n" > /logs/verifier/reward.txt; fi
