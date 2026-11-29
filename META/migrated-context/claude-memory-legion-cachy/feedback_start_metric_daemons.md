---
name: Start metric daemons at session start
description: push-inverter.sh and emit-sysmetrics.py die between sessions — must restart each time
type: feedback
originSessionId: 58de4de9-f2f3-4930-8733-dae51e47f6b2
---
The metric daemons (push-inverter.sh, emit-sysmetrics.py) run in foreground shells that die when the session ends. They are NOT auto-started by `make session`. Start them early in each session:

```bash
python3 scripts/emit-sysmetrics.py --interval 30 &
bash scripts/push-inverter.sh --loop 60 &
```

**Why:** User expects live system metrics (CPU/RAM/load), power/solar/battery, AS7341 light spectrum, and bird counts on the dashboard throughout every session. Session 187: user was frustrated these weren't syncing because daemons weren't started.

**How to apply:** After `make session` completes, start both daemons before doing any proof work. Consider adding to a `make session` post-hook for persistence.
