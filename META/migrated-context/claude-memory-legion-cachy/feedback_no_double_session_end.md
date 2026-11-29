---
name: No double session_end emit
description: Never manually emit session_end — make end handles it automatically
type: feedback
---

Do NOT manually call `./scripts/emit.sh session_end` before running `make end`. The `make end` script (step 9) emits session_end automatically. Emitting it manually creates duplicate "DONE" events on the live dashboard.

**Why:** Session 077 showed two "DONE 077" events — one from manual emit, one from make end.

**How to apply:** Only emit session_start, strategy, proved, insight, build, context, and milestone events manually. Let make end handle session_end.
