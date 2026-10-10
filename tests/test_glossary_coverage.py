"""Regression checks for real glossary failure classes and future-source discovery."""
import copy
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

SPEC = importlib.util.spec_from_file_location('glossary_coverage', Path(__file__).resolve().parents[1] / 'scripts/check-glossary-coverage.py')
cov = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(cov)


class CoverageTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        (self.root / 'source.md').write_text('source')
        self.entry = {'id': 'mass-gap', 'title': 'mass gap', 'category': {'id': 'sec-physics', 'title': 'Physics'},
                      'aliases': ['gap'], 'match_terms': ['mass gap', 'mass-gap'],
                      'html': '<p class="entry-definition">An interval without spectral values.</p>',
                      'review': {'date': '2026-10-10', 'source_revision': '1234567', 'source': 'source.md'}}

    def tearDown(self):
        self.tmp.cleanup()

    def codes(self, entries):
        return {e['code'] for e in cov.audit_entries(entries, self.root)['errors']}

    def test_valid_source_review_and_definition(self):
        self.assertEqual(self.codes([self.entry]), set())

    def test_duplicate_id_is_not_hidden_by_set_conversion(self):
        self.assertIn('duplicate-id', self.codes([self.entry, copy.deepcopy(self.entry)]))

    def test_empty_definition(self):
        self.entry['html'] = '<p class="entry-definition"> </p>'
        self.assertIn('definition-count', self.codes([self.entry]))

    def test_nested_paragraph_cannot_be_a_valid_definition(self):
        self.entry['html'] = '<p class="entry-definition"><p>A definition.</p></p>'
        self.assertIn('definition-markup', self.codes([self.entry]))

    def test_duplicate_definition(self):
        self.entry['html'] *= 2
        self.assertIn('definition-count', self.codes([self.entry]))

    def test_broken_cross_reference(self):
        self.entry['html'] += '<a href="#missing">missing</a><a href="/glossary#absent">absent</a>'
        self.assertIn('broken-cross-reference', self.codes([self.entry]))

    def test_known_category_hash_routes_are_allowed(self):
        self.entry['html'] += '<a href="#sec-physics">Physics</a>'
        self.assertNotIn('broken-cross-reference', self.codes([self.entry]))

    def test_unicode_dash_collision(self):
        other = copy.deepcopy(self.entry)
        other.update(id='different', title='different', match_terms=['mass–gap'])
        self.assertIn('ambiguous-match-term', self.codes([self.entry, other]))

    def test_search_alias_collision_does_not_drive_tooltips(self):
        other = copy.deepcopy(self.entry)
        other.update(id='different', title='different', match_terms=['different'])
        self.assertNotIn('ambiguous-match-term', self.codes([self.entry, other]))

    def test_optional_code_terms_are_validated(self):
        self.entry['code_terms'] = ['sorry', 'rw']
        result = cov.audit_entries([self.entry], self.root)
        self.assertEqual(result['errors'], [])
        self.assertEqual(result['code_terms'], 2)
        self.assertEqual(result['match_terms'], 2)
        for invalid in [None, 'sorry', [''], [None]]:
            with self.subTest(invalid=invalid):
                self.entry['code_terms'] = invalid
                self.assertIn('invalid-code_terms', self.codes([self.entry]))

    def test_code_term_collision_with_prose_is_rejected(self):
        other = copy.deepcopy(self.entry)
        other.update(id='different', title='different', match_terms=['different'], code_terms=['mass–gap'])
        self.assertIn('ambiguous-match-term', self.codes([self.entry, other]))

    def test_code_term_collision_with_other_code_term_is_rejected(self):
        self.entry['code_terms'] = ['sorry']
        other = copy.deepcopy(self.entry)
        other.update(id='different', title='different', match_terms=['different'], code_terms=['SORRY'])
        self.assertIn('ambiguous-match-term', self.codes([self.entry, other]))

    def test_same_entry_code_and_prose_forms_are_allowed(self):
        self.entry['code_terms'] = ['mass–gap']
        self.assertNotIn('ambiguous-match-term', self.codes([self.entry]))

    def test_short_generic_match_rejected_but_explicit_acronym_allowed(self):
        self.entry['match_terms'] = ['a', 'BF', '1σ']
        errors = cov.audit_entries([self.entry], self.root)['errors']
        self.assertEqual([e['detail'] for e in errors if e['code'] == 'short-match-term'], ['a'])

    def test_missing_review_source(self):
        self.entry['review']['source'] = 'missing.lean'
        self.assertIn('missing-review-source', self.codes([self.entry]))

    def test_review_source_cannot_escape_repository(self):
        self.entry['review']['source'] = '../outside.md'
        self.assertIn('missing-review-source', self.codes([self.entry]))

    def test_null_review_remains_visible(self):
        self.entry['review'] = None
        result = cov.audit_entries([self.entry], self.root)
        self.assertEqual(result['unreviewed_entries'], ['mass-gap'])
        self.assertEqual(result['warnings'][0]['code'], 'pending-source-verification')

    def test_editorial_review_does_not_become_source_verification(self):
        self.entry['review'] = None
        self.entry['editorial_review'] = {'date': '2026-10-10', 'scope': 'Full-body wording screen'}
        self.entry['source_references'] = ['source.md']
        result = cov.audit_entries([self.entry], self.root)
        self.assertEqual(result['errors'], [])
        self.assertEqual(result['editorial_reviewed_entries'], 1)
        self.assertEqual(result['reviewed_entries'], 0)
        self.assertEqual(result['pending_source_verification'], ['mass-gap'])

    def test_editorial_metadata_and_source_locators_are_validated(self):
        self.entry['editorial_review'] = {'date': 'yesterday', 'scope': ''}
        self.entry['source_references'] = ['missing.lean']
        self.assertTrue({'invalid-editorial-date', 'invalid-editorial-scope', 'missing-source-reference'} <= self.codes([self.entry]))
        self.assertEqual(cov.audit_entries([self.entry], self.root)['editorial_reviewed_entries'], 0)

    def test_invalid_source_review_never_counts_as_verified(self):
        self.entry['review']['source'] = 'missing.lean'
        result = cov.audit_entries([self.entry], self.root)
        self.assertEqual(result['reviewed_entries'], 0)
        self.assertEqual(result['pending_source_verification'], ['mass-gap'])

    def test_malformed_entry_fields_report_errors_without_crashing(self):
        self.entry['id'] = []
        self.entry['category']['id'] = []
        self.entry['review'] = 'invalid'
        result = cov.audit_entries([self.entry, None], self.root)
        self.assertTrue({'invalid-id', 'invalid-category', 'invalid-review', 'entry-type'} <= {e['code'] for e in result['errors']})
        self.assertEqual(result['reviewed_entries'], 0)

    def test_required_concepts_validated_not_just_paper_name(self):
        mapping = {'schema_version': 1, 'papers': {'source.md': {'terms': ['absent-concept'], 'scope': 'the central concept'}},
                   'source_domains': {}, 'documents': {}, 'module_inventory': []}
        inventory = {'papers': ['source.md'], 'domains': [], 'documents': [], 'modules': []}
        result = cov.audit_mapping(mapping, {'mass-gap'}, inventory, self.root)
        self.assertEqual(result['errors'][0]['code'], 'missing-required-concept')

    def test_new_sources_discovered_even_under_known_domains(self):
        for p in ['Papers/new-paper/index.html', 'PhysProof/Analysis/Old.lean', 'PhysProof/Analysis/New.lean',
                  'PhysProof/NewField/Intro.lean', 'docs/NEW-MANUAL.md', 'dashboard/src/assets/new-essay.js']:
            (self.root / p).parent.mkdir(parents=True, exist_ok=True)
            (self.root / p).write_text('')
        mapping = {'schema_version': 1, 'papers': {},
                   'source_domains': {'PhysProof/Analysis': {'terms': ['mass-gap'], 'scope': 'Analysis'}},
                   'documents': {}, 'module_inventory': ['PhysProof/Analysis/Old.lean']}
        result = cov.audit_mapping(mapping, {'mass-gap'}, cov.discover(self.root), self.root)
        self.assertIn('Papers/new-paper', result['new_papers'])
        self.assertIn('dashboard/src/assets/new-essay.js', result['new_papers'])
        self.assertIn('PhysProof/NewField', result['new_domains'])
        self.assertIn('PhysProof/Analysis/New.lean', result['new_modules'])
        self.assertIn('docs/NEW-MANUAL.md', result['new_documents'])
        self.assertTrue(any(e['code'] == 'unmapped-paper' for e in result['errors']))

    def test_generated_cache_directory_is_not_a_new_paper(self):
        for name in ['__pycache__', 'node_modules', '.cache', 'real-paper']:
            (self.root / 'Papers' / name).mkdir(parents=True)
        self.assertEqual(cov.discover(self.root)['papers'], ['Papers/real-paper'])

    def test_corpus_receipt_reports_mentions_without_claiming_semantics(self):
        (self.root / 'JOURNAL').mkdir()
        (self.root / 'JOURNAL/session-1.md').write_text('A mass gap.\n```\nmass gap\n```\n<script>mass gap</script>')
        result = cov.corpus_report([self.entry], self.root)
        self.assertEqual(result['term_occurrences'], {'mass-gap': 1})
        self.assertEqual(result['file_count'], 1)
        self.assertEqual(len(result['files'][0]['sha256']), 64)

    def test_corpus_trie_preserves_longest_complete_term(self):
        pattern = cov.term_pattern(['mass', 'mass gap', 'gap', 'graph'])
        self.assertEqual([m[0] for m in pattern.finditer('mass gap, mass, graph; mass gaps')], ['mass gap', 'mass', 'graph', 'mass'])

    def test_long_uppercase_technical_terms_do_not_match_ordinary_words(self):
        (self.root / 'JOURNAL').mkdir()
        (self.root / 'JOURNAL/session-1.md').write_text('AWARENESS differs from ordinary awareness.')
        self.entry.update(id='awareness', match_terms=['AWARENESS'])
        self.assertEqual(cov.corpus_report([self.entry], self.root)['term_occurrences'], {'awareness': 1})

    def test_legacy_changelog_multisession(self):
        self.assertEqual(cov.latest_changelog_session('<span class="cl-tag">Sessions 272 / 276 / 280</span>'), 280)


if __name__ == '__main__':
    unittest.main()
