#!/usr/bin/env python3
"""analyze-annotations.py — Structured relevance analysis for Hypothesis annotations.

Three modes:

  --prompt     Read .hypothesis-inbox.json + .sorry-db, output a structured analysis
               prompt with full context for Claude to reason about.

  --record     Accept structured JSON analysis (stdin or --input FILE) and write
               .hypothesis-relevance.json. Then merge into inbox and push to dashboard.

  --show       Show current relevance analysis for all annotations.

Session workflow:
  1. Claude reads briefing with annotations + source context
  2. Claude runs: python3 scripts/analyze-annotations.py --prompt
     (outputs context-rich prompt with sorry targets, project areas, etc.)
  3. Claude reasons about each annotation's relevance
  4. Claude runs: python3 scripts/analyze-annotations.py --record --input analysis.json
     (or pipes JSON to stdin)
  5. Script merges relevance into .hypothesis-inbox.json and pushes to dashboard

The --record input format (JSON array):
[
  {
    "id": "hypothesis-annotation-id",
    "relevant_to": "SpectralTheorem.lean / spectral_theorem sorry",
    "impact": "VALIDATES",
    "explanation": "Paper confirms bounded transform is the right approach...",
    "action": "Proceed with current strategy, use Lemma 3.2 from paper"
  },
  ...
]

Impact values: VALIDATES, REDIRECTS, CONTRADICTS, INFORMS
"""

import json
import os
import subprocess
import sys

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(SCRIPT_DIR)
INBOX_FILE = os.path.join(PROJECT_ROOT, ".hypothesis-inbox.json")
RELEVANCE_FILE = os.path.join(PROJECT_ROOT, ".hypothesis-relevance.json")
SORRY_DB_FILE = os.path.join(PROJECT_ROOT, ".sorry-db")


def load_inbox():
    if not os.path.isfile(INBOX_FILE):
        return []
    with open(INBOX_FILE) as f:
        return json.load(f)


def load_sorry_db():
    if not os.path.isfile(SORRY_DB_FILE):
        return {"sorrys": [], "stats": {}}
    with open(SORRY_DB_FILE) as f:
        return json.load(f)


def extract_quote(ann):
    """Extract highlighted text from raw Hypothesis annotation."""
    # Handle both raw API format and processed format
    if "quote" in ann:
        return ann["quote"]
    for target in ann.get("target", []):
        for sel in target.get("selector", []):
            if sel.get("type") == "TextQuoteSelector":
                return sel.get("exact", "")
    return ""


def get_doc_title(ann):
    if "doc_title" in ann:
        return ann["doc_title"]
    doc = ann.get("document", {})
    titles = doc.get("title", [])
    return titles[0] if titles else ""


def get_comment(ann):
    if "comment" in ann:
        return ann["comment"]
    return ann.get("text", "").strip()


def mode_prompt():
    """Output a structured analysis prompt with full context."""
    annotations = load_inbox()
    if not annotations:
        print("No annotations in .hypothesis-inbox.json — nothing to analyze.")
        return

    sorry_db = load_sorry_db()
    sorrys = sorry_db.get("sorrys", [])

    # Build context: top proof targets
    open_sorrys = [s for s in sorrys if s.get("status") != "done"]
    open_sorrys.sort(key=lambda s: len(s.get("blocks", [])), reverse=True)
    top_targets = open_sorrys[:20]

    # Build context: project areas from file paths
    areas = set()
    for s in open_sorrys:
        f = s.get("file", "")
        parts = f.replace("PhysProof/", "").split("/")
        if len(parts) >= 2:
            areas.add(parts[0] + "/" + parts[1])
        elif parts:
            areas.add(parts[0])

    print("=" * 72)
    print("HYPOTHESIS ANNOTATION RELEVANCE ANALYSIS")
    print("=" * 72)
    print()
    print(f"{len(annotations)} annotation(s) to analyze.")
    print()

    # Project context
    print("## Project context")
    print()
    print(f"Open sorrys: {len(open_sorrys)}")
    print(f"Active areas: {', '.join(sorted(areas))}")
    print()
    print("### Top proof targets (by downstream impact)")
    print()
    for s in top_targets[:10]:
        name = s.get("decl_name", s.get("name", "?"))
        f = os.path.basename(s.get("file", "?"))
        diff = s.get("difficulty", "?")
        blocks = len(s.get("blocks", []))
        print(f"  - {name} ({f}, {diff}, blocks {blocks} others)")
    print()

    # Each annotation with full context
    for i, ann in enumerate(annotations, 1):
        ann_id = ann.get("id", "?")
        title = get_doc_title(ann)
        uri = ann.get("uri", "")
        quote = extract_quote(ann)
        comment = get_comment(ann)
        ctx = ann.get("source_context", {})
        context_window = ctx.get("context_window", "")

        print("-" * 60)
        print(f"### Annotation {i}: {title}")
        print(f"ID: {ann_id}")
        print(f"URI: {uri}")
        print(f"Date: {ann.get('created', '')[:10]}")
        print()

        if quote:
            print(f"**Highlighted text:**")
            print(f"  > {quote[:500]}")
            print()

        if comment:
            print(f"**Your comment:**")
            print(f"  {comment}")
            print()

        if context_window:
            print(f"**Source context** ({ctx.get('content_type', '?')}, {len(context_window)} chars):")
            # Show up to 2000 chars of context
            preview = context_window[:2000]
            for line in preview.split("\n")[:30]:
                print(f"  | {line}")
            if len(context_window) > 2000:
                print(f"  | ... ({len(context_window) - 2000} more chars)")
            print()

    # Output template
    print("=" * 72)
    print("## Your analysis")
    print()
    print("For each annotation, determine:")
    print("  1. RELEVANT TO: which sorry, file, module, or project area?")
    print("  2. IMPACT: VALIDATES | REDIRECTS | CONTRADICTS | INFORMS")
    print("     - VALIDATES: confirms an existing strategy")
    print("     - REDIRECTS: suggests a different approach")
    print("     - CONTRADICTS: challenges an assumption")
    print("     - INFORMS: provides new context without changing strategy")
    print("  3. EXPLANATION: why this impact classification (1-2 sentences)")
    print("  4. ACTION: what should be done differently (or 'continue as planned')")
    print()
    print("Write your analysis, then record it with:")
    print()
    print('  python3 scripts/analyze-annotations.py --record --input - << \'EOF\'')
    print("  [")

    for i, ann in enumerate(annotations):
        ann_id = ann.get("id", "?")
        comma = "," if i < len(annotations) - 1 else ""
        print(f'    {{"id": "{ann_id}", "relevant_to": "...", "impact": "...", "explanation": "...", "action": "..."}}{comma}')

    print("  ]")
    print("  EOF")
    print()


def mode_record(input_source):
    """Record structured relevance analysis and merge into inbox."""
    # Read input
    if input_source == "-" or input_source is None:
        raw = sys.stdin.read()
    elif os.path.isfile(input_source):
        with open(input_source) as f:
            raw = f.read()
    else:
        # Treat as inline JSON
        raw = input_source

    try:
        analysis = json.loads(raw)
    except json.JSONDecodeError as e:
        print(f"Invalid JSON: {e}", file=sys.stderr)
        sys.exit(1)

    if not isinstance(analysis, list):
        print("Expected a JSON array of annotation analyses.", file=sys.stderr)
        sys.exit(1)

    # Validate each entry
    valid_impacts = {"VALIDATES", "REDIRECTS", "CONTRADICTS", "INFORMS"}
    for entry in analysis:
        if "id" not in entry:
            print(f"Warning: entry missing 'id' field: {entry}", file=sys.stderr)
        impact = entry.get("impact", "")
        if impact and impact not in valid_impacts:
            print(f"Warning: unknown impact '{impact}' for {entry.get('id', '?')} — expected one of {valid_impacts}", file=sys.stderr)

    # Write relevance file
    with open(RELEVANCE_FILE, "w") as f:
        json.dump(analysis, f, indent=2)
    print(f"Wrote {len(analysis)} analyses to .hypothesis-relevance.json", file=sys.stderr)

    # Merge relevance into inbox
    annotations = load_inbox()
    rel_map = {r["id"]: r for r in analysis if "id" in r}
    merged = 0
    for ann in annotations:
        ann_id = ann.get("id", "")
        if ann_id in rel_map:
            rel = rel_map[ann_id]
            ann["relevance"] = {
                "relevant_to": rel.get("relevant_to", ""),
                "impact": rel.get("impact", ""),
                "explanation": rel.get("explanation", ""),
                "action": rel.get("action", ""),
            }
            merged += 1

    # Write updated inbox
    with open(INBOX_FILE, "w") as f:
        json.dump(annotations, f, indent=2)
    print(f"Merged relevance into {merged}/{len(annotations)} annotations in .hypothesis-inbox.json", file=sys.stderr)

    # Auto-push to dashboard
    push_script = os.path.join(SCRIPT_DIR, "push-annotations.sh")
    if os.path.isfile(push_script):
        print("Pushing annotations to dashboard...", file=sys.stderr)
        try:
            result = subprocess.run(
                ["bash", push_script, "--with-relevance"],
                capture_output=True, text=True, timeout=15,
                cwd=PROJECT_ROOT,
            )
            if result.returncode == 0:
                print(result.stdout.strip(), file=sys.stderr)
            else:
                print(f"Push failed: {result.stderr.strip()}", file=sys.stderr)
        except Exception as e:
            print(f"Push failed: {e}", file=sys.stderr)

    # Summary to stdout for Claude
    print(json.dumps({
        "recorded": len(analysis),
        "merged": merged,
        "impacts": {
            impact: sum(1 for r in analysis if r.get("impact") == impact)
            for impact in valid_impacts
            if any(r.get("impact") == impact for r in analysis)
        }
    }, indent=2))


def mode_show():
    """Show current relevance analysis."""
    if not os.path.isfile(RELEVANCE_FILE):
        print("No .hypothesis-relevance.json found.")
        return

    with open(RELEVANCE_FILE) as f:
        analysis = json.load(f)

    annotations = load_inbox()
    ann_map = {a.get("id", ""): a for a in annotations}

    for r in analysis:
        ann_id = r.get("id", "?")
        ann = ann_map.get(ann_id, {})
        title = get_doc_title(ann) or ann_id
        impact = r.get("impact", "?")
        relevant_to = r.get("relevant_to", "?")
        action = r.get("action", "?")

        print(f"[{impact}] {title}")
        print(f"  Relevant to: {relevant_to}")
        print(f"  Action: {action}")
        print()


def main():
    args = sys.argv[1:]

    if "--prompt" in args:
        mode_prompt()
    elif "--record" in args:
        input_source = None
        if "--input" in args:
            idx = args.index("--input")
            if idx + 1 < len(args):
                input_source = args[idx + 1]
        mode_record(input_source)
    elif "--show" in args:
        mode_show()
    else:
        print(__doc__)
        print("Usage:")
        print("  python3 scripts/analyze-annotations.py --prompt")
        print("  python3 scripts/analyze-annotations.py --record --input analysis.json")
        print("  python3 scripts/analyze-annotations.py --record --input -  (stdin)")
        print("  python3 scripts/analyze-annotations.py --show")


if __name__ == "__main__":
    main()
