#!/usr/bin/env python3
"""fetch-hypothesis-docs.py — Pull Hypothesis annotations tagged 'phys-docs' for research reports.

Fetches annotations tagged 'phys-docs', outputs structured JSON for the report pipeline,
then retags as 'phys-docs-ingested'.

Usage:
    python3 scripts/fetch-hypothesis-docs.py                  # Print markdown summary
    python3 scripts/fetch-hypothesis-docs.py --json           # Print raw JSON
    python3 scripts/fetch-hypothesis-docs.py --no-retag       # Don't retag after fetching
    python3 scripts/fetch-hypothesis-docs.py --emit SESSION   # Also emit events to dashboard
    python3 scripts/fetch-hypothesis-docs.py --output FILE    # Write structured JSON to file
"""

import json
import os
import subprocess
import sys
import urllib.request
import urllib.error

API_BASE = "https://api.hypothes.is/api"
TAG = "phys-docs"
INGESTED_TAG = "phys-docs-ingested"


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
        with urllib.request.urlopen(req, timeout=15) as resp:
            return json.loads(resp.read().decode())
    except urllib.error.HTTPError as e:
        err_body = e.read().decode() if e.fp else ""
        print(f"API error {e.code}: {err_body}", file=sys.stderr)
        return None
    except Exception as e:
        print(f"Request failed: {e}", file=sys.stderr)
        return None


def fetch_annotations(token):
    """Fetch annotations tagged 'phys-docs', excluding already-ingested."""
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
    # Hypothesis API tag search is prefix-based: tag=phys-docs also returns
    # annotations tagged 'phys' or 'phys-docs-ingested'. Filter to exact tag match.
    exact = [a for a in annotations if TAG in a.get("tags", [])]
    if len(exact) < len(annotations):
        prefix_only = len(annotations) - len(exact)
        print(f"({prefix_only} prefix-only matches excluded)", file=sys.stderr)
    filtered = [a for a in exact if INGESTED_TAG not in a.get("tags", [])]
    if len(filtered) < len(exact):
        skipped = len(exact) - len(filtered)
        print(f"({skipped} already-ingested annotations skipped)", file=sys.stderr)
    return filtered


def retag_annotation(token, annotation):
    """Replace 'phys-docs' tag with 'phys-docs-ingested'."""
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


def extract_surrounding_context(annotation):
    """Extract surrounding text context from selectors."""
    for target in annotation.get("target", []):
        for selector in target.get("selector", []):
            if selector.get("type") == "TextQuoteSelector":
                prefix = selector.get("prefix", "")
                suffix = selector.get("suffix", "")
                return {"prefix": prefix, "exact": selector.get("exact", ""), "suffix": suffix}
    return {"prefix": "", "exact": "", "suffix": ""}


def structure_annotation(ann):
    """Convert a raw Hypothesis annotation into structured research input."""
    doc = ann.get("document", {})
    titles = doc.get("title", [])
    context = extract_surrounding_context(ann)

    return {
        "id": ann.get("id", ""),
        "uri": ann.get("uri", ""),
        "doc_title": titles[0] if titles else "",
        "created": ann.get("created", "")[:10],
        "updated": ann.get("updated", "")[:10],
        "user_comment": ann.get("text", "").strip(),
        "highlighted_text": context["exact"],
        "context_before": context["prefix"],
        "context_after": context["suffix"],
        "tags": [t for t in ann.get("tags", []) if t not in (TAG, INGESTED_TAG)],
        "raw": ann,
    }


def format_markdown(annotations):
    """Format annotations as markdown summary."""
    if not annotations:
        return "No pending Hypothesis annotations tagged `phys-docs`."

    structured = [structure_annotation(a) for a in annotations]
    lines = []
    lines.append(f"{len(structured)} annotation(s) ready for research report generation:\n")

    for i, s in enumerate(structured, 1):
        if s["doc_title"] and s["uri"]:
            lines.append(f"**{i}. [{s['doc_title']}]({s['uri']})**")
        elif s["uri"]:
            lines.append(f"**{i}. {s['uri']}**")
        else:
            lines.append(f"**{i}. (no source)**")

        if s["created"]:
            lines.append(f"  *Annotated: {s['created']}*")

        if s["highlighted_text"]:
            q = s["highlighted_text"]
            if len(q) > 500:
                q = q[:497] + "..."
            for qline in q.split("\n"):
                lines.append(f"  > {qline}")

        if s["user_comment"]:
            lines.append(f"  **Research directive:** {s['user_comment']}")

        if s["tags"]:
            lines.append(f"  Tags: {', '.join(s['tags'])}")

        lines.append("")

    return "\n".join(lines)


def emit_events(annotations, session_id):
    """Emit dashboard event summarizing fetched doc annotations."""
    emit_script = os.path.join(os.path.dirname(__file__), "emit.sh")
    if not os.path.exists(emit_script) or not annotations:
        return

    msg = f"[docs] {len(annotations)} phys-docs annotations fetched for report generation"
    summaries = []
    for ann in annotations[:3]:
        comment = ann.get("text", "").strip()
        doc = ann.get("document", {})
        titles = doc.get("title", [])
        title = titles[0] if titles else ""
        if comment:
            summaries.append(comment[:100])
        elif title:
            summaries.append(title[:100])
    if summaries:
        msg += ": " + "; ".join(summaries)
        if len(annotations) > 3:
            msg += f" (+{len(annotations) - 3} more)"

    try:
        subprocess.run(
            [emit_script, "insight", session_id, msg[:500]],
            timeout=5,
            capture_output=True,
        )
    except Exception:
        pass


def main():
    args = sys.argv[1:]
    do_retag = "--no-retag" not in args
    as_json = "--json" in args
    output_file = None
    emit_session = None

    if "--output" in args:
        idx = args.index("--output")
        if idx + 1 < len(args):
            output_file = args[idx + 1]

    if "--emit" in args:
        idx = args.index("--emit")
        if idx + 1 < len(args):
            emit_session = args[idx + 1]

    token = get_token()
    if not token:
        print("(no HYPOTHESIS_API_TOKEN configured)", file=sys.stderr)
        print("No pending Hypothesis annotations tagged `phys-docs`.")
        sys.exit(0)

    annotations = fetch_annotations(token)

    if as_json:
        print(json.dumps(annotations, indent=2))
        return

    # Structure annotations for the report pipeline
    structured = [structure_annotation(a) for a in annotations]

    # Output markdown summary to stdout
    print(format_markdown(annotations))

    if not annotations:
        # Clear stale inbox from previous session
        default_inbox = os.path.join(os.path.dirname(__file__), "..", ".hypothesis-docs-inbox.json")
        if os.path.exists(default_inbox):
            os.remove(default_inbox)
        return

    # Write structured output for report pipeline
    if output_file:
        with open(output_file, "w") as f:
            json.dump(structured, f, indent=2)
        print(f"Wrote {len(structured)} structured annotations to {output_file}", file=sys.stderr)
    else:
        # Default: write to .hypothesis-docs-inbox.json
        out_path = os.path.join(os.path.dirname(__file__), "..", ".hypothesis-docs-inbox.json")
        with open(out_path, "w") as f:
            json.dump(structured, f, indent=2)
        print(f"Wrote to .hypothesis-docs-inbox.json", file=sys.stderr)

    # Emit events
    if emit_session:
        emit_events(annotations, emit_session)

    # Retag as ingested
    if do_retag:
        retagged = 0
        for ann in annotations:
            if retag_annotation(token, ann):
                retagged += 1
        print(f"({retagged}/{len(annotations)} retagged as `{INGESTED_TAG}`)", file=sys.stderr)


if __name__ == "__main__":
    main()
