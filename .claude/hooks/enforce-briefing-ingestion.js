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

    // CLAUDE_PROJECT_DIR is injected by Claude Code and is cwd-independent
    // (verified 2026-08-11). `process.env.PWD || process.cwd()` was the old
    // resolution and drifted with the session cwd — from an agent worktree or
    // .lake/packages it probed a .state/ that does not exist, so the gate read
    // "not ingested" for reasons unrelated to ingestion. Same defect class as
    // the exit-127 hook-path bug fixed in .claude/settings.json.
    const projectRoot = process.env.CLAUDE_PROJECT_DIR || process.env.PWD || process.cwd();

    // ---- The documentation contract, MEASURED ---------------------------
    //
    // This gate used to check a flag file that Claude created for itself by
    // running scripts/mark-briefing-ingested.sh. That is self-attestation:
    // the channel being audited is the one filing the report. Measured cost
    // of trusting it (50 transcripts, 2026-07-24 -> 2026-08-11): median 0 of
    // 36 mandated docs read per session, 19 of 25 sessions reading zero —
    // with the flag present every time.
    //
    // scripts/verify-docs-read.py reads the session TRANSCRIPT instead, which
    // the harness writes and Claude does not compose. Exit 0 = contract met,
    // 1 = files unread, 2 = undetermined.
    const verifier = path.join(projectRoot, 'scripts', 'verify-docs-read.py');
    let verdict = null;
    if (fs.existsSync(verifier)) {
      // Measure the SUBJECT, not the neighbour (s856). The hook input names
      // the CALLING session's transcript (data.transcript_path). Without it
      // the verifier falls back to newest-mtime in the shared project
      // transcript dir — in a multi-seat tree (33 live sessions measured
      // s856, one a busy autonomous loop writing continuously) that samples
      // whichever peer wrote last: a fully-compliant dispatcher read 0/40
      // twice in one hour, and a non-compliant one could equally free-ride
      // on a compliant peer's transcript. Same instrument class as the
      // header-budget probe that measured absent chrome (s851): assert the
      // subject exists before trusting the measurement.
      const vArgs = [verifier, '--json'];
      if (typeof data.transcript_path === 'string' && data.transcript_path) {
        vArgs.push('--transcript', data.transcript_path);
      }
      const r = require('child_process').spawnSync(
        'python3', vArgs,
        { cwd: projectRoot, encoding: 'utf8', timeout: 10000 });
      try { verdict = JSON.parse(r.stdout); } catch (e) { verdict = null; }
    }

    if (verdict && verdict.status === 'incomplete') {
      const missing = (verdict.unread || []).concat(
        (verdict.partial || []).map((f) => f + '  (partial read — does not count)'));
      const shown = missing.slice(0, 40);
      console.log(JSON.stringify({
        decision: "block",
        reason:
          "BLOCKED: the documentation contract is not met.\n\n" +
          `${verdict.read}/${verdict.mandated} mandated files fully read; ` +
          `${verdict.unread_count} unread, ${verdict.partial_count} partial.\n\n` +
          "Read these with the Read tool (whole file — no offset/limit):\n" +
          shown.map((f) => "  - " + f).join("\n") +
          (missing.length > shown.length
            ? `\n  ... and ${missing.length - shown.length} more` : "") +
          "\n\nThis is measured from the session transcript, not self-reported, " +
          "so re-running a flag script will not clear it. " +
          "Verify yourself with: python3 scripts/verify-docs-read.py\n" +
          "Contract: CLAUDE.md § Reference Documents. Manifest: scripts/mandatory_docs.py."
      }));
      return;
    }

    if (verdict && verdict.status === 'undetermined') {
      // Cannot tell is not the same as compliant — say so, but do not wedge
      // the session on an infrastructure failure.
      console.log(JSON.stringify({
        decision: "approve",
        systemMessage: "Docs-contract verifier could not find a transcript; " +
          "compliance is UNVERIFIED for this dispatch, not confirmed."
      }));
      return;
    }

    const statsFlag = path.join(projectRoot, '.emit-stats-done');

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
