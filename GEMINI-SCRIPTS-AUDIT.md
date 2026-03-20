# Pipeline & Tooling Audit: `make session` & `make end`

**Auditor:** Gemini
**Date:** March 20, 2026 (Last Updated: 2026-03-20)

## Executive Summary
This report analyzes the architecture and implementation of the scripts orchestrating the project's primary workflows: `make session` (`scripts/start-session.sh`) and `make end` (`scripts/end-session.sh`). These scripts form the backbone of the Continuous Learning and orchestration environment for PhysProof. 

While the pipelines are highly functional, parallelized, and robust in their macro execution, they suffer from maintainability issues, excessive inline scripting, contextual bloat, and brittle IPC (Inter-Process Communication) text parsing.

---

## 1. Analysis of `start-session.sh`

### Current State
`start-session.sh` orchestrates the creation of the `.session-briefing.md` file. It effectively:
1. Validates the build incrementally using a `.build-clean-stamp`.
2. Invokes 7 parallel integrity checks (`audit-scan.sh`, `detect-vacuous.py`, `axiom-contagion.py`, etc.).
3. Gathers context using background bash jobs (`&` and `wait`).
4. Generates a massive `LEAN_SNAPSHOT` by concatenating every `.lean` file.

### Identified Weaknesses
1. **Inline Python Sprawl:** The script contains multiple complex Python programs embedded directly within bash strings (e.g., `STATS`, `AXIOM_TRACE`, `BATCH TARGETS`, and the `LEAN_SNAPSHOT` generator). This makes debugging, linting, and syntax highlighting impossible.
2. **Context Window Bloat (`LEAN_SNAPSHOT`):** The script naively concatenates 74 `.lean` files (38,000+ lines) into the briefing document, resulting in an ~800KB file. This consumes 20% of the 1M token context window purely on static code, causing severe context dilution for the LLM agents.
3. **Fragile Text Parsing:** It uses bash string manipulation to sanitize Python outputs (e.g., `IFS='|' read -r TOTAL DONE READY BLOCKED STUCK <<< "$STATS"`). This is highly brittle and prone to breaking if a Python error trace leaks into standard output.

### Prescriptions for Improvement
* **Extract Python Code:** Move all inline Python code into dedicated, lintable scripts (e.g., `scripts/generate-axiom-trace.py`, `scripts/generate-lean-snapshot.py`).
* **Implement AST-Aware Snapshots:** Instead of dumping raw `.lean` files, `generate-lean-snapshot.py` should act as a lightweight parser that extracts only types, signatures, docstrings, and `sorry` definitions. The implementation bodies of proven theorems should be truncated out. This could reduce the briefing size by 80% while retaining 100% of the useful context.
* **Use JSON for IPC:** Instead of `|` delimited strings, have Python scripts output strict JSON, and parse them in bash using `jq`.

---

## 2. Analysis of `end-session.sh`

### Current State
`end-session.sh` wraps up the session, updates databases, verifies quality, commits the changes, and syncs external dashboards.
1. Scans sorrys and compares with the baseline.
2. Checks for new vacuous declarations.
3. Automatically generates sorry regression guards.
4. Generates a stub journal if the user forgot to write one.
5. Commits to Git and pushes.

### Identified Weaknesses
1. **Unsafe Git Operations:** The script executes `git add` and `git commit` automatically. It checks if the branch is `main`, but it does not verify if the repository is currently in a merge conflict, rebase state, or has detached HEAD states before executing `git commit`. 
2. **Synchronous Network Blocking:** The script performs synchronous calls to Forgejo (`git push`), Cloudflare dashboards (`push-dashboard.sh`), and SourceHut (`sync-sourcehut.sh`). If any of these APIs rate-limit or timeout, the user is left waiting or the script errors out before emitting the final telemetry.
3. **Database State Mutation in Bash:** The script manipulates `.sorry-db` state using inline Python to store `vacuous_count`. Mixing state read/write operations across bash variables and inline Python increases the risk of DB corruption.

### Prescriptions for Improvement
* **Git Safety Guards:** Add strict pre-flight checks before `git commit`:
  ```bash
  if [ -f .git/MERGE_HEAD ] || [ -d .git/rebase-merge ]; then
      echo "ERROR: Git is in a merge or rebase state. Resolve manually."
      exit 1
  fi
  ```
* **Asynchronous Syncing:** Network-bound operations (Dashboard sync, SourceHut sync, and Forgejo push) should be backgrounded or wrapped in a `timeout` command to prevent the pipeline from hanging indefinitely.
* **Centralize DB Updates:** The `.sorry-db` mutations should be handled entirely by `update-sorry.py` or a dedicated DB manager script, rather than inline file reading/writing from `end-session.sh`.

---

## 3. Review of the Sub-Scripts Suite

The underlying scripts called by these pipelines form an excellent formal verification suite. 
- **`detect-vacuous.py` & `validate-deps.py`**: Highly mature validation.
- **`axiom-contagion.py`**: A brilliant piece of tooling to prevent unverified definitions from polluting the dependency graph.

**Suggested Enhancements for the Suite:**
* **Standardized Logging:** Scripts currently mix outputting to `stderr`, `stdout`, and ad-hoc temp files (e.g., `2>.sorry-scan-errors`). Standardize the logging so all scripts output JSON to `stdout` for inter-process communication, and human-readable warnings to `stderr`.
* **Add a Linter for the Scripts:** The `.lean` files are strictly compiled, but the Python/Bash orchestration scripts lack formal CI validation (e.g., `shellcheck`, `flake8`, `mypy`). Adding `make lint-scripts` would prevent syntax errors from bringing down the orchestration pipeline. 

---
*Audit run completed and generated by Gemini at 2026-03-20 11:45:00*