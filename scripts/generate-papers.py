#!/usr/bin/env python3
"""generate-papers.py -- Generate PhD-level mathematical papers for all PhysProof graph nodes.

Uses Claude Opus to produce three-depth mathematical papers (expository + survey + full proofs)
from Lean source files, references, narratives, and sorry-db data. Outputs .papers-db JSON
with cached HTML papers ready for KV sync.

Follows the generate-narratives.py pattern: hash-based caching, atomic JSON write, progress output.

Usage:
    python3 scripts/generate-papers.py            # generate all papers
    python3 scripts/generate-papers.py --dry-run   # validate without API calls
    python3 scripts/generate-papers.py --file PATH # generate single file only
    python3 scripts/generate-papers.py --force      # ignore cache, regenerate all
"""

import hashlib
import json
import os
import sys
import time
from datetime import datetime, timezone
from pathlib import Path

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

SORRY_DB = ".sorry-db"
REFERENCES_DB = ".references-db"
NARRATIVES_DB = ".narratives-db"
PAPERS_DB = ".papers-db"
# Session 711 (Mischa directive): prefer Fable 5; override via PHYSPROOF_LLM_MODEL.
MODEL = os.environ.get("PHYSPROOF_LLM_MODEL", "claude-fable-5")
MAX_TOKENS = 8192
TIMEOUT_SECONDS = 600
MAX_RETRIES = 2
RETRY_DELAYS = [10, 30]

NOTATION_TABLE = """\
Standard notation used across all PhysProof papers (use consistently):
- H or \\mathcal{H} — Hilbert space
- \\mathcal{D}(T) — domain of operator T
- \\sigma(T) — spectrum of operator T
- \\rho(T) — resolvent set
- \\langle \\phi, \\psi \\rangle — inner product (linear in second argument, Mathlib convention)
- \\| \\psi \\| — norm
- T^* — adjoint of T
- E(\\cdot) — projection-valued measure / spectral measure
- \\mathbb{R}, \\mathbb{C}, \\mathbb{N}, \\mathbb{Z} — number fields
- \\otimes — tensor product
- \\oplus — direct sum
- \\cong — isomorphism
- \\hookrightarrow — embedding / injection
- sorry — Lean placeholder for unproved theorem (render as Open Problem)
"""

SYSTEM_PROMPT = f"""\
You are writing PhD-level mathematical papers for PhysProof, a Lean 4 library formalizing \
physics from first principles toward the Yang-Mills existence and mass gap problem.

Each paper has THREE LAYERS in one document:
1. EXPOSITORY — Opening paragraphs explaining what this module formalizes and why it matters. \
Accessible to a physicist who doesn't know Lean. Connect to real physics.
2. SURVEY — Theorem statements with proof sketches. Formal definitions with mathematical context. \
Like a review article.
3. FULL PROOFS — Complete mathematical arguments where the Lean proof exists. For sorry'd theorems, \
write structured "Open Problem" blocks with the statement, known approaches, and difficulty.

OUTPUT FORMAT: HTML with these conventions:
- Use $...$ for inline math and $$...$$ for display math (KaTeX auto-render)
- Use <div class="thm-env thm-theorem">...</div> for theorems (italic body, auto-numbered)
- Use <div class="thm-env thm-definition">...</div> for definitions (roman body, auto-numbered)
- Use <div class="thm-env thm-lemma">...</div> for lemmas (italic, auto-numbered)
- Use <div class="thm-proof">...</div> for proofs (gets "Proof." prefix and QED tombstone)
- Use <div class="thm-open-problem" data-difficulty="DIFF"><span class="difficulty-badge">DIFF</span>...</div> for sorry'd theorems
- Use <h2>...</h2> for section headings, <p>...</p> for paragraphs
- Use <ol><li>...</li></ol> for references at the end
- Do NOT use \\begin{{theorem}} or other LaTeX environments — KaTeX does not support them
- Do NOT use \\label, \\ref, \\cite, \\newcommand, align, equation environments
- Use \\text{{}} inside math for text, \\operatorname{{}} for operator names
- For multi-line equations use $$...$$  with \\\\  line breaks inside, or separate $$ blocks

{NOTATION_TABLE}

CRITICAL RULES:
- NEVER claim a sorry'd theorem is proved. If status is "open", render as Open Problem.
- NEVER fabricate citations. Only reference papers listed in the REFERENCES section.
- Write 1500-4000 words per paper depending on module complexity.
- Include a References section at the end with numbered entries from the REFERENCES data.
- Start with an <h2> title, not <h1>.
"""


# ---------------------------------------------------------------------------
# .env loading
# ---------------------------------------------------------------------------

def load_dotenv(path=".env"):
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

def load_json_db(path, default=None):
    if default is None:
        default = {}
    if not os.path.isfile(path):
        return default
    try:
        with open(path) as f:
            return json.load(f)
    except (json.JSONDecodeError, IOError):
        return default


def load_lean_source(file_path):
    """Read the actual Lean source file."""
    if os.path.isfile(file_path):
        try:
            with open(file_path, encoding="utf-8") as f:
                content = f.read()
            # 1M-context audit (session 274): raised 15000 → 80000. The earlier
            # cap was tuned for small-context models; at 1M tokens an 80KB file
            # is trivial. Most PhysProof modules are < 40KB anyway.
            if len(content) > 80000:
                content = content[:80000] + "\n\n[... truncated at 80000 chars ...]"
            return content
        except (IOError, UnicodeDecodeError):
            pass
    return ""


def get_node_data(sorry_db, file_path):
    """Extract node metadata from sorry-db."""
    nodes = sorry_db.get("nodes", [])
    for n in nodes:
        if n.get("file") == file_path:
            return n
    return {}


def get_sorrys_for_file(sorry_db, file_path):
    """Get all sorry entries for a file with their status and metadata."""
    sorrys = sorry_db.get("sorrys", [])
    return [s for s in sorrys if s.get("file") == file_path]


def get_references_for_file(refs_db, file_path):
    """Get references for a file."""
    files = refs_db.get("files", {})
    return files.get(file_path, {}).get("references", [])


def get_narrative_for_file(narr_db, file_path):
    """Get existing narrative for a file."""
    return narr_db.get("files", {}).get(file_path, {}).get("narrative", "")


# ---------------------------------------------------------------------------
# Input hash for cache invalidation
# ---------------------------------------------------------------------------

def compute_input_hash(lean_source, sorrys, refs, narrative):
    """SHA-256 of all inputs, truncated to 16 chars."""
    payload = json.dumps({
        "source_hash": hashlib.sha256(lean_source.encode()).hexdigest()[:12],
        "sorrys": [(s.get("name"), s.get("status")) for s in sorrys],
        "refs": refs,
        "narrative_hash": hashlib.sha256(narrative.encode()).hexdigest()[:8] if narrative else "",
    }, sort_keys=True)
    return hashlib.sha256(payload.encode()).hexdigest()[:16]


# ---------------------------------------------------------------------------
# Prompt building
# ---------------------------------------------------------------------------

def build_user_prompt(file_path, node_data, lean_source, sorrys, refs, narrative):
    """Build the per-file user prompt."""
    # Sorry summary
    total = len(sorrys)
    done = sum(1 for s in sorrys if s.get("status") == "done")
    open_count = total - done

    # Format sorrys with details
    sorry_details = []
    for s in sorrys:
        name = s.get("name", "unknown")
        status = s.get("status", "open")
        diff = s.get("difficulty", "unknown")
        desc = s.get("description", s.get("body", ""))[:200]
        strategy = s.get("strategy", "")[:200]
        attempts = s.get("attempts", 0)
        sorry_details.append(
            f"  - {name}: status={status}, difficulty={diff}"
            + (f", attempts={attempts}" if attempts else "")
            + (f"\n    description: {desc}" if desc else "")
            + (f"\n    strategy: {strategy}" if strategy else "")
        )

    # Format references
    ref_text = json.dumps(refs, indent=2) if refs else "No references available."

    label = node_data.get("label", file_path.split("/")[-1].replace(".lean", ""))
    body = node_data.get("body", "")[:2000]

    return f"""\
Generate a PhD-level mathematical paper for this PhysProof module.

FILE: {file_path}
LABEL: {label}

MODULE DESCRIPTION:
{body}

EXISTING NARRATIVE (use as starting point for expository section):
{narrative if narrative else "None available — write the expository section from scratch."}

SORRY STATUS: {total} total declarations, {done} proved, {open_count} open
SORRY DETAILS:
{chr(10).join(sorry_details) if sorry_details else "  No sorry entries (module may be purely definitional or fully proved)."}

REFERENCES:
{ref_text}

LEAN SOURCE (read for mathematical content, type signatures, proof structure):
```lean
{lean_source[:60000]}
```

Write the complete HTML paper now. Start with <h2> title."""


# ---------------------------------------------------------------------------
# Claude CLI call
# ---------------------------------------------------------------------------

def call_claude_cli(user_prompt):
    """Call Claude via the claude CLI (OAuth). Returns (text, tokens) or raises."""
    import subprocess

    # Embed system prompt into user message to avoid tool-use interference
    combined = f"<instructions>\n{SYSTEM_PROMPT}\n</instructions>\n\n{user_prompt}"

    cmd = [
        "claude", "-p",
        "--model", MODEL,
        "--output-format", "json",
        "--max-turns", "2",
        "--tools", "",
        "--no-session-persistence",
    ]

    last_error = None
    for attempt in range(1 + MAX_RETRIES):
        try:
            result = subprocess.run(
                cmd,
                input=combined,
                capture_output=True,
                text=True,
                timeout=TIMEOUT_SECONDS,
                cwd="/tmp",
            )
            if result.returncode != 0:
                stderr = result.stderr.strip()[:200]
                raise RuntimeError(f"claude CLI exited {result.returncode}: {stderr}")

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
                event_types = [e.get("type") for e in events]
                result_events = [e for e in events if e.get("type") == "result"]
                if result_events:
                    r = result_events[0]
                    raise RuntimeError(f"Empty result. subtype={r.get('subtype')} is_error={r.get('is_error')}")
                raise RuntimeError(f"No result event. Types: {event_types[:5]}")
            return text, tokens
        except (subprocess.TimeoutExpired, RuntimeError, json.JSONDecodeError) as e:
            last_error = e
            if attempt < MAX_RETRIES:
                delay = RETRY_DELAYS[attempt] if attempt < len(RETRY_DELAYS) else 15
                print(f"    (retry {attempt + 1}/{MAX_RETRIES}, waiting {delay}s: {str(e)[:80]})", file=sys.stderr)
                time.sleep(delay)
                continue
            raise

    raise last_error


# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

def main():
    dry_run = "--dry-run" in sys.argv
    force = "--force" in sys.argv
    single_file = None
    if "--file" in sys.argv:
        idx = sys.argv.index("--file")
        if idx + 1 < len(sys.argv):
            single_file = sys.argv[idx + 1]

    load_dotenv()

    if not dry_run:
        import shutil
        if not shutil.which("claude"):
            print("ERROR: 'claude' CLI not found. Install Claude Code first.", file=sys.stderr)
            sys.exit(1)
        print("Auth: claude CLI (OAuth session)")

    # Load all data sources
    sorry_db = load_json_db(SORRY_DB, {"nodes": [], "sorrys": []})
    refs_db = load_json_db(REFERENCES_DB, {"files": {}})
    narr_db = load_json_db(NARRATIVES_DB, {"files": {}})
    existing_papers = load_json_db(PAPERS_DB, {"files": {}})

    # Get all nodes from sorry-db
    nodes = sorry_db.get("nodes", [])
    if single_file:
        nodes = [n for n in nodes if n.get("file") == single_file]
        if not nodes:
            print(f"ERROR: No node found for {single_file}", file=sys.stderr)
            sys.exit(1)

    n_nodes = len(nodes)
    if n_nodes == 0:
        print("No nodes found in .sorry-db. Nothing to do.")
        sys.exit(0)

    action = "Validating" if dry_run else "Generating"
    print(f"{action} papers for {n_nodes} nodes...")

    result_files = {}
    stats = {
        "total_nodes": n_nodes,
        "generated": 0,
        "cached": 0,
        "failed": 0,
        "total_tokens": 0,
        "estimated_cost_usd": 0.0,
    }

    for idx, node in enumerate(sorted(nodes, key=lambda n: n.get("file", "")), 1):
        file_path = node.get("file", "")
        if not file_path:
            continue

        label = node.get("label", file_path.split("/")[-1].replace(".lean", ""))

        # Gather inputs
        lean_source = load_lean_source(file_path)
        sorrys = get_sorrys_for_file(sorry_db, file_path)
        refs = get_references_for_file(refs_db, file_path)
        narrative = get_narrative_for_file(narr_db, file_path)
        input_hash = compute_input_hash(lean_source, sorrys, refs, narrative)

        # Check cache
        cached = existing_papers.get("files", {}).get(file_path, {})
        if not force and cached.get("input_hash") == input_hash and cached.get("paper"):
            print(f"  [{idx}/{n_nodes}] {label}... [cached]")
            result_files[file_path] = cached
            stats["cached"] += 1
            stats["total_tokens"] += cached.get("tokens_used", 0)
            continue

        if dry_run:
            print(f"  [{idx}/{n_nodes}] {label}... [would generate]")
            stats["generated"] += 1
            continue

        # Build prompt and call API
        user_prompt = build_user_prompt(file_path, node, lean_source, sorrys, refs, narrative)

        try:
            text, tokens = call_claude_cli(user_prompt)

            # Strip markdown code fences if Claude wraps the HTML
            text = text.strip()
            if text.startswith("```html"):
                text = text[7:]
            if text.startswith("```"):
                text = text[3:]
            if text.endswith("```"):
                text = text[:-3]
            text = text.strip()

            result_files[file_path] = {
                "paper": text,
                "input_hash": input_hash,
                "generated_at": datetime.now(timezone.utc).isoformat(),
                "tokens_used": tokens,
                "label": label,
            }
            stats["generated"] += 1
            stats["total_tokens"] += tokens
            print(f"  [{idx}/{n_nodes}] {label}... done ({tokens} tokens, {len(text)} chars)")
        except Exception as e:
            error_msg = str(e)[:150]
            print(f"  [{idx}/{n_nodes}] {label}... FAILED: {error_msg}", file=sys.stderr)
            stats["failed"] += 1
            # Keep old cached version if it exists
            if file_path in existing_papers.get("files", {}):
                result_files[file_path] = existing_papers["files"][file_path]

    if dry_run:
        print(f"\n[dry-run] Would generate {stats['generated']} papers ({stats['cached']} cached). No API calls made.")
        sys.exit(0)

    # Cost estimate at legacy Opus $15/MTok output — Fable 5 pricing TBD; lower-bound, reconcile vs CLI total_cost_usd
    stats["estimated_cost_usd"] = round(stats["total_tokens"] * 0.000075, 2)

    # Merge with existing papers (preserve papers not touched in this run)
    merged_files = dict(existing_papers.get("files", {}))
    # GC orphans: drop entries whose source Lean file no longer exists.
    # Without this, deleted/renamed Lean files leave stale paper entries that
    # accumulate forever (s467 audit found 23 such orphans in .papers-db).
    orphans = [p for p in list(merged_files) if not Path(p).exists()]
    for p in orphans:
        merged_files.pop(p, None)
    if orphans:
        print(f"  GC: dropped {len(orphans)} orphan entries "
              f"(source Lean file deleted)")
    merged_files.update(result_files)

    # Build output
    db = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "model": MODEL,
        "files": merged_files,
        "stats": stats,
    }

    # Atomic write
    tmp_file = PAPERS_DB + ".tmp"
    with open(tmp_file, "w") as f:
        json.dump(db, f, indent=2)
    os.replace(tmp_file, PAPERS_DB)

    print(f"\nGenerated {stats['generated']} papers "
          f"({stats['cached']} cached, {stats['failed']} failed). "
          f"Total tokens: {stats['total_tokens']} "
          f"(est. ${stats['estimated_cost_usd']})")


if __name__ == "__main__":
    main()
