#!/usr/bin/env python3
"""fetch-hypothesis.py — Pull Hypothesis annotations tagged 'phys' for session briefing.

Fetches all annotations with tag 'phys', outputs markdown, then retags as 'phys-ingested'.
Maintains a local ledger (.hypothesis-ingested-ids) so annotations are never re-ingested
even if the API retag fails.

With --fetch-context: fetches the source page/PDF behind each annotation and extracts
readable text around the annotation position. Saves as source_context in the inbox JSON.

Usage:
    python3 scripts/fetch-hypothesis.py                  # Print markdown to stdout
    python3 scripts/fetch-hypothesis.py --json           # Print raw JSON
    python3 scripts/fetch-hypothesis.py --no-retag       # Don't retag after fetching
    python3 scripts/fetch-hypothesis.py --emit SESSION   # Also emit events to dashboard
    python3 scripts/fetch-hypothesis.py --fetch-context  # Fetch source page/PDF content
    python3 scripts/fetch-hypothesis.py --defer-emit     # Save emit data for later (don't emit now)
"""

import html as html_mod
import json
import os
import re
import subprocess
import sys
import urllib.request
import urllib.error

API_BASE = "https://api.hypothes.is/api"
TAG = "phys"
INGESTED_TAG = "phys-ingested"
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(SCRIPT_DIR)
LEDGER_FILE = os.path.join(PROJECT_ROOT, ".hypothesis-ingested-ids")
INBOX_FILE = os.path.join(PROJECT_ROOT, ".hypothesis-inbox.json")
PENDING_EMIT_FILE = os.path.join(PROJECT_ROOT, ".hypothesis-pending-emit.json")

# Skip fetching context for our own dashboard — it's dynamic JS, not readable content
OWN_DOMAINS = {"physproof.thisness.us", "localhost", "127.0.0.1"}


def get_token():
    token = os.environ.get("HYPOTHESIS_API_TOKEN", "")
    if not token:
        env_path = os.path.join(PROJECT_ROOT, ".env")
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

    # Filter out: already has phys-ingested tag, OR already in local ledger
    filtered = []
    skipped = 0
    for a in annotations:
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


def extract_text_position(annotation):
    """Extract start/end character offsets from TextPositionSelector."""
    for target in annotation.get("target", []):
        for selector in target.get("selector", []):
            if selector.get("type") == "TextPositionSelector":
                return selector.get("start"), selector.get("end")
    return None, None


# ── Source context fetching ──────────────────────────────────────────

def strip_html_tags(html_str):
    """Strip HTML tags and decode entities to get readable text."""
    # Remove script/style blocks
    text = re.sub(r'<(script|style|noscript)[^>]*>.*?</\1>', '', html_str, flags=re.DOTALL | re.IGNORECASE)
    # Remove HTML tags
    text = re.sub(r'<[^>]+>', ' ', text)
    # Decode HTML entities
    text = html_mod.unescape(text)
    # Collapse whitespace
    text = re.sub(r'\s+', ' ', text).strip()
    return text


def fetch_page_text(uri, timeout=15):
    """Fetch a web page and extract readable text. Returns (text, content_type)."""
    try:
        from urllib.parse import urlparse
        parsed = urlparse(uri)
        if parsed.hostname in OWN_DOMAINS:
            return None, "skipped-own-domain"

        req = urllib.request.Request(uri, headers={
            "User-Agent": "PhysProof-HypothesisBot/1.0 (research project; +https://physproof.thisness.us)",
            "Accept": "text/html,application/xhtml+xml,application/pdf,*/*",
        })
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            content_type = resp.headers.get("Content-Type", "").lower()
            data = resp.read(2 * 1024 * 1024)  # max 2MB

            if "pdf" in content_type or uri.lower().endswith(".pdf"):
                return extract_pdf_text(data), "pdf"
            else:
                html_str = data.decode("utf-8", errors="replace")
                return strip_html_tags(html_str), "html"
    except Exception as e:
        print(f"  Context fetch failed for {uri}: {e}", file=sys.stderr)
        return None, "error"


def extract_pdf_text(pdf_bytes):
    """Extract text from PDF bytes using pdftotext (poppler) if available."""
    import tempfile
    try:
        with tempfile.NamedTemporaryFile(suffix=".pdf", delete=False) as tmp:
            tmp.write(pdf_bytes)
            tmp_path = tmp.name
        result = subprocess.run(
            ["pdftotext", "-layout", "-l", "20", tmp_path, "-"],
            capture_output=True, text=True, timeout=30
        )
        os.unlink(tmp_path)
        if result.returncode == 0:
            return result.stdout
    except FileNotFoundError:
        print("  pdftotext not found — install poppler-utils for PDF context", file=sys.stderr)
    except Exception as e:
        print(f"  PDF extraction failed: {e}", file=sys.stderr)
    try:
        os.unlink(tmp_path)
    except Exception:
        pass
    return None


def extract_context_window(full_text, quote, char_start=None, window=1500):
    """Extract a window of text around the annotation position.

    Uses TextPositionSelector offsets if available, otherwise finds the quote
    in the full text. Returns ~3000 chars centered on the annotation.
    """
    if not full_text:
        return None

    pos = None

    # Try position selector first
    if char_start is not None and 0 <= char_start < len(full_text):
        pos = char_start
    # Fall back to finding the quote
    elif quote:
        # Try exact match first, then fuzzy (first 40 chars)
        idx = full_text.find(quote)
        if idx == -1 and len(quote) > 40:
            idx = full_text.find(quote[:40])
        if idx >= 0:
            pos = idx

    if pos is None:
        # Can't locate — return first 3000 chars as general context
        return full_text[:window * 2] if len(full_text) > window * 2 else full_text

    start = max(0, pos - window)
    end = min(len(full_text), pos + len(quote or "") + window)
    context = full_text[start:end]

    # Clean up: try to start/end at sentence boundaries
    if start > 0:
        first_period = context.find(". ")
        if 0 < first_period < 200:
            context = context[first_period + 2:]
    if end < len(full_text):
        last_period = context.rfind(". ")
        if last_period > len(context) - 200 and last_period > 0:
            context = context[:last_period + 1]

    return context


def fetch_source_context(annotation):
    """Fetch and extract source context for a single annotation.

    Returns a dict with: source_text (full extracted text around annotation),
    content_type (html/pdf/skipped), and context_window (focused ~3000 chars).
    """
    uri = annotation.get("uri", "")
    if not uri:
        return {"source_text": None, "content_type": "no-uri", "context_window": None}

    quote = extract_quote(annotation)
    char_start, _ = extract_text_position(annotation)

    full_text, content_type = fetch_page_text(uri)

    if not full_text:
        return {"source_text": None, "content_type": content_type, "context_window": None}

    context = extract_context_window(full_text, quote, char_start)

    return {
        "source_text": full_text[:10000],  # Cap stored full text at 10KB
        "content_type": content_type,
        "context_window": context,
    }


# ── Output formatting ────────────────────────────────────────────────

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

        # Source context (if fetched)
        ctx = ann.get("_source_context", {})
        context_window = ctx.get("context_window")
        if context_window:
            ctype = ctx.get("content_type", "unknown")
            lines.append(f"\n  **Source context** ({ctype}, {len(context_window)} chars):")
            # Show first 800 chars of context in briefing (full context in inbox JSON)
            preview = context_window[:800]
            if len(context_window) > 800:
                preview += "..."
            for cline in preview.split("\n")[:15]:
                lines.append(f"  > {cline}")

        lines.append("")

    # Relevance analysis prompt
    lines.append("---")
    lines.append("**Relevance analysis required.** For each annotation above, assess:")
    lines.append("1. **Relevant to**: which sorry, file, module, or project area?")
    lines.append("2. **Strategy impact**: does this change, validate, or contradict a current approach?")
    lines.append("3. **Action**: what should be done differently because of this annotation?")
    lines.append("Include this analysis in the session journal under `## Hypothesis annotations`.")
    lines.append("")

    return "\n".join(lines)


def emit_events(annotations, session_id):
    """Emit a single consolidated dashboard event summarizing all annotations."""
    emit_script = os.path.join(SCRIPT_DIR, "emit.sh")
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


def save_pending_emit(annotations):
    """Save annotation data for deferred emission (after session_start)."""
    summaries = []
    for ann in annotations:
        comment = ann.get("text", "").strip()
        doc = ann.get("document", {})
        titles = doc.get("title", [])
        title = titles[0] if titles else ""
        uri = ann.get("uri", "")
        quote = extract_quote(ann)
        summaries.append({
            "comment": comment[:200],
            "title": title[:200],
            "uri": uri,
            "quote": quote[:200] if quote else "",
            "created": ann.get("created", "")[:10],
            "id": ann.get("id", ""),
        })

    with open(PENDING_EMIT_FILE, "w") as f:
        json.dump({"count": len(annotations), "annotations": summaries}, f, indent=2)
    print(f"(saved {len(annotations)} annotations for deferred emission)", file=sys.stderr)


def save_annotations_file(annotations):
    """Save raw annotations (with source context) to .hypothesis-inbox.json."""
    # Strip internal keys before saving
    clean = []
    for ann in annotations:
        entry = dict(ann)
        ctx = entry.pop("_source_context", None)
        if ctx:
            entry["source_context"] = ctx
        clean.append(entry)

    with open(INBOX_FILE, "w") as f:
        json.dump(clean, f, indent=2)


def main():
    args = sys.argv[1:]
    do_retag = "--no-retag" not in args
    do_fetch_context = "--fetch-context" in args
    defer_emit = "--defer-emit" in args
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

    # Fetch source context for each annotation if requested
    if do_fetch_context and annotations:
        print(f"Fetching source context for {len(annotations)} annotation(s)...", file=sys.stderr)
        for ann in annotations:
            uri = ann.get("uri", "")
            doc = ann.get("document", {})
            titles = doc.get("title", [])
            title = titles[0] if titles else uri[:60]
            print(f"  Fetching: {title}...", file=sys.stderr)
            ctx = fetch_source_context(ann)
            ann["_source_context"] = ctx
            ctype = ctx.get("content_type", "?")
            clen = len(ctx.get("context_window", "") or "")
            print(f"    -> {ctype}, {clen} chars of context", file=sys.stderr)

    if as_json:
        print(json.dumps(annotations, indent=2))
        return

    # Output markdown
    print(format_markdown(annotations))

    if not annotations:
        # Clear stale inbox/emit files from previous session
        for path in [INBOX_FILE, PENDING_EMIT_FILE]:
            if os.path.exists(path):
                os.remove(path)
        return

    # Save for session reference
    save_annotations_file(annotations)

    # Record IDs in local ledger BEFORE retag — survives retag failures
    new_ids = [a["id"] for a in annotations if "id" in a]
    save_ingested_ids(new_ids)

    # Emit events to dashboard (or defer for later)
    if defer_emit:
        save_pending_emit(annotations)
    elif emit_session:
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
