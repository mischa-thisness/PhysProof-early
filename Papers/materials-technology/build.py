#!/usr/bin/env python3
"""Build the applications guide with checked source locators and an audit export."""
from pathlib import Path
from html import escape
from html.parser import HTMLParser
import hashlib, json, re, subprocess
ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent

def link(file, declaration):
    source = (ROOT / file).read_text()
    if declaration:
        match = re.search(r'^[ \t]*(?:protected\s+)?(?:noncomputable\s+)?(?:theorem|lemma|def)\s+(?:\w+\.)*' + re.escape(declaration) + r'\b', source, re.M)
        if not match:
            raise ValueError(f'Missing declaration {declaration} in {file}')
        line = source[:match.start()].count('\n') + 1
    else:
        line = 1
    return {'file':file, 'declaration':declaration, 'line':line, 'sha256':hashlib.sha256(source.encode()).hexdigest(), 'href':'/?file='+file.replace('/', '%2F')+'#L'+str(line)}

data=json.loads((HERE/'content.json').read_text())
# A verified source revision is stable across regenerations with page-only edits.
revision='48ee95d0d'
full_revision=subprocess.check_output(['git','rev-parse',revision],cwd=ROOT,text=True).strip()
# Preserve the original review; a later source change needs its own scoped review.
# The speed card remains the Mandelstam-Tamm result in unchanged HilbertSpaceQM.
source_reviews={
    'PhysProof/Validation/QuantumSpeedLimitTest.lean': {
        'revision':'18a794490eda0eaf22e79b0e0bd2f4451cb1a88f',
        'reviewed':'2026-10-23',
        'scope':'The added finite-state Margolus-Levitin result and Wave 32 pure-kernel *_matches_derived companion theorems preserve the recorded coefficients and the guide\'s Mandelstam-Tamm claim. The support file still provides theoretical reference values, not independent laboratory confirmation. No application-card claim is expanded.',
    },
    'PhysProof/Physics/Quantum/HilbertSpaceQM.lean': {
        'revision':'5218f5a8c61abfd987aa64125819a5d1102e9ed6',
        'reviewed':'2026-10-14',
        'scope':'Only REFERENCES comment metadata (DOI/URL fields) was repaired; all Lean declarations, Mandelstam-Tamm / Robertson statements, and proofs are byte-unchanged.',
    },
    'PhysProof/Validation/QuantumInfo/CHSHPrediction.lean': {
        'revision':'18a794490eda0eaf22e79b0e0bd2f4451cb1a88f',
        'reviewed':'2026-10-23',
        'scope':'Appended pure-kernel *_matches_derived companion theorems; all existing CHSH prediction declarations, intervals, and proofs are byte-unchanged.',
    },
    'PhysProof/Validation/LandauerLadderTest.lean': {
        'revision':'c546e311e87a8e69e218155085d7ec43b42f6219',
        'reviewed':'2026-10-23',
        'scope':'Appended pure-kernel *_matches_derived companion theorems; all existing Landauer ladder declarations, intervals, and proofs are byte-unchanged.',
    },
}
# Append scoped reviews without replacing the original review records above.
# These commits were inspected against each file's preceding reviewed revision;
# regenerating this page must never silently approve a new source hash.
source_review_updates=[
    {
        'file':'PhysProof/Targets/GridAreaLaw.lean',
        'previous_revision':full_revision,
        'revision':'3d2b506fc8e7c8040150e55483bb263f3e513832',
        'reviewed':'2026-10-23',
        'scope':'Lean 4.36 compatibility only: the graph symmetry proof is packaged in the new Symmetric structure. The adjacency relation, boundary, UniformAreaLaw statement and existing open admission are unchanged. The guide still distinguishes the proved circuit bound from the open general gap-only area law.',
    },
    {
        'file':'PhysProof/Physics/Quantum/DirichletBox.lean',
        'previous_revision':full_revision,
        'revision':'3d2b506fc8e7c8040150e55483bb263f3e513832',
        'reviewed':'2026-10-23',
        'scope':'Lean 4.36 compatibility only: explicit definitional conversions replace simplification in regularity and derivative proofs. All declaration headers, mode definitions, ODE and boundary hypotheses, guards and options are unchanged. No device-level prediction or laboratory validation is added.',
    },
    {
        'file':'PhysProof/Physics/Quantum/HilbertSpaceQM.lean',
        'previous_revision':'5218f5a8c61abfd987aa64125819a5d1102e9ed6',
        'revision':'3d2b506fc8e7c8040150e55483bb263f3e513832',
        'reviewed':'2026-10-23',
        'scope':'Lean 4.36 compatibility only: four derivative proofs use explicit definitional conversions. All declaration headers, quantum-state and observable definitions, Mandelstam-Tamm statements, guards and options are unchanged. The bounded, self-adjoint, time-independent Hamiltonian scope and lack of independent laboratory confirmation remain unchanged.',
    },
    {
        'file':'PhysProof/Physics/Quantum/GridEdgeCircuit.lean',
        'previous_revision':full_revision,
        'revision':'b39ee34c44d445a109ff535c854bdd04e3283d76',
        'reviewed':'2026-10-23',
        'scope':'Lean 4.36 compatibility only: an anonymous Bell-edge example explicitly unfolds EdgeSites and bellEdge during simplification. All named declarations, gate data, circuit entropy statements and proofs, guards and options are unchanged. The preparation-model assumptions and the open general area-law boundary are unchanged.',
    },
    {
        'file':'PhysProof/Targets/GridCircuitBoundary.lean',
        'previous_revision':full_revision,
        'revision':'f040cd0d240adde98bf16cb9a00ff8dced2fda2e',
        'reviewed':'2026-10-23',
        'scope':'Lean 4.36 compatibility only: the edge-crossing count proof explicitly identifies Boolean and propositional crossing filters by endpoint-membership cases. All declaration headers, circuit and boundary definitions, entropy bounds, edge-use hypotheses, guards and options are unchanged. The finite circuit preparation assumptions and the open general gap-only area-law boundary remain unchanged; no engineering or empirical claim is added.',
    },
    {
        'file':'PhysProof/Validation/QuantumSpeedLimitTest.lean',
        'previous_revision':'18a794490eda0eaf22e79b0e0bd2f4451cb1a88f',
        'revision':'5237f6af1082f681ca98496b706cb9910ca02af7',
        'reviewed':'2026-10-23',
        'kind':'rebind',
        'scope':'Rebound on 2026-10-31, no new review: 18a794490e is on no branch, so a public clone cannot read it. 5237f6af1, the Session 1010 Wave 32 landing on main, carries the byte-identical blob 91c021b1122a2bcd76dc6fa43ab4e1d75ff59d65, so the 2026-10-23 review applies unchanged.',
    },
    {
        'file':'PhysProof/Validation/QuantumInfo/CHSHPrediction.lean',
        'previous_revision':'18a794490eda0eaf22e79b0e0bd2f4451cb1a88f',
        'revision':'5237f6af1082f681ca98496b706cb9910ca02af7',
        'reviewed':'2026-10-23',
        'kind':'rebind',
        'scope':'Rebound on 2026-10-31, no new review: 18a794490e is on no branch, so a public clone cannot read it. 5237f6af1, the Session 1010 Wave 32 landing on main, carries the byte-identical blob b25eb326745fd9faa70e4965a5c158b7e8e2e278, so the 2026-10-23 review applies unchanged.',
    },
    {
        'file':'PhysProof/Validation/LandauerLadderTest.lean',
        'previous_revision':'c546e311e87a8e69e218155085d7ec43b42f6219',
        'revision':'5237f6af1082f681ca98496b706cb9910ca02af7',
        'reviewed':'2026-10-23',
        'kind':'rebind',
        'scope':'Rebound on 2026-10-31, no new review: c546e311e is on no branch, so a public clone cannot read it. 5237f6af1, the Session 1010 Wave 32 landing on main, carries the byte-identical blob 29eba3fcf5dc984185b1ffdbc8c5ac4f38da69ec, so the 2026-10-23 review applies unchanged.',
    },
]
effective_source_reviews=dict(source_reviews)
for review in source_review_updates:
    previous=effective_source_reviews.get(review['file'],{}).get('revision',full_revision)
    if previous!=review['previous_revision']:
        raise ValueError('Source review history mismatch: '+review['file'])
    effective_source_reviews[review['file']]=review
cards=[]
audit=[]
for case in data['cases']:
    anchor=link(case['file'],case['declaration'])
    supports=[link(x['file'],x['declaration']) for x in case['support']]
    for a in [anchor]+supports:
        reviewed_revision=effective_source_reviews.get(a['file'],{}).get('revision',full_revision)
        committed=subprocess.check_output(['git','show',reviewed_revision+':'+a['file']],cwd=ROOT)
        if hashlib.sha256(committed).hexdigest()!=a['sha256']:
            raise ValueError('Reviewed source changed: '+a['file'])
        a['source_revision']=reviewed_revision
    ref=f'<a href="{escape(case["reference"])}">{escape(case["referenceLabel"])} ↗</a>' if case['reference'] else ''
    cards.append(f'''<article class="mp-card" id="{case['id']}"><div class="mp-card-top"><span>{escape(case['category'])}</span><span class="mp-number">{case['number']}</span></div><h3>{escape(case['title'])}</h3><div class="mp-formula">{escape(case['formula'])}</div><div class="mp-status">{escape(case['status'])}</div><p>{escape(case['summary'])}</p><p><strong>Use it for.</strong> {escape(case['use'])}</p><details><summary>Assumptions, test and source</summary><p><strong>Test.</strong> {escape(case['test'])}</p><p><strong>Boundary.</strong> {escape(case['limit'])}</p><div class="mp-source"><a href="{anchor['href']}"><code>{escape(case['declaration'])}</code> ↗</a>{ref}</div></details></article>''')
    audit.append({**case,'anchor':anchor,'support':supports,'application_status':'Proposed application of the inspected model; not a demonstrated engineering outcome'})
# Numerical inputs are exact rational transcriptions, verified against Lean literals below.
chsh_sources=['PhysProof/Validation/QuantumInfo/CHSHCorpusTest.lean','PhysProof/Validation/ParticlePhysics/BellTest.lean','PhysProof/Validation/ParticlePhysics/CHSHLoopholeFreeTest.lean']
lean='\n'.join((ROOT/f).read_text() for f in chsh_sources)
names=['rosenfeld2017_chsh','weihs1998_chsh','nadlinger2022_chsh','hensen2016_chsh','zhang2022_chsh','bbt2018_eth_chsh','matsukevich2008_chsh','ansmann2009_chsh','hensen2015','storz_chsh']
rows=[]; table=[]
for i,(m,name) in enumerate(zip(data['chsh'],names,strict=True)):
    block=re.search(r'def '+name+r'\s*:\s*Measurement\s+where(.*?)(?=\n(?:/|def |theorem |noncomputable |end |--))',lean,re.S)
    if not block: raise ValueError('Missing CHSH measurement '+name)
    for field,key in [('value','v'),('uncertainty','u')]:
        n,d=m[key]
        match=re.search(field+r'\s*:=\s*([^\n]+)',block.group(1))
        if not match or re.sub(r'\s','',match.group(1).split('--')[0])!=f'{n}/{d}': raise ValueError('CHSH transcription drift: '+name+' '+field)
    if m['doi'] not in block.group(1): raise ValueError('DOI drift: '+name)
    v=m['v'][0]/m['v'][1]; u=m['u'][0]/m['u'][1]
    pos=lambda x:100*(x-1.7)/1.4
    label=f'<a href="https://doi.org/{m["doi"]}">{escape(m["label"])}</a>'
    rows.append(f'<div class="mp-chart-row">{label}<div class="mp-track" aria-hidden="true"><span class="mp-interval" id="mp-bar-{i}" style="left:{pos(v-u):.6f}%;width:{pos(v+u)-pos(v-u):.6f}%"></span><span class="mp-point" id="mp-point-{i}" style="left:{pos(v):.6f}%"></span></div></div>')
    table.append(f'<tr><td>{label}</td><td>{v:g}</td><td>{u:g}</td><td id="mp-interval-{i}">[{v-u:.4f}, {v+u:.4f}]</td></tr>')
html=(HERE/'template.html').read_text()
def source_refresh(file,review):
    if review.get('kind')=='rebind':
        # A rebinding points an existing review at a reachable commit with the same file bytes; it is not a review.
        return f'The {escape(review["reviewed"])} review of {escape(Path(file).name)} now points to <code>{escape(review["revision"])}</code>, which holds the same file bytes; no new review was made.'
    return f'{escape(Path(file).name)} was re-reviewed on {escape(review["reviewed"])} at <code>{escape(review["revision"])}</code>; the application claims are unchanged.'
source_refreshes=' '.join(source_refresh(file,review) for file,review in list(source_reviews.items())+[(review['file'],review) for review in source_review_updates])
for token,value in {'CASE_CARDS':'\n'.join(cards),'CHSH_ROWS':'\n'.join(rows),'CHSH_TABLE':'\n'.join(table),'CHSH_JSON':json.dumps(data['chsh'],separators=(',',':')),'SOURCE_REVISION':full_revision,'SOURCE_REFRESHES':source_refreshes}.items():
    placeholder='<!--'+token+'-->'
    assert html.count(placeholder)==1, token
    html=html.replace(placeholder,value)
(HERE/'index.html').write_text(html)
(HERE/'claim-audit.json').write_text(json.dumps({'title':data['title'],'reviewed':data['reviewed'],'source_revision':full_revision,'source_reviews':source_reviews,'source_review_updates':source_review_updates,'scope':'Source inspection and explicit mathematical scope. No new Lean results, independent experimental confirmation, or world-first novelty claim. Publication and browser receipts are separate.','cases':audit,'chsh':data['chsh'],'chsh_source_hashes':{f:hashlib.sha256((ROOT/f).read_bytes()).hexdigest() for f in chsh_sources}},indent=2)+'\n')
class TextEdition(HTMLParser):
    def __init__(self): super().__init__(); self.out=[]; self.skip=0; self.href=[]; self.started=False; self.heading=False
    def handle_starttag(self,tag,attrs):
        attrs=dict(attrs)
        if tag=='main':self.started=True
        if tag in ('script','style','svg'): self.skip+=1
        if self.skip or not self.started:return
        if tag in ('h1','h2','h3'):self.heading=True;self.out.append('\n\n'+'#'*int(tag[1])+' ')
        elif tag in ('p','article','section','div','details','summary','tr'): self.out.append('\n\n')
        elif tag=='br':self.out.append(' ' if self.heading else '\n')
        elif tag in ('th','td'):self.out.append(' | ')
        elif tag=='a':self.href.append(attrs.get('href',''));self.out.append('[')
        elif tag=='code':self.out.append('`')
        elif tag=='strong':self.out.append('**')
    def handle_endtag(self,tag):
        if tag in ('script','style','svg'): self.skip-=1;return
        if self.skip or not self.started:return
        if tag=='a':
            href=self.href.pop()
            if href.startswith('/'):href='https://physproof.thisness.us'+href
            self.out.append(']('+href+') ')
        elif tag=='code':self.out.append('`')
        elif tag=='strong':self.out.append('** ')
        elif tag=='span':self.out.append(' ')
        elif tag in ('h1','h2','h3'):self.heading=False;self.out.append('\n\n')
        elif tag in ('p','nav'):self.out.append('\n\n')
        elif tag=='main':self.started=False
    def handle_data(self,text):
        if not self.skip and self.started:self.out.append(text)
p=TextEdition();p.feed(html)
text=re.sub(r'\n[ \t]*\n(?:[ \t]*\n)+','\n\n',''.join(p.out))
text='\n'.join(line.rstrip() for line in text.splitlines()).replace('** .','**.')
(HERE/'paper.md').write_text('<!-- Generated text edition from template.html and content.json. -->\n'+text.strip()+'\n')
print(f'Built {len(cards)} application cards; verified {len(rows)} CHSH transcriptions; generated HTML, claim audit and text edition.')
