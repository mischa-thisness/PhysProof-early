#!/usr/bin/env python3
"""Validate + assemble the Lean 4 / Mathlib glossary section into
dashboard/src/html/glossary.js.

Usage:
  python3 assemble_lean.py validate   # mechanical checks only, no write
  python3 assemble_lean.py assemble    # validate (hard gate) then write

Single source of truth for titles + order: terms.json.
Entry content (svg/plain/technical): entries.json (the workflow result).
Idempotent: strips any prior <h2 id="sec-lean"> section + nav chip first.
"""
import json, re, sys, os

ROOT = "/home/mischa/projects/PhysProof"
GLOSS = f"{ROOT}/dashboard/src/html/glossary.js"
HERE = f"{ROOT}/.work/glossary-review/lean"
TERMS = json.load(open(f"{HERE}/terms.json"))
ENTRIES_PATH = f"{HERE}/entries.json"

# ---- backslash / safety normalisation (reused from assemble.py) ----
LATEX_NEXT = r'[A-Za-z{}\[\]|,;:!()]'
def fix_bs(html):
    return re.sub(r'(\\+)(' + LATEX_NEXT + r')',
                  lambda m: (m.group(1) + ('\\' if len(m.group(1)) % 2 else '')) + m.group(2), html)
def safe(html):
    html = fix_bs(html)
    html = html.replace("</script", "<\\/script")
    assert "`" not in html, "backtick in entry"
    assert "${" not in html, "interpolation in entry"
    return html

ALLOWED_COLOR_VARS = {"--accent", "--accent2", "--ok", "--warn", "--bad",
                      "--fg-dim", "--rule", "--heading"}
NAMED_COLORS = {"red","blue","green","black","white","gray","grey","orange",
                "yellow","purple","pink","cyan","magenta","brown","lime","navy",
                "teal","maroon","olive","silver","gold","violet","indigo"}

def existing_slugs():
    txt = open(GLOSS).read()
    return set(re.findall(r'<h3 id="([^"]+)"', txt))

def validate(entries, ex_slugs):
    term_slugs = [t["slug"] for t in TERMS]
    new_set = set(term_slugs)
    allowed_links = ex_slugs | new_set
    by_slug = {}
    errors, warns = [], []

    seen = set()
    for e in entries:
        s = e.get("slug", "")
        if s in seen:
            errors.append(f"[{s}] duplicate slug in entries")
        seen.add(s)
        by_slug[s] = e

    missing = [s for s in term_slugs if s not in by_slug]
    if missing:
        errors.append(f"MISSING entries for {len(missing)} slugs: {missing}")
    extra = [s for s in by_slug if s not in new_set]
    if extra:
        errors.append(f"UNEXPECTED slugs not in terms.json: {extra}")
    clash = [s for s in by_slug if s in ex_slugs]
    if clash:
        errors.append(f"slug COLLIDES with existing glossary entry: {clash}")

    for s, e in by_slug.items():
        svg = e.get("svg", "") or ""
        plain = e.get("plain", "") or ""
        tech = e.get("technical", "") or ""
        for field, val in (("svg", svg), ("plain", plain), ("technical", tech)):
            if "`" in val:
                errors.append(f"[{s}] backtick in {field}")
            if "${" in val:
                errors.append(f"[{s}] '${{' in {field}")
        # svg structure
        if not svg.startswith('<svg viewBox="0 0 80 80"'):
            errors.append(f"[{s}] svg opener not exact: {svg[:60]!r}")
        m = re.match(r'<svg\b[^>]*>', svg)
        opener = m.group(0) if m else ""
        if re.search(r'(?<![-\w])(width|height)\s*=', opener):
            errors.append(f"[{s}] width/height on <svg> root")
        if svg.count("<svg") != 1 or svg.count("</svg>") != 1 or not svg.rstrip().endswith("</svg>"):
            errors.append(f"[{s}] svg not a single well-formed <svg>...</svg>")
        # colour palette
        # hex colour, but NOT an HTML numeric entity like &#928; (Π) or &#8202; (hair space)
        if re.search(r'(?<!&)#[0-9A-Fa-f]{3,8}\b', svg):
            errors.append(f"[{s}] hardcoded hex colour in svg")
        if re.search(r'\b(rgb|rgba|hsl|hsla)\s*\(', svg):
            errors.append(f"[{s}] rgb/hsl colour in svg")
        for var in re.findall(r'var\((--[a-z0-9-]+)\)', svg):
            if var not in ALLOWED_COLOR_VARS:
                errors.append(f"[{s}] disallowed css var {var} in svg")
        # named colours appearing as a stroke/fill value
        for attr, col in re.findall(r'(stroke|fill)="([^"]*)"', svg):
            base = col.strip().lower()
            if base in NAMED_COLORS:
                errors.append(f"[{s}] named colour '{col}' in svg {attr}")
        # balanced $ in plain/technical
        for field, val in (("plain", plain), ("technical", tech)):
            if val.count("$") % 2 != 0:
                errors.append(f"[{s}] unbalanced $ in {field} (count={val.count('$')})")
        # hrefs resolve
        for href in re.findall(r'href="#([^"]+)"', plain + " " + tech):
            if href not in allowed_links:
                errors.append(f"[{s}] dangling cross-link #{href}")
        # sentence count in plain (fuzzy): strip math/tags, count terminals
        bare = re.sub(r'\$[^$]*\$', ' ', plain)
        bare = re.sub(r'<[^>]+>', '', bare)
        n_sent = len(re.findall(r'[.!?](?:\s|$)', bare))
        if n_sent < 3 or n_sent > 5:
            warns.append(f"[{s}] plain has ~{n_sent} sentences (want 3-5)")
        if len(plain.strip()) < 120:
            warns.append(f"[{s}] plain looks short ({len(plain)} chars)")
        # verdict surfacing
        if e.get("verdict") == "unverified":
            warns.append(f"[{s}] entry was NOT semantically verified (verify stage lost)")
        for iss in (e.get("issues") or []):
            warns.append(f"[{s}] verifier note: {iss}")
    return errors, warns

def build_section(entries):
    by_slug = {e["slug"]: e for e in entries}
    blocks = []
    for t in TERMS:
        e = by_slug[t["slug"]]
        h3 = f'<h3 id="{t["slug"]}">{t["title"]} <a class="anchor" href="#{t["slug"]}">¶</a></h3>'
        card = (f'<!--P:{t["slug"]}--><div class="plain"><div class="plain-svg" aria-hidden="true">'
                f'{e["svg"]}</div><p class="plain-text">{e["plain"]}</p></div><!--/P-->')
        tech = f'<p>{e["technical"]}</p>'
        blocks.append(safe(h3 + "\n" + card + "\n" + tech))
    intro = ('<h2 id="sec-lean">Lean 4 &amp; Mathlib idioms</h2>\n'
             '<p class="subtitle" style="margin:0.4rem 0 1rem">How the proofs are actually written: the Lean&nbsp;4 language commands, the type-theory and proof-term idioms, the core tactics, and the Mathlib library types the rest of this glossary&rsquo;s mathematics is built from. Every term here appears across the PhysProof source.</p>')
    return intro + "\n\n" + "\n\n".join(blocks) + "\n\n"

def strip_prior(text):
    # remove an existing sec-lean section (from its h2 to the next h2)
    text = re.sub(r'<h2 id="sec-lean">.*?(?=<h2 )', '', text, flags=re.S)
    # remove the nav chip if present
    text = text.replace('  <a href="#sec-lean">▸ lean &amp; mathlib</a>\n', '')
    return text

def assemble(entries):
    text = open(GLOSS).read()
    text = strip_prior(text)
    section = build_section(entries)
    anchor = '<h2 id="changelog-heading">Changelog</h2>'
    assert text.count(anchor) == 1, "changelog anchor not unique"
    text = text.replace(anchor, section + anchor)
    nav_after = '  <a href="#sec-ops">▸ operations</a>\n'
    chip = '  <a href="#sec-lean">▸ lean &amp; mathlib</a>\n'
    assert text.count(nav_after) == 1, "operations nav chip not unique"
    text = text.replace(nav_after, nav_after + chip, 1)
    open(GLOSS, "w").write(text)
    ids = re.findall(r'<h3 id="([^"]+)"', text)
    dups = sorted(s for s in set(ids) if ids.count(s) > 1)
    print(f"wrote {GLOSS}")
    print(f"  total <h3> entries now: {len(ids)} (distinct {len(set(ids))})")
    print(f"  duplicate ids: {dups if dups else '(none)'}")

def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else "validate"
    if not os.path.exists(ENTRIES_PATH):
        sys.exit(f"missing {ENTRIES_PATH} — save the workflow result there first")
    entries = json.load(open(ENTRIES_PATH))
    if isinstance(entries, dict) and "entries" in entries:
        entries = entries["entries"]
    ex = existing_slugs()
    errors, warns = validate(entries, ex)
    print(f"=== VALIDATE: {len(entries)} entries, {len(errors)} errors, {len(warns)} warnings ===")
    for w in warns:
        print("  WARN", w)
    for e in errors:
        print("  ERR ", e)
    if mode == "assemble":
        if errors:
            sys.exit(f"\nREFUSING to assemble: {len(errors)} hard errors above.")
        assemble(entries)
    elif errors:
        sys.exit(1)

if __name__ == "__main__":
    main()
