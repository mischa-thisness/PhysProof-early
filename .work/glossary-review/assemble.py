#!/usr/bin/env python3
"""Assemble the comprehensive glossary update into dashboard/src/html/glossary.js.
Re-runnable: always starts from the committed glossary (git show HEAD) so re-runs
are idempotent."""
import json, re, subprocess, sys
from collections import defaultdict, OrderedDict

ROOT = "/home/mischa/projects/PhysProof"
GLOSS = f"{ROOT}/dashboard/src/html/glossary.js"
DATA = f"{ROOT}/.work/glossary-review/entries-final.json"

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

d = json.load(open(DATA))
entries = d["entries"]; leads = d["leads"]

by_sec = OrderedDict()
for e in entries:
    by_sec.setdefault(e["section"], []).append(e)

def block(sec):
    return "\n\n".join(safe(e["final_html"]) for e in by_sec.get(sec, []))

# start from committed version for idempotency
text = subprocess.run(["git", "-C", ROOT, "show", "HEAD:dashboard/src/html/glossary.js"],
                      capture_output=True, text=True, check=True).stdout

# 1. ids on existing H2s (for section-jump nav)
h2ids = {
    '<h2>Project vocabulary</h2>': '<h2 id="sec-vocab">Project vocabulary</h2>',
    '<h2>Physics</h2>': '<h2 id="sec-physics">Physics</h2>',
    '<h2>Graph and information theory</h2>': '<h2 id="sec-graph">Graph and information theory</h2>',
    '<h2>Data sources</h2>': '<h2 id="sec-data">Data sources</h2>',
    '<h2>Autopilot &amp; operations</h2>': '<h2 id="sec-ops">Autopilot &amp; operations</h2>',
    '<h2>Physics &amp; information theory (extended)</h2>': '<h2 id="sec-extended">Physics &amp; information theory (extended)</h2>',
}
for a, b in h2ids.items():
    assert text.count(a) == 1, f"anchor not unique/found: {a}"
    text = text.replace(a, b)

# 2. new section H2s + intros
MATH = ('<h2 id="sec-math">Mathematical foundations</h2>\n'
        '<p class="subtitle" style="margin:0.4rem 0 1rem">The linear-algebra, analysis, measure, group-theory and category prerequisites the rest of the glossary assumes — the toolkit a sophomore needs to read every other entry.</p>')
PHYSF = ('<h2 id="sec-phys-found">Physical foundations</h2>\n'
         '<p class="subtitle" style="margin:0.4rem 0 1rem">The physics an entry above takes for granted: states and observables, Hamiltonians and gauge fields, relativity, thermodynamics, units, and the project\'s own awareness predicate.</p>')
INFO = ('<h2 id="sec-infocs">Information &amp; computation</h2>\n'
        '<p class="subtitle" style="margin:0.4rem 0 1rem">Bits and qubits, logic and computability, Shannon and algorithmic information — the computer-science and information-theory bridge between the physics and the proof system.</p>')

inserts = OrderedDict([
    ('<h2 id="sec-physics">Physics</h2>',
        block('project-vocab') + "\n\n" + MATH + "\n\n" + block('math-foundations') + "\n\n" + PHYSF + "\n\n" + block('physics-foundations') + "\n\n"),
    ('<h2 id="sec-graph">Graph and information theory</h2>',
        block('physics') + "\n\n" + INFO + "\n\n" + block('info-cs') + "\n\n"),
    ('<h2 id="sec-data">Data sources</h2>', block('graph-info') + "\n\n"),
    ('<h2 id="sec-ops">Autopilot &amp; operations</h2>', block('data') + "\n\n"),
    ('<h2 id="sec-extended">Physics &amp; information theory (extended)</h2>', block('ops') + "\n\n"),
    ('<h2 id="changelog-heading">Changelog</h2>', block('physics-extended') + "\n\n"),
])
for anchor, ins in inserts.items():
    assert text.count(anchor) == 1, f"insert anchor not unique: {anchor}"
    text = text.replace(anchor, ins + anchor)

# 3. intuition lead-ins after existing h3s
lead_n = 0
for L in leads:
    if L.get("skip") or not L.get("intuition_p", "").strip():
        continue
    slug = L["slug"]; p = safe(L["intuition_p"].strip())
    pat = re.compile(r'(<h3 id="' + re.escape(slug) + r'"[^>]*>[^\n]*?</h3>)')
    if not pat.search(text):
        print(f"  WARN: lead slug not found, skipping: {slug}"); continue
    text = pat.sub(lambda m: m.group(1) + "\n" + p, text, count=1)
    lead_n += 1

# 4. section-jump nav row
navjumps = ("  <a href=\"#sec-vocab\">▸ vocabulary</a>\n"
            "  <a href=\"#sec-math\">▸ math foundations</a>\n"
            "  <a href=\"#sec-phys-found\">▸ physical foundations</a>\n"
            "  <a href=\"#sec-physics\">▸ physics</a>\n"
            "  <a href=\"#sec-extended\">▸ extended physics</a>\n"
            "  <a href=\"#sec-infocs\">▸ information &amp; computation</a>\n"
            "  <a href=\"#sec-graph\">▸ graph</a>\n"
            "  <a href=\"#sec-data\">▸ data</a>\n"
            "  <a href=\"#sec-ops\">▸ operations</a>\n")
assert text.count('<div class="nav">\n') == 1
text = text.replace('<div class="nav">\n', '<div class="nav">\n' + navjumps, 1)

# 5. subtitle
old_sub = '<p class="subtitle">Terms the PhysProof stats bar assumes you know. Written for a physics or CS sophomore who has seen linear algebra and intro quantum mechanics. Every pill modal links here; click a jargon term in a modal to jump to the definition.</p>'
new_sub = ('<p class="subtitle">A comprehensive reference for the vocabulary the PhysProof dashboard and codebase assume — from the mathematical and physical <a href="#sec-math">foundations</a> an undergraduate needs, through the project\'s honest-count and operations terms. Written for a physics or CS sophomore; every entry opens with a plain-English intuition. Filter with the box below or jump to a <a href="#sec-math">section</a>. Every pill modal deep-links here.</p>')
assert text.count(old_sub) == 1, "subtitle anchor not found"
text = text.replace(old_sub, new_sub)

# 6. changelog card (prepend)
card = ('<div id="changelog" class="changelog-cards">\n'
        '  <article class="cl-card">\n'
        '    <header class="cl-head">\n'
        '      <span class="cl-tag">Session 667</span>\n'
        '      <span class="cl-when">+333 entries · +%d lead-ins</span>\n'
        '    </header>\n'
        '    <div class="cl-body">\n'
        '      <p><strong>Comprehensive undergrad + project sweep.</strong> A multi-agent review of the full codebase, all docs, every paper, and the dashboard surfaces added three foundations sections — <a href="#sec-math">Mathematical foundations</a> (Hilbert space, eigenvalue, self-adjoint, tensor product, group / Lie group, measure, manifold, category …), <a href="#sec-phys-found">Physical foundations</a> (Hamiltonian, gauge theory, SU(N), general relativity, Planck units, the A1–A4 predicate …), and <a href="#sec-infocs">Information &amp; computation</a> (bit / qubit, Shannon entropy, KL divergence, Turing-completeness, Solomonoff, Curry–Howard …) — plus deep extensions to <a href="#sec-physics">Physics</a>, the <a href="#sec-extended">extended</a> physics / pregeometry set, graph metrics, data sources, and operations, and new project-vocabulary terms. Every new entry leads with an intuitive explainer; %d existing technical-only entries gained an “Intuitively,” lead-in. A new coverage gate (<code>check-glossary-coverage.py</code>, wired into <code>INTEGRITY_CHECKS</code>) keeps the glossary from drifting behind the project again.</p>\n'
        '    </div>\n'
        '  </article>\n') % (lead_n, lead_n)
assert text.count('<div id="changelog" class="changelog-cards">\n') == 1
text = text.replace('<div id="changelog" class="changelog-cards">\n', card)

# 7. point eponymous links at their now-dedicated entries (s289-class high findings).
#    spectral-gap-undecidability link is correct (sub-token false positive) and left as-is.
LINK_FIXES = {
    '<a href="#pregeometry">spin-network</a>': '<a href="#spin-network">spin-network</a>',
    '<a href="#effort-protocol">priority-ranking</a>': '<a href="#priority-ranking">priority-ranking</a>',
    '<a href="#quantum-speed-limit">Margolus-Levitin</a>': '<a href="#margolus-levitin">Margolus-Levitin</a>',
}
for a, b in LINK_FIXES.items():
    if text.count(a):
        text = text.replace(a, b)

open(GLOSS, "w").write(text)
ids = re.findall(r'<h3 id="([^"]+)"', text)
print(f"wrote {GLOSS}")
print(f"  total <h3> entries now: {len(ids)} (distinct {len(set(ids))})")
print(f"  intuition lead-ins inserted: {lead_n}")
dups = [s for s in set(ids) if ids.count(s) > 1]
print(f"  duplicate ids: {dups if dups else '(none)'}")
