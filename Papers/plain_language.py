"""Validated editorial explanations shared by the two October reading editions.

The manuscript remains the scientific source. Exact heading coverage prevents a
new or renamed section from silently inheriting the wrong explanation.
"""
import html
import json
from pathlib import Path
import re
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'scripts'))
from plg_lib import CONFIDENCE_BANDS, confidence_badge_html, validate_plg


def load_sections(directory):
    source = (directory / 'paper.md').read_text()
    headings = re.findall(r'^(#{2,3}) (.+)$', source, re.M)
    data = json.loads((directory / 'plain-language.json').read_text())
    if data.get('schema_version') != 1:
        raise ValueError('Unsupported plain-language schema')
    entries = data.get('sections', [])
    if [item.get('heading') for item in entries] != [label for _, label in headings]:
        raise ValueError('Plain-language sections must match every manuscript h2/h3 in order')
    for item in entries:
        for key in ('heading', 'text', 'justification', 'breaks'):
            if not isinstance(item.get(key), str) or not item[key].strip():
                raise ValueError(f'Missing plain-language {key}: {item.get("heading")}')
        if type(item.get('confidence')) is not int:
            raise ValueError('Analogy confidence must be an integer')
        ok, reasons = validate_plg(item)
        if not ok:
            raise ValueError(f'{item["heading"]}: {reasons}')
    return entries


def attach_explanations(rendered, entries):
    by_heading = {item['heading']: item for item in entries}
    seen = []

    def insert(match):
        label = html.unescape(re.sub(r'<[^>]+>', '', match['label']))
        if label not in by_heading:
            return match[0]  # Authored figure headings are not manuscript sections.
        if label in seen:
            raise ValueError(f'Duplicate rendered manuscript heading: {label}')
        seen.append(label)
        entry = by_heading[label]
        anchor = html.escape(match['anchor'], quote=True)
        paragraphs = ''.join('<p>' + html.escape(p) + '</p>'
                             for p in entry['text'].split('\n\n'))
        badge = confidence_badge_html(entry['confidence'], entry['breaks'])
        return (match[0] + '\n<details class="pp-plg" data-section="' + anchor + '" open>'
                '<summary><span>In plain language</span><span class="pp-plg-rating">'
                'Analogy confidence: ' + badge + '</span></summary>'
                '<div class="pp-plg-body">' + paragraphs +
                '<p class="pp-plg-reason"><strong>Why this rating:</strong> ' +
                html.escape(entry['justification']) + '</p>'
                '<p class="pp-plg-limit"><strong>Where the analogy stops:</strong> ' +
                html.escape(entry['breaks']) + '</p></div></details>')

    result = re.sub(r'<h[23] id="(?P<anchor>[^"]+)">(?P<label>.*?)</h[23]>',
                    insert, rendered, flags=re.S)
    if seen != [entry['heading'] for entry in entries]:
        raise ValueError('Rendered plain-language coverage differs from the manuscript')
    return result


def reader_intro(count, slug):
    bands = '; '.join(f'{lo}–{hi}: {label}' for lo, hi, _, label, _ in reversed(CONFIDENCE_BANDS))
    return ('<aside class="pp-plg-guide" aria-label="About the plain-language explanations">'
            '<p><strong>A plain-language guide to every section.</strong> '
            f'The {count} explanations below use everyday comparisons to introduce the argument. '
            'Each gives an analogy confidence score, a reason, and a limit.</p>'
            '<p><strong>What confidence means:</strong> an editorial judgment of how faithfully '
            'the comparison preserves the section’s reasoning. It is not a measured probability, '
            'a rating of the proof, or a claim that the science is established. Small differences '
            'between scores should not be read as precise measurements.</p>'
            '<p class="pp-plg-scale">' + html.escape(bands) + '.</p>'
            '<div class="pp-plg-tools"><span class="pp-plg-buttons" hidden>'
            '<button type="button" data-plg-open="true">Expand explanations</button>'
            '<button type="button" data-plg-open="false">Collapse explanations</button></span>'
            '<a href="/' + html.escape(slug, quote=True) + '/plain-language.md" download>'
            'Download the plain-language guide</a></div></aside>')


def markdown_guide(directory, entries):
    source = (directory / 'paper.md').read_text()
    title = re.search(r'^# (.+)$', source, re.M)[1]
    levels = dict((label, marks) for marks, label in re.findall(r'^(#{2,3}) (.+)$', source, re.M))
    output = ['# ' + title + ' — In plain language',
              'Editorial companion to the [full paper](https://physproof.thisness.us/' + directory.name + ').',
              'Confidence rates the fidelity of each analogy, not the truth of the science or '
              'the probability that a claim is correct. These are editorial judgments, not calibrated '
              'measurements; small score differences do not imply measured precision.',
              '**Scale:** ' + '; '.join(f'{lo}–{hi}: {label}' for lo, hi, _, label, _ in reversed(CONFIDENCE_BANDS)) + '.']
    for entry in entries:
        output.extend([levels[entry['heading']] + ' ' + entry['heading'], entry['text'],
                       '**Analogy confidence: ' + str(entry['confidence']) + '/100.**',
                       '**Why this rating:** ' + entry['justification'],
                       '**Where the analogy stops:** ' + entry['breaks']])
    return '\n\n'.join(output) + '\n'


def assets():
    return ((HERE / 'plain-language.css').read_text(),
            (HERE / 'plain-language.js').read_text())
