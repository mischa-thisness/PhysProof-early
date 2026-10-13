"""Prepare the narrow, reviewable client patch without writing the reserved file."""
from pathlib import Path
import difflib, re
p = Path('dashboard/src/html/client-app.js')
before = p.read_text()
a = before.index('function renderDerivedModal() {')
b = before.index('// ── Axiom Ledger report', a)
s = before[a:b]
start=s.index('  // ── header ──')
end=s.index('  // ── campaign map ──')
s=s[:start]+'''  // Name markers are an inventory; authored catalogue reviews carry the scope.
  html += '<div class="mreport-header"><div class="mreport-title" style="color:' + accent + '">Source-marked derivation bridges</div>';
  html += '<div class="mreport-value vz-hero-val" style="color:' + accent + '">&#8866; ' + count + ' <span class="mreport-unit">named theorem markers</span></div>';
  html += '<div class="mreport-subtitle">This index counts validation declarations whose names contain <code>_matches_derived</code>. It helps locate derivation bridges. The name alone establishes neither a first-principles derivation nor a checked proof dependency.</div></div>';
  html += '<div class="mreport-hook" style="border-left-color:' + accent + '">A mathematical bound, its comparison with an encoded value, and the evidence that an apparatus realizes the model are separate claims. The reviewed trails below state the inputs and limits of each result.</div>';
  html += '<div class="vz-sec"><div class="mreport-section-title" style="color:' + accent + '">Finite speed limit, BCS formula, and optimal cloning</div><div id="dv-review-summary">' + evReviewedAdvances() + '</div></div>';

'''+s[end:]
replacements={
' derived bounds':' named bridges',
' derived bound':' named bridge',
'no named bridge yet':'no matching name marker',
'Campaign map &mdash; ':'Marker map &mdash; ',
' anchored validation files reached':' anchored validation files with markers',
'carrying a pinned experiment or a derivation. Green depth = how many of its bounds are derived; hollow cells are the campaign&rsquo;s remaining frontier.':'carrying a benchmark record or a naming marker. Green depth shows the number of matching theorem names; hollow cells have no matching name marker.',
'>1 bound<':'>1 marker<',
'>not yet derived<':'>no marker<',
'How deep each domain goes':'Marker coverage by domain',
'Files are attributed to the domain of their experiments. The genuinely-open set &mdash; Standard-Model free parameters and the mass gap itself &mdash; stays honest typed sorrys and is never counted here.':'Files are attributed to the domain of their benchmark records. Marker coverage does not measure the completeness of a physical derivation or the absence of proof assumptions.',
'The ledger &mdash; every derivation theorem':'The ledger &mdash; matching theorem names',
}
for old,new in replacements.items():
 if old not in s:raise ValueError(old)
 s=s.replace(old,new)
start=s.index('  // ── honest scope ──')
end=s.index('  // ── related + refs ──')
s=s[:start]+'''  // ── scope and computation ──
  html += '<div class="vz-sec"><div class="mreport-section-title" style="color:' + accent + '">What the counter establishes</div>';
  html += '<div class="mreport-prose"><p>The producer scans theorem names under <code>PhysProof/Validation/</code>, including suffixes after <code>_matches_derived</code>. It does not inspect their type, prove that adjacent source links imply one another, or audit kernel axioms. Other theorem names are absent from this inventory even when their mathematics is relevant.</p><p>The finite Margolus–Levitin state bound and the tighter BCS formula enclosure add reviewed evidence without adding naming markers. The cloning optimality bridge adds a marker. Reviewed rows count record-level trails, so one mathematical advance can support more than one row; theoretical references are not new experiments.</p><p>A numerical enclosure of the specified BCS formula is not a derivation of that formula from a microscopic gap equation. A finite closed-system speed bound does not establish open or driven dynamics. A universal cloning channel theorem does not establish that a laboratory apparatus realizes its model.</p><p>Corrections and retractions can legitimately lower either count. Inspect the statements, review freshness, build evidence, and source provenance separately.</p></div></div>';
  html += '<div class="vz-sec"><div class="mreport-section-title" style="color:' + accent + '">Computation</div><div class="mreport-formula" style="border-left-color:' + accent + '"><div class="mreport-formula-display">derived = number of theorem names matching *_matches_derived*</div><div class="mreport-formula-code">scripts/push-dashboard.sh scans PhysProof/Validation/ on every data push.</div></div></div>';

'''+s[end:]
s=s.replace("  openModal('derived-modal');\n}","  openModal('derived-modal');\n  evLoadReviews();\n}")
after=before[:a]+s+before[b:]
after=after.replace("var dvTitle = 'Derived node-bounds: ' + derivedB.count + ' validation bounds re-derived in Lean from first principles instead of quoted from a paper'", "var dvTitle = 'Source-marked derivation bridges: ' + derivedB.count + ' theorem names matching *_matches_derived*. Naming markers are distinct from reviewed bound rows and build evidence'")
after=after.replace("' — campaign has reached ' + dvFilesWith", "' — markers in ' + dvFilesWith")
after=after.replace("'. Click for the campaign map + theorem ledger.'", "'. Click for reviewed trails, scope, and the name-marker ledger.'")
after=after.replace("' validation files carry a derived bound'", "' validation files carry a name marker'")
patch=''.join(difflib.unified_diff(before.splitlines(True),after.splitlines(True),fromfile='a/'+str(p),tofile='b/'+str(p)))
Path('META/validation-dashboard-finish-2026-10-13/client-app.patch').write_text(patch)
candidate=Path('.work/validation-dashboard/client-app.candidate.mjs')
candidate.parent.mkdir(parents=True, exist_ok=True)
test_source=re.sub(r"(?m)^(import .*? from )'([^']+)'", lambda m: m.group(1)+"'"+(p.parent/m.group(2)).resolve().as_uri()+"'", after)
candidate.write_text(test_source)
print('Wrote patch and syntax-test candidate; reserved source file unchanged.')
