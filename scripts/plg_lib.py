#!/usr/bin/env python3
"""plg_lib.py — the Plain-Language Gloss (PLG): one shared honesty primitive.

Every generated PhysProof artifact — session journals, live-feed proof
emissions, heartbeats, and node-inspect details / proof narratives — carries a
*Plain-Language Gloss* so a lay reader gets an intuitive, analogical handle on
work that is otherwise opaque. A PLG is one small unit:

    text         the everyday-objects analogy / metaphor (length flexible)
    confidence   int 0..100 — how faithfully the metaphor preserves the real
                 math/physics. NOT the proof's confidence; the *analogy's*.
    breaks       str — where the analogy leaks; REQUIRED iff confidence < 60
    svg          optional inline metaphor SVG (node-inspect cards only)

Why a confidence number at all. A hard "every artifact must carry an analogy"
gate would normally pressure fabricated filler — against the project's
"never fabricate to clear a floor" rule (CLAUDE.md Core Principle 5). The
confidence number dissolves that: the gate requires *an analogy + a rating*,
never a *high* rating. The honest response to "I have no faithful metaphor
here" is a low score plus a stated break-down — not an invented good metaphor.
A low score is visible and auditable; fabricated filler is not.

This module is the SINGLE source of truth for the scale and the validation
rule. Every gate (journal-quality.py, session_helpers.py, heartbeat-lint.py,
the emission close-out check in emission-compliance.py, narrative-audit.py)
imports `validate_plg()` from here so the rule is never duplicated and never
drifts. The dashboard (shell.js) replicates only the tiny badge renderer in JS;
its CSS class names and band thresholds are mirrored from `CONFIDENCE_BANDS`
below — keep them in sync.

See docs/PLAIN-LANGUAGE-PROTOCOL.md for the authoring protocol.

Usage:
  from plg_lib import validate_plg, parse_journal_plg, parse_marker_plg, band_for
  ok, reasons = validate_plg({"text": "...", "confidence": 72, "breaks": None})

  python3 scripts/plg_lib.py --self-test      # unit tests (exit 0/2)
  python3 scripts/plg_lib.py --check "..."    # parse+validate a journal section
"""
from __future__ import annotations

import html as _html
import re
import sys

# ── The confidence scale (the single source of truth) ────────────────────
# Below BREAKS_FLOOR an analogy MUST name where it breaks down: a lossy
# metaphor presented without its caveat is the kind of quiet over-claim the
# honest-count framework exists to catch.
BREAKS_FLOOR = 60

# (low, high, key, label, blurb). Inclusive ranges, contiguous, covering 0..100.
CONFIDENCE_BANDS = [
    (90, 100, "faithful", "structurally faithful",
     "only cosmetic simplification; the metaphor's moving parts map onto the real ones"),
    (60, 89, "good", "good intuition",
     "minor leak; trustworthy as a first picture, caveat optional"),
    (30, 59, "lossy", "evocative but lossy",
     "captures the flavour, drops real structure; must say where it breaks"),
    (0, 29, "mnemonic", "loose mnemonic",
     "a hook to remember it by, not a faithful model; must say where it breaks"),
]

# Badge CSS class per band (mirrored in shell.js confidencePlgBadge()).
BAND_CLASS = {
    "faithful": "plg-conf plg-conf-faithful",
    "good": "plg-conf plg-conf-good",
    "lossy": "plg-conf plg-conf-lossy",
    "mnemonic": "plg-conf plg-conf-mnemonic",
}

# ── Parsing regexes (one per serialization surface) ──────────────────────
# Journal section trailer:  "Analogy confidence: 72/100"
_CONF_LINE_RE = re.compile(
    r"(?im)^\s*Analogy\s+confidence\s*:\s*(\d{1,3})\s*/\s*100\s*$")
# Journal section trailer:  "Breaks down where: <clause>"
_BREAKS_LINE_RE = re.compile(
    r"(?im)^\s*Breaks\s+down\s+where\s*:\s*(.+?)\s*$")
# Heartbeat / generic inline marker:  <!-- plg: conf=70 breaks="..." -->
_MARKER_RE = re.compile(
    r"<!--\s*plg:\s*conf=(\d{1,3})(?:\s+breaks=\"([^\"]*)\")?\s*-->", re.I)
# Inline parenthetical (lenient, heartbeat prose):  (analogy confidence 70/100)
_PAREN_CONF_RE = re.compile(
    r"\(\s*analogy\s+confidence\s+(\d{1,3})\s*/\s*100\s*\)", re.I)
# Lean /- PLAIN -/ block fields
_LEAN_CONF_RE = re.compile(r"(?im)^\s*confidence\s*:\s*(\d{1,3})\s*$")
_LEAN_BREAKS_RE = re.compile(r"(?im)^\s*breaks\s*:\s*(.+?)\s*$")
_SVG_RE = re.compile(r"<svg\b.*?</svg>", re.I | re.S)

# Heading used on the journal section across all surfaces.
JOURNAL_HEADING = "In plain language"


# ── Validation (the gate every surface shares) ───────────────────────────
def validate_plg(plg) -> tuple:
    """Validate a normalized PLG dict.

    plg = {"text": str, "confidence": int, "breaks": str|None, "svg": str|None}
    Returns (ok: bool, reasons: list[str]). `reasons` is empty iff ok.
    The rule, deliberately minimal so it can never pressure fabrication:
      1. text present and non-trivial
      2. confidence is an int in 0..100
      3. if confidence < BREAKS_FLOOR, a breaks-down clause is present
    Strength of the analogy is NOT graded — only honesty of disclosure.
    """
    reasons = []
    if not isinstance(plg, dict):
        return False, ["not a PLG object"]

    text = (plg.get("text") or "").strip()
    if len(text) < 12:
        reasons.append("analogy text missing or too short (need a real metaphor)")

    conf = plg.get("confidence")
    if conf is None:
        reasons.append("confidence rating missing (need an integer 0-100)")
    else:
        try:
            conf = int(conf)
        except (TypeError, ValueError):
            reasons.append("confidence is not an integer")
            conf = None
    if conf is not None and not (0 <= conf <= 100):
        reasons.append("confidence out of range 0-100")
        conf = None

    breaks = (plg.get("breaks") or "").strip()
    if conf is not None and conf < BREAKS_FLOOR and len(breaks) < 6:
        reasons.append(
            "confidence < %d requires a 'breaks down where' clause" % BREAKS_FLOOR)

    return (len(reasons) == 0), reasons


def band_for(confidence) -> dict:
    """Return the band metadata for a confidence value (clamped)."""
    try:
        c = max(0, min(100, int(confidence)))
    except (TypeError, ValueError):
        c = 0
    for lo, hi, key, label, blurb in CONFIDENCE_BANDS:
        if lo <= c <= hi:
            return {"key": key, "label": label, "blurb": blurb, "low": lo, "high": hi}
    return {"key": "mnemonic", "label": "loose mnemonic",
            "blurb": CONFIDENCE_BANDS[-1][4], "low": 0, "high": 29}


# ── Parsers (text serialization → normalized PLG dict) ────────────────────
def parse_marker_plg(text: str):
    """Parse a <!-- plg: conf=N breaks="..." --> marker. Returns dict or None."""
    if not text:
        return None
    m = _MARKER_RE.search(text)
    if not m:
        return None
    return {"confidence": int(m.group(1)), "breaks": (m.group(2) or None)}


def parse_journal_plg(section_body: str):
    """Parse a journal '## In plain language' section body into a PLG dict.

    The analogy text is everything above the 'Analogy confidence:' trailer.
    Returns dict {text, confidence, breaks} (confidence None if absent).
    """
    if not section_body:
        return {"text": "", "confidence": None, "breaks": None}
    conf = None
    m = _CONF_LINE_RE.search(section_body)
    if m:
        conf = int(m.group(1))
    breaks = None
    mb = _BREAKS_LINE_RE.search(section_body)
    if mb:
        breaks = mb.group(1).strip()
    # text = body with the trailer lines removed
    text = section_body
    text = _CONF_LINE_RE.sub("", text)
    text = _BREAKS_LINE_RE.sub("", text)
    return {"text": text.strip(), "confidence": conf, "breaks": breaks}


def parse_lean_plg(block_body: str):
    """Parse a Lean /- PLAIN ... -/ block body into a PLG dict (incl. svg)."""
    if not block_body:
        return None
    conf = None
    m = _LEAN_CONF_RE.search(block_body)
    if m:
        conf = int(m.group(1))
    breaks = None
    mb = _LEAN_BREAKS_RE.search(block_body)
    if mb:
        breaks = mb.group(1).strip()
    svg = None
    ms = _SVG_RE.search(block_body)
    if ms:
        svg = ms.group(0)
    # text = body minus the field lines and the svg
    text = block_body
    if svg:
        text = text.replace(svg, "")
    text = _LEAN_CONF_RE.sub("", text)
    text = _LEAN_BREAKS_RE.sub("", text)
    return {"text": text.strip(), "confidence": conf, "breaks": breaks, "svg": svg}


def heartbeat_plg(body: str):
    """Extract a PLG from a heartbeat body (marker is authoritative for conf).

    The analogy text lives in the prose body (it counts toward the word floor);
    the machine-readable confidence rides in a <!-- plg: --> marker or an inline
    (analogy confidence N/100). Returns {text, confidence, breaks} or None.
    """
    if not body:
        return None
    plg = parse_marker_plg(body)
    if plg is None:
        mp = _PAREN_CONF_RE.search(body)
        if mp:
            plg = {"confidence": int(mp.group(1)), "breaks": None}
    if plg is None:
        return None
    plg.setdefault("breaks", None)
    plg["text"] = body  # whole prose body is the analogy carrier
    return plg


# ── Rendering helpers (Python-side; shell.js mirrors confidencePlgBadge) ──
def confidence_badge_html(confidence, breaks=None) -> str:
    """Small inline badge: '72/100 · good intuition' with band colour class."""
    band = band_for(confidence)
    cls = BAND_CLASS.get(band["key"], "plg-conf")
    try:
        c = int(confidence)
    except (TypeError, ValueError):
        c = 0
    title = band["blurb"]
    if breaks:
        title += " — breaks down where: " + breaks
    return ('<span class="%s" title="%s">%d/100 · %s</span>'
            % (cls, _html.escape(title, quote=True), c, _html.escape(band["label"])))


# ── Self-test ────────────────────────────────────────────────────────────
def _self_test() -> int:
    fails = []

    def check(cond, msg):
        if not cond:
            fails.append(msg)

    # validate: a faithful analogy passes with no breaks clause
    ok, r = validate_plg({"text": "Think of it as a tuning fork.", "confidence": 92})
    check(ok, "high-confidence valid PLG should pass: %s" % r)

    # validate: low confidence without breaks fails
    ok, r = validate_plg({"text": "Like a vending machine for protons.", "confidence": 40})
    check(not ok, "low-confidence PLG without breaks must fail")

    # validate: low confidence WITH breaks passes
    ok, r = validate_plg({"text": "Like a vending machine for protons.",
                          "confidence": 40, "breaks": "real protons aren't coins"})
    check(ok, "low-confidence PLG with breaks should pass: %s" % r)

    # validate: missing confidence fails
    ok, r = validate_plg({"text": "A metaphor here.", "confidence": None})
    check(not ok, "missing confidence must fail")

    # validate: out of range
    ok, r = validate_plg({"text": "A metaphor here.", "confidence": 140})
    check(not ok, "out-of-range confidence must fail")

    # validate: trivial text fails
    ok, r = validate_plg({"text": "x", "confidence": 90})
    check(not ok, "trivial text must fail")

    # bands cover 0..100 contiguously
    for c in range(0, 101):
        b = band_for(c)
        check(b["low"] <= c <= b["high"], "band coverage gap at %d" % c)

    # journal parser round-trip
    sec = ("Think of the mass gap as the lowest rung of a ladder that floats a\n"
           "fixed height above the floor.\n\n"
           "Analogy confidence: 78/100\n")
    plg = parse_journal_plg(sec)
    check(plg["confidence"] == 78, "journal conf parse")
    check("ladder" in plg["text"] and "confidence" not in plg["text"].lower(),
          "journal text strip")
    ok, r = validate_plg(plg)
    check(ok, "parsed journal PLG should validate: %s" % r)

    # journal parser: low conf needs breaks
    sec2 = ("A loose picture.\n\nAnalogy confidence: 35/100\n"
            "Breaks down where: the spectrum is continuous, not a ladder\n")
    plg2 = parse_journal_plg(sec2)
    check(plg2["confidence"] == 35 and plg2["breaks"], "journal breaks parse")
    ok, r = validate_plg(plg2)
    check(ok, "low-conf journal w/ breaks should validate: %s" % r)

    # marker parser
    plg3 = parse_marker_plg('blah <!-- plg: conf=70 breaks="it leaks here" --> end')
    check(plg3 and plg3["confidence"] == 70 and plg3["breaks"] == "it leaks here",
          "marker parse")

    # heartbeat extraction via inline parenthetical
    hb = heartbeat_plg("Some reflection. Like a thermostat. (analogy confidence 88/100)")
    check(hb and hb["confidence"] == 88, "heartbeat paren conf")

    # lean block parser w/ svg
    lean = ("Think of confinement as a rubber band: pull the quarks apart and the\n"
            "tension only grows.\nconfidence: 65\n<svg viewBox=\"0 0 10 10\"></svg>\n")
    pl = parse_lean_plg(lean)
    check(pl["confidence"] == 65 and pl["svg"] and "rubber band" in pl["text"],
          "lean block parse")

    # badge html
    badge = confidence_badge_html(78)
    check("78/100" in badge and "plg-conf-good" in badge, "badge render")

    if fails:
        print("plg_lib self-test FAILED:")
        for f in fails:
            print("  - " + f)
        return 2
    print("plg_lib self-test: OK (all checks passed)")
    return 0


def _main(argv) -> int:
    if "--self-test" in argv:
        return _self_test()
    if "--check" in argv:
        i = argv.index("--check")
        body = argv[i + 1] if i + 1 < len(argv) else ""
        plg = parse_journal_plg(body)
        ok, reasons = validate_plg(plg)
        print("PLG:", plg)
        print("valid:", ok)
        for r in reasons:
            print("  -", r)
        return 0 if ok else 1
    print(__doc__.strip().splitlines()[0])
    print("run with --self-test or --check \"<journal section body>\"")
    return 0


if __name__ == "__main__":
    sys.exit(_main(sys.argv[1:]))
