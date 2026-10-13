# Daemon launcher lifetime repair

Fresh base: `6e6a59ec36c05874dc43829382b87d164657e56e`. Worker task: `session-daemon-detach-2026-10-13`; no session assigned.

`make metrics` returned zero on the original production run, but both launched daemon generations subsequently disappeared. Preserve that failed acceptance; later timer-launched daemons do not replace it. The retained sanitized original receipt hashes bind this observation.

An isolated Unified Exec probe launched two harmless heartbeat producers with identical nohup/stdio/FD9 handling. The producer left in the caller process group disappeared after one heartbeat. The setsid producer kept its exact PID/start tick and produced65 heartbeats by64.7 seconds; its full log subsequently records its own145-second deadline exit. No production process was signalled. The observed failure is compatible with command-runner group cleanup, but the probe does not identify the exact signal used against the earlier production PIDs.

Both real launcher commands now use `nohup setsid` without `--fork`, retaining `$!`, existing readiness checks, and closed stdio/FD9. Missing setsid fails after the canonical guard and before locks, cleanup, signals or registry changes. The auto-wired daemon suite has26 tests, including actual extracted launcher functions with harmless producers, exact PID/session/group/identity checks, released startup lock, and advancing heartbeats after cleanup of the fixture launcher group. Three deliberate negative controls independently remove sysmetrics detachment, inverter detachment, or the dependency check and fail the targeted test.

No supervisor, service, readiness interval, dashboard, session allocation, or scientific counts changed. Detachment does not protect against whole-cgroup shutdown or arbitrary signals. The named integrator still needs final source/build/smoke gates and controlled runtime acceptance; this worker submission is not publication or acceptance.
