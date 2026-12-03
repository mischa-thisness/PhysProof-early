// What host and home telemetry the public Worker may show to anonymous
// readers. The build host's gauges (sysmetrics), the agent's usage gauges
// (context-usage, usage-limits) and the Home Assistant readings
// (inverter-state) are private by default: they are served in full only to a
// request that carries a valid write key. No imports, so node tests load it.
//
// PUBLIC_TELEMETRY (Worker var or secret):
//   unset / "off"  anonymous readers get none of them (the default)
//   "coarse"       anonymous readers get build-progress sysmetrics only,
//                  projected onto COARSE_SYSMETRICS_FIELDS; usage gauges and
//                  home sensors stay private
// Any other value is treated as "off".
export function publicTelemetryMode(env) {
  const v = env && typeof env.PUBLIC_TELEMETRY === "string" ? env.PUBLIC_TELEMETRY.trim().toLowerCase() : "";
  return v === "coarse" ? "coarse" : "off";
}

// Fields that identify the host or its patch level and reboot cadence. They
// are dropped from every stored sample, whoever sent it (older emitters still
// post them).
const HOST_IDENTIFYING_FIELDS = ["kernel", "uptime", "os", "hostname", "boot_time"];

function stripProcIds(list) {
  return Array.isArray(list) ? list.map(p => {
    if (!p || typeof p !== "object") return p;
    const { pid, ...rest } = p;
    return rest;
  }) : list;
}

export function scrubSysmetricsSample(sample) {
  if (!sample || typeof sample !== "object" || Array.isArray(sample)) return sample;
  const out = { ...sample };
  for (const f of HOST_IDENTIFYING_FIELDS) delete out[f];
  if ("lean_procs" in out) out.lean_procs = stripProcIds(out.lean_procs);
  if ("lake_procs" in out) out.lake_procs = stripProcIds(out.lake_procs);
  return out;
}

// Build progress and load, nothing physical (no temperature or power draw)
// and nothing that identifies the machine.
export const COARSE_SYSMETRICS_FIELDS = [
  "sampled_at", "received_at", "cpu_avg", "cpu_count", "mem_pct", "mem_total_gb", "mem_avail_gb", "mem_used_gb",
  "swap_pct", "disk_pct", "lean_count", "lean_rss_gb", "lake_building", "lake_count",
  "build_completed", "build_total", "build_elapsed_s", "verified_build_revision", "verified_build_at",
  "claude_agents", "worktree_agents",
];

function coarseProcs(list, fields) {
  if (!Array.isArray(list)) return [];
  return list.map(p => {
    const o = {};
    if (p && typeof p === "object") for (const f of fields) if (f in p) o[f] = p[f];
    return o;
  });
}

export function coarseSysmetricsSample(sample) {
  if (!sample || typeof sample !== "object" || Array.isArray(sample)) return null;
  const out = {};
  for (const f of COARSE_SYSMETRICS_FIELDS) if (f in sample) out[f] = sample[f];
  out.lean_procs = coarseProcs(sample.lean_procs, ["module", "rss_mb", "elapsed_s"]);
  out.lake_procs = coarseProcs(sample.lake_procs, ["module", "elapsed_s"]);
  return out;
}

export function coarseSysmetrics(ring) {
  return Array.isArray(ring) ? ring.map(coarseSysmetricsSample).filter(Boolean) : null;
}
