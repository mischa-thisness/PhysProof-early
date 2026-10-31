"""Reproduce the source-preservation census; does not run Lean."""
from pathlib import Path
import hashlib
import json
import re
import subprocess
import sys

sys.dont_write_bytecode = True
ROOT = Path(__file__).resolve().parents[2]
META = Path(__file__).resolve().parent
BASE = 'ec6d2f75f84faf9af6b1af5d4fb473c88abc5828'
PATH = 'PhysProof/Physics/QFT/Constructive/WilsonEvenTorusReflection.lean'
sys.path.insert(0, str(ROOT / 'scripts'))
from _lean_comments import strip_comments_and_strings
from _lean_decl_re import decl_re


def census(text):
    code = strip_comments_and_strings(text)
    matches = list(decl_re(multiline=True).finditer(code))
    headers, definitions = [], {}
    for i, match in enumerate(matches):
        stop = matches[i + 1].start() if i + 1 < len(matches) else len(code)
        segment = code[match.start():stop]
        header = segment.split(':=', 1)[0].split('\n  |', 1)[0].split(' where', 1)[0]
        headers.append((match['kind'], match['name'], ' '.join(header.split())))
        if match['kind'] not in ('theorem', 'lemma'):
            definitions[match['name']] = ' '.join(segment.split())
    return {
        'headers': headers, 'definitions': definitions,
        'guards': re.findall(r'^\s*(assert_(?:pure_kernel|no_sorry)[^\n]*)', code, re.M),
        'options': re.findall(r'^\s*(set_option[^\n]*)', code, re.M),
        'tokens': {t: len(re.findall(r'\b' + t + r'\b', code))
                   for t in ('sorry', 'admit', 'axiom', 'native_decide', 'unsafe')},
    }


old = subprocess.check_output(['git', 'show', BASE + ':' + PATH], cwd=ROOT).decode()
new = (ROOT / PATH).read_text()
expected = old
transforms = [
    ('continuous_finset_sum', 'continuous_finsetSum', 2),
    ('      · simpa only [if_neg h] using (measurable_id : Measurable (id : GaugeGroup N → _))',
     '      · simp only [if_neg h]\n        change Measurable (id : GaugeGroup N → _)\n        exact measurable_id', 2),
    ('      · simpa only [if_neg h] using MeasurePreserving.id (suHaar N)',
     '      · simp only [if_neg h]\n        change MeasurePreserving (id : GaugeGroup N → _) (suHaar N) (suHaar N)\n        exact MeasurePreserving.id (suHaar N)', 1),
    ('simpa only [← hid] using hpos', 'simpa only [← hid, glueEven, μ, η] using hpos', 1),
    ('simp only [Real.norm_eq_abs, abs_mul]',
     'simp only [Pi.mul_apply, Function.comp_apply, Real.norm_eq_abs, abs_mul]', 1),
]
for before, after, count in transforms:
    assert expected.count(before) == count
    expected = expected.replace(before, after)
assert expected == new
a, b = census(old), census(new)
for key in ('headers', 'guards', 'options', 'tokens'):
    assert a[key] == b[key], key
assert a['definitions'].keys() == b['definitions'].keys()
changed = [k for k in a['definitions'] if a['definitions'][k] != b['definitions'][k]]
assert changed == ['orientEquiv_even'], changed
receipt = {
    'base': BASE, 'path': PATH, 'source_sha256': hashlib.sha256(new.encode()).hexdigest(),
    'exact_whole_file_transform_verified': True,
    'declaration_headers_preserved': len(a['headers']),
    'non_theorem_declaration_segments': len(a['definitions']),
    'changed_non_theorem_segments': changed,
    'unchanged_non_theorem_segments': len(a['definitions']) - 1,
    'guards_preserved': len(a['guards']), 'options_preserved': a['options'],
    'trust_tokens_baseline_and_final': a['tokens'],
    'manual_review': [
        'Two calls use the renamed continuous_finsetSum; boundary/positive action data unchanged.',
        'orientEquiv_even changes only proposition-valued measurable_toFun/measurable_invFun proof fields. Its toFun, invFun, inverse proofs, orient function and all underlying measurable/configuration spaces remain byte-identical. Explicit change presents the same identity function to measurable_id.',
        'measurePreserving_splitConfig_even similarly presents the existing identity map explicitly before using the same MeasurePreserving.id theorem. Product Haar laws and orientation map unchanged.',
        'scalar_reflection_positive_even unfolds existing glueEven and proof-local μ and η when matching hpos. The positivity argument, all dimensions and positive half-periods, coupling quantifier over all real β, bounded measurability hypothesis and closed-half support assumption remain unchanged.',
        'integrable_reflected_pairing_even unfolds pointwise multiplication and composition before the original absolute-value estimate. The integral, normalized Gibbs law, bound and measurability assumptions remain unchanged.',
        'No added admissions, axioms, options, noncomputable annotations, imports or weakened guards. All original authored scope prose and examples are byte-identical.',
    ],
    'limitations': [
        'Named source census and exact edit reconstruction supplement manual review; Lean target build is recorded separately.',
        'No full-project build or independent kernel replay claimed.',
    ],
}
(META / 'source-preservation.json').write_text(json.dumps(receipt, indent=2) + '\n')
print(json.dumps({k: receipt[k] for k in ('source_sha256', 'declaration_headers_preserved', 'guards_preserved')}))
