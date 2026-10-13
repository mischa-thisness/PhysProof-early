# Session vitals JSON contract, version 2

This contract was agreed with the frontend worker before implementation. It is
telemetry about a selected numbered project session, never session reservation
or authorization. JSON null means unknown; consumers must not coerce it to zero.

| Field | Meaning |
| --- | --- |
| `schema_version` | Integer 2. |
| `session_id` | Positive decimal string without leading zeroes, or null. Explicit selection, then explicit `PHYSPROOF_SESSION_ID`, then `.session-number`; invalid explicit identity never falls back. |
| `session_identity_source` | `explicit`, `environment`, `.session-number` or `unknown`. |
| `session_state` | `active`, `completed` or `unknown`. |
| `session_started_at` / `session_ended_at` | UTC ISO timestamps or null; active has an explicitly null end. |
| `session_elapsed_min` | Integer completed minutes from first dated start to first dated end, or measurement time while active; null for unknown window. |
| `session_clock_source` | `dated-session-events` or `unknown`. |
| `session_clock_reason` | Explanation for an unknown clock, otherwise null. |
| `session_start_source` / `session_end_source` | Project-relative archived event path, or null. |
| `ts` | UTC measurement timestamp. `received_at`, added by transport, is delivery time and cannot refresh the measurement. |
| `session_proofs` | Count of unique recorded `proved` events attributed to the selected session inside its dated window; null for unknown window. This is an event count, not a count of independently checked theorems. |
| `session_proofs_source` | `dated-session-events` or `unknown`. |
| `proof_velocity_h` | Recorded event count divided by completed elapsed minutes / 60; null when the window is unknown or shorter than one minute. |
| `active_agents`, `total_agents`, `tokens_per_proof`, `max_agent_ctx_pct`, `max_agent_name`, `compressions` | Null: no session-bound harness source is available. |
| `harness_metrics_status` / `harness_metrics_reason` | `unverified` and explanation. No newest-peer-Claude discovery supplies these values. |
| Existing `sorrys_open`, `sorrys_done`, `build_status`, `build_age_s`, `contagion_count`, `sorry_trajectory` | Existing independent project store/build derivations are preserved. |

The clock validates the archive's session ID, event ID/file name, boundary target,
UTC timestamp and path. Future, malformed, mismatched, unreadable or ambiguous
archive evidence remains unknown. Symlinked archive paths are rejected. Duplicate
ingestion starts retain the earliest start; the first valid end freezes the
clock, even if a later ingestion start exists for the same numbered session.
An end before the first start is inconsistent, so that window is unknown.

Frontend consumers must use measurement age, preserve nulls, and never advance
a completed clock. The independent frontend implementation and its tests are
owned by the `session-vitals-ui-2026-10-13` worker. This branch wires
`node tests/session-vitals-ui.mjs` unconditionally into both Make umbrellas;
integration must include that companion submission before running the umbrellas.
