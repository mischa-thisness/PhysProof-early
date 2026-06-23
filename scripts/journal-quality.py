#!/usr/bin/env python3
"""
journal-quality.py — Score journal quality on multiple dimensions.

Distinguishes rich manual journals (session-181: 19KB, genuine analysis)
from auto-generated stubs (session-187: 3.4KB, placeholder text).

Dimensions:
  - Content density: bytes per section excluding markdown formatting
  - Specificity: ratio of backtick-quoted identifiers to total words
  - Strategy depth: strategy descriptions >50 chars
  - Literature fill: non-placeholder content
  - Calibration data: "rated X, actually Y" patterns
  - Originality: % content NOT matching template placeholders

Usage:
  python3 scripts/journal-quality.py JOURNAL/session-189.md      # score one
  python3 scripts/journal-quality.py --all                       # score all
  python3 scripts/journal-quality.py --summary                   # one-line latest
  python3 scripts/journal-quality.py --top 10                    # top 10 exemplars
  python3 scripts/journal-quality.py --json JOURNAL/session-189.md
"""

import argparse
import glob
import json
import os
import re
import sys
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent

sys.path.insert(0, str(Path(__file__).resolve().parent))
try:
    import plg_lib
except ImportError:
    plg_lib = None

# Template placeholder patterns (from session_helpers.py + TEMPLATE.md)
PLACEHOLDER_PATTERNS = [
    r'\(Edit with',
    r'\(auto-generated',
    r'\(Partial progress with SPECIFIC',
    r'\(Approaches that succeeded',
    r'\(Name the pattern',
    r'\(Expected vs actual',
    r'\(Citations for each',
    r'\(What did formalization reveal',
    r'\(How does today.s work pull',
    r'\(Concrete next steps',
    r'\(How did last session',
    r'\(Format:.*DIFFICULTY',
    r'\(Things you noticed',
    r'\(One paragraph',
    r'\(N/M targets proved',
    r'Run `make integrity`',
    r'no literature search performed',
    r'no calibration data',
    r'no formalization insights recorded',
    r'no successful strategies recorded',
    r'no new patterns this session',
    r'no progress toward mass gap',
]

# Required coverage slots. Each slot is a list of acceptable header
# substrings; a slot counts as satisfied when ANY of its substrings appears
# in some `##` header. 'What we proved' and 'What we advanced' share ONE slot
# (de-gaming, plan D): a session that only advanced work without closing a new
# proof should not be pushed to invent a "proved" section to score — counting
# the pair once removes that artificial pressure against the honest floor.
REQUIRED_SLOTS = [
    ['Goal'],
    ['What we proved', 'What we advanced'],
    ['What worked'],
    ['Proof patterns'],
    ['Difficulty calibration'],
    ['Literature'],
    ['Formalization insights'],
    ['In plain language'],
    ['How this connects'],
    ['What should happen next'],
    ['Sorry status changes'],
    ['Session audit'],
]

# Back-compat alias for any external reference (first substring per slot).
REQUIRED_SECTIONS = [slot[0] for slot in REQUIRED_SLOTS]

# Human-readable label per slot for the --diagnose "missing headers" hint.
SLOT_LABELS = {
    'What we proved': 'What we proved / What we advanced',
    'Proof patterns': 'Proof patterns discovered',
    'How this connects': 'How this connects to the mass gap',
}


def _session_key(p):
    """Numeric sort key for session-NNN.md paths.

    Lexicographic sort breaks at session 1000 ('session-1000.md' sorts
    before 'session-613.md'), so 'latest journal' selection must sort by
    the embedded session number.
    """
    m = re.search(r'session-(\d+)', p.name)
    return (int(m.group(1)) if m else -1, p.name)


def extract_sections(content):
    """Extract sections from journal markdown."""
    sections = {}
    current_heading = None
    current_lines = []

    for line in content.split('\n'):
        heading_match = re.match(r'^##\s+(.+)', line)
        if heading_match:
            if current_heading is not None:
                sections[current_heading] = '\n'.join(current_lines).strip()
            current_heading = heading_match.group(1).strip()
            current_lines = []
        elif current_heading is not None:
            current_lines.append(line)

    if current_heading is not None:
        sections[current_heading] = '\n'.join(current_lines).strip()

    return sections


def score_journal(filepath):
    """Score a journal file on quality dimensions. Returns dict with scores.

    Special-case (Bug B+C fix, journal audit 2026-05-26): journals carrying
    the corrupt-stub banner (`**Corrupt auto-generated stub.**`) or the
    missing-journal placeholder banner (`**Missing journal placeholder.**`)
    are marked-as-corrupt and skip normal scoring. Same convention as the
    session-007 phantom-stub banner already in tree. This prevents the
    21 annotated stubs from dragging the per-session quality average down
    and prevents the dashboard from re-firing JOURNAL BELOW STANDARD
    events that the now-fixed autogen would no longer recursively
    embed — but that other consumers might still react to."""
    content = Path(filepath).read_text(errors='replace')

    # Skip journals explicitly marked as corrupt or missing placeholders.
    # Mirrors the session-007 phantom-stub treatment (the corruption is
    # acknowledged in-file; no point scoring against the standard).
    skip_markers = (
        '**Corrupt auto-generated stub.**',
        '**Missing journal placeholder.**',
        '**Phantom-stub journal.**',
        '**Empty autopilot-cycle stub.**',
    )
    head = content[:2000]
    for marker in skip_markers:
        if marker in head:
            # Schema-compatible excluded result. Downstream consumers
            # check `excluded` and skip averages.
            return {
                'file': str(filepath),
                'total_bytes': len(content),
                'section_count': 0,
                'total_score': 0,
                'grade': 'EXCLUDED',
                'excluded': True,
                'marker': marker,
                'dimensions': {
                    'density': {'score': 0, 'max': 20, 'dense_sections': 0},
                    'specificity': {'score': 0, 'max': 15, 'backtick_pct': 0},
                    'strategy_depth': {'score': 0, 'max': 15, 'strategy_items': 0},
                    'literature': {'score': 0, 'max': 10},
                    'calibration': {'score': 0, 'max': 10},
                    'originality': {'score': 0, 'max': 15, 'placeholder_pct': 0},
                    'coverage': {'score': 0, 'max': 15,
                                 'sections_found': 0,
                                 'sections_required': len(REQUIRED_SLOTS),
                                 'missing': [SLOT_LABELS.get(s[0], s[0])
                                             for s in REQUIRED_SLOTS]},
                },
            }

    sections = extract_sections(content)
    total_bytes = len(content)

    # ── Dimension 1: Content density (0-20 pts) ──
    section_bytes = {}
    for name, text in sections.items():
        # Strip markdown formatting
        clean = re.sub(r'[#*`\-\[\]()]', '', text)
        clean = re.sub(r'\s+', ' ', clean).strip()
        section_bytes[name] = len(clean)

    # Sections with >100 bytes of content
    dense_sections = sum(1 for b in section_bytes.values() if b > 100)
    density_score = min(20, int(20 * dense_sections / 10))

    # ── Dimension 2: Specificity (0-15 pts) ──
    # Ratio of backtick-quoted identifiers to total words
    backtick_count = len(re.findall(r'`[^`]+`', content))
    word_count = len(content.split())
    specificity = backtick_count / word_count if word_count > 0 else 0
    # Target: ~5% backtick density = very specific
    specificity_score = min(15, int(15 * specificity / 0.05))

    # ── Dimension 3: Strategy depth (0-15 pts) ──
    # Strategy descriptions >50 chars in analysis sections.
    # Each section counts at most ONCE: the old list carried both
    # 'Proof patterns discovered' and 'Proof patterns', and the
    # substring matcher counted every bullet under that one header
    # twice — inflating the dimension (3 bullets maxed the 5-bullet
    # cap), which let the honest ≥95 floor pass on journals that fell
    # short. 'Proof patterns' alone matches the longer header too.
    strategy_sections = ['What worked', 'Proof patterns', 'What we proved']
    strategy_count = 0
    for name, text in sections.items():
        if not any(s.lower() in name.lower() for s in strategy_sections):
            continue
        # Count substantive bullet points
        for line in text.split('\n'):
            line = line.strip()
            if line.startswith('-') and len(line) > 60:
                strategy_count += 1
    strategy_score = min(15, int(15 * strategy_count / 5))

    # ── Dimension 4: Literature fill (0-10 pts) ──
    lit_score = 0
    for name, text in sections.items():
        if 'literature' in name.lower():
            is_placeholder = any(re.search(p, text, re.IGNORECASE) for p in PLACEHOLDER_PATTERNS)
            if not is_placeholder and len(text) > 50:
                # Has actual literature content
                has_citation = bool(re.search(r'\d{4}|DOI|arxiv|ISBN|http', text, re.IGNORECASE))
                lit_score = 10 if has_citation else 5
            break

    # ── Dimension 5: Calibration data (0-10 pts) ──
    # De-gamed (plan D): the old third branch `[→→]\s*\w+` matched ANY
    # "→ word", so sprinkling arrows scored points with no real calibration.
    # A pattern now requires a genuine predicted-vs-actual comparison: either a
    # verb form ("rated/predicted/expected X ... actual...") or a difficulty
    # token connected by an arrow to another difficulty token
    # ("MEDIUM → HARD", "EASY -> actually HARD"). The verb form still matches
    # every honest `rated X, actually Y` bullet (no exemplar regresses).
    _DIFF = (r'(?:trivial|easy|medium|hard|very[\s-]*hard|stuck|false|'
             r'placeholder|impossible|unknown)')
    cal_re = (r'(?:rated|predicted|expected)\s+\w+.*actual'
              r'|' + _DIFF + r'\b.*?(?:→|-+>)\s*(?:actually\s+)?' + _DIFF)
    cal_score = 0
    for name, text in sections.items():
        if 'calibration' in name.lower() or 'difficulty' in name.lower():
            cal_patterns = re.findall(cal_re, text, re.IGNORECASE)
            if cal_patterns:
                cal_score = min(10, len(cal_patterns) * 3)
            break

    # ── Dimension 6: Originality (0-15 pts) ──
    placeholder_hits = 0
    total_sections_checked = 0
    for name, text in sections.items():
        if not text:
            continue
        total_sections_checked += 1
        for pat in PLACEHOLDER_PATTERNS:
            if re.search(pat, text, re.IGNORECASE):
                placeholder_hits += 1
                break

    if total_sections_checked > 0:
        originality = 1.0 - (placeholder_hits / total_sections_checked)
    else:
        originality = 0
    originality_score = int(15 * originality)

    # ── Dimension 7: Section coverage (0-15 pts) ──
    # Slot-based: a slot is satisfied if ANY of its acceptable substrings
    # appears in some header. Missing slots are recorded for --diagnose.
    found_sections = 0
    missing_slots = []
    for slot in REQUIRED_SLOTS:
        satisfied = any(
            sub.lower() in name.lower()
            for sub in slot
            for name in sections
        )
        if satisfied:
            found_sections += 1
        else:
            missing_slots.append(SLOT_LABELS.get(slot[0], slot[0]))
    coverage_score = min(15, int(15 * found_sections / len(REQUIRED_SLOTS)))

    # ── Total ──
    total_score = (density_score + specificity_score + strategy_score +
                   lit_score + cal_score + originality_score + coverage_score)

    if total_score >= 75:
        grade = 'EXCELLENT'
    elif total_score >= 55:
        grade = 'GOOD'
    elif total_score >= 40:
        grade = 'FAIR'
    elif total_score >= 25:
        grade = 'STUB'
    else:
        grade = 'EMPTY'

    return {
        'file': str(filepath),
        'total_score': total_score,
        'grade': grade,
        'total_bytes': total_bytes,
        'section_count': len(sections),
        'dimensions': {
            'density': {'score': density_score, 'max': 20, 'dense_sections': dense_sections},
            'specificity': {'score': specificity_score, 'max': 15, 'backtick_pct': round(specificity * 100, 1)},
            'strategy_depth': {'score': strategy_score, 'max': 15, 'strategy_items': strategy_count},
            'literature': {'score': lit_score, 'max': 10},
            'calibration': {'score': cal_score, 'max': 10},
            'originality': {'score': originality_score, 'max': 15, 'placeholder_pct': round((1 - originality) * 100, 1)},
            'coverage': {'score': coverage_score, 'max': 15, 'sections_found': found_sections, 'sections_required': len(REQUIRED_SLOTS), 'missing': missing_slots},
        },
    }


def format_score(result):
    """Format a quality score for display."""
    r = result
    d = r['dimensions']
    lines = [
        f"  {Path(r['file']).name}: {r['total_score']}/100 ({r['grade']}) — {r['total_bytes']:,} bytes, {r['section_count']} sections",
        f"    density={d['density']['score']}/{d['density']['max']}  "
        f"specificity={d['specificity']['score']}/{d['specificity']['max']}  "
        f"strategy={d['strategy_depth']['score']}/{d['strategy_depth']['max']}  "
        f"lit={d['literature']['score']}/{d['literature']['max']}  "
        f"cal={d['calibration']['score']}/{d['calibration']['max']}  "
        f"orig={d['originality']['score']}/{d['originality']['max']}  "
        f"coverage={d['coverage']['score']}/{d['coverage']['max']}",
    ]
    if d['originality'].get('placeholder_pct', 0) > 30:
        lines.append(f"    WARNING: {d['originality']['placeholder_pct']:.0f}% of sections still have placeholder text")
    return '\n'.join(lines)


def diagnose(result):
    """Return a list of actionable gap+fix-hint strings, one per dimension
    below its max. Empty list means a perfect 100/100. Reuses the existing
    score_journal() dict — no new scoring logic."""
    if result.get('excluded'):
        return [f"EXCLUDED — banner-marked stub ({result.get('marker', '').strip('*')}); "
                f"not scored against the standard."]
    d = result['dimensions']
    gaps = []

    cov = d['coverage']
    if cov['score'] < cov['max']:
        missing = ', '.join(cov.get('missing', [])) or '(unknown)'
        gaps.append(f"coverage {cov['score']}/{cov['max']} "
                    f"({cov['sections_found']}/{cov['sections_required']} slots) "
                    f"→ add missing `##` headers: {missing}")

    cal = d['calibration']
    if cal['score'] < cal['max']:
        gaps.append(f"calibration {cal['score']}/{cal['max']} → write Difficulty "
                    f"calibration as `` - `decl`: rated X, actually Y — reason `` "
                    f"(~3 genuine entries; one per decl whose difficulty you predicted)")

    strat = d['strategy_depth']
    if strat['score'] < strat['max']:
        gaps.append(f"strategy {strat['score']}/{strat['max']} "
                    f"({strat['strategy_items']} bullets) → add `-` dash bullets "
                    f">60 chars in 'What worked' / 'Proof patterns discovered' / "
                    f"'What we proved' (need 5; numbered '1.' lists do not count)")

    lit = d['literature']
    if lit['score'] < lit['max']:
        if lit['score'] == 0:
            gaps.append(f"literature {lit['score']}/{lit['max']} → add a Literature "
                        f"section with ≥1 citation (a 4-digit year / DOI / arXiv / URL)")
        else:
            gaps.append(f"literature {lit['score']}/{lit['max']} → add a citation "
                        f"marker (year / DOI / arXiv / URL) to the Literature section")

    dens = d['density']
    if dens['score'] < dens['max']:
        gaps.append(f"density {dens['score']}/{dens['max']} "
                    f"({dens['dense_sections']} sections >100 bytes) → expand thin "
                    f"sections; 10 dense sections max the dimension")

    spec = d['specificity']
    if spec['score'] < spec['max']:
        gaps.append(f"specificity {spec['score']}/{spec['max']} "
                    f"({spec['backtick_pct']}% backtick) → quote more decl / lemma / "
                    f"tactic names in `backticks` (target ~5%)")

    orig = d['originality']
    if orig['score'] < orig['max']:
        gaps.append(f"originality {orig['score']}/{orig['max']} "
                    f"({orig['placeholder_pct']}% placeholder) → replace remaining "
                    f"template placeholder text with real session content")

    return gaps


def plg_check(filepath):
    """Validate the journal's '## In plain language' Plain-Language Gloss.

    Returns (ok: bool, reasons: list[str]). Uses the shared plg_lib rule so the
    confidence-presence requirement never drifts from the other surfaces. A
    missing section is its own reason (the required-slot coverage already flags
    absence; this also names it for --diagnose and the --plg-gate exit path).
    """
    if plg_lib is None:
        return True, []  # library unavailable — don't manufacture a failure
    content = Path(filepath).read_text(errors='replace')
    sections = extract_sections(content)
    body = None
    for head, txt in sections.items():
        if plg_lib.JOURNAL_HEADING.lower() in head.lower():
            body = txt
            break
    if body is None:
        return False, ["no '## In plain language' section"]
    plg = plg_lib.parse_journal_plg(body)
    return plg_lib.validate_plg(plg)


def format_diagnosis(result):
    """Format the --diagnose output for a single journal."""
    name = Path(result['file']).name
    ok_plg, plg_reasons = plg_check(result['file'])
    plg_line = None
    if not ok_plg:
        plg_line = "    • In plain language (PLG): " + "; ".join(plg_reasons)
    gaps = diagnose(result)
    if not gaps and plg_line is None:
        return f"  {name}: {result.get('total_score', 0)}/100 — clean, no gaps. ✓"
    n_issues = len(gaps) + (1 if plg_line else 0)
    lines = [f"  {name}: {result['total_score']}/100 ({result['grade']}) — "
             f"{n_issues} item(s) short of max:"]
    lines += [f"    • {g}" for g in gaps]
    if plg_line:
        lines.append(plg_line)
    return '\n'.join(lines)


def main():
    parser = argparse.ArgumentParser(description='Journal quality scorer')
    parser.add_argument('file', nargs='?', help='Journal file to score')
    parser.add_argument('--all', action='store_true', help='Score all journals')
    parser.add_argument('--summary', action='store_true', help='One-line latest journal')
    parser.add_argument('--top', type=int, default=0, help='Show top N exemplars')
    parser.add_argument('--json', action='store_true', help='JSON output')
    parser.add_argument('--diagnose', action='store_true',
                        help='Print actionable per-dimension gaps + fix hints')
    parser.add_argument('--plg-gate', action='store_true',
                        help='Exit 1 if the latest (or given) journal lacks a valid '
                             'Plain-Language Gloss. For make integrity / CI; the '
                             'autonomous close-out path stays warn-loud, not blocking.')
    parser.add_argument('--threshold', type=int, default=40, help='Warn below this score')
    args = parser.parse_args()

    journal_dir = PROJECT_ROOT / "JOURNAL"

    # --plg-gate: HARD gate for the integrity battery. Validates the In-plain-
    # language Plain-Language Gloss on the target journal (latest non-excluded
    # if no file given). Skips banner-marked corrupt/missing stubs.
    if args.plg_gate:
        if args.file:
            target = args.file
        else:
            journals = sorted(journal_dir.glob('session-*.md'), key=_session_key)
            target = None
            for j in reversed(journals):
                if not score_journal(j).get('excluded'):
                    target = str(j)
                    break
        if target is None:
            print("  PLG gate: no non-excluded journal to check")
            return
        ok, reasons = plg_check(target)
        if ok:
            print(f"  PLG gate: {Path(target).name} — valid Plain-Language Gloss ✓")
            return
        print(f"  PLG gate FAILED: {Path(target).name} — " + "; ".join(reasons))
        print("  Add/fix the '## In plain language' section "
              "(analogy + 'Analogy confidence: N/100'); see docs/PLAIN-LANGUAGE-PROTOCOL.md")
        sys.exit(1)

    # --diagnose: actionable gap report. With a file, diagnose that file;
    # without, diagnose the most-recent non-excluded journal.
    if args.diagnose:
        if args.file:
            print(format_diagnosis(score_journal(args.file)))
            return
        journals = sorted(journal_dir.glob('session-*.md'), key=_session_key)
        for j in reversed(journals):
            r = score_journal(j)
            if not r.get('excluded'):
                print(format_diagnosis(r))
                return
        print("  No non-excluded journals found")
        return

    if args.all or args.top > 0:
        journals = sorted(journal_dir.glob('session-*.md'), key=_session_key)
        results = []
        for j in journals:
            try:
                results.append(score_journal(j))
            except Exception as e:
                print(f"  Error scoring {j.name}: {e}", file=sys.stderr)

        # Filter out excluded (banner-marked corrupt / missing) journals
        # from the scoring pool. They are surfaced separately below.
        excluded = [r for r in results if r.get('excluded')]
        results = [r for r in results if not r.get('excluded')]

        if args.top > 0:
            results.sort(key=lambda r: -r['total_score'])
            results = results[:args.top]
            print(f"  Top {args.top} journal exemplars:")
            print(f"  {'='*60}")
            for r in results:
                print(format_score(r))
        elif args.json:
            json.dump(results, sys.stdout, indent=2)
            print()
        else:
            for r in results:
                print(format_score(r))
            # Summary stats
            scores = [r['total_score'] for r in results]
            if scores:
                avg = sum(scores) / len(scores)
                below = sum(1 for s in scores if s < args.threshold)
                print(f"\n  Average: {avg:.0f}/100 | Below {args.threshold}: {below}/{len(scores)}")
            if excluded:
                print(f"  Excluded (banner-marked corrupt/missing stubs): "
                      f"{len(excluded)} journals — see "
                      f"META/journal-audit-2026-05-26.md")
        return

    if args.summary:
        journals = sorted(journal_dir.glob('session-*.md'), key=_session_key)
        if journals:
            # Walk back from the newest to find the most-recent NON-EXCLUDED
            # journal — banner-marked stubs would otherwise dominate the
            # summary line and trigger spurious BELOW STANDARD emissions.
            result = None
            for j in reversed(journals):
                r = score_journal(j)
                if not r.get('excluded'):
                    result = r
                    break
            if result is None:
                print("  Journal quality: all recent journals are banner-marked "
                      "(corrupt/missing) — see META/journal-audit-2026-05-26.md")
            else:
                r = result
                print(f"  Journal quality: {r['total_score']}/100 ({r['grade']}) — {Path(r['file']).name}")
        else:
            print("  No journals found")
        return

    if args.file:
        result = score_journal(args.file)
        if args.json:
            json.dump(result, sys.stdout, indent=2)
            print()
        elif result.get('excluded'):
            print(f"  {Path(result['file']).name}: EXCLUDED — "
                  f"banner-marked stub ({result.get('marker', '').strip('*')}). "
                  f"Not scored against quality standard.")
        else:
            print(format_score(result))
            if result['total_score'] < args.threshold:
                print(f"\n  BELOW THRESHOLD ({args.threshold}): Consider enriching this journal")
        return

    parser.print_help()


if __name__ == '__main__':
    main()
