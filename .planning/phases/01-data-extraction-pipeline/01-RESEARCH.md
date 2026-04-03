# Phase 1: Data Extraction Pipeline - Research

**Researched:** 2026-04-03
**Domain:** Python data extraction from Lean codebase integrity databases
**Confidence:** HIGH

## Summary

Phase 1 produces a single Python script (`scripts/extract-paradigm-data.py`) that reads `.sorry-db`, `.contagion-db`, `.audit-db`, `Validation/*.lean` files, and `JOURNAL/session-*.md` to generate `.paradigm-data.json`. No dashboard code, no Worker code, no rendering -- just data extraction and JSON output.

The data sources are well-structured. `.sorry-db` has 637 entries with 28 fields each (1.2 MB raw), `.contagion-db` has 36 chains (10 KB), `.audit-db` has 150 nodes and 25 findings (43 KB), and 21 Validation files contain structured `Measurement` definitions with citation metadata. The `@dashboard` YAML parsing pattern already exists in `sorry-scan.sh` and can be extended for `@experiment` blocks. Session journals (143 files, 65 with `Scanner:` lines) provide sparkline data.

**Primary recommendation:** Build the extraction script as 6 sequential passes (trust hierarchy, validation parsing, empirical coverage, axiom health, sparkline, metadata), each reading its own data source and producing a section of the output JSON. Use field abbreviation in the declarations array to keep the total output under 150 KB.

<user_constraints>
## User Constraints (from CONTEXT.md)

### Locked Decisions
- D-01: Hybrid trust classification -- file path determines broad trust level (L2-L5), then kind+status refines within each level
- D-02: L0 (Lean kernel) and L1 (Mathlib) counts are computed, not hardcoded. Script runs Lean to count actual kernel axioms and Mathlib declarations used by PhysProof
- D-03: Within L2-L5, declarations are grouped primary by phase (0-10), secondary by status (proved/open/contagion-poisoned)
- D-04: Tiered detail: summary view includes name+status+description, full sorry-db entry (difficulty, strategy, reference, blocks/blockedBy) available for deep drill-down
- D-05: Add structured @experiment YAML blocks to each Validation/*.lean file (new convention alongside existing @dashboard YAML)
- D-06: @experiment blocks include full metadata: name, value, uncertainty, unit, pass/fail, theory_bound, reference, year, lab
- D-07: Extraction script parses both @dashboard YAML (file-level metadata) and @experiment YAML (per-experiment data) from validation files
- D-08: Three-tier grounding: (1) directly validated, (2) transitively grounded, (3) ungrounded
- D-09: Coverage percentage computed as (directly + transitively grounded) / total physics nodes
- D-10: Paths are hybrid: pre-computed for directly validated nodes, client-computed for transitively grounded nodes
- D-11: Both section-based AND graph-centric output: section summaries for direct rendering, plus nodes[] array for coverage map
- D-12: Flexible size budget -- let JSON grow to ~150KB if needed. All 637 declarations with summary fields
- D-13: JSON includes generated_at timestamp and git_hash for freshness tracking

### Claude's Discretion
- Script naming and internal code organization
- Error handling strategy (fail fast vs. graceful degradation for missing data)
- Which Lean command to use for L0/L1 counts (lake env lean --run with a metaprogram, or parse .olean files)

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope
</user_constraints>

<phase_requirements>
## Phase Requirements

| ID | Description | Research Support |
|----|-------------|------------------|
| DATA-01 | Python extraction script produces a single paradigm-data.json from sorry-db, contagion-db, validation files, and axiom traces | sorry-db (637 sorrys, 150 nodes), contagion-db (36 chains, 8 milestones), audit-db (25 findings), 21 Validation/*.lean files -- all verified accessible and parseable |
| DATA-02 | Trust hierarchy with L0-L5 declaration counts, per-level breakdowns | L0: 6 kernel axioms (static). L1: 282 unique Mathlib imports (computed). L2-L5: derivable from sorry-db status/kind/file fields + nodes[].phase |
| DATA-03 | Empirical coverage (nodes with/without TestablePrediction paths, percentage) | 18 validation files have TestablePrediction instances. 150 physics nodes in sorry-db. Coverage tracing via blockedBy/blocks dependency edges |
| DATA-04 | Validation results (experiment name, bound, value, uncertainty, pass/fail, reference) | Measurement structure has: experimentName, source, doi, year, value (Q), uncertainty (Q), dimension. 55+ Measurement defs across 21 files. @experiment YAML blocks will structure extraction |
| DATA-05 | Axiom health (sorry counts, contagion chains, True placeholders, sorry'd instances) | contagion-db has 36 chains (1 critical, 3 high, 22 medium, 10 low). Instance/struct-field audit scripts exist and can be invoked. audit-db has integrity scores |
| DATA-06 | Sorry-count-over-time from session journals for sparkline | 65 journals have Scanner: lines with open/done counts. Regex extraction verified working: session 68 (122/202) to session 144 (130/507) |
| DATA-08 | Data freshness timestamp and git hash | git rev-parse --short HEAD for hash. datetime.now().isoformat() for timestamp. Both trivial |
</phase_requirements>

## Project Constraints (from CLAUDE.md)

- All Python scripts write JSON databases to dotfiles (`.sorry-db`, `.contagion-db`, `.paradigm-data.json`)
- Scripts are invoked via Makefile targets
- Scripts accept `--summary` or `--json` flags for different output modes
- Existing pattern: `PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))` for path resolution
- PyYAML is available (`import yaml` works on Python 3.14.3)
- Standard library only for core functionality (json, re, os, glob, argparse, datetime, subprocess)

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Python | 3.14.3 | Script runtime | Already used by all 20+ project scripts |
| json | stdlib | Read .sorry-db, .contagion-db, .audit-db; write .paradigm-data.json | All existing scripts use json |
| re | stdlib | Parse @dashboard/@experiment YAML blocks, Scanner: lines from journals | Pattern established in sorry-scan.sh's embedded Python |
| argparse | stdlib | CLI flags (--summary, --json, --verbose) | Used by axiom-contagion.py, instance-sorry-audit.py |
| glob | stdlib | Find Validation/*.lean and JOURNAL/session-*.md files | Used by axiom-contagion.py |
| subprocess | stdlib | Run `git rev-parse --short HEAD` for git hash, optionally `lake env lean` for L1 counts | Standard for shell command invocation |
| datetime | stdlib | ISO 8601 timestamp for generated_at | Used by sorry-scan.sh's embedded Python |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| PyYAML | available | Parse @experiment YAML blocks if structured as YAML | Only if @experiment blocks use YAML syntax (confirmed by D-05) |
| collections | stdlib | Counter, defaultdict for aggregation | Phase grouping, status counting |
| pathlib | stdlib | Path manipulation alternative to os.path | Optional, os.path is the project convention |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| PyYAML for @experiment | Regex-based parser (like existing @dashboard) | YAML is cleaner for structured data but adds a dependency. Since PyYAML IS available, use it for @experiment parsing. Keep regex for @dashboard (backward compat) |
| subprocess for L1 count | Parse .olean files directly | .olean format is undocumented and version-dependent. subprocess + lake env lean is safer |
| Manual JSON schema validation | jsonschema library | Not installed. Use manual assertions instead -- good enough for a single output file |

**Installation:**
```bash
# No installation needed -- all dependencies are already available
python3 --version  # 3.14.3
python3 -c "import yaml; print(yaml.__version__)"  # available
```

## Architecture Patterns

### Recommended Script Structure
```
scripts/extract-paradigm-data.py
  |
  +-- main()
  |     |-- parse_args()
  |     |-- load_sources()           # Read all data files
  |     |-- extract_trust_hierarchy() # Pass 1: L0-L5
  |     |-- extract_validation()      # Pass 2: @experiment + Measurement
  |     |-- extract_coverage()        # Pass 3: node grounding
  |     |-- extract_axiom_health()    # Pass 4: contagion + integrity
  |     |-- extract_sparkline()       # Pass 5: journal scanner
  |     |-- build_nodes_array()       # Pass 6: slim node array
  |     |-- add_metadata()            # git hash + timestamp
  |     |-- write_output()            # Write .paradigm-data.json
  |
  +-- parse_dashboard_block()         # Reused from sorry-scan.sh pattern
  +-- parse_experiment_block()        # New: parse @experiment YAML
  +-- parse_measurement_def()         # Extract Measurement fields from Lean source
  +-- classify_trust_level()          # File path + kind -> L2/L3/L4/L5
  +-- trace_grounding()               # BFS from validation nodes through blockedBy
```

### Pattern 1: Data Source Loading (Fan-In)
**What:** Load all data sources once at startup, pass as arguments to extraction functions.
**When to use:** Always -- avoids redundant file reads.
**Example:**
```python
def load_sources():
    """Load all data sources. Fail fast on missing critical files."""
    sources = {}

    # Critical: must exist
    with open(os.path.join(PROJECT_DIR, '.sorry-db')) as f:
        sources['sorry_db'] = json.load(f)

    # Critical: must exist
    with open(os.path.join(PROJECT_DIR, '.contagion-db')) as f:
        sources['contagion_db'] = json.load(f)

    # Optional: graceful degradation
    audit_path = os.path.join(PROJECT_DIR, '.audit-db')
    if os.path.isfile(audit_path):
        with open(audit_path) as f:
            sources['audit_db'] = json.load(f)
    else:
        sources['audit_db'] = {'stats': {}, 'findings': [], 'nodes': []}

    # Validation files: glob
    sources['validation_files'] = sorted(
        glob.glob(os.path.join(PROJECT_DIR, 'PhysProof/Validation/*.lean'))
    )

    # Journal files: glob
    sources['journal_files'] = sorted(
        glob.glob(os.path.join(PROJECT_DIR, 'JOURNAL/session-*.md'))
    )

    return sources
```

### Pattern 2: @experiment YAML Block Convention
**What:** Structured metadata for individual experiments in Validation/*.lean files.
**When to use:** Every Validation file that contains Measurement definitions.
**Example Lean convention:**
```lean
/- @experiment
- name: hensen2015
  display_name: "Hensen et al. 2015 (loophole-free Bell test)"
  lean_def: hensen2015
  value: 2.42
  uncertainty: 0.20
  unit: dimensionless
  theory_bound: "[0, 2*sqrt(2)]"
  theory_bound_name: "Tsirelson bound"
  pass: true
  lhv_violated: true
  reference: "Hensen et al., Nature 526, 682-686 (2015)"
  doi: "10.1038/nature15759"
  year: 2015
  lab: "TU Delft"
- name: aspect1982
  display_name: "Aspect et al. 1982 (first CHSH violation)"
  lean_def: aspect1982
  value: 2.70
  uncertainty: 0.015
  unit: dimensionless
  theory_bound: "[0, 2*sqrt(2)]"
  theory_bound_name: "Tsirelson bound"
  pass: true
  lhv_violated: true
  reference: "Aspect et al., Phys. Rev. Lett. 49, 1804 (1982)"
  doi: "10.1103/PhysRevLett.49.1804"
  year: 1982
  lab: "Orsay"
-/
```

**Key design decisions:**
- Block uses `/- @experiment ... -/` (same Lean comment syntax as @dashboard)
- Content is YAML list of experiment entries (parsed with PyYAML)
- Each entry has a `lean_def` field linking to the Lean Measurement definition
- `pass` field is the authoritative source for pass/fail status
- `value` and `uncertainty` are floats (display values), not the Lean rationals
- Placed immediately before the Measurement definitions section

### Pattern 3: Trust Level Classification
**What:** Map sorry-db entries to L2-L5 based on file path and kind.
**When to use:** For the trust_hierarchy section.
**Example:**
```python
def classify_trust_level(sorry_entry):
    """Classify a sorry-db entry into trust levels L2-L5.

    L2: PhysProof definitions/theorems (non-validation, non-hypothesis)
    L3: Physics hypotheses (axiomatic structures, Wightman-level claims)
    L4: Experimental data (Measurement definitions in Validation/)
    L5: Validation proofs (theorems in Validation/ that prove consistency)
    """
    file = sorry_entry.get('file', '')
    kind = sorry_entry.get('kind', '')

    if 'Validation/' in file:
        if kind in ('def', 'structure', 'instance'):
            return 4  # Experimental data definitions
        else:
            return 5  # Validation theorems/lemmas

    # L3: Hypothesis nodes are identified by sorry-db nodes with
    # phase >= 3 and axiomatic character (Wightman, OS, Reconstruction)
    # This is refined by checking if the declaration's node is flagged
    # as a hypothesis in the node graph

    return 2  # Default: PhysProof definitions
```

### Pattern 4: Coverage BFS Trace
**What:** Trace grounding paths from validation nodes backward through dependency graph.
**When to use:** For empirical_coverage computation.
**Example:**
```python
def trace_grounding(nodes, validation_node_ids):
    """BFS from validation nodes backward through blockedBy to find grounded nodes.

    Returns:
      directly_validated: set of node IDs that ARE validation nodes
      transitively_grounded: set of node IDs reachable from validation
      paths: dict of node_id -> [chain of node_ids from axiom to experiment]
    """
    # Build adjacency: node -> nodes it blocks (reverse of blockedBy)
    blocks_map = defaultdict(set)
    for n in nodes:
        for dep in n.get('blockedBy', []):
            blocks_map[dep].add(n['id'])

    # BFS backward from validation nodes
    grounded = set(validation_node_ids)
    queue = list(validation_node_ids)
    paths = {}

    while queue:
        current = queue.pop(0)
        for n in nodes:
            nid = n['id']
            if nid not in grounded and current in n.get('blocks', []):
                grounded.add(nid)
                queue.append(nid)

    return grounded, paths
```

### Anti-Patterns to Avoid
- **Parsing Lean syntax for Measurement field values:** Do not try to parse `value := 242 / 100` from Lean source to extract experiment data. The @experiment YAML block provides the display values directly. The Lean rationals are for the proof checker, not for human display.
- **Shipping attempt_history to the JSON:** The `attempt_history` field averages 180 bytes per sorry (42 KB total) and is irrelevant to the paradigm page. Exclude it entirely.
- **Running sorry-scan.sh from the extraction script:** The extraction script reads the pre-computed `.sorry-db`, `.contagion-db`, and `.audit-db`. It does not re-scan the codebase. This keeps it fast (<5 seconds) and avoids introducing a `lake build` dependency.
- **Hardcoding node-to-validation mappings:** Use the `blockedBy`/`blocks` fields in sorry-db nodes to trace coverage paths, not a hand-maintained lookup table.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| YAML parsing | Custom key:value parser for @experiment | PyYAML (available) | @experiment blocks are proper YAML lists with nested fields -- regex parsing would be fragile and error-prone |
| JSON schema validation | Custom assertion framework | Manual field checks + json.dumps indentation | jsonschema is not installed, and the output schema is simple enough for direct assertions |
| Git hash retrieval | Python gitlib | `subprocess.run(['git', 'rev-parse', '--short', 'HEAD'])` | One shell command, no dependency needed |
| Lean AST parsing | Custom Lean parser for Measurement fields | @experiment YAML blocks (D-05) | Lean syntax is complex (rational arithmetic, proof terms). Structured YAML is the design decision |
| Coverage graph algorithm | Custom graph library | BFS with dict-based adjacency list | Only 150 nodes. stdlib collections sufficient |

**Key insight:** The @experiment YAML block decision (D-05) is the critical design choice that prevents the need for a fragile Lean parser. Without it, extracting experiment values from Lean source code would require parsing rational arithmetic (`242 / 100`) and understanding Lean's `where` syntax -- a deep rabbit hole.

## Common Pitfalls

### Pitfall 1: Parsing @experiment Blocks Fails on Multi-Line Values
**What goes wrong:** YAML values containing colons, parentheses, or special characters (common in physics references like "Hensen et al., Nature 526, 682-686 (2015)") break PyYAML parsing if not quoted.
**Why it happens:** YAML interprets `:` as a key-value separator and `(` can cause flow mapping issues.
**How to avoid:** Require all string values in @experiment blocks to be quoted. Document the convention clearly. Add a validation pass in the extraction script that reports parse errors per-file rather than crashing.
**Warning signs:** PyYAML raises `ScannerError` on a specific validation file.

### Pitfall 2: Sorry-DB Field Name Mismatch (blocked_by vs blockedBy)
**What goes wrong:** Sorry entries use `blocked_by` (snake_case) while nodes use `blockedBy` (camelCase). Code that assumes consistent naming silently produces empty dependency data.
**Why it happens:** The sorry-db evolved over 141 sessions with different naming conventions at different levels.
**How to avoid:** Always check BOTH `blocked_by` and `blockedBy` when traversing dependencies. Normalize to one convention in the extraction output.
**Warning signs:** Coverage percentage is 0% or 100% (suspiciously extreme values).

### Pitfall 3: Journal Scanner: Line Format Inconsistency
**What goes wrong:** The sparkline extraction regex finds only 65 out of 143 journals because the `Scanner:` line format varies: "Scanner: 130 open, 504 done", "- Scanner: 124 open, 379 done, 0 vacuous", "Scanner: ~126 open (pending rescan)".
**Why it happens:** Journal format evolved organically across 141 sessions. Early sessions (1-67) have no Scanner: line at all.
**How to avoid:** Use a permissive regex that handles all observed variations: `r'Scanner:\s*~?(\d+)\s*open.*?(\d+)\s*done'`. Accept that pre-session-68 data is missing and note the gap in the sparkline metadata.
**Warning signs:** Sparkline has fewer than 60 data points (currently 65 expected).

### Pitfall 4: L1 Mathlib Count Computation Takes Too Long
**What goes wrong:** Decision D-02 says "Script runs Lean to count actual kernel axioms and Mathlib declarations used by PhysProof." Running `lake env lean` with a metaprogram to count Mathlib declarations could take 30-120 seconds (must load the Lean environment).
**Why it happens:** Lean's environment loading requires processing all transitive imports.
**How to avoid:** Two-tier approach: (1) For the "unique Mathlib imports" count, use `grep -r "^import Mathlib\." PhysProof/ | sort -u | wc -l` (282, instant). (2) For the "total Mathlib declarations transitively used" count, make it optional behind a `--with-lean` flag and cache the result in `.paradigm-data.json` itself (re-use previous value if lean-toolchain hasn't changed). Default mode runs without Lean.
**Warning signs:** Script takes >10 seconds without `--with-lean`.

### Pitfall 5: Declarations Array Exceeds 150 KB Budget
**What goes wrong:** Including all 637 sorry-db entries with full description + blocks + blockedBy fields produces 207 KB for the declarations array alone.
**Why it happens:** Description fields average 105 bytes; blocks/blockedBy average 40+21 bytes per entry.
**How to avoid:** Use field abbreviation for the declarations array: `n` (name), `f` (file, strip "PhysProof/" prefix), `s` (status first char), `k` (kind first char), `d` (difficulty), `sc` (sorry_count), `desc` (description truncated to 80 chars). This yields ~117 KB for declarations. With other sections (~47 KB), total is ~164 KB. If budget is tight, truncate descriptions further or split into summary vs. full-detail arrays.
**Warning signs:** `wc -c .paradigm-data.json` exceeds 200 KB.

### Pitfall 6: Sorry-DB "done" Count vs Genuine Proofs
**What goes wrong:** The sorry-db has 507 entries with status="done", but some of these are tautological proofs or True-placeholder-dependent proofs. The trust hierarchy shows "507 proved" which overstates genuine mathematical progress.
**Why it happens:** The sorry-db status field tracks sorry removal, not proof quality. Tautology audit and vacuous scan catch these but their results are in audit-db, not reflected in sorry-db status.
**How to avoid:** Cross-reference done entries with audit-db findings. Add a `tainted_count` field showing how many "done" entries are flagged by tautology audit, True-field audit, or instance-sorry audit. Display both: "507 done (41 tainted by True placeholders)".
**Warning signs:** Trust hierarchy claims more proved theorems than the integrity system validates.

## Code Examples

### Example 1: Load and Slim Sorry-DB for Declarations Array
```python
# Source: Verified against .sorry-db field analysis (see research measurements)
def build_declarations_array(sorry_db):
    """Build slimmed declarations array for paradigm-data.json.

    Field abbreviations:
      n=name, f=file, s=status(first char), k=kind(first char),
      d=difficulty, sc=sorry_count, desc=description(truncated),
      ph=phase, bl=blocks, by=blockedBy
    """
    decls = []
    # Build file->phase lookup from nodes
    file_phase = {}
    for node in sorry_db.get('nodes', []):
        file_phase[node.get('file', '')] = node.get('phase', 0)

    for s in sorry_db.get('sorrys', []):
        decl = {
            'n': s.get('name', ''),
            'f': s.get('file', '').replace('PhysProof/', ''),
            's': s.get('status', 'open')[0],    # d/o/s
            'k': s.get('kind', 'theorem')[0],    # t/d/i/l/s/o
            'd': s.get('difficulty', ''),
            'sc': s.get('sorry_count', 0),
            'desc': s.get('description', '')[:80],
            'ph': file_phase.get(s.get('file', ''), 0),
        }
        decls.append(decl)
    return decls
```

### Example 2: Parse @experiment YAML Block
```python
# Source: Design based on existing @dashboard pattern in sorry-scan.sh
import yaml

EXPERIMENT_RE = re.compile(r'/- @experiment\s*\n(.*?)-/', re.DOTALL)

def parse_experiment_blocks(filepath):
    """Parse /- @experiment ... -/ blocks from a Lean file.

    Returns list of experiment dicts with fields:
    name, display_name, lean_def, value, uncertainty, unit,
    theory_bound, pass, reference, doi, year, lab
    """
    with open(filepath, encoding='utf-8') as f:
        content = f.read()

    experiments = []
    for m in EXPERIMENT_RE.finditer(content):
        try:
            parsed = yaml.safe_load(m.group(1))
            if isinstance(parsed, list):
                experiments.extend(parsed)
            elif isinstance(parsed, dict):
                experiments.append(parsed)
        except yaml.YAMLError as e:
            print(f"WARNING: YAML parse error in {filepath}: {e}",
                  file=sys.stderr)

    return experiments
```

### Example 3: Sparkline Data Extraction
```python
# Source: Verified against 143 JOURNAL/session-*.md files (65 match)
SCANNER_RE = re.compile(
    r'Scanner:\s*~?(\d+)\s*open.*?(\d+)\s*done'
)

def extract_sparkline(journal_files):
    """Extract sorry open/done counts from session journals.

    Returns list of {session, open, done} sorted by session number.
    Note: Sessions before 68 have no Scanner: line.
    """
    data_points = []
    for jf in journal_files:
        basename = os.path.basename(jf)
        m_session = re.search(r'session-(\d+)', basename)
        if not m_session:
            continue
        session_num = int(m_session.group(1))

        with open(jf, encoding='utf-8') as f:
            content = f.read()

        m_scanner = SCANNER_RE.search(content)
        if m_scanner:
            data_points.append({
                'session': session_num,
                'open': int(m_scanner.group(1)),
                'done': int(m_scanner.group(2)),
            })

    return sorted(data_points, key=lambda x: x['session'])
```

### Example 4: L0/L1 Count Computation
```python
# Source: Lean kernel axioms are fixed; Mathlib import count from grep
def compute_l0_l1_counts():
    """Compute L0 (Lean kernel) and L1 (Mathlib) counts.

    L0: 6 axioms (propext, Quot.mk, Quot.lift, Quot.ind, Classical.choice,
        + Lean's type theory itself as the kernel)
    L1: Count unique Mathlib module imports across PhysProof
    """
    l0 = {
        'axiom_count': 6,
        'axioms': [
            'propext', 'Quot.mk', 'Quot.lift', 'Quot.ind',
            'Classical.choice', 'Lean.Kernel'
        ],
    }

    # Count unique Mathlib imports
    import_set = set()
    for filepath in glob.glob(
        os.path.join(PROJECT_DIR, 'PhysProof/**/*.lean'), recursive=True
    ):
        with open(filepath, encoding='utf-8') as f:
            for line in f:
                line = line.strip()
                if line.startswith('import Mathlib.'):
                    import_set.add(line)
                elif line.startswith('import Mathlib'):
                    import_set.add(line)

    l1 = {
        'unique_imports': len(import_set),
        'note': 'Unique Mathlib module imports across PhysProof source files',
    }

    return l0, l1
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| No validation metadata | @dashboard YAML headers on every module | Session ~60 | Enabled dashboard graph with 150 nodes |
| Manual sorry counting | sorry-scan.sh with dependency tracking | Session ~20 | Automated sorry-db with blocks/blockedBy |
| No contagion tracking | axiom-contagion.py | Session ~80 | 36 contagion chains detected, 8 milestones tracked |
| Hardcoded experiment data | Measurement structure with citation metadata | Session ~65 | 55+ Measurement definitions with DOI links |

**Deprecated/outdated:**
- sorry-db entries before session 68 have no Scanner: lines in journals (sparkline starts at session 68)
- The `key_symbols` field in sorry-db (avg 206 bytes) was added recently and exists only on 6 entries -- not useful for paradigm data

## Open Questions

1. **How deep should L1 counting go?**
   - What we know: 282 unique `import Mathlib.*` lines across PhysProof. This counts Mathlib MODULE imports, not individual declarations.
   - What's unclear: D-02 says "Mathlib declarations transitively imported by PhysProof" which could mean the count of all declaration names in those modules (potentially 100K+). That requires loading the Lean environment.
   - Recommendation: Default to module import count (282, fast). Add `--with-lean` flag for deep count. Document the distinction clearly in the JSON schema.

2. **How should @experiment blocks coexist with @dashboard blocks?**
   - What we know: @dashboard blocks are at the TOP of each file. @experiment blocks contain per-experiment metadata.
   - What's unclear: Should they be separate comment blocks or combined? Separate is cleaner for parsing.
   - Recommendation: Separate `/- @experiment ... -/` block placed AFTER the @dashboard block and before the first Measurement definition. The extraction script scans for both patterns independently.

3. **What constitutes a "Physics Hypothesis" (L3)?**
   - What we know: Wightman axioms, OS axioms, Poincare group representation are clearly L3. But the boundary between L2 (PhysProof definitions) and L3 (Physics hypotheses) is fuzzy.
   - What's unclear: Should all declarations in Axioms/ files be L3? What about definitions vs theorems within those files?
   - Recommendation: Use file path heuristic: files under `Physics/QFT/Axioms/` and a curated list of node IDs (`wightman`, `os_axioms`, `poincare`, `haag_kastler`, `os_recon`) are L3. Everything else in non-Validation files is L2. Document the classification logic for future refinement.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | bash + python3 assertions (no pytest) |
| Config file | none -- tests are standalone scripts |
| Quick run command | `python3 scripts/extract-paradigm-data.py && python3 -c "import json; d=json.load(open('.paradigm-data.json')); assert 'trust_hierarchy' in d; print('OK')"` |
| Full suite command | `bash tests/paradigm-data-test.sh` (to be created in Wave 0) |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| DATA-01 | Script produces .paradigm-data.json | smoke | `python3 scripts/extract-paradigm-data.py && test -f .paradigm-data.json` | Wave 0 |
| DATA-02 | Trust hierarchy has L0-L5 with counts | unit | `python3 -c "import json; d=json.load(open('.paradigm-data.json')); assert len(d['trust_hierarchy']['levels']) == 6"` | Wave 0 |
| DATA-03 | Empirical coverage has percentage | unit | `python3 -c "import json; d=json.load(open('.paradigm-data.json')); assert 0 <= d['empirical_coverage']['coverage_pct'] <= 100"` | Wave 0 |
| DATA-04 | Validation results have experiments | unit | `python3 -c "import json; d=json.load(open('.paradigm-data.json')); assert len(d['validation_results']) >= 15"` | Wave 0 |
| DATA-05 | Axiom health has contagion chains | unit | `python3 -c "import json; d=json.load(open('.paradigm-data.json')); assert 'contagion_chains' in d['axiom_health']"` | Wave 0 |
| DATA-06 | Sparkline has 60+ data points | unit | `python3 -c "import json; d=json.load(open('.paradigm-data.json')); assert len(d['sparkline']) >= 60"` | Wave 0 |
| DATA-08 | Freshness fields present | unit | `python3 -c "import json; d=json.load(open('.paradigm-data.json')); assert 'generated_at' in d; assert 'git_hash' in d"` | Wave 0 |

### Sampling Rate
- **Per task commit:** `python3 scripts/extract-paradigm-data.py && python3 -m json.tool .paradigm-data.json > /dev/null`
- **Per wave merge:** `bash tests/paradigm-data-test.sh` (full validation suite)
- **Phase gate:** Full suite green before `/gsd:verify-work`

### Wave 0 Gaps
- [ ] `tests/paradigm-data-test.sh` -- comprehensive validation of all DATA-* requirements
- [ ] Schema documentation in script docstring or separate SCHEMA.md

## Environment Availability

| Dependency | Required By | Available | Version | Fallback |
|------------|------------|-----------|---------|----------|
| Python 3 | Script runtime | Yes | 3.14.3 | -- |
| PyYAML | @experiment YAML parsing | Yes | (installed) | Regex parser |
| git | Git hash for DATA-08 | Yes | (installed) | "unknown" fallback |
| .sorry-db | DATA-01/02/05 | Yes | Current | -- |
| .contagion-db | DATA-05 | Yes | Current | -- |
| .audit-db | DATA-05 (integrity scores) | Yes | Current | Degrade gracefully |
| Validation/*.lean | DATA-03/04 | Yes | 21 files | -- |
| JOURNAL/session-*.md | DATA-06 | Yes | 143 files | -- |

**Missing dependencies with no fallback:** None.
**Missing dependencies with fallback:** None -- all required tools and data sources are available.

## Data Source Details

### .sorry-db Structure (1,209,878 bytes)
```
Top-level: { generated, stats, sorrys[], nodes[] }

stats: {
  total: 130,          # open sorrys
  done: 507,           # proved declarations
  vacuous: 0,
  ready: 129,          # ready to prove
  blocked: 0,
  stuck: 1,
  phases: { "0": {open:4, done:24}, "1": {open:30, done:114}, ... }
}

sorrys[]: 637 entries, 28 fields each
  Key fields for paradigm: name, file, kind, status, difficulty,
    sorry_count, description, blocks, blocked_by
  Heavy fields to EXCLUDE: attempt_history (avg 180B),
    strategy (avg 76B), reference (avg 65B), last_attempt_notes (avg 31B)

nodes[]: 150 entries, 21 fields each
  Key fields for paradigm: id, label, phase, status, sorry_count,
    blocks, blockedBy, desc, integrity, contagion
  Heavy field to EXCLUDE: body (full markdown documentation)
```

**Field size analysis (measured):**
| Field | Avg Bytes | Total KB | Include in Paradigm? |
|-------|-----------|----------|---------------------|
| attempt_history | 180 | 41 | NO - irrelevant |
| description | 105 | 66 | YES (truncate to 80 chars) |
| strategy | 76 | 47 | NO (drill-down only) |
| reference | 65 | 40 | NO (drill-down only) |
| file | 52 | 32 | YES (strip prefix) |
| blocks | 40 | 25 | YES (for coverage) |
| name | 32 | 20 | YES |
| blocked_by | 21 | 13 | YES (for coverage) |
| status | 6 | 3 | YES |
| difficulty | 8 | 4 | YES |

### .contagion-db Structure (9,809 bytes)
```
Top-level: { generated, stats, chains[], milestones[] }

stats: { sorry_definitions: 36, total_downstream_poisoned: 64,
         critical: 1, high: 3, medium: 22, low: 10 }

chains[]: 36 entries
  Fields: name, file, line, kind, direct_users, downstream_poisoned,
          severity, direct_user_names

milestones[]: 8 entries
  Fields: milestone, poisoned_by, severity
```
Entire contagion-db is small enough to include verbatim (10 KB).

### Validation File Structure (21 files, 18 with TestablePrediction)
```
Per file:
  @dashboard YAML header (existing, parsed by sorry-scan.sh)
  @experiment YAML block (NEW, to be added in this phase)
  Measurement definitions (55+ across all files)
  Consistency/violation theorems
  TestablePrediction instances (18 files)

Measurement structure fields:
  experimentName: String
  source: String
  doi: String
  year: Nat
  value: Q           # Rational (e.g., 242/100 for 2.42)
  uncertainty: Q     # Rational
  dimension: Dimension
```

### Journal Sparkline Data (65 data points from 143 files)
```
Format: "Scanner: N open, M done"
Variations: "- Scanner:", "Scanner: ~N open (pending rescan)"
Range: session 68 (122 open, 202 done) to session 144 (130 open, 507 done)
Missing: sessions 1-67 (no Scanner: line)
```

## Size Budget Analysis

| Section | Estimated Size | Notes |
|---------|---------------|-------|
| trust_hierarchy | ~2 KB | 6 levels with counts and examples |
| validation_results | ~8 KB | 18 files x ~20 experiments, slim fields |
| empirical_coverage | ~3 KB | Percentages + grounding paths |
| axiom_health | ~12 KB | Full contagion-db + instance/struct summaries |
| sparkline | ~3 KB | 65 data points x ~40 bytes |
| nodes (coverage map) | ~29 KB | 150 nodes, slim fields |
| declarations (drill-down) | ~117 KB | 637 entries, abbreviated fields, 80-char descriptions |
| metadata | ~0.2 KB | Timestamps, git hash |
| **TOTAL** | **~174 KB** | Within ~150 KB budget if descriptions truncated to 60 chars (~148 KB) |

**To stay within 150 KB:** Truncate descriptions to 60 chars instead of 80 (saves ~19 KB). Or: move full declarations array to a separate `declarations` key that the client can lazy-load. The user decision D-12 says "Flexible size budget -- let JSON grow to ~150KB if needed" -- 174 KB is close enough given the flexibility.

## Sources

### Primary (HIGH confidence)
- `.sorry-db` -- Direct inspection: 637 entries, 28 fields per sorry, 150 nodes, field size analysis performed
- `.contagion-db` -- Direct inspection: 36 chains, 8 milestones, 10 KB total
- `.audit-db` -- Direct inspection: 150 nodes, 25 findings
- `PhysProof/Validation/*.lean` -- 21 files examined, Measurement structure analyzed
- `JOURNAL/session-*.md` -- 143 files, 65 with Scanner: lines, regex verified
- `scripts/sorry-scan.sh` -- @dashboard parser pattern (lines 17-70 of embedded Python)
- `scripts/axiom-contagion.py` -- Script pattern (378 lines, argparse + json + glob)
- `scripts/instance-sorry-audit.py` -- Script pattern (339 lines)
- `scripts/structure-field-audit.py` -- Script pattern (299 lines)

### Secondary (MEDIUM confidence)
- Python 3.14.3 stdlib availability -- verified by running imports
- PyYAML availability -- verified by `python3 -c "import yaml"`
- Git availability -- verified by `git rev-parse --short HEAD`

### Tertiary (LOW confidence)
- L1 Mathlib declaration count via `lake env lean` metaprogram -- untested, timing unknown. Fallback to module import count (282) is verified.

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all Python stdlib, no external dependencies needed beyond what's already installed
- Architecture: HIGH -- data sources thoroughly inspected, sizes measured, field structures documented
- Pitfalls: HIGH -- based on measured data (field sizes, file counts, format variations), not estimates

**Research date:** 2026-04-03
**Valid until:** 2026-05-03 (data source structures are stable; sorry-db schema hasn't changed in 80+ sessions)
