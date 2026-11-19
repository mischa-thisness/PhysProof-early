#!/usr/bin/env python3
"""Assemble receipt.json for the division-algebra glossary package (run last, from the worktree root):

  python3 META/glossary-new-concepts-2026-11-16/division-algebras/author-entries.py   > .scratch-work/author.out
  python3 META/glossary-new-concepts-2026-11-16/division-algebras/axiom-check.py      > .scratch-work/axiom.out
  python3 META/glossary-new-concepts-2026-11-16/division-algebras/validate-fragments.py --main /home/mischa/projects/PhysProof > .scratch-work/validate.out
  python3 META/glossary-new-concepts-2026-11-16/division-algebras/make-receipt.py

Reads the outputs above (the .scratch-work captures are untracked) and the committed package files.
"""
import hashlib
import json
import re
from pathlib import Path

W = Path(__file__).resolve().parents[3]
D = 'META/glossary-new-concepts-2026-11-16/division-algebras'
IDS = ['quaternions', 'octonions', 'g2']
val = json.loads((W / D / 'validation.json').read_text())
vout = json.loads((W / '.scratch-work/validate.out').read_text())
ax = json.loads((W / D / 'axiom-check.json').read_text())
ents = {i: json.loads((W / D / 'entries' / f'{i}.json').read_text()) for i in IDS}
revs = {i: json.loads((W / D / 'reviews' / f'{i}.json').read_text()) for i in IDS}


def sha(p): return hashlib.sha256((W / p).read_bytes()).hexdigest()
def lines(p): return (W / p).read_bytes().count(b'\n')


files = sorted([f'{D}/author-entries.py', f'{D}/axiom-check.py', f'{D}/axiom-check.json', f'{D}/make-receipt.py',
                f'{D}/validate-fragments.py', f'{D}/validation.json']
               + [f'{D}/entries/{i}.json' for i in IDS] + [f'{D}/reviews/{i}.json' for i in IDS])
popups = val['checks']['popup-length-within-base-range']['detail']
snapshot_rows = [s['path'] for i in IDS for s in ents[i]['review']['source_snapshots']]
entries = []
for i in IDS:
    e, r = ents[i], revs[i]
    srcs = r['evidence']['sources']
    entries.append({
        'id': i, 'title': e['title'], 'category': e['category']['id'], 'match_terms': e['match_terms'],
        'code_terms': e.get('code_terms', []), 'search_aliases': e['aliases'],
        'fragment': f'{D}/entries/{i}.json', 'review_receipt': f'{D}/reviews/{i}.json',
        'review_receipt_sha256': e['review']['receipt']['sha256'], 'content_sha256': e['review']['content_sha256'],
        'local_sources': [s['path_or_url'] for s in srcs if not s['path_or_url'].startswith('https://')],
        'external_sources': [s['path_or_url'] for s in srcs if s['path_or_url'].startswith('https://')],
        'links_to_existing_ids': sorted(set(re.findall(r'href="#([^"]+)"', e['html']))),
        'disposition': r['evidence']['disposition'], 'popup_chars': popups['new'][i]})

BINDING = ('wording-mutant', 'matching-mutant', 'receipt-tamper-mutant', 'source-drift-mutant')
controls = []
for c in val['controls']:
    kind = ('mutation (negative control) of the review binding: any change of this kind is rejected, so it does '
            'not test the mathematical claim') if c['name'].startswith(BINDING) else \
        'mutation (negative control) of a claim, lint or evidence instrument'
    controls.append({'name': c['name'], 'kind': kind, 'expected': 'rejected',
                     'observed': ('rejected: ' if c['rejected'] else 'NOT rejected: ')
                     + json.dumps(c['observed'], ensure_ascii=False)[:400]})
alg = val['checks']['conventions-and-examples-exact']['detail']['algebra']
controls += [
    {'name': 'convention control: identity map in place of (a,b)->(a,b*) between PhysProof mul and Baez 2.2 product',
     'kind': 'negative control (exact rational arithmetic, 300 seeded samples)', 'expected': 'fails to intertwine',
     'observed': 'fails to intertwine (some sample differs)' if alg['control_identity_map_does_not_intertwine'] else 'intertwined (control failed)'},
    {'name': 'sign mutant: first-component minus flipped to plus in the Cayley-Dickson product',
     'kind': 'negative control (exact rational arithmetic)', 'expected': 'norm multiplicativity fails',
     'observed': 'norm multiplicativity fails on a sample' if alg['control_sign_mutant_breaks_norm'] else 'still multiplicative (control failed)'},
    {'name': 'false example: q=(1+i+j+k)/2 claimed to satisfy q^2=-1', 'kind': 'negative control (exact arithmetic)',
     'expected': 'rejected', 'observed': 'rejected: q^2 = ' + alg['control_false_example_q_squared_is_minus_one']['q^2']},
]
for row in ax['rows']:
    if 'expected_project_axiom' in row:
        controls.append({'name': f"instrument control: #print axioms {row['decl']} must list the project axiom",
                         'kind': 'kernel-instrument control (same Lean run as the 69 cited declarations)',
                         'expected': f"includes {row['expected_project_axiom']}",
                         'observed': 'axioms: ' + ', '.join(row['axioms'])})

ax_tail = [ln for ln in ax['output'].strip().split('\n') if ln.strip()][-4:]
checks = [
    {'command': f'python3 {D}/author-entries.py', 'exit_code': 0,
     'output_tail': (W / '.scratch-work/author.out').read_text().strip()},
    {'command': f'python3 {D}/axiom-check.py   (wraps: {ax["command"]})', 'exit_code': ax['exit_code'],
     'output_tail': (W / '.scratch-work/axiom.out').read_text().strip() + ' | last lines: ' + ' / '.join(ax_tail)},
    {'command': f'python3 {D}/validate-fragments.py --main /home/mischa/projects/PhysProof', 'exit_code': 0,
     'output_tail': json.dumps({'failures': vout['failures'], 'checks': vout['checks'],
                                'controls_rejected': vout['controls_rejected'], 'popup_chars': vout['popup_chars'],
                                'corpus_reach': vout['corpus_reach']}, ensure_ascii=False)},
    {'command': 'cd /home/mischa/projects/PhysProof && python3 -B scripts/check-glossary-coverage.py --summary   (baseline, read-only, main at d1e7780fc; rerun in the repair round)',
     'exit_code': 0, 'output_tail': 'glossary coverage gap: 0 hard; 354 advisory (source/concept review)'},
    {'command': 'python3 -B scripts/check-glossary-semantic.py --self-test   (rerun in the repair round)', 'exit_code': 0,
     'output_tail': 'SELF-TEST: 8 fixtures PASS'},
    {'command': 'premise check (first round): git show d1e7780fc:dashboard/src/data/glossary-entries.json, grep of ids/titles/aliases/match_terms/code_terms/html for quaternion, octonion, Cayley, G2/G₂, division algebra, exceptional',
     'exit_code': 0,
     'output_tail': 'No entry defines quaternions, octonions or G2 (637 entries). Mentions only of SU(2) in su2-irrep, spin-spinor, standard-model-group, pati-salam, gut-embeddings, spin-network, yang-mills-2d; e8-root-system is the only exceptional-group entry.'},
    {'command': 'grep (read-only, first round) of the pinned Mathlib under .lake/packages/mathlib/Mathlib for "Frobenius\'s theorem|Frobenius theorem|frobenius_theorem", "Hurwitz\'s theorem|Hurwitz theorem", "octonion|Octonion"',
     'exit_code': 0,
     'output_tail': 'No Frobenius or Hurwitz theorem by those names; octonions appear only in comments (Jordan/Basic.lean, Ring/Identities.lean, Polynomial/Smeval.lean, Topology/Homotopy/HSpaces.lean). Absence by name only.'},
    {'command': 'repair round: git grep -n -E "^\\s*assert_[a-z_]+\\s+\\S*\\b(finrank_space|mul_eq_zero_iff|mul_conj|conj)\\s*$" d1e7780fc -- PhysProof',
     'exit_code': 1, 'output_tail': '(no match: no guard anywhere in PhysProof/ targets a name ending in these four)'},
]

axioms = {row['decl']: row['axioms'] for row in ax['rows']}
receipt = {
 'task': 'claude-gloss-new-division-algebras-2026-11-16',
 'item': 'gloss-new-division-algebras',
 'author': 'Claude Code worker (Opus 5.5)',
 'session_id': '1062',
 'branch': 'claude/gloss-new-division-algebras-2026-11-16',
 'base': 'd1e7780fc2626629b561abfc788240c4de5af4c3',
 'toolchain': 'leanprover/lean4:v4.36.0-rc2',
 'kind': 'glossary data review (JSON only; no Lean delivered; a scratch #print axioms run is recorded as evidence)',
 'summary': {
  'new_concepts': 3, 'entry_fragments': 3, 'v2_review_receipts': 3,
  'match_terms_added': sum(len(ents[i]['match_terms']) for i in IDS),
  'code_terms_added': sum(len(ents[i].get('code_terms', [])) for i in IDS),
  'local_source_files_bound': len(set(snapshot_rows)),
  'source_snapshot_rows': len(snapshot_rows),
  'external_fetches': 8,
  'external_pages_distinct': 7,
  'cited_declarations_axiom_listed': ax['declarations_checked'],
  'validation_checks_passed': sum(1 for c in val['checks'].values() if c['ok']),
  'validation_checks_total': len(val['checks']),
  'mutation_controls_rejected': sum(c['rejected'] for c in val['controls']),
  'mutation_controls_total': len(val['controls']),
  'exact_arithmetic_negative_controls': 3,
  'existing_entries_at_base': val['existing_entries'],
  'entries_after_insertion': val['existing_entries'] + 3,
  'assembled_root_audit': val['checks']['assembled-root-full-catalogue-audit']['detail'],
  'popup_chars_new_entries': popups['new'],
  'popup_chars_base_catalogue': {'median': popups['base_median'], 'p99': popups['base_p99'], 'max': popups['base_max']},
  'corpus_reach': val.get('corpus_reach'),
 },
 'repair_round': {
  'date': '2026-11-18',
  'previous_head': '553ce0857246470c9839b69948eaac2ecbb7522c',
  'issues_and_fixes': [
   {'issue': "g2 intuition said the kernel proves the group 'topologically simple'; in-tree theorems give only no proper nontrivial connected normal subgroup (normal_connected_eq_bot_or_top) and trivial center (center_aut_eq_bot).",
    'fix': "Intuition now says 'compact and connected, has trivial center and has no proper nontrivial connected normal subgroup'. validate-fragments.py gained a probe that every normal-subgroup dichotomy stated for Subgroup G₂/Aut assumes ConnectedSpace, an IsSimpleGroup absence pattern, and a planted closed-normal theorem that the probe rejects."},
   {'issue': "octonions receipt said all cited OctonionAutomorphism declarations are guarded; finrank_space, mul_eq_zero_iff, mul_conj and conj (and the definitions Space, mul, one, normSq) are not.",
    'fix': "Guard statements are generated from each file's assert_ lines into a bracket, with a tree-wide clause for the four theorems (no guard anywhere in PhysProof/ targets them); validate-fragments.py re-derives every bracket with independent code and rejects free-text guard claims."},
   {'issue': "quaternions receipt said all six SU2Sphere declarations carry assert_pure_kernel guards; the S3 abbreviation has none.",
    'fix': 'Same generated bracket (S3 listed under no guard); a mutant replaying the original error is rejected.'},
   {'issue': "quaternions page did not mention Geometry/FiberBundle/QuaternionSphere.lean (unit sphere of Mathlib's ℍ as an analytic Lie group), where the match term fires; g2 field list omitted topGroup.",
    'fix': "Quaternions scope paragraph names QuaternionSphere's nonabelian analytic Lie group structure, with QuaternionSphere.lean bound as a hashed source (its unnamed LieGroup instance cited by text, line 57); g2 field list now starts with 'a topological group' and names all seven fields."},
   {'issue': '(beyond the review) the first receipts rested purity on guards only; no #print axioms had been run.',
    'fix': 'axiom-check.py lists the axioms of all 69 cited declarations against main\'s compiled modules at d1e7780fc (main HEAD and every cited file verified equal to BASE): 64 use propext, Classical.choice, Quot.sound; 3 (DynkinType, DynkinType.rank, DynkinType.dim) use none; compact_simple_classification and lieDim list PhysProof.compact_simple_classification, as the g2 page says.'},
  ],
 },
 'entries': entries,
 'integration': {
  'steps': [
   'Insert the three objects from entries/*.json into dashboard/src/data/glossary-entries.json unchanged (glossary-apply.py style: skip any id that already exists). Their review blocks already carry schema_version 2, content_sha256, the receipt path and sha256, and source_snapshots.',
   'The ids are exactly the ones the 2026-11-15 shard reviews name as missing concepts (lie-e8-octonion.json: octonions, quaternions, g2 on the Octonion*/G2CompactSimpleConstruction modules; lie-su-gut.json: quaternions on SpecialUnitaryQuaternion* and two GUT modules), so those references resolve once inserted. No coverage-map record is proposed in this package; adding the three ids to the PhysProof/Algebra/LieGroup source-domain terms is optional.',
   'Run python3 scripts/build-glossary.py, python3 scripts/check-glossary-coverage.py --gate, python3 scripts/check-glossary-semantic.py and make glossary-test after the dashboard build.'],
  'do_not_edit': "Do not edit reviews/*.json: their sha256 is bound into each entry, and an edit makes check-glossary-coverage report 'authored review receipt changed'. Changing an entry's wording or match terms marks its review stale (by design).",
  'cross_links': 'The fragments link only to existing ids (complex-numbers, su-n, spin-group-spinor, normed-space, compact-simple-lie-group), not to each other or to concurrent wave-2 ids, so any subset can be inserted.',
  'sibling_packages_checked': {
   'how': 'validate-fragments.py reads every refs/heads/claude/gloss-*-2026-11-16 tip through git (read-only) and checks ids and normalized match/code terms against these three fragments.',
   'result': 'no id or term collision',
   'read_at': [{'ref': r['ref'], 'commit': r['commit'], 'entry_ids': r['entry_ids']}
               for r in val['checks']['sibling-package-collisions']['detail']['read_at']],
   'related_sibling_ids_not_linked': 'no-small-subgroups, topological-group, normal-subgroup-simple-group (topological-groups), special-orthogonal-group (clifford-spin-orthogonal), root-system, cartan-matrix, simple-lie-algebra (roots-cartan-simple). After those land, the g2 entry could link no small subgroups and the quaternions entry SO(3)/SO(4); not done here to keep the fragments independent.'},
 },
 'checks': checks,
 'axioms': axioms,
 'axioms_note': 'Axioms of the cited existing declarations (none is new). From axiom-check.json: #print axioms against main\'s compiled modules at d1e7780fc; quaternionSphereLieGroupWitness is a scratch theorem restating the unnamed instance LieGroup (𝓡 3) ω QuaternionSphere by inferInstance. Not a rebuild or independent replay.',
 'declarations': [],
 'root_import': None,
 'controls': controls,
 'missing_concepts': [
  {'concept': 'normed division algebra / Hurwitz theorem (as its own entry)', 'seen_in': 'OctonionAutomorphism.lean header (division octonions vs split octonions); not formalized'},
  {'concept': 'alternative algebra and Moufang identities', 'seen_in': 'OctonionAutomorphism.lean left_alternative, right_alternative; no Moufang identity in-tree'},
  {'concept': 'imaginary octonions and the seven-dimensional cross product', 'seen_in': 'OctonionImaginaryAction.lean (ImaginaryCoordinates)'},
  {'concept': 'split octonions (contrast case)', 'seen_in': 'OctonionAutomorphism.lean normSq_mul docstring'},
  {'concept': 'Hopf fibration', 'seen_in': 'SU2Sphere.lean hopfSU2, hopfR4; Geometry/FiberBundle/QuaternionSphere*.lean'},
  {'concept': 'real forms (split and compact)', 'seen_in': 'already proposed as real-form by the 2026-11-15 lie-e8-octonion shard; G2 entry mentions compact and split forms in text only'},
 ],
 'discoveries': [
  "PhysProof.Octonion.mul is character for character the product in the raw wikitext of Wikipedia's Cayley–Dickson construction article, (a,b)(c,d) = (ac − d*b, da + bc*); Baez's §2.2 displays (ac − db*, a*d + cb), and (a,b) ↦ (a, b*) maps one product to the other (hand identity, re-checked in exact rational arithmetic with a negative control). The module header's 'second quaternion conjugated relative to Baez' is therefore accurate, and the two conventions give isomorphic algebras.",
  "Sideways check of 'dimension 14 is not proved': CompactSimple.lean does write DynkinType.dim .G₂ = 14 and DynkinType.rank .G₂ = 2, but as a label table for the abstract Dynkin type. lieDim G₂ (defined because G₂ has a CompactSimpleLieGroup instance) is Classical.choose of the axiom compact_simple_classification, whose HasDynkinType body never mentions G, so lieDim G₂ is not shown to be 14. The repair-round #print axioms confirms lieDim depends on PhysProof.compact_simple_classification.",
  "G₂ is also a DynkinType constructor (.G₂) and a bound variable in StonesTheorem.lean and BundleHorizontalLift.lean (and a local Givens rotation in SOConnectivity proofs), so a naive grep for G₂ misreports; the absence probes resolve which occurrences denote the exceptional group.",
  "Two quaternion encodings coexist with no in-tree bridge: Mathlib's Quaternion ℝ (octonion modules, UnitQuaternion, QuaternionSphere) and SU2Sphere's quatMul on EuclideanSpace ℝ (Fin 4) (SU(2) modules). A comment-stripped search at d1e7780fc finds no file using both in code.",
  "The in-tree statements that a normal subgroup of the octonion automorphism group is trivial or everything (normal_connected_eq_bot_or_top), or everything once nontrivial (normal_connected_eq_top_of_ne_bot), assume ConnectedSpace N; the other normal-subgroup lemmas found (for example normal_eq_top_of_quaternionFixer_le) need a containment hypothesis instead, and quaternionFixer_normal_noncentral_eq_top is about the quaternion fixer subgroup, not the whole group. The interface's simple field assumes closed and connected. Closed-subgroup (topological) simplicity plausibly follows in a few steps (identity component of a closed normal subgroup, van Dantzig, no small subgroups, trivial center), but no in-tree theorem states it; this is reasoning, not checked, and the survey was by theorem names in the Octonion*/G2* modules plus the validator's dichotomy probe.",
  "Stale headers recorded, not edited (outside owned paths): G2CompactSimpleConstruction.lean lines 7-10 and the docstring of G₂_center_finite_constructed still call instCompactSimpleLieGroupG₂ an axiom and say SOConnectivity 'remains unchanged' (it is a theorem since d05d265a7); OctonionAutomorphismNSS.lean line 12 still mentions 'the remaining G₂ property axiom'.",
  "'g2' also names the photon second-order coherence g^(2) (PhotonCountingBackground.lean, SemiclassicalPhotonCounting.lean), on top of the short-match-term rule; only qualified phrases ('exceptional group G2', 'compact G₂', 'octonion automorphism group') are match terms, and G2/G₂ stay search aliases. The cost is small reader reach (4 corpus mentions for g2).",
 ],
 'limitations': [
  "The axiom listing (axiom-check.json) reads main's compiled .olean files through lean-check.sh after checking that main's HEAD is d1e7780fc and that every cited file in main's working tree has the base blob. It does not rebuild the cited modules or replay their proofs independently; it trusts that the oleans were built from those sources. validate-fragments.py checks the recorded output and does not rerun Lean.",
  "External pages (Baez's The Octonions §2.2 and §4.1; Wikipedia Quaternion, Octonion, Cayley–Dickson construction (rendered and raw wikitext), G2 (mathematics); Mathlib Algebra/Quaternion.lean raw at 9d581dfff2e4) were fetched on 2026-11-18 (local date; the live-feed timestamps of the first round are 2026-11-19 UTC) through a summarizing fetch tool. The Cayley–Dickson formula was read from raw wikitext with a verbatim request; the Mathlib declarations were cross-checked against the local .lake checkout by grep; other quotations were not byte-compared. Only the first 100000 characters of the Quaternion article were read. No page was refetched in the repair round. No DOI or arXiv identifier was written.",
  'Absence claims (no dimension, rank, Lie-algebra-type, smooth-structure, simple-connectivity, SO(7)-embedding or IsSimpleGroup statement for G₂; no Hurwitz, Frobenius-for-division-algebras or Gleason–Yamabe declaration; no quatMul/ℍ bridge) are regex searches over comment-stripped PhysProof/*.lean at d1e7780fc. They can miss a statement phrased with other names, and files that bind G₂ as a local variable are excluded from the G₂-name patterns. The connectedness probe covers only dichotomies of the form N = ⊥ ∨ N = ⊤ on Subgroup G₂/Aut; a statement N ≠ ⊥ → N = ⊤ without connectedness, or a generic theorem over every CompactSimpleLieGroup, would escape it. The Mathlib absence is by declaration name only.',
  "Guard brackets are per-file statements (which guard lines in the cited file name each cited declaration, matched by name suffix); only the octonions bracket adds a tree-wide clause. A guard in another file is not reported by the per-file clauses.",
  'Validation ran the repository checkers on the base catalogue plus the fragments, in the sparse worktree and in a temporary root assembled from the 979 files the catalogue references at d1e7780fc. The full build-glossary.py generation, make glossary-test and browser reader checks were not run (they write generated dashboard files outside the owned path).',
  f"Review snapshots bind {len(set(snapshot_rows))} distinct Lean files at d1e7780fc ({len(snapshot_rows)} snapshot rows; OctonionAutomorphism.lean is bound by both octonions and g2); any later edit to one of them (for example a fix of the stale header line in OctonionAutomorphismNSS.lean) marks that entry's review stale (advisory), as designed. G2CompactSimpleConstruction.lean is not bound, so its edits do not.",
  f"Popup lengths {popups['new']['quaternions']} (quaternions) and {popups['new']['g2']} (g2) are within the catalogue maximum {popups['base_max']} but above its 99th percentile {popups['base_p99']}; the quaternions popup grew in the repair round by the QuaternionSphere sentence and the fifth source name. Shortening further would start removing admissions or the SU(2)/SO(4) and stabilizer results.",
  'The quaternions entry describes and binds only QuaternionSphere.lean among the eight Geometry/FiberBundle/Quaternion*.lean modules; the other seven (smooth frames, the right action, atlas lifts) are not described.',
  "The sibling-collision check is a snapshot of branch tips at run time (recorded in validation.json); a sibling that changes its match terms afterwards is not covered.",
  "Live feed: the first round's 'code' event said the fragments are hashed to 15 Lean files; the correct count then was 13 distinct files (14 snapshot rows), now 14 (15) after QuaternionSphere.lean was bound. A follow-up discovery event stated the first correction.",
  "Live feed: the first round's 'struggle' event was accepted with emit.sh's SCHEMA_WARN that the type is deprecated; it was not re-sent. The repair round's first discovery event was sent with --plg-conf 8 (meant 80; emit.sh warned that a confidence below 60 needs a breaks-down clause) and said 66 cited declarations; the next pattern event states both corrections (69 declarations).",
 ],
 'uncertainty': [
  'Analogy fidelity scores (74-80/100) are editorial judgements.',
  "Whether 'octonion automorphism group' should route to g2 is a choice: in PhysProof that group is G₂ by definition, but in a general text 'the automorphism group of an octonion algebra' can mean a split form. The entry's definition covers the split and complex forms in one sentence.",
  "'compact G2' / 'compact G₂' assume the reader means the compact real form; this matches every corpus occurrence found (3 files).",
  'The definition paragraphs state textbook facts (simple connectivity, dimension 14, rank 2, trivial center, the SO(3) double cover, Frobenius and Hurwitz) from the fetched sources; they are labelled as the general concept and kept apart from the scope paragraphs.',
  "'A concrete fibre for the fibre-bundle modules' paraphrases QuaternionSphere.lean's header ('a concrete manifold for unitary quaternion fibres'); the bundle modules that use it were read by header only.",
 ],
 'events_emitted': 14,
 'events_note': '11 in the first round, 3 in the repair round (discovery, pattern, explain at depth 1).',
}
receipt['files'] = [{'path': p, 'sha256': sha(p), 'lines': lines(p)} for p in files]
(W / D / 'receipt.json').write_text(json.dumps(receipt, indent=1, ensure_ascii=False) + '\n')
print(json.dumps(receipt['summary'], ensure_ascii=False)[:1500])
