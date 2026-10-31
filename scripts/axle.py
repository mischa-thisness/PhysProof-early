#!/usr/bin/env python3
"""axle.py — Fail-soft stdlib client for the AXLE hosted Lean engine (axiommath.ai).

AXLE is a SECOND, ADVISORY oracle for PhysProof — never the gate. The local
`lake build` + `assert_pure_kernel`/`assert_no_sorry` + `axiom-audit.sh` stays
authoritative (see META/axle-integration-proposal-2026-06-08.md). This client is:

  - **stdlib-only** (urllib, no `requests`/`httpx`/`axiom-axle` SDK) so it runs under
    bare `python3` from the Makefile/hooks without a venv;
  - **fail-soft** — NO API key, a network error, a 4xx/5xx, or a timeout all return a
    structured `{"ok": False, "axle_disabled"/"error": ...}` dict and NEVER raise. A
    caller can always ignore the result and fall back to the local gate;
  - **cached** — identical (tool, payload) requests hit an on-disk cache under
    `.axle-cache/` (alpha-stable by payload hash); pass `use_cache=False` to bypass.

Config (env, or `.env` fallback — same convention as sync-annotations.py):
    AXLE_API_KEY   required to call tools (POST /api/v1/<tool>); absent ⇒ disabled.
    AXLE_API_URL   default https://axle.axiommath.ai
    AXLE_ENV       default stock env (lean-4.29.0). Stock is Mathlib-only and may
                   differ from PhysProof's lean-toolchain pin; query `environments`
                   before choosing an environment. Checking project imports needs
                   a matching custom environment (Track A). `environments` is
                   UNAUTHENTICATED and works with no key.

CLI:
    python3 scripts/axle.py environments                      # GET /v1/environments (no key needed)
    python3 scripts/axle.py selftest                          # live env probe + key/disabled report
    python3 scripts/axle.py check FILE.lean [--env E]
    python3 scripts/axle.py disprove FILE.lean [--names a,b]
    python3 scripts/axle.py verify-proof STMT.lean PROOF.lean [--permitted-sorries a,b]
    python3 scripts/axle.py extract-decls FILE.lean
    python3 scripts/axle.py sorry2lemma FILE.lean
    add --json for the raw response, --no-cache to bypass the cache.

Exit code is ALWAYS 0 on a clean disabled/fail-soft path (so a Makefile/loop step
never breaks because AXLE is down); 2 only on genuinely bad local CLI usage.
"""

import argparse
import hashlib
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent
ENV_PATH = PROJECT_ROOT / ".env"
CACHE_DIR = PROJECT_ROOT / ".axle-cache"
EMIT_SH = PROJECT_ROOT / "scripts" / "emit.sh"

DEFAULT_URL = "https://axle.axiommath.ai"
DEFAULT_ENV = "lean-4.29.0"  # newest stock toolchain (Mathlib-only) as of 2026-06-08
SERVER_TIMEOUT_CAP = 900     # AXLE hard server cap (15 min); we never exceed it
DEFAULT_TIMEOUT = 120        # AXLE per-call default
RETRY_STATUSES = {429, 503}  # rate-limited / temporarily unavailable → bounded backoff
MAX_RETRIES = 3


def load_env_var(name: str, default: str = "") -> str:
    """Env var, falling back to .env (never .env.example). Mirrors sync-annotations.py."""
    val = os.environ.get(name, "")
    if val:
        return val
    if ENV_PATH.exists():
        for line in ENV_PATH.read_text().splitlines():
            line = line.strip()
            if line.startswith(f"{name}="):
                return line.split("=", 1)[1].strip().strip('"').strip("'")
    return default


def api_key() -> str:
    return load_env_var("AXLE_API_KEY")


def api_url() -> str:
    return load_env_var("AXLE_API_URL", DEFAULT_URL).rstrip("/")


def default_env() -> str:
    return load_env_var("AXLE_ENV", DEFAULT_ENV)


def is_enabled() -> bool:
    return bool(api_key())


def axle_emit(verb: str, decl: str, etype: str, message: str, depth: int = 3) -> None:
    """Best-effort: surface an AXLE result on the live proof-activity feed via emit.sh.

    The target is namespaced `axle:<verb>/<decl>` so AXLE work is FEED-VISIBLE but
    COMPLIANCE-NEUTRAL: emission-compliance.py excludes the `axle:` prefix from
    Claude's MANUAL-cognition count (AXLE is machine activity, not Claude's
    reasoning). Off via PHYSPROOF_AXLE_EMIT=0. Never raises.
    (The 2026-08-06 audit found this docstring also citing _cognitive_silence.py
    as a live consumer — that script had no callers and was archived s797.)
    """
    if os.environ.get("PHYSPROOF_AXLE_EMIT", "1") == "0" or not EMIT_SH.exists():
        return
    target = ("axle:%s/%s" % (verb, decl)) if decl else ("axle:%s" % verb)
    try:
        subprocess.run(["bash", str(EMIT_SH), etype, target[:120], message[:1900], str(depth)],
                       cwd=str(PROJECT_ROOT), timeout=8,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        pass


def _cache_path(kind: str, payload: dict) -> Path:
    blob = json.dumps({"kind": kind, "payload": payload}, sort_keys=True)
    h = hashlib.sha256(blob.encode()).hexdigest()[:24]
    return CACHE_DIR / f"{kind}-{h}.json"


def _request(method: str, path: str, payload=None, timeout: int = DEFAULT_TIMEOUT,
             need_key: bool = True) -> dict:
    """One HTTP round-trip, fail-soft. Returns a dict; never raises.

    On success: {"ok": True, ...server fields...}.
    On any failure: {"ok": False, "error"/"axle_disabled": ...} (caller ignores safely).
    """
    if need_key and not api_key():
        return {"ok": False, "axle_disabled": True,
                "reason": "AXLE_API_KEY not set — AXLE skipped (local build remains the gate)"}

    url = f"{api_url()}{path}"
    timeout = min(int(timeout), SERVER_TIMEOUT_CAP)
    data = json.dumps(payload).encode() if payload is not None else None
    headers = {"Content-Type": "application/json"}
    if api_key():
        headers["Authorization"] = f"Bearer {api_key()}"

    last_err = None
    for attempt in range(MAX_RETRIES):
        req = urllib.request.Request(url, data=data, headers=headers, method=method)
        try:
            with urllib.request.urlopen(req, timeout=timeout + 5) as resp:
                body = json.loads(resp.read().decode())
                if isinstance(body, list):
                    body = {"items": body}
                body.setdefault("ok", True)
                return body
        except urllib.error.HTTPError as e:
            try:
                detail = json.loads(e.read().decode())
            except Exception:
                detail = {"raw": str(e)}
            last_err = {"ok": False, "error": "http_error", "status": e.code, "detail": detail}
            if e.code in RETRY_STATUSES and attempt < MAX_RETRIES - 1:
                time.sleep(2 ** attempt)  # 1s, 2s, 4s bounded backoff
                continue
            return last_err
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError, OSError) as e:
            last_err = {"ok": False, "error": "network", "detail": str(e)}
            if attempt < MAX_RETRIES - 1:
                time.sleep(2 ** attempt)
                continue
            return last_err
    return last_err or {"ok": False, "error": "unknown"}


def _tool(tool: str, payload: dict, use_cache: bool = True,
          timeout: int = DEFAULT_TIMEOUT) -> dict:
    """POST /api/v1/<tool> with caching. Fail-soft."""
    payload = dict(payload)
    payload.setdefault("environment", default_env())
    payload.setdefault("timeout_seconds", min(timeout, SERVER_TIMEOUT_CAP))

    cache = _cache_path(tool, payload)
    if use_cache and cache.exists():
        try:
            cached = json.loads(cache.read_text())
            cached["_cached"] = True
            return cached
        except Exception:
            pass

    result = _request("POST", f"/api/v1/{tool}", payload, timeout=timeout)
    if use_cache and result.get("ok") and not result.get("axle_disabled"):
        CACHE_DIR.mkdir(exist_ok=True)
        try:
            cache.write_text(json.dumps(result, indent=0))
        except Exception:
            pass
    return result


# ---- public tool wrappers -------------------------------------------------

def environments() -> dict:
    """GET /v1/environments — UNAUTHENTICATED; works without a key. Fail-soft."""
    return _request("GET", "/v1/environments", need_key=False, timeout=30)


def check(content: str, environment: str = "", **kw) -> dict:
    return _tool("check", {"content": content,
                           **({"environment": environment} if environment else {})}, **kw)


def disprove(content: str, names=None, terminal_tactics=None, **kw) -> dict:
    payload = {"content": content, "theorems_only": True}
    if names:
        payload["names"] = names
    if terminal_tactics:
        payload["terminal_tactics"] = terminal_tactics
    return _tool("disprove", payload, **kw)


def verify_proof(formal_statement: str, content: str, permitted_sorries=None, **kw) -> dict:
    payload = {"formal_statement": formal_statement, "content": content}
    if permitted_sorries:
        payload["permitted_sorries"] = permitted_sorries
    return _tool("verify_proof", payload, **kw)


def extract_decls(content: str, **kw) -> dict:
    return _tool("extract_decls", {"content": content}, **kw)


def sorry2lemma(content: str, **kw) -> dict:
    return _tool("sorry2lemma", {"content": content}, **kw)


def permitted_sorries_for(decl_names=None) -> list:
    """The project's permanent-by-design sorrys to pass to verify_proof.permitted_sorries.

    Sourced from _sorry_classify.PERMANENT_TAGS so this never drifts from the honest-count
    discipline. The 6 `honest-unconditional` `_unconditional` companions are deliberately
    EXCLUDED — they are status `open` (real TODOs) and AXLE *should* flag their sorry.
    """
    try:
        sys.path.insert(0, str(PROJECT_ROOT / "scripts"))
        from _sorry_classify import is_permanent  # noqa
    except Exception:
        return []
    db = PROJECT_ROOT / ".sorry-db"
    if not db.exists():
        return []
    try:
        sorrys = json.loads(db.read_text()).get("sorrys", [])
    except Exception:
        return []
    names = []
    for s in sorrys:
        if is_permanent(s):
            nm = s.get("decl_name") or s.get("name")
            if nm:
                names.append(nm)
    if decl_names:
        names = [n for n in names if any(d in n for d in decl_names)]
    return sorted(set(names))


# ---- CLI ------------------------------------------------------------------

def _read(path: str) -> str:
    return Path(path).read_text()


def _emit(result: dict, raw: bool):
    if raw:
        print(json.dumps(result, indent=2))
        return
    if result.get("axle_disabled"):
        print(f"AXLE disabled: {result.get('reason')}")
    elif not result.get("ok"):
        print(f"AXLE fail-soft ({result.get('error')}): "
              f"{json.dumps(result.get('detail', result))[:300]}")
    else:
        # concise human view of the fields that matter per tool
        for k in ("okay", "disproved_theorems", "lemma_names", "items", "documents",
                  "failed_declarations"):
            if k in result:
                v = result[k]
                v = list(v.keys()) if isinstance(v, dict) else v
                print(f"{k}: {v if not isinstance(v, list) or len(v) <= 12 else f'[{len(v)} items]'}")
        if result.get("_cached"):
            print("(from cache)")


def main(argv=None):
    # common flags work BEFORE or AFTER the subcommand (parent parser)
    common = argparse.ArgumentParser(add_help=False)
    common.add_argument("--json", action="store_true", help="print raw JSON response")
    common.add_argument("--no-cache", action="store_true", help="bypass the on-disk cache")
    common.add_argument("--env", default="", help="override environment (default AXLE_ENV / lean-4.29.0)")
    common.add_argument("--emit", action="store_true",
                        help="surface meaningful results on the live feed (axle:<verb>/<decl> target)")
    # NOTE: common is added to subparsers only (not the main parser) — adding it to both
    # makes a pre-subcommand `--json` get reset to the subparser default. So flags go
    # AFTER the subcommand: `axle.py extract-decls FILE --json`.
    p = argparse.ArgumentParser(description="Fail-soft AXLE client (advisory; local build is the gate)")
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("environments", parents=[common])
    sub.add_parser("selftest", parents=[common])
    sp = sub.add_parser("check", parents=[common]);        sp.add_argument("file")
    sp = sub.add_parser("disprove", parents=[common]);     sp.add_argument("file"); sp.add_argument("--names", default="")
    sp = sub.add_parser("verify-proof", parents=[common]); sp.add_argument("statement"); sp.add_argument("proof")
    sp.add_argument("--permitted-sorries", default="")
    sp = sub.add_parser("extract-decls", parents=[common]); sp.add_argument("file")
    sp = sub.add_parser("sorry2lemma", parents=[common]);   sp.add_argument("file")
    a = p.parse_args(argv)

    uc = not a.no_cache
    envkw = {"environment": a.env} if a.env else {}

    if a.cmd == "environments":
        r = environments()
        if a.json:
            print(json.dumps(r, indent=2))
        elif r.get("ok"):
            for e in r.get("items", []):
                print(f"  {e.get('name'):16} {e.get('lean_toolchain', ''):28} "
                      f"{'custom' if e.get('repo_url') else 'mathlib-only'}")
        else:
            print(f"AXLE fail-soft: {r}")
        return 0

    if a.cmd == "selftest":
        print(f"AXLE_API_URL = {api_url()}")
        print(f"AXLE_ENV     = {a.env or default_env()}")
        print(f"API key      = {'present' if is_enabled() else 'ABSENT (tools disabled, env probe still works)'}")
        r = environments()
        if r.get("ok"):
            names = [e.get("name") for e in r.get("items", [])]
            print(f"environments ({len(names)}): {names}")
            project_toolchain = (PROJECT_ROOT / "lean-toolchain").read_text().strip()
            project_version = project_toolchain.rsplit(":", 1)[-1].removeprefix("v")
            matches = [e.get("name") for e in r.get("items", [])
                       if str(e.get("lean_toolchain") or "").rsplit(":", 1)[-1]
                       .removeprefix("v") == project_version]
            print(f"Project toolchain: {project_toolchain}")
            print(f"Matching toolchain environments: {matches or 'none reported'}")
            print("Toolchain equality alone does not establish matching dependencies or project imports.")
        else:
            print(f"environments probe fail-soft: {r}")
        print(f"permitted_sorries (permanent-by-design): {permitted_sorries_for()}")
        return 0

    if a.cmd == "check":
        r = check(_read(a.file), use_cache=uc, **envkw); _emit(r, a.json)
        if a.emit and r.get("ok") and r.get("okay") is False:
            axle_emit("check", Path(a.file).stem, "stuck",
                      "AXLE check did not elaborate: %s" % str(r.get("failed_declarations") or "errors")[:160])
    elif a.cmd == "disprove":
        names = [x for x in a.names.split(",") if x]
        r = disprove(_read(a.file), names=names or None, use_cache=uc, **envkw); _emit(r, a.json)
        if a.emit and r.get("ok"):
            dt = r.get("disproved_theorems") or []
            if dt:
                axle_emit("disprove", ",".join(dt)[:60], "counterexample",
                          "AXLE disprove: %s is FALSE — Plausible found a counterexample (statement bug; skip per protocol)" % ", ".join(dt))
    elif a.cmd == "verify-proof":
        ps = [x for x in a.permitted_sorries.split(",") if x]
        r = verify_proof(_read(a.statement), _read(a.proof), permitted_sorries=ps or None,
                         use_cache=uc, **envkw); _emit(r, a.json)
        if a.emit and r.get("ok"):
            axle_emit("verify", Path(a.statement).stem, "calibration",
                      "AXLE verify_proof okay=%s for %s (advisory 2nd oracle; local build is the gate)" % (r.get("okay"), Path(a.statement).stem))
    elif a.cmd == "extract-decls":
        _emit(extract_decls(_read(a.file), use_cache=uc, **envkw), a.json)
    elif a.cmd == "sorry2lemma":
        r = sorry2lemma(_read(a.file), use_cache=uc, **envkw); _emit(r, a.json)
        if a.emit and r.get("ok"):
            ln = r.get("lemma_names") or []
            if ln:
                axle_emit("sorry2lemma", Path(a.file).stem, "strategy",
                          "AXLE sorry2lemma atomized into %d leaf lemma(s): %s" % (len(ln), ", ".join(ln[:6])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
