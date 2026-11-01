#!/usr/bin/env python3
"""sync-annotations.py — Fetch Hypothesis annotations and POST to dashboard /api/annotations.

Pulls annotations created by Mischa's account on the physproof.thisness.us
domain and any Lean files / Papers / docs the project hosts. Filters out
nothing tag-wise — the goal is to surface ALL annotations in the native
sidebar, not just the report-pipeline subset that fetch-hypothesis-docs.py
handles. Usage:

    python3 scripts/sync-annotations.py        # fetch + push to dashboard
    python3 scripts/sync-annotations.py --dry  # fetch + print, no push
    python3 scripts/sync-annotations.py --json # write .annotations.json locally

Replaces the failed iframe-embed approach (session 356): the third-party
embed was URL-bound to the SPA shell and rendered blank because annotations
live across many SPA-routed URLs. Native sidebar pulls from this synced
KV store via /api/annotations.
"""

import argparse
import json
import os
import sys
import urllib.parse
import urllib.request
from pathlib import Path

API_BASE = "https://api.hypothes.is/api"
PROJECT_ROOT = Path(__file__).resolve().parent.parent
ENV_PATH = PROJECT_ROOT / ".env"

# Pull annotations whose URL contains any of these substrings. Keeps the
# sidebar focused on PhysProof-relevant annotations rather than every
# annotation the user has ever made.
URL_FILTERS = [
    "physproof.thisness.us",
]

MAX_PAGES = 20  # 200 * 20 = 4000 annotations max
PAGE_LIMIT = 200


def load_env_var(name: str) -> str:
    val = os.environ.get(name, "")
    if val:
        return val
    if ENV_PATH.exists():
        for line in ENV_PATH.read_text().splitlines():
            line = line.strip()
            if line.startswith(f"{name}="):
                return line.split("=", 1)[1].strip().strip('"').strip("'")
    return ""


def fetch_annotations(token: str, user: str = "") -> list[dict]:
    """Fetch annotations via Hypothesis API search.

    If `user` is set (e.g. acct:NAME@hypothes.is), filter by that author.
    Otherwise pull annotations across the project's relevant URLs via
    `wildcard_uri` searches — one per URL prefix in URL_FILTERS.
    """
    out: list[dict] = []
    seen_ids: set[str] = set()

    def consume_search(query_params: dict) -> None:
        for page in range(MAX_PAGES):
            params = urllib.parse.urlencode({
                **query_params,
                "limit": PAGE_LIMIT,
                "offset": page * PAGE_LIMIT,
                "sort": "updated",
                "order": "desc",
            })
            req = urllib.request.Request(
                f"{API_BASE}/search?{params}",
                headers={"Authorization": f"Bearer {token}"},
            )
            try:
                with urllib.request.urlopen(req, timeout=15) as resp:
                    data = json.loads(resp.read())
            except urllib.error.HTTPError as e:
                print(f"ERROR: HTTP {e.code} for {query_params}: {e.read().decode()[:200]}",
                      file=sys.stderr)
                return
            rows = data.get("rows", [])
            if not rows:
                return
            for row in rows:
                rid = row.get("id")
                if rid and rid not in seen_ids:
                    seen_ids.add(rid)
                    out.append(row)
            if len(rows) < PAGE_LIMIT:
                return

    if user:
        consume_search({"user": user})
    else:
        # No user filter — search by URL prefix across project-relevant hosts.
        # Hypothesis API: wildcards (* and _) live in the path, not the domain.
        for prefix in URL_FILTERS:
            host = prefix.rstrip("/").split("/", 1)[0]
            tail = prefix.rstrip("/")[len(host):]  # may be "" or "/path"
            consume_search({"wildcard_uri": f"https://{host}{tail}/*"})
            consume_search({"wildcard_uri": f"http://{host}{tail}/*"})
            # The bare URL (no trailing path) is its own search target.
            consume_search({"uri": f"https://{prefix.rstrip('/')}/"})
            consume_search({"uri": f"https://{prefix.rstrip('/')}"})

    return out


def keep_annotation(ann: dict) -> bool:
    """Project-relevance filter."""
    uri = ann.get("uri") or ""
    if not uri:
        return False
    return any(f in uri for f in URL_FILTERS)


def shape_annotation(ann: dict) -> dict:
    """Strip to the fields the sidebar renders."""
    target = (ann.get("target") or [{}])[0]
    selectors = target.get("selector") or []
    quote = ""
    for sel in selectors:
        if sel.get("type") == "TextQuoteSelector":
            quote = sel.get("exact") or ""
            break
    user = ann.get("user", "")
    handle = user.replace("acct:", "").split("@", 1)[0] if user else ""
    return {
        "id": ann.get("id"),
        "created": ann.get("created"),
        "updated": ann.get("updated"),
        "uri": ann.get("uri"),
        "title": (ann.get("document") or {}).get("title", [""])[0]
                 if isinstance((ann.get("document") or {}).get("title"), list)
                 else ((ann.get("document") or {}).get("title") or ""),
        "user": handle,
        "tags": ann.get("tags") or [],
        "text": ann.get("text") or "",
        "quote": quote,
        "is_reply": bool(ann.get("references")),
    }


def post_to_dashboard(payload: dict, dash_url: str, sync_key: str, dry: bool) -> int:
    if dry:
        print(f"[DRY] Would POST {len(payload['annotations'])} annotations to {dash_url}/api/annotations")
        return 0
    # Use curl to match push-dashboard.sh — Cloudflare's WAF (error 1010)
    # blocks the Python urllib User-Agent. curl is the project's standard
    # path for this kind of POST.
    import subprocess
    import tempfile
    body = json.dumps(payload)
    with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as f:
        f.write(body)
        payload_path = f.name
    try:
        cmd = [
            "curl", "-sS", "-w", "\n%{http_code}",
            "-X", "POST",
            "-H", "Content-Type: application/json",
            # The key goes in on stdin, so it never shows in ps.
            "-H", "@-",
            "-d", f"@{payload_path}",
            f"{dash_url.rstrip('/')}/api/annotations",
        ]
        r = subprocess.run(cmd, input=f"X-Sync-Key: {sync_key}\n",
                           capture_output=True, text=True, timeout=30)
        out = (r.stdout or "").strip().splitlines()
        http_code = out[-1] if out else "000"
        if http_code == "200":
            print(f"OK: {http_code} — {len(payload['annotations'])} annotations synced")
            return 0
        print(f"ERROR: HTTP {http_code} pushing annotations. "
              f"Response: {' '.join(out[:-1])[:300]}", file=sys.stderr)
        return 1
    finally:
        try:
            os.unlink(payload_path)
        except OSError:
            pass


def main() -> int:
    ap = argparse.ArgumentParser(description="Sync Hypothesis annotations to dashboard")
    ap.add_argument("--dry", action="store_true", help="Fetch + print, no push")
    ap.add_argument("--json", help="Write fetched annotations to JSON file")
    ap.add_argument("--user", default="",
                    help="Hypothesis user (acct:NAME@hypothes.is). Defaults to env HYPOTHESIS_USER.")
    args = ap.parse_args()

    token = load_env_var("HYPOTHESIS_API_TOKEN")
    if not token:
        print("ERROR: HYPOTHESIS_API_TOKEN missing from env or .env", file=sys.stderr)
        return 1

    user = args.user or load_env_var("HYPOTHESIS_USER")
    if user and not user.startswith("acct:"):
        user = f"acct:{user}@hypothes.is"

    raw = fetch_annotations(token, user)
    if user:
        # User-scoped fetches still need the URL relevance filter.
        relevant = [a for a in raw if keep_annotation(a)]
    else:
        # URL-scoped fetches already filter to project URLs.
        relevant = raw
    shaped = [shape_annotation(a) for a in relevant]

    mode = f"user={user}" if user else "wildcard_uri (project URLs)"
    print(f"Fetched {len(raw)} annotations via {mode}, "
          f"kept {len(shaped)} project-relevant.", file=sys.stderr)

    import datetime
    payload = {
        "annotations": shaped,
        "fetched_at": datetime.datetime.now(datetime.timezone.utc)
                      .isoformat().replace("+00:00", "Z"),
        "total": len(shaped),
    }

    if args.json:
        Path(args.json).write_text(json.dumps(payload, indent=2))
        print(f"Wrote {args.json}", file=sys.stderr)

    sync_key = load_env_var("PHYSPROOF_SYNC_KEY")
    dash_url = load_env_var("PHYSPROOF_DASH_URL") or "https://physproof.thisness.us"
    if not sync_key:
        print("ERROR: PHYSPROOF_SYNC_KEY missing from env or .env", file=sys.stderr)
        return 1

    return post_to_dashboard(payload, dash_url, sync_key, args.dry)


if __name__ == "__main__":
    sys.exit(main())
