# PhysProof Repository Summary

Based on an analysis of the repository files, here is a breakdown of what each folder and file does.

## 1. Core Lean 4 Source Code
These files contain the actual mathematical formalization project and its package configuration.
- **`PhysProof/`**: The main source directory for [.lean](file:///Users/m/projects/PhysProof/PhysProof.lean) files, organized into sub-areas like `Algebra/`, `Analysis/`, `Geometry/`, `Physics/`, `Foundations/`, and `Targets/`.
- **[PhysProof.lean](file:///Users/m/projects/PhysProof/PhysProof.lean)**: The main entry point file for the Lean project.
- **[lakefile.toml](file:///Users/m/projects/PhysProof/lakefile.toml) / [lake-manifest.json](file:///Users/m/projects/PhysProof/lake-manifest.json) / [lean-toolchain](file:///Users/m/projects/PhysProof/lean-toolchain)**: The standard Lean 4 package and build configuration files.
- **[Makefile](file:///Users/m/projects/PhysProof/Makefile)**: Exposes high-level commands for building (`make build`), checking modules (`make check`), and managing sessions.

## 2. Claude AI / Session Automation
A significant portion of the repository is dedicated to continuous learning and automation tailored for AI sessions (like Claude).
- **`scripts/`**: Contains Python and Bash scripts that manage the "sorry" proofs database, build logs, and session workflows (e.g., [sorry-scan.sh](file:///Users/m/projects/PhysProof/sorry-scan.sh), [bridge-journals.py](file:///Users/m/projects/PhysProof/scripts/bridge-journals.py), [lean-oracle.sh](file:///Users/m/projects/PhysProof/lean-oracle.sh), [next-target.py](file:///Users/m/projects/PhysProof/next-target.py)).
- **`JOURNAL/`**: Stores markdown records (`session-XXX.md`) of each coding session.
- **[.sorry-db](file:///Users/m/projects/PhysProof/.sorry-db) & [.session-briefing.md](file:///Users/m/projects/PhysProof/.session-briefing.md)**: Tracking data structure and briefing generated automatically to monitor unproven theorems ("sorries").
- **[start-session.sh](file:///Users/m/projects/PhysProof/start-session.sh), [end-session.sh](file:///Users/m/projects/PhysProof/end-session.sh) & others**: Small wrapper scripts in the root directory that delegate to the actual scripts inside `scripts/`.
- **`.claude/`**: Likely contains AI configuration or bridging data.

## 3. Dashboard Web App
A dashboard used to visualize the progress of the proofs.
- **`dashboard/`**: Contains a Cloudflare App / Node.js backend (with [package.json](file:///Users/m/projects/PhysProof/dashboard/package.json), [wrangler.toml](file:///Users/m/projects/PhysProof/dashboard/wrangler.toml), etc.) to serve the dashboard.

## 4. Documentation & Assets
- **[CLAUDE.md](file:///Users/m/projects/PhysProof/CLAUDE.md), [SETUP-INSTRUCTIONS.md](file:///Users/m/projects/PhysProof/SETUP-INSTRUCTIONS.md), [README.md](file:///Users/m/projects/PhysProof/README.md), [EMIT-PROTOCOL.md](file:///Users/m/projects/PhysProof/EMIT-PROTOCOL.md), [lessons-learned.md](file:///Users/m/projects/PhysProof/lessons-learned.md)**: AI context, project guidelines, and human-readable documentation.
- **`docs/`**: Additional long-form documentation (e.g., [TODO-live-dashboard.md](file:///Users/m/projects/PhysProof/docs/TODO-live-dashboard.md), `phase-audit-*.md`, [linearpmap-analysis.md](file:///Users/m/projects/PhysProof/docs/linearpmap-analysis.md)).
- **[alffa.svg](file:///Users/m/projects/PhysProof/alffa.svg), [logo.svg](file:///Users/m/projects/PhysProof/logo.svg)**: Vector assets for the project or dashboard.

## 5. Stale or Unneeded Files / Folders (Action Needed)

I have identified the following files and folders that appear to be stale or mistakenly created:

### Erroneous Brace Expansion Folders
These directories were almost certainly created by running a command like `mkdir -p {scripts,JOURNAL}` in a shell that didn't support brace expansion (like [sh](file:///Users/m/projects/PhysProof/bootstrap.sh) instead of `bash` or `zsh`). They are completely empty and safe to delete:
- **`{scripts,JOURNAL}/`** (in root)
- **`dashboard/{src,scripts}/`** (in `dashboard/`)

### Leftover Archives
There are a couple of tarballs sitting in the project root that appear to be outdated backups or extraction artifacts. Unless you specifically need to keep them for archival reasons, they can be removed:
- **`dashboard-v2.tar.gz`**
- **`physproof-tooling.tar.gz`**
