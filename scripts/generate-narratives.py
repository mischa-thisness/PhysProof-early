#!/usr/bin/env python3
"""generate-narratives.py -- Generate AI narratives for PhysProof files with references.

Uses Claude Opus 4.6 to produce layered scientific narratives connecting each
formalization file to its cited research. Reads .references-db and .sorry-db,
outputs .narratives-db JSON with cached narratives.

Note: .narratives-db is ephemeral (gitignored). Narratives also live in
Lean source files as /- NARRATIVE -/ blocks (the canonical source).
This script generates the cache; scan-references.py can also extract
narratives from Lean source files.

Follows the scan-references.py pattern: atomic JSON write, progress output.

Usage:
    python3 scripts/generate-narratives.py           # generate narratives
    python3 scripts/generate-narratives.py --dry-run  # validate without API calls
"""

import hashlib
import json
import os
import sys
import time
from datetime import datetime, timezone

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

REFERENCES_DB = ".references-db"
SORRY_DB = ".sorry-db"
NARRATIVES_DB = ".narratives-db"
# Session 711 (Mischa directive): prefer Fable 5; override via PHYSPROOF_LLM_MODEL.
MODEL = os.environ.get("PHYSPROOF_LLM_MODEL", "claude-fable-5")
# 1M-context audit (session 274): raised 1024 → 4096. Narrative target is
# 150-250 words (~60-100 output tokens) but the 1024 ceiling left almost
# no room for extended thinking before committing to the final wording.
# 4096 gives the model ~3500 tokens of scratch space, which is in line
# with what recent Opus 4.x reasoning styles want.
MAX_TOKENS = 4096
TIMEOUT_SECONDS = 60
MAX_RETRIES = 2
RETRY_DELAYS = [5, 15]

SYSTEM_PROMPT = """\
You are writing scientific narratives for PhysProof, a Lean 4 library that formalizes physics from first principles toward the Yang-Mills existence and mass gap problem.

Output EXACTLY these four labeled blocks, in this order, each on its own line(s):

NARRATIVE: <a single paragraph, 5-8 sentences, 150-250 words, with this structure: (1) accessible hook — what this formalizes and why it matters, for any reader; (2) technical context — proof strategy, references followed, key mathematical choices; (3) experimental/empirical connection, if applicable; (4) formalization status — what's proved vs. sorry'd and what the gaps mean. Prose, no bullet points, no markdown.>
PLAIN: <a Plain-Language Gloss: explain what this file formalizes by ANALOGY to everyday objects, for a reader with no Lean and no physics. 1-4 sentences. Anchor the metaphor to what this file ACTUALLY formalizes — do NOT introduce physics or claims not present in the references/docstrings above. You may bold one key term with **double asterisks**.>
CONFIDENCE: <an integer 0-100: how faithfully your PLAIN analogy preserves the real math/physics. 90-100 = structurally faithful; 60-89 = good intuition; 30-59 = evocative but lossy; 0-29 = loose mnemonic. Rate honestly — a weak analogy scored low is correct, a forced analogy scored high is not.>
BREAKS: <one clause naming where the analogy leaks. REQUIRED when CONFIDENCE < 60; otherwise write "none".>"""


# ---------------------------------------------------------------------------
# .env loading (dotenv-style, no external dependency)
# ---------------------------------------------------------------------------

def load_dotenv(path=".env"):
    """Load KEY=VALUE pairs from .env file into os.environ (if not already set)."""
    if not os.path.isfile(path):
        return
    try:
        with open(path) as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith("#"):
                    continue
                if "=" not in line:
                    continue
                key, _, value = line.partition("=")
                key = key.strip()
                value = value.strip().strip('"').strip("'")
                if key and key not in os.environ:
                    os.environ[key] = value
    except (IOError, UnicodeDecodeError):
        pass


# ---------------------------------------------------------------------------
# Data loading
# ---------------------------------------------------------------------------

def load_references_db():
    """Load .references-db JSON. Exit with error if missing."""
    if not os.path.isfile(REFERENCES_DB):
        print(f"ERROR: {REFERENCES_DB} not found. Run 'make scan-references' first.", file=sys.stderr)
        sys.exit(1)
    with open(REFERENCES_DB) as f:
        return json.load(f)


def load_sorry_db():
    """Load .sorry-db JSON. Warn and return empty structure if missing."""
    if not os.path.isfile(SORRY_DB):
        print(f"WARNING: {SORRY_DB} not found. Narratives will lack sorry status context.", file=sys.stderr)
        return {"sorrys": []}
    with open(SORRY_DB) as f:
        return json.load(f)


def load_narratives_db():
    """Load existing .narratives-db for cache lookup. Return empty dict if missing."""
    if not os.path.isfile(NARRATIVES_DB):
        return {"files": {}}
    try:
        with open(NARRATIVES_DB) as f:
            return json.load(f)
    except (json.JSONDecodeError, IOError):
        return {"files": {}}


# ---------------------------------------------------------------------------
# Sorry summary for a file
# ---------------------------------------------------------------------------

def _sorry_for_file(sorry_db, file_path):
    by_file = sorry_db.get("_by_file")
    if by_file is not None:
        return by_file.get(file_path, [])
    return [s for s in sorry_db.get("sorrys", []) if s.get("file") == file_path]


def sorry_summary_for_file(sorry_db, file_path):
    """Compute {total, done, open} sorry counts for a given file path."""
    file_sorrys = _sorry_for_file(sorry_db, file_path)
    total = len(file_sorrys)
    done = sum(1 for s in file_sorrys if s.get("status") == "done")
    open_count = total - done
    return {"total": total, "done": done, "open": open_count}


def docstrings_for_file(sorry_db, file_path):
    """Extract unique body and desc fields from .sorry-db entries for a file."""
    file_sorrys = _sorry_for_file(sorry_db, file_path)
    seen = set()
    parts = []
    for s in file_sorrys:
        for field in ("description", "body", "desc"):
            val = s.get(field, "")
            if val and val not in seen:
                seen.add(val)
                parts.append(val)
    return "\n".join(parts) if parts else "No documentation available"


# ---------------------------------------------------------------------------
# Input hash for cache invalidation
# ---------------------------------------------------------------------------

def compute_input_hash(file_refs, sorry_summary):
    """SHA-256 hash of references + sorry summary, truncated to 16 chars."""
    payload = json.dumps({"refs": file_refs, "sorry": sorry_summary}, sort_keys=True)
    return hashlib.sha256(payload.encode()).hexdigest()[:16]


def parse_narrative_output(text):
    """Split the model's labeled output into its four blocks.

    Returns {narrative, plain, plain_confidence, plain_breaks}. Tolerant of a
    model that omits labels: if no NARRATIVE: label is found, the whole text is
    the narrative and the PLG fields are left empty (the audit then flags the
    file as needing a hand-authored /- PLAIN -/ gloss).
    """
    import re
    out = {"narrative": text.strip(), "plain": None,
           "plain_confidence": None, "plain_breaks": None}
    if "NARRATIVE:" not in text.upper():
        return out

    def grab(label, nxt):
        # label .. up to the next label or end (case-insensitive labels)
        pat = re.compile(r"(?is)" + label + r"\s*:\s*(.*?)\s*(?:" + nxt + r"\s*:|$)")
        m = pat.search(text)
        return m.group(1).strip() if m else ""

    narrative = grab("NARRATIVE", "PLAIN")
    plain = grab("PLAIN", "CONFIDENCE")
    conf_raw = grab("CONFIDENCE", "BREAKS")
    breaks = grab("BREAKS", "$a")  # no following label
    if narrative:
        out["narrative"] = narrative
    if plain:
        out["plain"] = plain
    mconf = re.search(r"\d{1,3}", conf_raw or "")
    if mconf:
        out["plain_confidence"] = max(0, min(100, int(mconf.group(0))))
    if breaks and breaks.strip().lower() not in ("none", "n/a", "-"):
        out["plain_breaks"] = breaks.strip()
    return out


# ---------------------------------------------------------------------------
# Anthropic API call
# ---------------------------------------------------------------------------

def build_user_prompt(file_path, references, docstring, sorry_summary):
    """Build the per-file user prompt."""
    return f"""\
Generate a scientific narrative for this Lean 4 formalization file.

FILE: {file_path}

REFERENCES:
{json.dumps(references, indent=2)}

MODULE DOCUMENTATION:
{docstring}

SORRY STATUS:
- Total declarations with sorry: {sorry_summary['total']}
- Proved (done): {sorry_summary['done']}
- Open sorry's: {sorry_summary['open']}

Write the narrative paragraph now."""


def call_claude_cli(user_prompt):
    """Call Claude via the claude CLI (uses OAuth session token). Returns (text, tokens) or raises."""
    import subprocess

    cmd = [
        "claude", "-p",
        "--model", MODEL,
        "--output-format", "json",
        "--system-prompt", SYSTEM_PROMPT,
        # The prompt carries module docstrings from the repository. With no
        # built-in tools, text in a docstring cannot make the call read
        # files (Read/Grep/Glob need no approval in -p mode) and leak them
        # into the published narrative (SEC-2, audit 2026-11).
        "--tools", "",
        "--no-session-persistence",
    ]

    last_error = None
    for attempt in range(1 + MAX_RETRIES):
        try:
            result = subprocess.run(
                cmd,
                input=user_prompt,
                capture_output=True,
                text=True,
                timeout=TIMEOUT_SECONDS,
            )
            if result.returncode != 0:
                raise RuntimeError(f"claude CLI exited {result.returncode}: {result.stderr.strip()}")

            # Output is a JSON array of events; find the "result" event
            events = json.loads(result.stdout)
            if not isinstance(events, list):
                events = [events]
            text = ""
            tokens = 0
            for evt in events:
                if evt.get("type") == "result":
                    text = evt.get("result", "")
                    usage = evt.get("usage", {})
                    tokens = usage.get("output_tokens", 0)
                    break
            if not text:
                raise RuntimeError("No result event in claude CLI output")
            return text, tokens
        except (subprocess.TimeoutExpired, RuntimeError, json.JSONDecodeError) as e:
            last_error = e
            if attempt < MAX_RETRIES:
                delay = RETRY_DELAYS[attempt] if attempt < len(RETRY_DELAYS) else 15
                print(f"    (retry {attempt + 1}/{MAX_RETRIES}, waiting {delay}s)", file=sys.stderr)
                time.sleep(delay)
                continue
            raise

    raise last_error


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    global MODEL
    load_dotenv()
    MODEL = os.environ.get("PHYSPROOF_LLM_MODEL", MODEL)
    # Argument hardening (session 845, hb-558 follow-up): this script SPENDS
    # TOKENS on a real run, so unknown flags must fail closed. Before this,
    # `--help` (or any typo) was silently ignored and a full generation run
    # started — the s844 journal's "didn't (small)" item.
    args = sys.argv[1:]
    if any(a in ("--help", "-h") for a in args):
        print(__doc__)
        sys.exit(0)
    dry_run = "--dry-run" in args
    # --limit N: call the API for at most N cache-miss files this run; carry the
    # rest forward unchanged (the budget-paced loop chunks the 281-file backfill
    # across sessions). NOTE: the script rewrites the whole .narratives-db from
    # result_files, so unprocessed files MUST be carried forward, not dropped.
    limit = None
    consumed = set()
    if "--limit" in args:
        _i = args.index("--limit")
        consumed.add(_i)
        if _i + 1 < len(args):
            try:
                limit = int(args[_i + 1])
                consumed.add(_i + 1)
            except ValueError:
                print(f"ERROR: --limit needs an integer, got {args[_i + 1]!r}",
                      file=sys.stderr)
                sys.exit(2)
        else:
            print("ERROR: --limit needs an integer argument", file=sys.stderr)
            sys.exit(2)
    unknown = [a for i, a in enumerate(args)
               if i not in consumed and a != "--dry-run"]
    if unknown:
        print(f"ERROR: unknown argument(s): {' '.join(unknown)}",
              file=sys.stderr)
        print("Usage: generate-narratives.py [--dry-run] [--limit N]",
              file=sys.stderr)
        sys.exit(2)

    # Auth: uses claude CLI which handles its own OAuth
    if not dry_run:
        import shutil
        if not shutil.which("claude"):
            print("ERROR: 'claude' CLI not found. Install Claude Code first.", file=sys.stderr)
            sys.exit(1)
        print("Auth: claude CLI (OAuth session)")

    # Load input data
    refs_db = load_references_db()
    sorry_db = load_sorry_db()
    by_file = {}
    for s in sorry_db.get("sorrys", []):
        fp = s.get("file")
        if fp:
            by_file.setdefault(fp, []).append(s)
    sorry_db["_by_file"] = by_file
    existing_narratives = load_narratives_db()

    files = refs_db.get("files", {})
    n_files = len(files)

    if n_files == 0:
        print("No files with references found in .references-db. Nothing to do.")
        sys.exit(0)

    if dry_run:
        print(f"[dry-run] Validating inputs for {n_files} files...")
    else:
        print(f"Generating AI narratives for {n_files} files...")

    # Track results
    result_files = {}
    stats = {
        "files_with_narratives": 0,
        "files_generated": 0,
        "files_cached": 0,
        "files_failed": 0,
        "total_tokens": 0,
        "estimated_cost_usd": 0.0,
    }

    for idx, (file_path, file_data) in enumerate(sorted(files.items()), 1):
        file_refs = file_data.get("references", [])
        sorry_sum = sorry_summary_for_file(sorry_db, file_path)
        input_hash = compute_input_hash(file_refs, sorry_sum)

        # Check cache
        cached = existing_narratives.get("files", {}).get(file_path, {})
        # Require the `plain` field too, so pre-PLG cache entries regenerate once
        # to pick up the Plain-Language Gloss. ('plain' present as a key — even
        # null — means it was generated under the PLG-aware prompt.)
        if (cached.get("input_hash") == input_hash and cached.get("narrative")
                and "plain" in cached):
            print(f"  [{idx}/{n_files}] {file_path}... [cached]")
            result_files[file_path] = cached
            stats["files_cached"] += 1
            stats["files_with_narratives"] += 1
            stats["total_tokens"] += cached.get("tokens_used", 0)
            continue

        if dry_run:
            print(f"  [dry-run] Would generate narrative for: {file_path}")
            stats["files_generated"] += 1
            continue

        # --limit reached: carry the existing entry forward unchanged (no API
        # call, no data loss) so a later run picks it up.
        if limit is not None and stats["files_generated"] >= limit:
            if cached:
                result_files[file_path] = cached
                if cached.get("narrative"):
                    stats["files_with_narratives"] += 1
            continue

        # Build prompt and call API
        docstring = docstrings_for_file(sorry_db, file_path)
        user_prompt = build_user_prompt(file_path, file_refs, docstring, sorry_sum)

        try:
            text, tokens = call_claude_cli(user_prompt)
            parsed = parse_narrative_output(text)
            result_files[file_path] = {
                "narrative": parsed["narrative"],
                "plain": parsed["plain"],
                "plain_confidence": parsed["plain_confidence"],
                "plain_breaks": parsed["plain_breaks"],
                "input_hash": input_hash,
                "generated_at": datetime.now(timezone.utc).isoformat(),
                "tokens_used": tokens,
            }
            stats["files_generated"] += 1
            stats["files_with_narratives"] += 1
            stats["total_tokens"] += tokens
            print(f"  [{idx}/{n_files}] {file_path}... done ({tokens} tokens)")
        except Exception as e:
            error_msg = str(e)
            print(f"  [{idx}/{n_files}] {file_path}... FAILED: {error_msg}", file=sys.stderr)
            stats["files_failed"] += 1

    if dry_run:
        print(f"\n[dry-run] Would generate {stats['files_generated']} narratives. No API calls made.")
        sys.exit(0)

    # Cost estimate at legacy Opus $15/MTok output — Fable 5 pricing TBD; lower-bound, reconcile vs CLI total_cost_usd
    stats["estimated_cost_usd"] = round(stats["total_tokens"] * 0.000075, 2)

    # Build output
    db = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "model": MODEL,
        "files": result_files,
        "stats": stats,
    }

    # Atomic write via tmpfile + os.replace
    tmp_file = NARRATIVES_DB + ".tmp"
    with open(tmp_file, "w") as f:
        json.dump(db, f, indent=2)
    os.replace(tmp_file, NARRATIVES_DB)

    print(f"\nGenerated {stats['files_generated']} narratives "
          f"({stats['files_cached']} cached, {stats['files_failed']} failed). "
          f"Total tokens: {stats['total_tokens']}")


if __name__ == "__main__":
    main()
