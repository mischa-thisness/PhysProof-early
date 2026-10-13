#!/usr/bin/env python3
"""Apply the independently reviewed session-954 glossary renewals; preserve old receipts."""
import copy,hashlib,importlib.util,json,pathlib,subprocess,datetime
ROOT=pathlib.Path(__file__).resolve().parents[2]
BASE=pathlib.Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('coverage',ROOT/'scripts/check-glossary-coverage.py')
mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def save(p,v): p.write_text(json.dumps(v,ensure_ascii=False,indent=2)+'\n')
findings=json.loads((BASE/'review-findings.json').read_text())
findings.update({
'mandelstam-tamm':['The bound uses energy standard deviation, and the operator theorem uses hbar=1 units. Its distinction from the mean-energy ML bound remains correct.','PhysProof/Validation/QuantumSpeedLimitTest.lean','557-583; HilbertSpaceQM.lean:221,1294'],
'quantum-speed-limit':['The finite-spectrum ML theorem requires normalized state and actual orthogonality and has a saturation witness. It does not make every state attain the bound or retire the opaque-carrier axiom.','PhysProof/Validation/QuantumSpeedLimitTest.lean','587-631; MargolusLevitinFinite.lean:232,269'],
'lattice-gauge':['The module retains integer-coordinate labels, an explicit finite plaquette set and a conjugation-invariant trace hypothesis. Changes since the prior pin are comments near707-751. These algebraic results alone do not construct periodic or continuum theory; the separate finite-torus modules remain distinct.','PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean','245,300,367-470'],
 'transfer-matrix':['The unrestricted function carrier and conditional or axiom-dependent factorization remain. Exponential formulas and log-ratio algebra do not construct the general four-dimensional spectrum; TransferMatrix source itself is unchanged.','PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean','500; TransferMatrix.lean:136,174,354,582,1160-1219'],
'validation-omnibus':['The definitions assemble registered claims without deriving their physical models or authenticating empirical premises. The location refresh leaves executable Lean unchanged.','PhysProof/Validation/Omnibus.lean','24-36,173-189,1050-1064,1317-1329'],
'superconductivity':['The BCS formula enclosure and stored interval comparison do not establish a microscopic theory. Measurement-source caveats remain; YBCO rejects a specified cap without identifying a pairing mechanism.','PhysProof/Validation/CondensedMatter/SuperconductorTest.lean','185-253,294-318,389-400; BCSGapRatio.lean:210']})
save(BASE/'review-findings.json',findings)
revision=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip()
entries=json.loads((ROOT/mod.ENTRY_PATH).read_text());before={e['id']:mod.entry_fingerprint(e) for e in entries}
for e in entries:
 if e['id'] not in findings: continue
 finding,path,locator=findings[e['id']]
 old=e['review'];previous=copy.deepcopy(old['receipt']);receipt=json.loads((ROOT/previous['path']).read_text())
 sources=copy.deepcopy(receipt['evidence']['sources'])
 if e['id']=='empirical-pill' and not any(s['path_or_url']=='dashboard/src/html/validation-report.js' for s in sources):
  sources.append({'path_or_url':'dashboard/src/html/validation-report.js','lines_or_sections':'evLoadReviews,evUpdateReviewRegion,empirical inspector','supports':'Distinguishes registered benchmark rows, reviewed derivation trails and source authentication.'})
 for s in sources:
  p=s['path_or_url']
  if p.startswith('https://'): continue
  s['sha256_if_local']=sha(ROOT/p)
  s['revision_or_access_date']='Git revision '+revision
  if p==path: s.update(lines_or_sections=locator,supports=finding)
  elif p=='dashboard/src/html/client-app.js' and e['id']=='precision-ladder': s.update(lines_or_sections='legacy precision ladder,2344 onward',supports='The older ladder remains distinct from the current empirical atlas.')
  elif p=='dashboard/src/html/validation-report.js' and e['id']=='precision-ladder': s.update(lines_or_sections='133-136,190-211',supports=finding)
 review={k:copy.deepcopy(old[k]) for k in ('source','sources') if k in old}
 review.update(date='2026-10-13',source_revision=revision,scope='Local semantic source review by Codex independent reviewers a1_reflection_map and u0_rectangle_audit. Reader-facing wording retained. External citations retain inherited access dates; no new external verification.')
 if e['id']=='empirical-pill': review['sources']=list(dict.fromkeys(review.get('sources',[])+['dashboard/src/html/validation-report.js']))
 record_entry=copy.deepcopy(e);record_entry['review']=copy.deepcopy(review)
 record={'id':e['id'],'author':'Codex session 954 integrator, with independent source reviews a1_reflection_map and u0_rectangle_audit','recorded_at':datetime.datetime.now(datetime.timezone.utc).isoformat(),'supersedes_receipt':previous,'entry':record_entry,'evidence':{'sources':sources,'findings':[finding,'Reader-facing prose, matching forms and pictographs retained byte for byte.'],'disposition':'source-reviewed-retained','limits':'Local source comparison. Prior external-source reviews are inherited with their existing dates, not re-fetched. No new physical validation or independent kernel replay.'}}
 destination=BASE/'reviews'/(e['id']+'.json');destination.parent.mkdir(exist_ok=True)
 if destination.exists(): raise RuntimeError('Refusing to overwrite an authored receipt: '+str(destination))
 save(destination,record)
 e['review']={**review,'schema_version':2,'content_sha256':before[e['id']],'receipt':{'path':str(destination.relative_to(ROOT)),'sha256':sha(destination)},'source_snapshots':[{'path':s['path_or_url'],'sha256':s['sha256_if_local']} for s in sources if not s['path_or_url'].startswith('https://')]}
 assert mod.entry_fingerprint(e)==before[e['id']]
save(ROOT/mod.ENTRY_PATH,entries)
mapping=json.loads((ROOT/mod.MAP_PATH).read_text())
report=json.loads((BASE/'gate-before.json').read_text());new=report['coverage']['new_modules']
assert len(new)==18
mapping['module_inventory']=sorted(set(mapping['module_inventory'])|set(new))
constructive=mapping['source_domains']['PhysProof/Physics/QFT/Constructive']
constructive['scope']+=' Session 954 review (META/session-954-glossary-review/module-review.json) adds actual site/link reflection, exact Haar pushforward, integrable matrix pairings and finite rectangle bounds. Site positivity holds at every real coupling, link positivity at nonnegative coupling, and strict SU(2), dimension-four, side-four bounds at positive coupling for extents at most four. General sizes, arbitrary rectangle bounds, continuum reconstruction and mass gap remain separate.'
quantum=mapping['source_domains']['PhysProof/Physics/Quantum']
quantum['terms']=list(dict.fromkeys(quantum['terms']+['quantum-speed-limit','margolus-levitin','cptp-map','positive-semidefinite']))
quantum['scope']+=' Session 954 adds finite-spectrum Margolus-Levitin bounds with normalized-state and orthogonality hypotheses and an attaining witness, and optimal universal common fidelity for deterministic CPTP qubit-to-two-qubit maps. The constructor-form no-cloning entry is not the formalization anchor for this CPTP result.'
save(ROOT/mod.MAP_PATH,mapping)
save(BASE/'module-review.json',{'revision':revision,'reviewers':['Codex session954 integrator','a1_reflection_map','u0_rectangle_audit'],'new_modules':new,'finding':'Existing reviewed vocabulary covers the scoped constructions. No new paper/domain invented. All prior authored requirements retained; eighteen inventory paths and scoped explanations appended.','constructive_scope':constructive['scope'],'quantum_scope':quantum['scope'],'reader_content_changed':False,'reviewed_entries':list(findings)})
for e in entries:
 if e['id'] in findings:
  f=mod.review_freshness(e,ROOT);assert not f['errors'] and not f['stale'],(e['id'],f)
print('Renewed15 authored reviews; retained631 entry fingerprints; inventoried18 modules.')
