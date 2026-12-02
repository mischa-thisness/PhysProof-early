#!/usr/bin/env python3
"""fetch-hypothesis-docs.py — Pull Hypothesis annotations tagged 'phys-docs' for research reports.

Fetches annotations tagged 'phys-docs' that were written by an allowlisted
account, outputs structured JSON for the report pipeline, then retags them as
'phys-docs-ingested'.

Hypothesis search is public, so a tag alone does not say who wrote a row. The
query is scoped with user=<account> and every returned row is re-checked
against the allowlist (scripts/_hypothesis_trust.py). The allowlist is
HYPOTHESIS_USER plus HYPOTHESIS_ALLOWED_USERS when either is set, otherwise the
account that owns HYPOTHESIS_API_TOKEN. With no resolvable account nothing is
ingested.

The markdown summary quotes annotation text inside fenced blocks marked as
untrusted data, and --emit publishes a count only.

Usage:
    python3 scripts/fetch-hypothesis-docs.py                  # Print markdown summary
    python3 scripts/fetch-hypothesis-docs.py --json           # Print raw JSON
    python3 scripts/fetch-hypothesis-docs.py --no-retag       # Don't retag after fetching
    python3 scripts/fetch-hypothesis-docs.py --emit SESSION   # Also emit events to dashboard
    python3 scripts/fetch-hypothesis-docs.py --output FILE    # Write structured JSON to file
"""

import json
import os
import re
import subprocess
import sys
import urllib.parse
import urllib.request
import urllib.error

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import _hypothesis_trust as trust  # noqa: E402

API_BASE = "https://api.hypothes.is/api"
TAG = "phys-docs"
INGESTED_TAG = "phys-docs-ingested"

# Caps for the briefing summary. The inbox JSON keeps the full text.
QUOTE_LIMIT = 500
COMMENT_LIMIT = 2000
FIELD_LIMIT = 300


def get_env_value(name):
    """Read a setting from the environment, falling back to the repo .env."""
    value = os.environ.get(name, "")
    if not value:
        env_path = os.path.join(os.path.dirname(__file__), "..", ".env")
        try:
            with open(env_path, encoding="utf-8") as f:
                for line in f:
                    line = line.strip()
                    if line.startswith(f"{name}="):
                        value = line.split("=", 1)[1].strip().strip('"').strip("'")
                        break
        except FileNotFoundError:
            pass
    return value


def get_token():
    return get_env_value("HYPOTHESIS_API_TOKEN")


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


def fetch_profile_userid(token):
    """Return the account that owns the API token, or None."""
    profile = api_request("GET", "/profile", token)
    if isinstance(profile, dict):
        return profile.get("userid")
    return None


def resolve_trusted_users(token):
    """Resolve the allowlist of accounts whose annotations are ingested."""
    users, source = trust.resolve_trusted_users(
        None,
        get_env_value,
        lambda: fetch_profile_userid(token),
        warn=lambda msg: print(f"({msg})", file=sys.stderr),
    )
    if not users:
        print(
            "(no trusted Hypothesis account resolved; set HYPOTHESIS_USER. "
            "Nothing ingested.)",
            file=sys.stderr,
        )
    return users


def fetch_annotations(token, trusted_users):
    """Fetch 'phys-docs' annotations by allowlisted accounts, excluding already-ingested."""
    annotations = []
    seen_ids = set()
    for user in trusted_users:
        offset = 0
        while True:
            query = urllib.parse.urlencode({
                "tag": TAG,
                "user": user,
                "limit": 200,
                "offset": offset,
                "sort": "created",
                "order": "asc",
            })
            result = api_request("GET", f"/search?{query}", token)
            if not isinstance(result, dict) or not result.get("rows"):
                break
            rows = result["rows"]
            for row in rows:
                rid = row.get("id") if isinstance(row, dict) else None
                if rid and rid not in seen_ids:
                    seen_ids.add(rid)
                    annotations.append(row)
            offset += len(rows)
            if offset >= result.get("total", 0):
                break
    # The user= parameter is a request, not a guarantee: re-check every row.
    annotations, dropped = trust.filter_trusted(annotations, trusted_users)
    if dropped:
        print(f"({dropped} annotations from non-allowlisted accounts ignored)", file=sys.stderr)
    filtered = [a for a in annotations if INGESTED_TAG not in a.get("tags", [])]
    if len(filtered) < len(annotations):
        skipped = len(annotations) - len(filtered)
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
        "trust": "untrusted-quoted-data",
        "author": trust.normalize_user(ann.get("user")),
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
    """Format annotations as a markdown summary of quoted, untrusted text.

    Titles, URLs, highlights, notes and tags all come from Hypothesis or from
    the annotated page, so every one of them goes inside the fenced block.
    """
    if not annotations:
        return "No pending Hypothesis annotations tagged `phys-docs`."

    structured = [structure_annotation(a) for a in annotations]
    lines = []
    lines.append(
        f"{len(structured)} annotation(s) from the allowlisted Hypothesis "
        f"account(s), pending research report generation.\n"
    )
    lines.append(trust.UNTRUSTED_NOTICE)
    lines.append("")

    for i, s in enumerate(structured, 1):
        created = s["created"] if re.fullmatch(r"\d{4}-\d{2}-\d{2}", s["created"]) else "unknown date"
        lines.append(f"**Annotation {i}** (annotated {created}), quoted:")
        lines.append("")

        body = []
        title = trust.clean_text(s["doc_title"], FIELD_LIMIT).replace("\n", " ")
        uri = trust.clean_text(s["uri"], FIELD_LIMIT).replace("\n", " ")
        body.append(f"source: {title or '(untitled)'}")
        body.append(f"url: {uri or '(none)'}")
        quote = trust.clean_text(s["highlighted_text"], QUOTE_LIMIT)
        if quote:
            body.append("highlighted passage:")
            body.extend(f"  {qline}" for qline in quote.split("\n"))
        comment = trust.clean_text(s["user_comment"], COMMENT_LIMIT)
        if comment:
            body.append("annotator's note:")
            body.extend(f"  {cline}" for cline in comment.split("\n"))
        tags = [trust.clean_text(t, 60).replace("\n", " ") for t in s["tags"] if isinstance(t, str)]
        if tags:
            body.append(f"tags: {', '.join(tags[:20])}")

        lines.extend(trust.quote_block("\n".join(body)))
        lines.append("")

    return "\n".join(lines)


def build_emit_message(annotations):
    """Dashboard event text: a count only, never annotation or page text."""
    return f"[docs] {len(annotations)} phys-docs annotations fetched for report generation"


def emit_events(annotations, session_id):
    """Emit a dashboard event with the number of fetched doc annotations."""
    emit_script = os.path.join(os.path.dirname(__file__), "emit.sh")
    if not os.path.exists(emit_script) or not annotations:
        return

    try:
        subprocess.run(
            [emit_script, "insight", session_id, build_emit_message(annotations)],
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

    trusted_users = resolve_trusted_users(token)
    annotations = fetch_annotations(token, trusted_users) if trusted_users else []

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
        with open(output_file, "w", encoding="utf-8") as f:
            json.dump(structured, f, indent=2)
        print(f"Wrote {len(structured)} structured annotations to {output_file}", file=sys.stderr)
    else:
        # Default: write to .hypothesis-docs-inbox.json
        out_path = os.path.join(os.path.dirname(__file__), "..", ".hypothesis-docs-inbox.json")
        with open(out_path, "w", encoding="utf-8") as f:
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
