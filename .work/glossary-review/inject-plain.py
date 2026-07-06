#!/usr/bin/env python3
"""Inject per-entry plain-language explainer cards (metaphor SVG + 3-5 sentence
analogical intuition) into dashboard/src/html/glossary.js.

Idempotent: each card is wrapped in <!--P:slug-->...<!--/P--> markers, so a
re-run removes the prior card before inserting the new one. Also strips the
legacy leading "<p><em>Intuitively,</em>...</p>" lead-in for any slug it touches
(superseded by the card).

Input: .work/glossary-review/explainers.json
       { "<slug>": { "explainer": "<inline html, 3-5 sentences>",
                     "svg": "<svg ...>...</svg>" }, ... }

Robust: validates each entry and SKIPS (does not abort on) bad ones, printing a
FAILURES report so they can be regenerated.

Run:  python3 .work/glossary-review/inject-plain.py [explainers.json]
"""
import re, json, sys, xml.dom.minidom as MD

ROOT = "/home/mischa/projects/PhysProof"
GLOSS = f"{ROOT}/dashboard/src/html/glossary.js"
DATA = sys.argv[1] if len(sys.argv) > 1 else f"{ROOT}/.work/glossary-review/explainers.json"

LATEX_NEXT = r'[A-Za-z{}\[\]|,;:!()]'
def fix_bs(html):
    return re.sub(r'(\\+)(' + LATEX_NEXT + r')',
                  lambda m: (m.group(1) + ('\\' if len(m.group(1)) % 2 else '')) + m.group(2), html)

def safe(html):
    html = fix_bs(html)
    html = html.replace("</script", "<\\/script")
    return html

def validate(slug, expl, svg):
    errs = []
    if "`" in expl: errs.append("explainer has backtick")
    if "${" in expl: errs.append("explainer has ${")
    if re.search(r'<h[1-6]|<p[ >]', expl): errs.append("explainer wraps a block tag (return inline only)")
    s = svg.strip()
    if not (s.startswith("<svg") and s.endswith("</svg>")): errs.append("svg not bare <svg>...</svg>")
    if "`" in svg or "${" in svg: errs.append("svg has backtick/${")
    if "<script" in svg.lower(): errs.append("svg has <script>")
    for bad in ("foreignobject", "<image", "xlink:href", "<animate", "http://", "https://"):
        if bad in svg.lower(): errs.append(f"svg has disallowed '{bad}'")
    try:
        MD.parseString(s)
    except Exception as e:
        errs.append(f"svg not well-formed XML: {e}")
    # advisory: sentence count
    n = len(re.findall(r'[.!?](?:\s|$)', re.sub(r'<[^>]+>', '', expl)))
    return errs, n

def main():
    data = json.load(open(DATA))
    text = open(GLOSS).read()
    done, missing, failures, warns = 0, [], [], []
    for slug, d in data.items():
        expl = d.get("explainer", "").strip()
        svg = d.get("svg", "").strip()
        errs, nsent = validate(slug, expl, svg)
        if errs:
            failures.append((slug, errs)); continue
        if not (3 <= nsent <= 6):
            warns.append((slug, f"{nsent} sentences"))
        h3pat = re.compile(r'(<h3 id="' + re.escape(slug) + r'"[^>]*>.*?</h3>\n)', re.S)
        m = h3pat.search(text)
        if not m:
            missing.append(slug); continue
        after = m.end()
        rest = text[after:]
        rest = re.sub(r'^<!--P:' + re.escape(slug) + r'-->.*?<!--/P-->\n', '', rest, count=1, flags=re.S)
        rest = re.sub(r'^<p><em>Intuitively,</em>.*?</p>\n', '', rest, count=1, flags=re.S)
        card = (f'<!--P:{slug}--><div class="plain">'
                f'<div class="plain-svg" aria-hidden="true">{safe(svg)}</div>'
                f'<p class="plain-text">{safe(expl)}</p>'
                f'</div><!--/P-->\n')
        text = text[:after] + card + rest
        done += 1
    open(GLOSS, "w").write(text)
    print(f"injected {done} cards into {GLOSS}")
    print(f"  total <!--P:--> cards now: {text.count('<!--P:')}")
    if warns:
        print(f"  sentence-count warnings ({len(warns)}): {warns[:20]}{'...' if len(warns)>20 else ''}")
    if missing:
        print(f"  MISSING slugs ({len(missing)}): {missing}")
    if failures:
        print(f"  FAILURES ({len(failures)}):")
        for slug, errs in failures:
            print(f"    {slug}: {'; '.join(errs)}")
        json.dump([f[0] for f in failures], open(f"{ROOT}/.work/glossary-review/inject-failures.json","w"))

if __name__ == "__main__":
    main()
