import re, json, subprocess, sys
sys.path.insert(0,'scripts')
import importlib.util
spec = importlib.util.spec_from_file_location('ax', 'scripts/axiom-stratification.py')
ax = importlib.util.module_from_spec(spec); spec.loader.exec_module(ax)
head = open('PhysProof/Axioms/MathLibDebt.lean', encoding='utf-8').read()
base = subprocess.run(['git','show','45a20ce86:PhysProof/Axioms/MathLibDebt.lean'],capture_output=True,text=True).stdout
SCRIPT_RE = r'def\s+mathlibDebtItems\s*:\s*List\s+String\s*:?=\s*\[(.*?)\]'
FIX_RE = r'def\s+mathlibDebtItems\s*:\s*List\s+String\s*:?=\s*\[\n(.*?)^\s*\]\s*$'
def actual_entries(content):
    lines = content.split('\n')
    start = next(i for i,l in enumerate(lines) if re.match(r'\s*def\s+mathlibDebtItems\s*:', l))
    end = next(i for i in range(start, len(lines)) if re.match(r'^\s*\]\s*$', lines[i]))
    body = '\n'.join(lines[start:end])
    return set(re.findall(r'^\s*"([^"]+)",?\s*(?:--.*)?$', body, re.M)), end+1
import io, contextlib
for label, content in (('HEAD', head), ('BASELINE', base)):
    m = re.search(SCRIPT_RE, content, re.S)
    endline = content[:m.end()].count('\n')+1
    with contextlib.redirect_stderr(io.StringIO()):
        parsed = ax._extract_identifier_strings(m.group(1), 'mathlibDebtItems')
    actual, closeline = actual_entries(content)
    mf = re.search(FIX_RE, content, re.S|re.M)
    print(f"{label}: C-01 proposed fix regex matches: {mf is not None}")
    with contextlib.redirect_stderr(io.StringIO()):
        fixed = ax._extract_identifier_strings(mf.group(1), 'mathlibDebtItems') if mf else set()
    print(f"{label}: script-regex block ends line {endline}, parsed {len(parsed)}; actual entries {len(actual)} (closing ] at line {closeline}); C-01 fix regex parses {len(fixed)}; fix==actual: {fixed==actual}")
    print(f"   unparsed by script regex: {sorted(actual-parsed)}")
# revert-[Nontrivial H] hypothesis
rev = head.replace('[Nontrivial H]', 'Nontrivial H')
m = re.search(SCRIPT_RE, rev, re.S)
with contextlib.redirect_stderr(io.StringIO()):
    p = ax._extract_identifier_strings(m.group(1), 'x')
print(f"HEAD with '[Nontrivial H]' -> 'Nontrivial H': block ends line {rev[:m.end()].count(chr(10))+1}, parsed {len(p)}")
# 30-name delta check
def blockers(path):
    return set(re.findall(r'^  \[axiom\] (\S+)', open(path).read(), re.M))
post = blockers('META/s913-land-verify/refute-counts-C-03/out.ym.post.txt')
basel = blockers('META/s913-land-verify/refute-counts-C-03/out.ym.baseline-strat.txt')
delta = post - basel
print(f"axiom blockers post {len(post)}, baseline {len(basel)}, delta {len(delta)}, baseline-post {basel-post}")
headactual,_ = actual_entries(head)
print(f"delta ⊆ actual HEAD ledger list: {delta <= headactual}; delta - ledger = {delta - headactual}")
print(f"baseline blockers in ledger: {basel & headactual}")
bstrat = {a['name']:a for a in json.load(open('META/s913-land-verify/counts/baseline.axiom-stratification.json'))['axioms']}
pstrat = {a['name']:a for a in json.load(open('.axiom-stratification.json'))['axioms']}
lv = {}
for n in sorted(delta):
    b = bstrat.get(n, {}); p = pstrat.get(n, {})
    lv.setdefault((b.get('level'), b.get('reason','')[:45], p.get('level'), p.get('reason','')[:45]), []).append(n)
for k,v in lv.items(): print(f"  baseline L{k[0]} '{k[1]}' -> post L{k[2]} '{k[3]}': {len(v)}")
# simulate fixed parser on post: assign ledger-listed names L2 debt reason and re-evaluate YM
spec2 = importlib.util.spec_from_file_location('ra', 'scripts/release-audit.py')
ra = importlib.util.module_from_spec(spec2); spec2.loader.exec_module(ra)
sim = json.load(open('.axiom-stratification.json'))
n_fixed = 0
for a in sim['axioms']:
    if a['name'] in headactual and a['reason'].startswith('Unclassified'):
        a['level'] = 2; a['reason'] = 'Listed in PhysProof.Axioms.mathlibDebtItems (debt-tracked)'; n_fixed += 1
from pathlib import Path
Path('META/s913-land-verify/refute-counts-C-03/sim.fixed-parser.axiom-stratification.json').write_text(json.dumps(sim))
ra.AXIOM_STRAT_PATH = Path('META/s913-land-verify/refute-counts-C-03/sim.fixed-parser.axiom-stratification.json').resolve()
buf = io.StringIO()
with contextlib.redirect_stdout(buf): rc = ra.cmd_pillar('yang-mills', False)
print(f"SIMULATED fixed-parser post stratification ({n_fixed} names restored to L2): rc={rc}")
print(buf.getvalue())
