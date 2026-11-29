---
name: push-dashboard.sh needs PHYSPROOF_DASH_URL
description: push-dashboard.sh requires PHYSPROOF_DASH_URL env var — without it the sync silently skips
type: feedback
---

`scripts/push-dashboard.sh` requires `PHYSPROOF_DASH_URL=https://physproof.thisness.us` to be set. Without it, the script says "⚠ PHYSPROOF_DASH_URL not set. Skipping dashboard sync." but earlier versions may have appeared to succeed.

**Why:** The env var isn't set in the default shell profile. The `make session` flow sets it, but ad-hoc runs of `push-dashboard.sh` miss it.

**How to apply:** Always run: `PHYSPROOF_DASH_URL=https://physproof.thisness.us bash scripts/push-dashboard.sh`
