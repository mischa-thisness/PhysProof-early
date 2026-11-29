thread_id: 01a0bca4-df41-7460-9911-e24e0eb20e06
updated_at: 2026-09-18T18:12:35+00:00
rollout_path: /Users/m/.codex/sessions/2026/09/19/rollout-2026-09-19T20-28-36-01a0bca4-df41-7460-9911-e24e0eb20e06.jsonl
cwd: /Users/m/projects/PhysProof-alpha

# Claude Code doctor audit and cleanup completed

Rollout context: Read-only diagnostics were run in `/Users/m/projects/PhysProof-alpha`, followed by user-approved cleanup.

## Task 1: Diagnose Claude Code setup

Outcome: success

Key steps:
- Verified native Claude Code install at `~/.local/bin/claude`, version 2.1.274 before update, no npm leftovers, and valid PATH/configuration.
- Parse-checked user/project settings and project skills; all valid.
- Audited 29 transcripts across 4 projects covering 32 days.
- Found seven unused Claude.ai/plugin connectors, an unused `agentchattr` MCP inherited from `/Users/m/projects/.mcp.json`, and a 30-second startup timeout attributed to that server.
- Confirmed auto mode was already enabled, hooks had no timeouts, and no recurring permission denial pattern warranted broader pre-approval.

Reusable knowledge:
- Project-specific MCP exclusions are stored in `~/.claude.json` under `.projects[project].disabledMcpServers`.
- Parent-directory `.mcp.json` can affect all nested projects; this project inherits `agentchattr` from `/Users/m/projects/.mcp.json`.
- Project-local MCP exclusions belong in `.claude/settings.local.json`, which is gitignored.
- The project’s checked-in `CLAUDE.md` requires restating goal, approach, and touched files before non-trivial edits, conflicting with the global execution-first memory instruction; this was deliberately left unresolved for user decision.

References:
- Project: `/Users/m/projects/PhysProof-alpha`
- Disabled connectors: `claude_ai:Notion:Notion`, `claude_ai:Figma:Figma`, `claude_ai:Claude Docs:Claude Docs`, `claude_ai:Google Drive:Google Drive`, `claude_ai:Google Calendar:Google Calendar`, `claude_ai:Context7:Context7`, `claude_ai:Excalidraw:Excalidraw`
- Backup: `~/.claude.json.doctor-backup-20260918-121205`

## Task 2: Apply approved cleanup

Outcome: success

Preference signals:
- The user selected “Clean up everything (recommended)” -> for similar diagnostics, the user may prefer applying the complete reversible cleanup rather than choosing each item individually, when clearly presented with rollback details.

Key steps:
- Added the seven unused connector names to this project’s `disabledMcpServers` list in `~/.claude.json` and verified them.
- Created `.claude/settings.local.json` containing `disabledMcpjsonServers: ["agentchattr"]`; JSON parsing and gitignore coverage were verified.
- Ran `claude update`; version advanced successfully from 2.1.274 to 2.1.277.

Failures and how to do differently:
- The reported latest version was 2.1.276, but 2.1.277 became available during the update; report the post-update version as authoritative.
- Changes take effect in the next session because MCP loading occurs at startup.

References:
- `.claude/settings.local.json` is ignored by `.gitignore` and was not shown by `git status`.
- Update verification: `2.1.277 (Claude Code)`; exit code 0.
