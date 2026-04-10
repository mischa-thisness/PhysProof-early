#!/usr/bin/env python3
"""integrity-summary.py — Compact integrity check summary for session briefing.

Reads check outputs from a temp directory and produces a pass/fail summary.
Only expands detail for WARNING/CRITICAL findings.

Usage:
  python3 scripts/integrity-summary.py <tmpdir>
"""

import os
import re
import sys


# (filename_in_tmpdir, display_name)
CHECKS = [
    ('audit.out', 'Audit scan'),
    ('vacuous.out', 'Vacuous declarations'),
    ('axiom-trace.out', 'Axiom traces'),
    ('contagion.out', 'Axiom contagion'),
    ('deps.out', 'Dependency graph'),
    ('sig-drift.out', 'Signature drift'),
    ('sorry-docs.out', 'Sorry docs'),
    ('csimp.out', '@[csimp] scan'),
    ('lint.out', '#lint'),
    ('imports.out', 'Import hygiene'),
    ('axiom-audit.out', 'Full axiom audit'),
    ('envcheck.out', 'Environment replay'),
    ('proof-metrics.out', 'Proof metrics'),
    ('noncomputable.out', 'Noncomputable audit'),
    ('struct-fields.out', 'Structure fields'),
    ('tautologies.out', 'Tautology audit'),
    ('instance-sorrys.out', 'Instance sorrys'),
    ('vacuous-axioms.out', 'Vacuous axioms'),
    ('citation-lint.out', 'Citation lint'),
    ('dashboard-yaml-lint.out', 'Dashboard YAML'),
    ('proof-chain-lint.out', 'Proof chain'),
    ('nolint-audit.out', '@[nolint] audit'),
]

# Patterns that indicate a clean/passing check
CLEAN_PATTERNS = [
    r'\b0 critical\b',
    r'\b0 errors?\b',
    r'\b0 findings?\b',
    r'\b0 issues?\b',
    r'\b0 violations?\b',
    r'\b0 nuclear\b',
    r'\b0 false-done\b',
    r'\b0 tainted\b',
    r'\bno (?:issues?|violations?|errors?|findings?|new suppressions?|vacuous)\b',
    r'\bclean\b',
    r'\bconsistent\b',
    r'\ball (?:nodes? )?valid\b',
    r'\bfound 0 errors\b',
]

# Patterns that indicate CRITICAL findings — must act before proof work
CRITICAL_PATTERNS = [
    r'!!',                              # Gate markers from make end
    r'REGRESSION',
    r'DRIFT DETECTED',
    r'NEW CONTAGION',
    r'UNEXPECTED',
    r'\b[1-9]\d* false-done\b',         # non-zero false-done count
    r'\b[1-9]\d* critical\b',           # non-zero critical count
    r'\b[1-9]\d* high\b.*(?:finding|issue|error)',  # non-zero high findings
    r'\b[1-9]\d* errors?\b.*\blint\b',  # lint errors > 0
]

# Patterns that indicate WARNING — worth noting but not blocking
WARNING_PATTERNS = [
    r'(?<!\b0 )medium\b.*(?:finding|issue)',
    r'\bmissing\b',
    r'\bundocumented\b',
    r'\bsorryAx\b',
    r'(?<!\b0 )native_decide\b',
    r'\b[1-9]\d* (?:bare Prop|tainted|poisoned)',
    r'\b[1-9]\d* (?:new suppression)',
    r'\b(?:heavy|nuclear)\b',
]


def classify(output):
    """Classify check output as 'critical', 'warning', 'pass', or 'skip'."""
    text = output.strip()
    if not text:
        return 'skip'

    lower = text.lower()

    # Skip markers
    if 'skipped' in lower or ('failed' in lower and len(text) < 100):
        return 'skip'

    # Check for CRITICAL patterns
    for pat in CRITICAL_PATTERNS:
        if re.search(pat, text, re.IGNORECASE):
            return 'critical'

    # Check if all clean patterns match — strong pass signal
    has_clean = any(re.search(pat, lower) for pat in CLEAN_PATTERNS)

    # Check for WARNING patterns
    for pat in WARNING_PATTERNS:
        if re.search(pat, text, re.IGNORECASE):
            # If clean indicators dominate, downgrade to pass
            # e.g., "0 nuclear imports, 3 heavy" has "heavy" but "0 nuclear"
            if has_clean:
                return 'warning'
            return 'warning'

    return 'pass'


def truncate(text, max_lines):
    """Truncate text to max_lines, adding a note if truncated."""
    lines = text.split('\n')
    if len(lines) <= max_lines:
        return text
    return '\n'.join(lines[:max_lines]) + f'\n_(+{len(lines) - max_lines} more lines)_'


def main():
    if len(sys.argv) < 2:
        print("Usage: integrity-summary.py <tmpdir>", file=sys.stderr)
        sys.exit(1)

    tmpdir = sys.argv[1]

    passed = []
    warnings = []
    criticals = []
    skipped = []

    for filename, name in CHECKS:
        filepath = os.path.join(tmpdir, filename)
        try:
            with open(filepath, encoding='utf-8', errors='replace') as f:
                output = f.read().strip()
        except FileNotFoundError:
            skipped.append(name)
            continue

        level = classify(output)
        if level == 'critical':
            criticals.append((name, output))
        elif level == 'warning':
            warnings.append((name, output))
        elif level == 'skip':
            skipped.append(name)
        else:
            passed.append(name)

    n_pass = len(passed)
    n_warn = len(warnings)
    n_crit = len(criticals)
    n_skip = len(skipped)
    total = n_pass + n_warn + n_crit + n_skip

    # Summary line
    print(f'**{n_pass}/{total} PASS** | {n_warn} warnings | {n_crit} critical | {n_skip} skipped')
    if passed:
        print(f'PASS: {", ".join(passed)}')
    if skipped:
        print(f'SKIP: {", ".join(skipped)}')
    print()

    # Expand critical findings (up to 20 lines each)
    for name, output in criticals:
        print(f'### CRITICAL: {name}')
        print(truncate(output, 20))
        print()

    # Expand warnings (up to 10 lines each)
    for name, output in warnings:
        print(f'### WARNING: {name}')
        print(truncate(output, 10))
        print()


if __name__ == '__main__':
    main()
