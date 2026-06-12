#!/usr/bin/env node
/**
 * PreToolUse hook: blocks subagent (Task/Agent) tool calls until
 * .briefing-ingested exists. Registered in .claude/settings.json under
 * PreToolUse with matcher "Task|Agent" — the subagent dispatch tool is
 * named "Task" in current Claude Code ("Agent" in older versions).
 * (Audit 2026-06: this was previously wired under SessionStart, where the
 * input JSON carries no tool_name, so the gate was a silent no-op.)
 *
 * After `make session`, Claude must fully ingest the session briefing before
 * launching any agents. This hook enforces that by checking for a flag file.
 *
 * The flag file is created by `scripts/mark-briefing-ingested.sh` which Claude
 * must call after confirming full briefing ingestion.
 *
 * Also blocks if usage stats haven't been emitted (checks .emit-stats-done
 * flag, which is auto-created by `scripts/emit.sh --stats` — no manual step
 * needed).
 */

const fs = require('fs');
const path = require('path');

// Read hook input from stdin
let input = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (chunk) => { input += chunk; });
process.stdin.on('end', () => {
  try {
    const data = JSON.parse(input);
    const toolName = data.tool_name || '';

    // Only gate subagent dispatch calls ("Task" in current Claude Code,
    // "Agent" in older versions)
    if (toolName !== 'Task' && toolName !== 'Agent') {
      // Allow all other tools
      console.log(JSON.stringify({ decision: "approve" }));
      return;
    }

    const projectRoot = process.env.PWD || process.cwd();
    // QW-5 (s469): the stamp writer (scripts/mark-briefing-ingested.sh) relocated
    // the flag to .state/stamps/briefing-ingested, with the legacy root location
    // (.briefing-ingested) as a fallback only when .state/ is absent. Probe the
    // canonical new path FIRST, then fall back — mirrors the writer + the other
    // readers (_session_active.py, scope-creep-detect.py). Before this fix (s649)
    // the hook read only the legacy path, so the gate was unsatisfiable via the
    // canonical script and silently blocked every agent launch.
    const briefingFlagNew = path.join(projectRoot, '.state', 'stamps', 'briefing-ingested');
    const briefingFlagLegacy = path.join(projectRoot, '.briefing-ingested');
    const briefingIngested = fs.existsSync(briefingFlagNew) || fs.existsSync(briefingFlagLegacy);
    const statsFlag = path.join(projectRoot, '.emit-stats-done');

    // Check if briefing was ingested
    if (!briefingIngested) {
      console.log(JSON.stringify({
        decision: "block",
        reason: "BLOCKED: You must fully ingest .session-briefing.md before launching agents.\n" +
          "1. Read the ENTIRE briefing (use Explore agent or sequential chunks)\n" +
          "2. Run the 6-dimension audit\n" +
          "3. Call: bash scripts/mark-briefing-ingested.sh\n" +
          "4. Then you may launch agents.\n" +
          "See memory: feedback_full_briefing_ingestion.md"
      }));
      return;
    }

    // Check if stats were emitted (flag auto-created by emit.sh --stats)
    if (!fs.existsSync(statsFlag)) {
      console.log(JSON.stringify({
        decision: "block",
        reason: "BLOCKED: You must emit usage stats before launching agents.\n" +
          "Run: bash scripts/emit.sh --stats\n" +
          "(Flag .emit-stats-done is created automatically by emit.sh --stats)"
      }));
      return;
    }

    // Both checks pass — allow the Agent call
    console.log(JSON.stringify({ decision: "approve" }));
  } catch (e) {
    // On error, don't block
    console.log(JSON.stringify({ decision: "approve" }));
  }
});
