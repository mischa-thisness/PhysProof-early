## Instructions for Your Running Claude Code Session

Paste this into your Claude Code session at https://claude.ai/code/session_01SKmmxy2efGMEawzMYDfkxH:

---

### Install the continuous learning tooling.

1. Download and extract the tooling package to the project root:

```bash
# If you downloaded physproof-tooling.tar.gz to ~/Downloads:
cd /path/to/PhysProof
tar xzf ~/Downloads/physproof-tooling.tar.gz

# Or if you have the install-tooling.sh and scripts/ directory:
bash install-tooling.sh
```

Alternatively, create each file manually:

```bash
mkdir -p scripts JOURNAL
chmod +x scripts/*.sh
```

2. Run the initial setup:

```bash
# Scan all sorry's in the project and build the database
make scan

# Check project builds
make build

# See what's ready to work on
make targets
```

3. Before each work session:

```bash
make session
# This generates .session-briefing.md with:
#   - Build status
#   - Sorry progress stats
#   - Top proof targets ranked by impact
#   - Previous session notes
#   - Accumulated lessons
```

4. During the session, use the lean oracle for structured error feedback:

```bash
# Full project
make build

# Single module (much faster iteration)
make check F=Analysis.UnboundedOperator.Basic
```

5. To update sorry status after proving something or getting stuck:

```bash
# List all sorry's
python3 scripts/update-sorry.py --list

# Mark as done
python3 scripts/update-sorry.py IsSelfAdjoint.isClosed --status done

# Mark as stuck with notes
python3 scripts/update-sorry.py spectral_theorem --status stuck --notes "Need bounded transform first"

# Set dependencies
python3 scripts/update-sorry.py stones_theorem --blocked-by spectral_theorem_unbounded
python3 scripts/update-sorry.py spectral_theorem_unbounded --blocks "stones_theorem,yang_mills_mass_gap"

# Bump attempt count
python3 scripts/update-sorry.py spectrum_real --bump
```

6. End each session:

```bash
# Writes journal, rescans sorry's, updates CLAUDE.md, commits
make end MSG="session 3: proved spectrum_real, started spectral measures"
```

### The workflow loop:

```
make session                    # prepare context
  → Claude Code reads .session-briefing.md
  → picks highest-impact sorry
  → works in edit → lake build → fix loop
  → writes JOURNAL/session-NNN.md
  → updates .sorry-db via update-sorry.py
make end MSG="what I did"       # wrap up, commit
```

### File reference:

```
scripts/
  sorry-scan.sh           Scan .lean files → .sorry-db
  next-target.py          Rank sorry's by impact score
  update-sorry.py         Update sorry status/notes/deps
  lean-oracle.sh          Structured lake build feedback
  start-session.sh        Generate .session-briefing.md
  end-session.sh          Wrap up + commit + summary
  update-claude-context.sh  Append project state to CLAUDE.md

JOURNAL/
  lessons-learned.md      Accumulated cross-session insights
  session-001.md          Per-session logs (created during sessions)

.sorry-db                 JSON database of all sorry's
.session-briefing.md      Generated context for current session
```
