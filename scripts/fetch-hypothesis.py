#!/usr/bin/env python3
"""fetch-hypothesis.py — Pull Hypothesis annotations tagged 'phys' for session briefing.

Fetches all annotations with tag 'phys', outputs markdown, then retags as 'phys-ingested'.
Maintains a local ledger (.hypothesis-ingested-ids) so annotations are never re-ingested
even if the API retag fails.

Usage:
    python3 scripts/fetch-hypothesis.py                  # Print markdown to stdout
    python3 scripts/fetch-hypothesis.py --json           # Print raw JSON
    python3 scripts/fetch-hypothesis.py --no-retag       # Don't retag after fetching
    python3 scripts/fetch-hypothesis.py --emit SESSION   # Also emit events to dashboard
"""

import json
import os
import subprocess
import sys
import urllib.request
import urllib.error

API_BASE = "https://api.hypothes.is/api"
TAG = "phys"
INGESTED_TAG = "phys-ingested"
LEDGER_FILE = os.path.join(os.path.dirname(__file__), "..", ".hypothesis-ingested-ids")


def get_token():
    token = os.environ.get("HYPOTHESIS_API_TOKEN", "")
    if not token:
        env_path = os.path.join(os.path.dirname(__file__), "..", ".env")
        try:
            with open(env_path) as f:
                for line in f:
                    line = line.strip()
                    if line.startswith("HYPOTHESIS_API_TOKEN="):
                        token = line.split("=", 1)[1]
                        break
        except FileNotFoundError:
            pass
    return token


def load_ingested_ids():
    """Load set of annotation IDs we've already ingested (local ledger)."""
    try:
        with open(LEDGER_FILE) as f:
            return set(line.strip() for line in f if line.strip())
    except FileNotFoundError:
        return set()


def save_ingested_ids(ids):
    """Append newly ingested IDs to the local ledger."""
    with open(LEDGER_FILE, "a") as f:
        for ann_id in ids:
            f.write(ann_id + "\n")


def api_request(method, path, token, data=None):
    url = f"{API_BASE}{path}"
    headers = {
        "Authorization": f"Bearer {token}",
        "Accept": "application/json",
    }
    body = None
    if data is not None:
        headers["Content-Type"] = "application/json"
        body = json.dumps(data).encode()

    req = urllib.request.Request(url, data=body, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=10) as resp:
            return json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        err_body = e.read().decode() if e.fp else ""
        print(f"API error {e.code}: {err_body}", file=sys.stderr)
        return None
    except Exception as e:
        print(f"Request failed: {e}", file=sys.stderr)
        return None


def fetch_annotations(token):
    """Fetch annotations tagged 'phys', excluding already-ingested (by tag OR local ledger)."""
    ingested_ids = load_ingested_ids()

    annotations = []
    offset = 0
    while True:
        result = api_request(
            "GET",
            f"/search?tag={TAG}&limit=200&offset={offset}&sort=created&order=asc",
            token,
        )
        if not result or not result.get("rows"):
            break
        annotations.extend(result["rows"])
        if len(annotations) >= result.get("total", 0):
            break
        offset += len(result["rows"])

    # Hypothesis API tag search is prefix-based: tag=phys also returns
    # annotations tagged 'phys-docs', 'phys-ingested', etc. Filter to exact tag match.
    exact = [a for a in annotations if TAG in a.get("tags", [])]
    if len(exact) < len(annotations):
        prefix_only = len(annotations) - len(exact)
        print(f"({prefix_only} prefix-only matches excluded)", file=sys.stderr)

    # Filter out: already has phys-ingested tag, OR already in local ledger
    filtered = []
    skipped = 0
    for a in exact:
        ann_id = a.get("id", "")
        if INGESTED_TAG in a.get("tags", []):
            skipped += 1
        elif ann_id in ingested_ids:
            skipped += 1
        else:
            filtered.append(a)

    if skipped:
        print(f"({skipped} already-ingested annotations skipped)", file=sys.stderr)
    return filtered


def retag_annotation(token, annotation):
    """Replace 'phys' tag with 'phys-ingested'."""
    ann_id = annotation["id"]
    new_tags = [t if t != TAG else INGESTED_TAG for t in annotation.get("tags", [])]
    result = api_request("PATCH", f"/annotations/{ann_id}", token, {"tags": new_tags})
    return result is not None


def extract_quote(annotation):
    """Extract the highlighted text from an annotation's selectors."""
    for target in annotation.get("target", []):
        for selector in target.get("selector", []):
            if selector.get("type") == "TextQuoteSelector":
                return selector.get("exact", "")
    return ""


def format_markdown(annotations):
    """Format annotations as a markdown section for session briefing."""
    if not annotations:
        return "No pending Hypothesis annotations tagged `phys`."

    lines = []
    lines.append(f"{len(annotations)} annotation(s) ingested from Hypothesis:\n")

    for i, ann in enumerate(annotations, 1):
        doc_title = ""
        doc = ann.get("document", {})
        titles = doc.get("title", [])
        if titles:
            doc_title = titles[0]

        uri = ann.get("uri", "")
        quote = extract_quote(ann)
        comment = ann.get("text", "").strip()
        tags = [t for t in ann.get("tags", []) if t != TAG]
        created = ann.get("created", "")[:10]

        # Source line
        if doc_title and uri:
            lines.append(f"**{i}. [{doc_title}]({uri})**")
        elif uri:
            lines.append(f"**{i}. {uri}**")
        else:
            lines.append(f"**{i}. (no source)**")

        if created:
            lines.append(f"  *Annotated: {created}*")

        if quote:
            # Indent quote as blockquote, truncate if very long
            q = quote if len(quote) < 500 else quote[:497] + "..."
            for qline in q.split("\n"):
                lines.append(f"  > {qline}")

        if comment:
            lines.append(f"  {comment}")

        if tags:
            lines.append(f"  Tags: {', '.join(tags)}")

        lines.append("")

    return "\n".join(lines)


def emit_events(annotations, session_id):
    """Emit a single consolidated dashboard event summarizing all annotations."""
    emit_script = os.path.join(os.path.dirname(__file__), "emit.sh")
    if not os.path.exists(emit_script) or not annotations:
        return

    # Build a single summary message
    summaries = []
    for ann in annotations:
        comment = ann.get("text", "").strip()
        doc = ann.get("document", {})
        titles = doc.get("title", [])
        title = titles[0] if titles else ""
        # Short summary per annotation
        if comment:
            summaries.append(comment[:120])
        elif title:
            summaries.append(title[:120])

    msg = f"[hypothesis] {len(annotations)} annotations ingested"
    if summaries:
        # Include first few summaries, truncated to fit 500 char limit
        preview = "; ".join(summaries[:3])
        if len(annotations) > 3:
            preview += f" (+{len(annotations) - 3} more)"
        msg += f": {preview}"

    try:
        subprocess.run(
            [emit_script, "insight", session_id, msg[:500]],
            timeout=5,
            capture_output=True,
        )
    except Exception:
        pass


def save_annotations_file(annotations):
    """Save raw annotations to .hypothesis-inbox.json for session use."""
    out_path = os.path.join(os.path.dirname(__file__), "..", ".hypothesis-inbox.json")
    with open(out_path, "w") as f:
        json.dump(annotations, f, indent=2)


def main():
    args = sys.argv[1:]
    do_retag = "--no-retag" not in args
    emit_session = None
    if "--emit" in args:
        idx = args.index("--emit")
        if idx + 1 < len(args):
            emit_session = args[idx + 1]
    as_json = "--json" in args

    token = get_token()
    if not token:
        print("(no HYPOTHESIS_API_TOKEN configured)", file=sys.stderr)
        print("No pending Hypothesis annotations tagged `phys`.")
        sys.exit(0)

    annotations = fetch_annotations(token)

    if as_json:
        print(json.dumps(annotations, indent=2))
        return

    # Output markdown
    print(format_markdown(annotations))

    if not annotations:
        # Clear stale inbox from previous session
        inbox_path = os.path.join(os.path.dirname(__file__), "..", ".hypothesis-inbox.json")
        if os.path.exists(inbox_path):
            os.remove(inbox_path)
        return

    # Save for session reference
    save_annotations_file(annotations)

    # Record IDs in local ledger BEFORE retag — survives retag failures
    new_ids = [a["id"] for a in annotations if "id" in a]
    save_ingested_ids(new_ids)

    # Emit events to dashboard
    if emit_session:
        emit_events(annotations, emit_session)

    # Retag as ingested (best-effort — local ledger is the real guard)
    if do_retag:
        retagged = 0
        for ann in annotations:
            if retag_annotation(token, ann):
                retagged += 1
        print(f"({retagged}/{len(annotations)} retagged as `{INGESTED_TAG}`)", file=sys.stderr)


if __name__ == "__main__":
    main()
