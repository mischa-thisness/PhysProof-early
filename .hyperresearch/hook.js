#!/usr/bin/env node
/**
 * hyperresearch PreToolUse hook — advisory reminder that a local research
 * base exists. Not wired into the tracked .claude/settings.json: it is an
 * opt-in for machines that have hyperresearch installed. It never asks the
 * agent to avoid WebFetch or another permission-gated tool, and it names no
 * machine-specific path (hyperresearch must be on PATH).
 */
const fs = require('fs');
const path = require('path');

// Check if a .hyperresearch directory exists (vault is initialized)
function findVault() {
    let dir = process.env.CLAUDE_PROJECT_DIR || process.cwd();
    while (true) {
        if (fs.existsSync(path.join(dir, '.hyperresearch'))) return dir;
        const parent = path.dirname(dir);
        if (parent === dir) return null;
        dir = parent;
    }
}

const vault = findVault();
if (vault) {
    const msg = [
        'hyperresearch: this project has a local research base. If hyperresearch',
        'is installed, `hyperresearch search "<query>" -j` may already hold the',
        'source you are looking for. This is advisory only.',
    ].join('\n');
    process.stderr.write(msg + '\n');
}
