#!/usr/bin/env node
/**
 * PreToolUse hook: blocks Agent tool calls until .briefing-ingested exists.
 *
 * After `make session`, Claude must fully ingest the session briefing before
 * launching any agents. This hook enforces that by checking for a flag file.
 *
 * The flag file is created by `scripts/mark-briefing-ingested.sh` which Claude
 * must call after confirming full briefing ingestion.
 *
 * Also blocks if emit-stats hasn't been called (checks .emit-stats-done flag,
 * which is auto-created by emit-stats.sh — no manual step needed).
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

    // Only gate Agent tool calls
    if (toolName !== 'Agent') {
      // Allow all other tools
      console.log(JSON.stringify({ decision: "approve" }));
      return;
    }

    const projectRoot = process.env.PWD || process.cwd();
    const briefingFlag = path.join(projectRoot, '.briefing-ingested');
    const statsFlag = path.join(projectRoot, '.emit-stats-done');

    // Check if briefing was ingested
    if (!fs.existsSync(briefingFlag)) {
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

    // Check if emit-stats was called (flag auto-created by emit-stats.sh)
    if (!fs.existsSync(statsFlag)) {
      console.log(JSON.stringify({
        decision: "block",
        reason: "BLOCKED: You must emit usage stats before launching agents.\n" +
          "Run: ./scripts/emit-stats.sh\n" +
          "(Flag .emit-stats-done is created automatically by emit-stats.sh)"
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
