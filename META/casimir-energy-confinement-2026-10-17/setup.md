# Worker setup

Author: Codex Casimir energy confinement worker, 2026-10-17.
Task: casimir-energy-confinement-2026-10-17.
Reviewed dependency base: f7ce094cc74d7854cf049028f54d04eed69dda11,
casimir-finite-motion-2026-10-17. Parent created the managed isolated worktree
and atomic exact claim; the claim was checked before source writes.
Only TorsionalEnergy.lean, CasimirEnergyBridge.lean and this META directory are
owned. Current core/routed documents were compared bytewise with the preceding
reviewed Page-Wootters base and had no differences; applicable science-audit
instructions were reread. No session is assigned. Every wrapper invocation
sets explicit worker identity, unsets session and sets LAKE_NO_EMIT=1.

Private .lake was copied with cp -a --reflink=auto under the submitted donor's
.lake-build.lock. Cache, build and package roots are separate directories,
not shared writable links; private-cache.json records checks. Root serializes
compiler slots while Gemini continues its independent loop. No global
lifecycle, canonical generated stores, main integration or publication is run.
