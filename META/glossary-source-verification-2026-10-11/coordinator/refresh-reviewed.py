"""Apply authored coordinator reviews; record inherited review identity separately."""
import copy
import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[3]
OUT = Path(__file__).resolve().parent
SPEC = importlib.util.spec_from_file_location('coverage', ROOT / 'scripts/check-glossary-coverage.py')
COV = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(COV)
SOURCE = ROOT / 'dashboard/src/data/glossary-entries.json'
entries = json.loads(SOURCE.read_text())
by_id = {e['id']: e for e in entries}
revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], cwd=ROOT, text=True).strip()
DATE = '2026-10-11'


def save(entry, findings, sources, disposition='source-reviewed', inherited=None):
    receipt = {'id': entry['id'], 'entry': copy.deepcopy(entry),
               'evidence': {'sources': sources, 'findings': findings, 'disposition': disposition}}
    if inherited:
        receipt['evidence']['inherited_review'] = inherited
    path = OUT / 'entries' / (entry['id'] + '.json')
    path.parent.mkdir(exist_ok=True)
    path.write_text(json.dumps(receipt, indent=2, ensure_ascii=False) + '\n')
    snapshots = [{'path': s['path_or_url'], 'sha256': s['sha256_if_local']}
                 for s in sources if s.get('sha256_if_local')]
    entry['review'].update(schema_version=2, content_sha256=COV.entry_fingerprint(entry),
        receipt={'path': path.relative_to(ROOT).as_posix(), 'sha256': hashlib.sha256(path.read_bytes()).hexdigest()},
        source_snapshots=snapshots)


def review(id, paths, sections, findings, replacements=()):
    e = by_id[id]
    for old, new in replacements:
        assert old in e['html'], (id, old)
        e['html'] = e['html'].replace(old, new)
    sources = []
    for path in paths:
        row = {'path_or_url': path, 'revision_or_access_date': DATE if path.startswith('https://') else 'Git revision ' + revision,
               'lines_or_sections': sections, 'supports': findings}
        if not path.startswith('https://'):
            row['sha256_if_local'] = hashlib.sha256((ROOT / path).read_bytes()).hexdigest()
        sources.append(row)
    e['review'] = {'date': DATE, 'source_revision': revision, 'source': paths[0], 'sources': paths[1:],
                  'scope': 'Direct source comparison of definition, conditions and project scope. This is neither a new kernel replay nor experimental replication.'}
    e['source_references'] = paths
    save(e, findings, sources)


review('witness-depth', ['docs/WITNESS-DEPTH.md'], 'The distinction concretely; Why the four detectors miss it; companion limits',
       'Retained the difference between a valid theorem about specified witnesses and its intended scientific interpretation. Detector labels and companions do not close the semantic gap.')
review('session', ['docs/SESSION-CONTINUITY.md', 'docs/COORDINATION.md'], 'Identity and immutability; Roles and scope',
       'Updated coordinator wording to explicitly assigned integrator; unassigned investigations do not borrow the current session.',
       [('The coordinator reserves its number; cooperating agents use that same explicit session ID.',
         'The explicitly assigned integrator reserves its number; cooperating agents use their assigned session ID. Unassigned investigations keep their own receipts without inventing a session.')])
review('regime', ['DIRECTIVES.md', 'AUTONOMY.md'], 'Yang-Mills construction commitment; invariant 11',
       'LAND remains an informational workflow classification; actual failures and explicit stop instructions are separate.')
review('living-proof', ['docs/STRATEGY.md'], 'Opening and five pillar headings',
       'The named pillars support a strategic framing, not a theorem identifying computation with physical reality.')
review('universe-metrics', ['docs/DASHBOARD-GUIDE.md', 'scripts/compute-universe-metrics.py'],
       'Structure and resources; producer source reviewed in the earlier audit',
       'Manual wording still matches the source/graph statistics and assumed energy scenario. No physical-coherence, Kolmogorov-complexity or metered-electricity claim is introduced.')
review('autonomy-levels', ['DIRECTIVES.md', 'AUTONOMY.md', 'docs/COORDINATION.md'],
       'Level-2 standing authorization; Coordination revision; Roles and scope',
       'Preserved standing authorization while adding the current ownership boundary.',
       [('An authorized action should not be re-queued merely because an older taxonomy describes a proposal step.',
         'An authorized action should not be re-queued merely because an older taxonomy describes a proposal step. Authorization remains subject to the assigned worker or integrator role and owned scope.')])
review('directives', ['DIRECTIVES.md'], 'Opening precedence and active coordination revision',
       'Current instructions and explicit supersession, rather than generated snapshots, determine authorization.')

base = 'https://lean-lang.org/doc/reference/latest/'
definition_url = base + 'Definitions/Definitions/'
recursive_url = base + 'Definitions/Recursive-Definitions/'
lean_sources = {
    'lean-def': (definition_url, 'Definitions, delta reduction and semireducibility', 'A definition names a typed term; kernel unfolding and elaborator transparency are distinct.'),
    'lean-abbrev': (definition_url, 'Abbreviations and reducibility', 'An abbrev is reducible by default; an ordinary def is semireducible, not an opaque constant.'),
    'lean-noncomputable': (base + 'Definitions/Modifiers/', 'noncomputable modifier', 'The modifier exempts a definition from code generation, not from the logic and not by proving inherent mathematical uncomputability.'),
    'lean-opaque': (definition_url, 'Opaque constants', 'No kernel delta reduction of opaque bodies. The declaration must inhabit its type and is distinct from an axiom.'),
    'lean-partial': (recursive_url, 'Partial functions with nonempty codomains; Partial and Unsafe Definitions', 'Ordinary partial functions are opaque in logic with inhabited codomain; distinguish them from partial_fixpoint recursion with equations.'),
    'prop-type-sort': (base + 'The-Type-System/Universes/', 'Universe hierarchy and non-cumulativity', 'Prop is Sort 0 and Type u is Sort (u+1); ordinary Lean universes are not cumulative.'),
    'proof-irrelevance': (base + 'The-Type-System/Inductive-Types/', 'Subsingleton elimination', 'Proof irrelevance does not forbid singleton elimination; False and equality remain eliminable into data.'),
    'rfl-defeq': (base + 'Tactic-Proofs/Tactic-Reference/', 'rfl; reflexivity', 'For equality, rfl works by definitional equality; native evaluation has a distinct trust bridge.')}
for id, (url, sections, findings) in lean_sources.items():
    e = by_id[id]
    e['html'] = e['html'].replace('<p>Source: <code>AGENTS.md</code></p>',
        '<p class="entry-references"><a href="' + url + '" target="_blank" rel="noopener">Lean Language Reference</a></p>')
    if id == 'lean-opaque':
        e['html'] = e['html'].replace('whose implementation is hidden from definitional reduction outside its defining treatment',
                                    'whose implementation does not unfold by the kernel’s definitional reduction')
    if id == 'lean-partial':
        e['html'] = e['html'].replace('Its executable implementation can diverge.',
                                    'Its return type must be inhabited, and its executable implementation can diverge.')
        e['html'] = e['html'].replace('prove inherent undecidability.', 'prove inherent undecidability. The separate <code>partial_fixpoint</code> mechanism can supply defining equations and must not be conflated with ordinary <code>partial</code>.')
    review(id, [url], sections, findings)

review('symbiogenesis', ['docs/LIFE-COMPUTATION-SYMBIOGENESIS.md', 'Papers/heritable-whole/paper.md'],
       'Companion paper and evidence dispositions; biological integration versus proposed computational assay',
       'Retained inherited integration and causal-role criteria as the paper’s proposed operational test. The source remains a research intake and assay proposal, without a new biological or simulator result.')
review('validation-omnibus', ['PhysProof/Validation/Omnibus.lean'],
       'Generated-file header and omnibus_consistency conjunction',
       'The aggregate contains registered consistency declarations. Changing the registry does not turn their conjunction into independent validation of all physics or all measurements.')
review('value-of-information', ['Papers/compassionate-intelligence/paper.md', 'PhysProof/Foundations/InformationTheory/CompassionateDecision.lean'],
       'Paper Section 5 equation 7 and Theorem 5; Section 5.1 Counterexample 3; Appendix A',
       'Preserved finite nonempty action set, optimal baseline and free optional-information conditions. Removed an obsolete blanket claim excluding the supplement from the global source inventory.',
       [('The paper’s separate review archive supplies its Lean source and verification record; the supplement is not included in the dashboard’s global proof counts.',
         'The formal supplement is <code>CompassionateDecision.lean</code>; Appendix A records its source and verification scope. An entry’s source review is separate from any current build or global proof count.')])
review('functional-care', ['Papers/compassionate-intelligence/paper.md'],
       'Section 1 definition; Section 6 normative premise; Sections 11 and 13 proposed experiment and limitations',
       'The paper proposes a functional criterion and prospective test; neither subjective experience nor moral patienthood follows from it.')
for id, sections, findings in [
    ('journal', 'Three purposes; Identity and immutability; Verification and lifecycle', 'Authored record and evidence links do not themselves certify a build or publication; corrections remain append-only.'),
    ('session-capsule', 'Author a capsule', 'Capsules are separately authored, outcome-led accounts. Legacy or conflicting records remain explicit.'),
    ('provenance', 'Identity and immutability; Verification and lifecycle', 'Attribution and source evidence permit tracing but do not certify scientific truth.'),
    ('citation', 'Evidence-linked decisions; documentation reading contract', 'Mechanical path or URL existence cannot establish semantic support for the cited claim.')]:
    paths = ['docs/SESSION-CONTINUITY.md']
    if id == 'provenance': paths += ['docs/REPRODUCIBILITY.md']
    if id == 'citation': paths += ['docs/DOCUMENTATION-CONTRACT.md']
    review(id, paths, sections, findings)

# Earlier direct reviews are carried forward only with an unchanged source
# identity. This does not relabel the mechanical comparison as a new reading.
hydrogen = json.loads((ROOT / 'META/s936-glossary-audit/hydrogen-source-review.json').read_text())
followup = json.loads((ROOT / 'META/glossary-resume-2026-10-11/content/source-review.json').read_text())
followup_rows = {e['id']: e for e in followup['entries']}
hydrogen_ids = {'reduced-mass', 'finite-mass-correction', 'fine-structure-centroid', 'omitted-correction-budget'}
for e in entries:
    r = e.get('review')
    if not r or r.get('schema_version') == 2: continue
    old = copy.deepcopy(r)
    paths = sorted(set([r['source']] + r.get('sources', [])))
    sources = []
    for path in paths:
        if path.startswith('https://'):
            sources.append({'path_or_url': path, 'revision_or_access_date': r['date'], 'lines_or_sections': 'Earlier recorded review',
                            'supports': 'Inherited citation, not fetched again during the identity comparison.'})
            continue
        raw = (ROOT / path).read_bytes()
        if path.startswith('META/'):
            # Authored source-review receipts postdate the inspected source.
            # Their embedded SHA or explicit source revision is the evidence.
            if e['id'] in hydrogen_ids:
                for file in hydrogen['files']:
                    actual = hashlib.sha256((ROOT / file['path']).read_bytes()).hexdigest()
                    assert actual == file['sha256'], ('hydrogen source drift', file['path'])
                    sources.append({'path_or_url': file['path'], 'sha256_if_local': actual,
                        'revision_or_access_date': 'Git revision ' + hydrogen['reviewed_source_revision'],
                        'lines_or_sections': [{'start': x['start_line'], 'end': x['end_line']} for x in file['excerpts']],
                        'supports': 'Earlier direct source inspection retained; exact file hash remains unchanged.'})
            elif e['id'] in followup_rows:
                for source in followup_rows[e['id']]['source_paths']:
                    raw_source = subprocess.check_output(['git', 'show', followup['source_revision'] + ':' + source], cwd=ROOT)
                    assert raw_source == (ROOT / source).read_bytes(), ('source drift', source)
            else:
                raise AssertionError(('unrecognized receipt', e['id'], path))
        else:
            old_raw = subprocess.check_output(['git', 'show', r['source_revision'] + ':' + path], cwd=ROOT)
            assert raw == old_raw, ('source requires a new review', e['id'], path)
        sources.append({'path_or_url': path, 'sha256_if_local': hashlib.sha256(raw).hexdigest(),
                        'revision_or_access_date': 'Git revision ' + r['source_revision'],
                        'lines_or_sections': 'Earlier source-review record retained unchanged',
                        'supports': 'Mechanical identity comparison preserves the earlier review; no new semantic reading claimed.'})
    save(e, 'Carried forward the prior source review after checking the local source identities. Review date and scope stay historical.',
         list({s['path_or_url']: s for s in sources}.values()), 'inherited-source-review-with-identity-check', old)

SOURCE.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + '\n')
print('Coordinator refreshed or identity-bound', sum(e.get('review', {}).get('schema_version') == 2 for e in entries if e.get('review')), 'prior reviews')
