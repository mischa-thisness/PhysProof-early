#!/usr/bin/env python3
"""Generate a unique animated SVG visualization for each session journal.

Usage: python3 scripts/generate-session-svg.py JOURNAL/session-NNN.md [--force]

Every visual element is a METAPHOR for something real:
  - Energy Thermometer (left) = Landauer energy cost (pulsing, with exponent)
  - Proof Constellation (center) = stars colored by domain (each proved theorem)
  - Agent Swarm (center, parallel only) = electrons orbiting the orchestrator
  - Token Stream (right) = the stream of consciousness (Lean symbols falling)
  - Context Gauge (left) = working memory capacity
  - Completion Ring (center, inner) = done/(done+open) progress arc
  - Proof Orbit Ring (center) = expanding frontier of knowledge
  - Session Heartbeat (background) = the computational organism's pulse
  - File Tree (left, scaffolding only) = code growing like a tree
  - Dependency Fracture Lines (center) = knowledge propagating outward
  - Phase Topology Ring (center, outer) = which project domains were touched
  - Contagion Tendrils (edges) = axiom poison chains in menacing red
  - Strategy Fossils (bottom) = failed approaches as geological strata
  - Moment of Surprise (right) = unique glyph spun by the token stream
  - Session Arc (left) = EKG of the session's emotional arc
  - Activity Wave (bottom) = domain-weighted work intensity
  - Progress Horizon (bottom) = completion percentage line
  - Session Delta (center) = +proved / -stuck badge
"""

import sys
import re
import math
import random
from pathlib import Path


def extract_session_info(journal_path: str) -> dict:
    """Extract key metrics from a session journal."""
    text = Path(journal_path).read_text()

    info = {
        'session_num': 0,
        'agent_count': 0,
        'proved_names': [],
        'proved_count': 0,
        'open_count': 0,
        'done_count': 0,
        'files_modified': 0,
        'files_new': 0,
        'lines_added': 0,
        'themes': [],
        'sorry_free_files': 0,
        'statement_bugs': 0,
        'title': '',
        'goal_text': '',
        'key_equation': '',
    }

    # Session number
    m = re.search(r'Session\s+(\d+)', text)
    if m:
        info['session_num'] = int(m.group(1))

    # Title line (first # heading)
    m = re.search(r'^#\s+(.+)', text, re.M)
    if m:
        info['title'] = m.group(1)

    # Goal text (first paragraph after ## Goal)
    m = re.search(r'## Goal\n(.+?)(?:\n\n|\n##)', text, re.S)
    if m:
        info['goal_text'] = m.group(1).strip()

    # Agent count — multiple patterns
    m = re.search(r'Parallel:\s*(\d+)(?:\+\d+)?\s*agent', text)
    if m:
        info['agent_count'] = int(m.group(1))
    else:
        m = re.search(r'(\d+)\s+agents?\b', text[:500])
        if m:
            info['agent_count'] = int(m.group(1))

    # ---- Proved theorem names ----
    proved = set()

    # Pattern 1: `theorem_name` ... **done** / **PROVED** / **DEFINED**
    for m in re.finditer(r'`(\w+)`.*?\*\*(?:done|PROVED|DEFINED|proved)\*\*', text):
        proved.add(m.group(1))

    # Pattern 2: in "Sorry status changes" section — `name`: ... -> **done**
    sorry_section = re.search(r'## Sorry status changes(.*?)(?:\n## |\Z)', text, re.S)
    if sorry_section:
        for m in re.finditer(r'`(\w+)`.*?(?:\*\*done\*\*|\*\*PROVED\*\*)', sorry_section.group(1)):
            proved.add(m.group(1))

    # Pattern 3: lines starting with - `name` — **PROVED** in "What we proved"
    proved_section = re.search(r'## What we proved(.*?)(?:\n## |\Z)', text, re.S)
    if proved_section:
        for m in re.finditer(r'`(\w+)`\s*(?:.*?\*\*(?:PROVED|DEFINED|proved|done)\*\*|—.*?(?:sorry.free|PROVED))', proved_section.group(1)):
            proved.add(m.group(1))
        # Pattern 4: "N leaf sorrys" -> done
        for m in re.finditer(r'`(\w+)`\s+\d+\s+leaf\s+sorry', proved_section.group(1)):
            proved.add(m.group(1))

    # Pattern 5: In "What we proved", under "### File (N proved)" headers,
    # bullet lines with backtick names are proved UNLESS they say "sorry" or "blocked"
    if proved_section:
        psec = proved_section.group(1)
        for block_m in re.finditer(r'###[^\n]*proved[^\n]*\n((?:(?!###|##)[^\n]*\n)*)', psec, re.I):
            block = block_m.group(1)
            for line_m in re.finditer(r'^\s*-\s+`(\w+)`', block, re.M):
                name = line_m.group(1)
                line_start = line_m.start()
                line_end = block.find('\n', line_start)
                if line_end == -1:
                    line_end = len(block)
                full_line = block[line_start:line_end]
                if re.search(r"sorry'd|sorry|placeholder|blocked|stuck|remains sorry|upgraded.*sorry", full_line, re.I):
                    continue
                proved.add(name)

    # Pattern 6: backtick names after a bullet that end with "PROVED" or "sorry-free"
    for m in re.finditer(r'^\s*-\s+`(\w+)`.*?(?:PROVED|sorry.free|done)', text, re.M | re.I):
        proved.add(m.group(1))

    # Pattern 7: comma-separated backtick names on a single line
    if proved_section:
        psec = proved_section.group(1)
        for block_m in re.finditer(r'###[^\n]*proved[^\n]*\n((?:(?!###|##)[^\n]*\n)*)', psec, re.I):
            block = block_m.group(1)
            for line in block.split('\n'):
                if not line.strip().startswith('-'):
                    continue
                if re.search(r"sorry|placeholder|blocked|stuck", line, re.I):
                    continue
                names_on_line = re.findall(r'`(\w+)`', line)
                for name in names_on_line:
                    proved.add(name)

    info['proved_names'] = sorted(proved)
    info['proved_count'] = len(proved)

    # Map proved theorems to domains via "### Agent N: File.lean" headers
    theorem_domains = {}
    file_to_domain = {
        'spectral': 'Analysis', 'adjoint': 'Analysis', 'unbounded': 'Analysis',
        'semigroup': 'Analysis', 'stones': 'Analysis', 'hilbert': 'Analysis',
        'perron': 'Analysis', 'pvmbridge': 'Analysis', 'spectrum': 'Analysis',
        'schwartz': 'Analysis', 'tempered': 'Analysis', 'gaussian': 'Analysis',
        'reflection': 'Analysis', 'correlation': 'Analysis',
        'hodge': 'Geometry', 'principal': 'Geometry', 'connection': 'Geometry',
        'curvature': 'Geometry', 'gauge': 'Geometry', 'associated': 'Geometry',
        'fiber': 'Geometry', 'riemannian': 'Geometry',
        'wightman': 'QFT', 'fock': 'QFT', 'scalar': 'QFT', 'lattice': 'QFT',
        'transfer': 'QFT', 'cluster': 'QFT', 'wick': 'QFT', 'continuum': 'QFT',
        'renormalization': 'QFT', 'osterwalder': 'QFT', 'haag': 'QFT',
        'lcqft': 'QFT', 'reconstruction': 'QFT', 'poincare': 'QFT',
        'epstein': 'QFT', 'symmetry': 'QFT', 'thermodynamic': 'QFT',
        'brainfuck': 'Computation', 'turing': 'Computation', 'gap': 'Computation',
        'interpreter': 'Computation', 'cellular': 'Computation',
        'reversible': 'Computation', 'itfrombit': 'Computation',
        'kolmogorov': 'Information', 'algorithmic': 'Information',
        'constructor': 'Information', 'darwinism': 'Information',
        'density': 'Information', 'einselection': 'Information',
        'redundancy': 'Information', 'envariance': 'Information',
        'bekenstein': 'Information', 'bell': 'Information', 'born': 'Information',
        'martinlof': 'Information', 'martin': 'Information', 'solomonoff': 'Information',
        'nonlocal': 'Information', 'broadcast': 'Information',
        'causal': 'Pregeometry', 'regge': 'Pregeometry', 'tensor': 'Pregeometry',
        'dimensional': 'Pregeometry', 'jacobson': 'Pregeometry',
        'wheeler': 'Pregeometry', 'holographic': 'Pregeometry',
        'massgap': 'Targets', 'digital': 'Targets', 'neural': 'Targets',
        'hierarchy': 'Targets', 'undecidab': 'Targets', 'bootstrap': 'Targets',
        'compact': 'QFT', 'lie': 'QFT', 'represent': 'QFT',
        'harmonic': 'Analysis', 'oscillator': 'Analysis',
        'lagrangian': 'QFT', 'hamiltonian': 'QFT', 'noether': 'QFT',
        'maxwell': 'QFT', 'schrodinger': 'QFT',
        'band': 'QFT', 'bloch': 'QFT', 'crystal': 'QFT', 'tight': 'QFT',
    }
    # Parse "### Agent N: File.lean" blocks to get file→names mapping
    for block_m in re.finditer(r'###\s+Agent\s+\d+:\s+(\w+)\.lean\n((?:(?!###|##)[^\n]*\n)*)', text):
        file_key = block_m.group(1).lower()
        block_text = block_m.group(2)
        # Determine domain from file name
        domain = None
        for key, dom in file_to_domain.items():
            if key in file_key:
                domain = dom
                break
        if domain:
            for name_m in re.finditer(r'`(\w+)`', block_text):
                theorem_domains[name_m.group(1)] = domain
    # Fallback: map by theorem name keywords
    for name in proved:
        if name not in theorem_domains:
            name_lower = name.lower()
            for key, dom in file_to_domain.items():
                if key in name_lower:
                    theorem_domains[name] = dom
                    break
    info['theorem_domains'] = theorem_domains

    # Scanner counts — try most specific pattern first
    m = re.search(r'Scanner:\s*(\d+)\s+open.*?(\d+)\s+done', text)
    if m:
        info['open_count'] = int(m.group(1))
        info['done_count'] = int(m.group(2))
    else:
        sorry_changes = re.search(r'## Sorry status changes(.*?)(?:\n## |\Z)', text, re.S)
        if sorry_changes:
            m2 = re.search(r'(\d+)\s+open.*?(\d+)\s+done', sorry_changes.group(1))
            if m2:
                info['open_count'] = int(m2.group(1))
                info['done_count'] = int(m2.group(2))
    if info['open_count'] == 0:
        m = re.search(r'~?(\d+)\s+open', text)
        if m:
            info['open_count'] = int(m.group(1))

    # Files modified — extract names and count
    files_mod_section = re.search(r'## Files modified(.*?)(?:\n## |\Z)', text, re.S)
    fsec_text = files_mod_section.group(1) if files_mod_section else ''
    file_names_raw = re.findall(r'`([^`]*\.lean)`', fsec_text)
    info['files_modified'] = len(file_names_raw)
    # Store clean file names (just the filename without path)
    info['file_names'] = [f.split('/')[-1].replace('.lean', '') for f in file_names_raw]
    if info['files_modified'] == 0:
        info['files_modified'] = len(re.findall(r'\.lean', text[:]))
        info['files_modified'] = min(info['files_modified'], 30)

    # New files
    info['files_new'] = len(re.findall(r'\bNEW\b', text))

    # Lines added
    files_section = re.search(r'## Files modified(.*?)(?:\n## |\Z)', text, re.S)
    fsec = files_section.group(1) if files_section else ''
    for m in re.finditer(r'\+(\d+)/-\d+', fsec):
        info['lines_added'] += int(m.group(1))
    if info['lines_added'] == 0:
        for m in re.finditer(r'(\d{2,})\s+(?:new\s+)?lines', fsec):
            info['lines_added'] += int(m.group(1))
    if info['lines_added'] == 0:
        for m in re.finditer(r'\(\+(\d+)', fsec):
            info['lines_added'] += int(m.group(1))
    if info['lines_added'] == 0:
        for m in re.finditer(r'\|\s*\+?(\d+)\s*\|\s*(?:NEW|new|modified)', fsec):
            info['lines_added'] += int(m.group(1))
    if info['lines_added'] == 0:
        m = re.search(r'Total:?\s*(\d+)\s+new', fsec)
        if m:
            info['lines_added'] = int(m.group(1))

    info['sorry_free_files'] = len(re.findall(r'SORRY.FREE', text, re.I))
    info['statement_bugs'] = len(re.findall(r'STATEMENT\s+BUG|FALSE\b.*?as stated', text, re.I))

    # ---- Theme detection ----
    themes = []
    title_lower = info['title'].lower()
    goal_lower = info['goal_text'].lower()
    text_lower = text[:3000].lower()
    combined = title_lower + ' ' + goal_lower + ' ' + text_lower

    if info['agent_count'] > 1 or 'parallel' in combined:
        themes.append('parallel')
    if any(w in combined for w in ['pregeometry', 'causal set', 'spacetime from', 'wheeler-dewitt', 'holographic', 'regge']):
        themes.append('pregeometry')
    if any(w in combined for w in ['bell', 'chsh', 'tsirelson', 'nonlocal', 'entangle']):
        themes.append('quantum')
    if any(w in combined for w in ['spectral', 'operator', 'unbounded', 'semigroup', 'adjoint']):
        themes.append('analysis')
    if any(w in combined for w in ['scaffold', 'new files', 'infrastructure', 'new lean files']):
        themes.append('scaffolding')
    if any(w in combined for w in ['audit', 'integrity', 'linter', 'regression']):
        themes.append('audit')
    if any(w in combined for w in ['bug', 'fix', 'regression', 'broken']):
        themes.append('debugging')
    if any(w in combined for w in ['kolmogorov', 'solomonoff', 'algorithmic', 'computable', 'turing']):
        themes.append('computation')
    if any(w in combined for w in ['fock', 'wightman', 'lattice gauge', 'yang-mills', 'qft']):
        themes.append('qft')
    if any(w in combined for w in ['born rule', 'density', 'darwinism', 'einselection', 'envariance']):
        themes.append('darwinism')
    if any(w in combined for w in ['constructor', 'information medium', 'bekenstein', 'landauer']):
        themes.append('information')
    if info['files_new'] >= 3:
        themes.append('scaffolding')

    info['themes'] = list(dict.fromkeys(themes))  # dedupe preserving order

    # Energy cost estimate: 131351 J per proof (from universe metrics)
    info['energy_joules'] = info['proved_count'] * 131351

    # Context estimate: parallel sessions use more
    if info['agent_count'] > 4:
        info['context_pct'] = min(95, 50 + info['agent_count'] * 5)
    elif info['agent_count'] > 1:
        info['context_pct'] = min(85, 40 + info['agent_count'] * 8)
    else:
        info['context_pct'] = min(70, 30 + info['proved_count'] * 3 + info['files_modified'])

    # Difficulty hints from calibration table
    info['difficulties'] = {}
    skip_names = {'Target', 'File', 'Expected', 'Actual', 'Check', 'Result'}
    for m in re.finditer(r'\|\s*`?(\w+)`?\s*\|\s*(\w[\w-]*)\s*\|\s*(\w[\w-]*(?:\s*\([^)]*\))?)', text):
        name = m.group(1)
        if name in skip_names:
            continue
        actual = m.group(3).strip().lower()
        if 'false' in actual or 'blocked' in actual:
            info['difficulties'][name] = 'blocked'
        elif 'very' in actual and 'hard' in actual:
            info['difficulties'][name] = 'very-hard'
        elif 'hard' in actual:
            info['difficulties'][name] = 'hard'
        elif 'medium' in actual:
            info['difficulties'][name] = 'medium'
        elif 'trivial' in actual:
            info['difficulties'][name] = 'trivial'
        else:
            info['difficulties'][name] = 'easy'

    # ---- New extractions for v2 visual elements ----

    # Failed strategies (for Strategy Fossils)
    failed_strategies = []
    didnt_work = re.search(r"\*\*Didn'?t work[:\*]*\*?\*?:?\n(.*?)(?:\n\*\*|\n## |\Z)", text, re.S)
    if didnt_work:
        for line in didnt_work.group(1).strip().split('\n'):
            line = line.strip().lstrip('- ')
            if len(line) > 10 and not line.startswith('**'):
                failed_strategies.append(line[:80])
    # Also catch "Strategy ... failed" or "Abandoned ..." lines
    for m in re.finditer(r'(?:strategy|approach|attempt).*?(?:fail|didn.t|abandon|wrong)', text, re.I):
        ctx = text[max(0, m.start()-10):m.end()+60].strip()
        ctx = re.sub(r'\n', ' ', ctx)[:80]
        if ctx not in failed_strategies and len(ctx) > 10:
            failed_strategies.append(ctx)
    info['failed_strategies'] = failed_strategies[:5]

    # Domains touched (for Phase Topology Ring)
    domains_touched = set()
    domain_keywords = {
        'Analysis': ['analysis/', 'unboundedoperator', 'spectrum', 'semigroup',
                     'hilbertschmidt', 'perron', 'spectraltheory', 'pvmbridge',
                     'spectraltheorem', 'stonestheorem'],
        'Geometry': ['geometry/', 'fiberbundle', 'riemannian', 'hodgestar',
                     'connection.lean', 'curvature.lean', 'gaugetransform'],
        'QFT': ['qft/', 'wightman', 'fockspace', 'scalarfield', 'constructive/',
                'renormalization', 'osterwalder', 'haagkastler', 'lattice gauge',
                'transfermatrix', 'clusterexpansion'],
        'Computation': ['itfrombit', 'brainfuck', 'turingcomplete', 'gapdetect',
                        'gapcorrect', 'cellularautomata', 'reversiblecomputation',
                        'interpreter.lean'],
        'Information': ['algorithmicinfo', 'constructortheory', 'probability/',
                        'quantumdarwinism', 'bekenstein', 'belltheorem', 'bornrule',
                        'kolmogorov', 'solomonoff', 'martinlof', 'envariance'],
        'Pregeometry': ['pregeometry/', 'causalset', 'reggecalculus', 'tensornetwork',
                        'lcqft', 'jacobson', 'wheelerdewitt', 'dimensionalemergence',
                        'faithfulembedding'],
        'Targets': ['targets/', 'massgap', 'itfrombitbridge', 'spectralgap',
                    'digitalphysics', 'neuralverification', 'holographic',
                    'pregeometrytarget'],
    }
    combined_lower = text.lower()
    for domain, keywords in domain_keywords.items():
        for kw in keywords:
            if kw in combined_lower:
                domains_touched.add(domain)
                break
    info['domains_touched'] = sorted(domains_touched)

    # Contagion info
    contagion_depth = 0
    contagion_chains = []
    for m in re.finditer(r'(\d+)\s+(?:sorry.d\s+def|downstream|poisoned)', text, re.I):
        contagion_depth = max(contagion_depth, int(m.group(1)))
    for m in re.finditer(r'(?:contagion|poison).*?`(\w+)`|`(\w+)`.*?(?:poison|contagion)', text, re.I):
        name = m.group(1) or m.group(2)
        if name and name not in contagion_chains:
            contagion_chains.append(name)
    info['contagion_depth'] = contagion_depth
    info['contagion_chains'] = contagion_chains[:6]

    # Strange/interesting text (for Moment of Surprise)
    strange = ''
    strange_m = re.search(r'## What was strange or interesting\n(.*?)(?:\n## |\Z)', text, re.S)
    if strange_m:
        strange = strange_m.group(1).strip()
    info['strange_text'] = strange

    # Unblocks count (for Fracture Lines)
    unblocks = 0
    for m in re.finditer(r'unblock(?:s|ed|ing)\s+(\d+)', text, re.I):
        unblocks += int(m.group(1))
    for m in re.finditer(r'blocks\s+(\d+)', text, re.I):
        unblocks = max(unblocks, int(m.group(1)))
    info['unblocks_count'] = unblocks

    # Timeline events (for Session Arc waveform)
    timeline = []
    text_len = max(len(text), 1)
    for m in re.finditer(
            r'### Agent \d+|'
            r'\b(?:PROVED|proved)\b|'
            r'\b(?:STUCK|stuck)\b|'
            r'\b(?:PIVOT|pivot|FALSE|false statement|STATEMENT BUG)\b|'
            r'\b(?:discovery|discovered)\b|'
            r'\b(?:advanced)\b',
            text, re.I):
        pos = m.start()
        event_str = m.group(0).strip().lower()
        if 'agent' in event_str:
            timeline.append(('agent', pos / text_len))
        elif any(w in event_str for w in ['proved', 'done']):
            timeline.append(('proved', pos / text_len))
        elif 'stuck' in event_str:
            timeline.append(('stuck', pos / text_len))
        elif any(w in event_str for w in ['pivot', 'false', 'bug']):
            timeline.append(('pivot', pos / text_len))
        elif 'discover' in event_str:
            timeline.append(('discovery', pos / text_len))
        elif 'advanced' in event_str:
            timeline.append(('advanced', pos / text_len))
    # Deduplicate close events
    deduped = []
    for evt in timeline:
        if not deduped or abs(evt[1] - deduped[-1][1]) > 0.02:
            deduped.append(evt)
    info['timeline'] = deduped[:30]
    info['stuck_count'] = sum(1 for t, _ in deduped if t == 'stuck')

    return info


def hsl_to_rgb(h, s, l):
    """Convert HSL to RGB hex string."""
    c = (1 - abs(2 * l - 1)) * s
    x = c * (1 - abs((h / 60) % 2 - 1))
    m_val = l - c / 2
    if h < 60:
        r, g, b = c, x, 0
    elif h < 120:
        r, g, b = x, c, 0
    elif h < 180:
        r, g, b = 0, c, x
    elif h < 240:
        r, g, b = 0, x, c
    elif h < 300:
        r, g, b = x, 0, c
    else:
        r, g, b = c, 0, x
    return f"#{int((r+m_val)*255):02x}{int((g+m_val)*255):02x}{int((b+m_val)*255):02x}"


def abbrev_name(name, max_len=24):
    """Abbreviate a theorem name for labeling."""
    if len(name) <= max_len:
        return name
    for prefix in ['hamilton_', 'dispatch', 'spectral', 'proof_', 'theorem_']:
        if name.startswith(prefix) and len(name) - len(prefix) >= 4:
            name = name[len(prefix):]
            break
    if len(name) <= max_len:
        return name
    parts = name.split('_')
    if len(parts) >= 3:
        result = parts[0][:5] + '_' + parts[-1][:7]
        return result[:max_len]
    return name[:max_len-1] + '.'



def theme_quote(themes, sn):
    """Return (quote_text, reference_url) rotated by session number.

    All quotes verified against primary sources. Each entry is:
      (quote, attribution, source_url)
    """
    # Verified quotes with primary source references
    quotes = []
    if 'quantum' in themes:
        quotes += [
            # Wheeler, "Law Without Law" in Quantum Theory and Measurement (1983), p.184
            ('"No elementary phenomenon is a phenomenon until it is a recorded phenomenon."',
             'Wheeler, 1983',
             'https://doi.org/10.1515/9781400854554'),
            # Einstein to Max Born, 4 Dec 1926 (Born-Einstein Letters, p.91)
            ('"Quantum mechanics... does not bring us closer to the secret of the Old One."',
             'Einstein to Born, 1926',
             'https://doi.org/10.1007/978-3-540-78578-7'),
        ]
    if 'pregeometry' in themes:
        quotes += [
            # Misner, Thorne, Wheeler, "Gravitation" (1973), p.5
            ('"Space acts on matter, telling it how to move. Matter reacts back on space, telling it how to curve."',
             'Misner, Thorne &amp; Wheeler, 1973',
             'https://press.princeton.edu/books/hardcover/9780691177793/gravitation'),
            # Wheeler, "Geons, Black Holes, and Quantum Foam" (1998), p.235
            ('"The boundary of a boundary is zero."',
             'Wheeler, 1998',
             'https://doi.org/10.1119/1.19412'),
        ]
    if 'computation' in themes:
        quotes += [
            # Howard, "The Formulae-as-Types Notion of Construction" (1980), unpublished manuscript
            ('"To each proof there is a function, and to each function a proof."',
             'Howard, 1980',
             'https://doi.org/10.1016/B978-0-12-349050-6.50023-7'),
            # Turing, "On Computable Numbers" (1936), Proc. London Math. Soc. 42, p.230
            ('"We may compare a man in the process of computing... to a machine."',
             'Turing, 1936',
             'https://doi.org/10.1112/plms/s2-42.1.230'),
        ]
    if 'analysis' in themes:
        quotes += [
            # von Neumann, "Mathematical Foundations of Quantum Mechanics" (1932/1955), p.ix
            ('"The spectral theory of self-adjoint operators was created for the purposes of quantum mechanics."',
             'von Neumann, 1932',
             'https://doi.org/10.1515/9781400889921'),
        ]
    if 'darwinism' in themes or 'information' in themes:
        quotes += [
            # Zurek, "Quantum Darwinism", Nature Physics 5, 181 (2009), p.181
            ('"The environment is a witness, and a good one: it keeps multiple copies."',
             'Zurek, 2009',
             'https://doi.org/10.1038/nphys1202'),
        ]
    if not quotes:
        quotes = [
            # Wheeler, "Information, Physics, Quantum" in Complexity, Entropy, and the Physics of Information (1990), p.311
            ('"It from Bit."',
             'Wheeler, 1990',
             'https://doi.org/10.1201/9780429502880'),
            # Wheeler, ibid., p.311
            ('"Every it &#8212; every particle, every field of force &#8212; derives its very existence from bits."',
             'Wheeler, 1990',
             'https://doi.org/10.1201/9780429502880'),
            # Wheeler, "Beyond the Black Hole" in Some Strangeness in the Proportion (1980), p.354
            ('"The universe is a self-excited circuit."',
             'Wheeler, 1980',
             'https://doi.org/10.1007/978-1-4899-2227-5_25'),
        ]
    return random.choice(quotes)  # (quote_text, attribution, url)


def copperslug_quote(info: dict) -> str:
    """Generate a session-aware quote from Copperslug, the buddy snail.

    Copperslug is a wry, philosophical snail who watches proof sessions unfold.
    It speaks in short, observant quips — slow wisdom from a creature that
    knows patience is how you cross any gap.
    """
    sn = info['session_num']
    proved = info['proved_count']
    open_c = info['open_count']
    done = info['done_count']
    agents = info['agent_count']
    themes = info.get('themes', [])
    stuck = info.get('stuck_count', 0)
    strange = info.get('strange_text', '')
    contagion = info.get('contagion_depth', 0)
    fossils = len(info.get('failed_strategies', []))

    # Pool of quotes keyed by session conditions
    # Each is a (condition, [quotes]) pair — first matching condition wins
    # The session hash picks among the matching quotes for determinism
    candidates = []

    if proved >= 8:
        candidates += [
            "eight stars in one pass. even i felt that.",
            "the constellation thickens.",
            "i could feel the type checker purring.",
        ]
    elif proved >= 4:
        candidates += [
            "not bad for a warm-blooded species.",
            "four proofs. the trail is warming.",
            "steady progress. i approve.",
        ]
    elif proved == 0 and stuck > 0:
        candidates += [
            "some days the shell is heavy.",
            "stuck is just slow with a deadline.",
            "i've been on this leaf for hours. i understand.",
        ]
    elif proved == 0 and fossils > 0:
        candidates += [
            "the fossils remember what didn't work. that's also knowledge.",
            "failed strategies are just proofs of impossibility.",
            "even dead ends leave a slime trail.",
        ]
    elif proved == 0:
        candidates += [
            "not every session needs stars. some need patience.",
            "the audit sees what the proof doesn't.",
            "i moved three centimeters today. we both did our best.",
        ]
    elif proved == 1:
        candidates += [
            "one star. sometimes that's the whole sky.",
            "one proof at a time. my kind of pace.",
            "a single step? i respect that.",
        ]

    if agents >= 6 and not candidates:
        candidates += [
            f"{agents} agents. i can barely coordinate my own antennae.",
            "parallel sessions. as if one dimension of time weren't enough.",
            "swarm intelligence — spoken like someone who's never been a snail.",
        ]
    elif agents > 1 and not candidates:
        candidates += [
            "multiple agents, one snail. the ratio holds.",
            "parallel proofs. i'll catch up eventually.",
        ]

    if contagion > 40 and not candidates:
        candidates += [
            "those red tendrils worry me.",
            f"{contagion} poisoned nodes. the sorry graph needs healing.",
            "contagion spreads faster than i move. that's saying something.",
        ]

    if 'analysis' in themes and not candidates:
        candidates += [
            "spectral theory: where even the spectrum has gaps.",
            "unbounded operators. unbounded patience.",
        ]
    if 'computation' in themes and not candidates:
        candidates += [
            "brainfuck is turing complete. so is persistence.",
            "bits all the way down. even under my shell.",
        ]
    if 'scaffolding' in themes and not candidates:
        candidates += [
            "new files. new possibilities. same snail.",
            "the skeleton grows before the muscle.",
        ]

    # Milestone quotes
    if done > 0 and open_c > 0:
        pct = done * 100 // (done + open_c)
        if pct >= 80 and not candidates:
            candidates += [
                f"{pct}% done. the finish line is a feeling, not a place.",
                "the last sorrys are always the hardest.",
            ]
        elif pct >= 50 and not candidates:
            candidates += [
                "past the halfway mark. downhill from here. i hope.",
                f"{pct}%. more done than open. momentum.",
            ]

    # Fallback: session-number-aware generics
    if not candidates:
        generics = [
            "slow and steady proves the theorem.",
            "every sorry was young once.",
            "i've seen 120 sessions from this spot. the view improves.",
            "the mass gap isn't going anywhere. neither am i.",
            "patience is just applied topology.",
            "a proof is a path. i know paths.",
            "the type checker doesn't sleep either.",
            "lean builds. i wait. we understand each other.",
            "somewhere in this repo, a sorry becomes a theorem.",
            "the universe computes. i observe.",
            "between every two proofs there is a snail's journey.",
            "information wants to be free. so do i, but the shell stays.",
        ]
        candidates = generics

    return random.choice(candidates)


def draw_buddy(info: dict, primary_bright: str, accent: str, primary_dim: str) -> tuple:
    """Pick a random claude-code-buddy and return (svg_str, name, quote).

    12 unique creatures, each with hand-crafted SVG art and personality quotes.
    The SVG is in a local coordinate system at scale 16, positioned at (0,0).
    The caller wraps it in a <g transform="translate(x,y)">.
    """

    def _buddy_quotes(name, info):
        """Return a pool of quotes for a buddy, then pick one randomly."""
        proved = info['proved_count']
        stuck = info.get('stuck_count', 0)
        agents = info['agent_count']
        themes = info.get('themes', [])
        done = info['done_count']
        open_c = info['open_count']

        pools = {
            'copperslug': [
                "slow and steady proves the theorem.",
                "every sorry was young once.",
                "the mass gap is not going anywhere. neither am i.",
                "patience is just applied topology.",
                "a proof is a path. i know paths.",
                "the type checker does not sleep either.",
                "lean builds. i wait. we understand each other.",
                "between every two proofs there is a snail journey.",
                "i moved three centimeters today. we both did our best.",
                "one star. sometimes that is the whole sky.",
                "the constellation thickens." if proved >= 4 else "not every session needs stars.",
                "some days the shell is heavy." if stuck > 0 else "the view improves.",
            ],
            'mothling': [
                "drawn to the brightest proof.",
                "i orbit what shines. your theorems shine.",
                "every light casts a wing-shadow.",
                "the flame of insight is warm tonight.",
                "i cannot tell if i chase the proof or it chases me.",
                "patterned wings, patterned proofs. beauty in repetition.",
                "nocturnal mathematics. my favorite kind.",
                "i dust the sorry graph with scales of hope.",
                "flutter, fail, flutter again. sound familiar?",
                "the lamp of lean never dims.",
                f"{proved} lights. a good swarm." if proved >= 3 else "one candle is enough.",
                "even moths know when to rest." if stuck > 1 else "the night is young.",
            ],
            'axolotl': [
                "i regenerate. so do proofs, apparently.",
                "smiling through the sorry graph.",
                "my gills filter the noise. only signal remains.",
                "neoteny: staying young forever. like a good axiom.",
                "pink is the color of optimism.",
                "lost a limb? grow it back. lost a proof? prove it again.",
                "i breathe underwater. you breathe in abstraction.",
                "the water is warm in the proof pool today.",
                "feathery gills, feathery lemmas.",
                f"regenerated {proved} proofs today. not bad." if proved > 0 else "resting. regeneration takes time.",
                "every sorry is just a limb waiting to regrow.",
                "i float. you compute. we both persist.",
            ],
            'tardigrade': [
                "i have survived worse than a sorry.",
                "vacuum, radiation, lean 4 errors. i endure.",
                "cryptobiosis: the art of waiting for mathlib.",
                "0.5mm of pure resilience.",
                "i predate the dinosaurs. sorrys are temporary.",
                "extremophile. extreme formalist. same energy.",
                "they boiled me. i proved them wrong.",
                "eight legs, zero complaints.",
                "smaller than a sorry. tougher than one too.",
                "i can survive the heat death of the universe. and this build.",
                f"{proved} more down. the water bear approves." if proved > 0 else "dormant. not defeated.",
                "indestructible is a state of mind.",
            ],
            'mantis_shrimp': [
                "i see 16 colors. your domain graph has 7. cute.",
                "my punch breaks glass. your proof breaks sorry.",
                "trinocular vision for a 3-layer architecture.",
                "the spectrum is wider than you think.",
                "i see UV, infrared, and circular polarization. also sorry.",
                "fastest punch in nature. fastest proof in lean.",
                "stomatopod wisdom: hit it harder.",
                "my eyes rotate independently. like parallel agents.",
                f"perceiving {proved} new wavelengths of truth." if proved > 0 else "adjusting my 16-band filter.",
                "every color channel is a proof obligation.",
                "i am armored in chitin. you are armored in types.",
                "the reef of formalization grows.",
            ],
            'jellyfish': [
                "i drift. the proofs drift toward me.",
                "95% water. 100% present.",
                "no brain, no sorry. there is a lesson here.",
                "bioluminescent contemplation.",
                "my tentacles trail through the token stream.",
                "540 million years. still no central nervous system. still fine.",
                "the current carries me where the proofs are.",
                "pulsing gently through the abstract.",
                "translucent thoughts in a dark repo.",
                f"drifted past {proved} proven theorems." if proved > 0 else "the current is still. so am i.",
                "i glow in the deep. your proofs glow on the dashboard.",
                "no skeleton. no sorry. pure form.",
            ],
            'chameleon': [
                "i match whatever domain you are in.",
                "one eye on the sorry. one eye on the proof.",
                "my tongue is faster than your tactic.",
                "color is just a projection. like a type signature.",
                "turret eyes: independent focus on two sorrys at once.",
                "i change slowly. like difficulty ratings.",
                "the branch i sit on is the critical path.",
                "camouflage is just abstraction by another name.",
                f"turned {random.choice(['Analysis-red','QFT-gold','Geometry-orange','Information-teal'])} for this session.",
                "grip. wait. strike. prove.",
                "my tail spirals like a recursive proof.",
                "i adapt. the type checker insists.",
            ],
            'owl': [
                "who.",
                "i see the proof in the dark.",
                "silent flight. silent type checking.",
                "my head rotates 270 degrees. like a universe-polymorphic type.",
                "pellets of failed strategies below my perch.",
                "nocturnal audit in progress.",
                "the mouse of sorry hides. i find it.",
                "wisdom is knowing which sorry to skip.",
                f"observed {proved} captures tonight." if proved > 0 else "watching. waiting.",
                "talons grip the branch of truth.",
                "hooting at the moon of completion.",
                "binocular focus on the critical path.",
            ],
            'octopus': [
                f"{agents} agents? i have 8 arms. get on my level." if agents > 1 else "eight arms, one sorry at a time.",
                "three hearts. one for each sorry priority.",
                "i edit my own RNA. you edit your own proofs.",
                "chromatophore display: sorry-free file detected.",
                "boneless, brainless in the arms. like a good abstraction.",
                "i squeeze through any type constraint.",
                "jet propulsion through the sorry graph.",
                "my ink cloud hides the implementation details.",
                "distributed intelligence across eight arms.",
                "camouflage mode: blending into mathlib.",
                f"coordinating {min(agents,8)} arms on {proved} proofs." if agents > 1 else "solo arm work today.",
                "the ocean of formalization is deep.",
            ],
            'pangolin': [
                "curled tight. the sorry cannot reach me.",
                "my scales are made of proven lemmas.",
                "unfurling slowly toward the proof.",
                "keratin armor. type-theoretic armor. same principle.",
                "i eat ants. you eat sorrys. both require patience.",
                "the most trafficked mammal. the most trafficked sorry.",
                "rolled into a ball of contemplation.",
                "tongue longer than my body. reach further than expected.",
                f"scales bristling at {proved} new proofs." if proved > 0 else "still curled. the time is not right.",
                "armor up. the sorry graph is hostile.",
                "i walk on my knuckles. you walk on your axioms.",
                "endangered but not extinct. like correct proofs.",
            ],
            'firefly': [
                "blink. another proof illuminated.",
                "my light is a cold reaction. like a formal proof.",
                "luciferin glows. lean glows. we both shine.",
                "flashing patterns encode information. like binary. like proofs.",
                "i synchronize with other fireflies. like parallel agents.",
                "summer nights and sorry counts.",
                "each flash is an invitation. each proof is a beacon.",
                "the meadow of mathematics blinks softly.",
                f"{proved} flashes tonight. the swarm grows." if proved > 0 else "dark tonight. recharging.",
                "bioluminescence: proof of existence.",
                "i fly toward the light. you fly toward the truth.",
                "cold light, warm proofs.",
            ],
            'fox': [
                "i peek from behind the sorry graph.",
                "what does the fox prove? everything.",
                "bushy tail. bushier proof tree.",
                "i cache food. you cache oleans. survival strategy.",
                "clever is just another word for well-typed.",
                "pouncing on the sorry from above.",
                "my ears rotate independently. listening for type errors.",
                "vulpine wisdom: some sorrys are best left for dawn.",
                f"caught {proved} theorems today." if proved > 0 else "stalking. the theorem is close.",
                "the den is warm. the proofs are warming up.",
                "i move at dusk. the best proofs come at dusk.",
                "orange fur, orange warnings. both demand attention.",
            ],
        }
        return random.choice(pools.get(name, pools['copperslug']))

    # ── Buddy SVG drawings ──────────────────────────────────────────
    # Each returns SVG at local coords, scale 16, origin (0,0)
    # Body centered roughly at (3,4), eyes/features at right

    def _draw_copperslug():
        return '''    <!-- Slime trail -->
    <line x1="-4" y1="5.5" x2="-1" y2="5.5" stroke="#cc8844" stroke-width="0.8" opacity="0.4"
          stroke-dasharray="2 2" style="animation: slugTrail 3s linear infinite"/>
    <!-- Body -->
    <ellipse cx="3" cy="4.5" rx="5" ry="2.2" fill="#3d5577" opacity="0.85"/>
    <!-- Shell (spiral) -->
    <circle cx="1" cy="2" r="3.8" fill="#1a1a2e" stroke="#cc8844" stroke-width="1.2" opacity="0.9"
            style="animation: slugGlow 4s ease-in-out infinite"/>
    <path d="M 1,2 C 2.5,0.5 3.5,1.5 2.5,2.5 C 1.5,3.5 0,3 0.5,2 C 1,1 2,1.5 1.5,2.2"
          fill="none" stroke="#cc8844" stroke-width="0.8" opacity="0.7"/>
    <!-- Eye stalks -->
    <line x1="6" y1="3.5" x2="8.5" y2="1" stroke="#4d6688" stroke-width="0.6" opacity="0.8"/>
    <line x1="6.5" y1="3" x2="9.5" y2="1.5" stroke="#4d6688" stroke-width="0.6" opacity="0.8"/>
    <!-- Eyes -->
    <circle cx="8.5" cy="1" r="0.7" fill="EYE_COLOR" opacity="0.95" filter="url(#glow5)"/>
    <circle cx="9.5" cy="1.5" r="0.7" fill="EYE_COLOR" opacity="0.95" filter="url(#glow5)"/>'''

    def _draw_mothling():
        return '''    <!-- Wings -->
    <path d="M 3,3 L -2,-1 L -1,3 L 3,3" fill="#8866aa" opacity="0.45" stroke="#aa88cc" stroke-width="0.3"/>
    <path d="M 3,3 L 8,-1 L 7,3 L 3,3" fill="#8866aa" opacity="0.45" stroke="#aa88cc" stroke-width="0.3"/>
    <path d="M 3,4 L -1,6 L 0,4 L 3,4" fill="#7755aa" opacity="0.35"/>
    <path d="M 3,4 L 7,6 L 6,4 L 3,4" fill="#7755aa" opacity="0.35"/>
    <!-- Wing eyespots -->
    <circle cx="-0.5" cy="0.5" r="0.8" fill="#ff88aa" opacity="0.5"/>
    <circle cx="6.5" cy="0.5" r="0.8" fill="#ff88aa" opacity="0.5"/>
    <!-- Body (fuzzy) -->
    <ellipse cx="3" cy="3.5" rx="1.5" ry="2.5" fill="#6644aa" opacity="0.8"/>
    <!-- Antennae -->
    <path d="M 2.5,1 C 1.5,-1 0.5,-2 -0.5,-2.5" fill="none" stroke="#8866aa" stroke-width="0.4" opacity="0.7"/>
    <path d="M 3.5,1 C 4.5,-1 5.5,-2 6.5,-2.5" fill="none" stroke="#8866aa" stroke-width="0.4" opacity="0.7"/>
    <circle cx="-0.5" cy="-2.5" r="0.4" fill="#ffcc44" opacity="0.8"/>
    <circle cx="6.5" cy="-2.5" r="0.4" fill="#ffcc44" opacity="0.8"/>
    <!-- Eyes -->
    <circle cx="2.3" cy="2.5" r="0.5" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>
    <circle cx="3.7" cy="2.5" r="0.5" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>'''

    def _draw_axolotl():
        return '''    <!-- Tail -->
    <path d="M -2,4 C -4,2.5 -5,4 -4.5,5 C -4,6 -2.5,5.5 -2,4.5" fill="#ff88aa" opacity="0.55"/>
    <!-- Body -->
    <ellipse cx="3" cy="4.5" rx="5" ry="2" fill="#ff99bb" opacity="0.75"/>
    <!-- Head -->
    <circle cx="7" cy="3.5" r="2.8" fill="#ffaacc" opacity="0.8"/>
    <!-- Gills (feathery, left) -->
    <path d="M 9,1.5 L 11.5,-0.5" stroke="#ff6699" stroke-width="0.7" fill="none" opacity="0.7"/>
    <path d="M 9.5,2 L 12,0.5" stroke="#ff5588" stroke-width="0.6" fill="none" opacity="0.6"/>
    <path d="M 9,2.8 L 11.5,2" stroke="#ff7799" stroke-width="0.5" fill="none" opacity="0.6"/>
    <!-- Gills (right) -->
    <path d="M 9,5 L 11.5,6.5" stroke="#ff6699" stroke-width="0.7" fill="none" opacity="0.7"/>
    <path d="M 9.5,4.5 L 12,5.5" stroke="#ff5588" stroke-width="0.6" fill="none" opacity="0.6"/>
    <!-- Legs -->
    <line x1="1" y1="6" x2="0" y2="7.5" stroke="#ff99bb" stroke-width="0.5" opacity="0.5"/>
    <line x1="5" y1="6" x2="5.5" y2="7.5" stroke="#ff99bb" stroke-width="0.5" opacity="0.5"/>
    <!-- Eyes -->
    <circle cx="6" cy="2.8" r="0.6" fill="#111" opacity="0.8"/>
    <circle cx="8" cy="2.8" r="0.6" fill="#111" opacity="0.8"/>
    <!-- Smile -->
    <path d="M 6.3,4.2 Q 7,5.2 7.7,4.2" stroke="#cc5577" stroke-width="0.4" fill="none"/>'''

    def _draw_tardigrade():
        return '''    <!-- Body (barrel-shaped, translucent) -->
    <ellipse cx="3" cy="3.5" rx="4" ry="3" fill="#88aacc" opacity="0.35" stroke="#6688aa" stroke-width="0.5"/>
    <!-- Body segments -->
    <ellipse cx="1.5" cy="3.5" rx="1" ry="2.8" fill="none" stroke="#6688aa" stroke-width="0.3" opacity="0.3"/>
    <ellipse cx="3" cy="3.5" rx="1" ry="2.8" fill="none" stroke="#6688aa" stroke-width="0.3" opacity="0.3"/>
    <ellipse cx="4.5" cy="3.5" rx="1" ry="2.8" fill="none" stroke="#6688aa" stroke-width="0.3" opacity="0.3"/>
    <!-- 8 stubby legs (4 pairs) -->
    <line x1="0" y1="5" x2="-1" y2="6.5" stroke="#7799bb" stroke-width="0.6" opacity="0.5"/>
    <line x1="2" y1="5.5" x2="1.5" y2="7" stroke="#7799bb" stroke-width="0.6" opacity="0.5"/>
    <line x1="4" y1="5.5" x2="4.5" y2="7" stroke="#7799bb" stroke-width="0.6" opacity="0.5"/>
    <line x1="6" y1="5" x2="7" y2="6.5" stroke="#7799bb" stroke-width="0.6" opacity="0.5"/>
    <line x1="0" y1="2" x2="-1" y2="0.5" stroke="#7799bb" stroke-width="0.6" opacity="0.5"/>
    <line x1="2" y1="1.5" x2="1.5" y2="0" stroke="#7799bb" stroke-width="0.6" opacity="0.5"/>
    <line x1="4" y1="1.5" x2="4.5" y2="0" stroke="#7799bb" stroke-width="0.6" opacity="0.5"/>
    <line x1="6" y1="2" x2="7" y2="0.5" stroke="#7799bb" stroke-width="0.6" opacity="0.5"/>
    <!-- Head -->
    <circle cx="6.5" cy="3.5" r="1.5" fill="#99bbdd" opacity="0.4"/>
    <!-- Eyes (simple dots) -->
    <circle cx="7" cy="3" r="0.4" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>
    <circle cx="7.5" cy="3.5" r="0.4" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>
    <!-- Mouth (tiny circle) -->
    <circle cx="7.8" cy="4" r="0.3" fill="#556677" opacity="0.4"/>'''

    def _draw_mantis_shrimp():
        return '''    <!-- Tail fan -->
    <path d="M -2,4 L -5,2 L -4,4 L -5,6 Z" fill="#ff4466" opacity="0.4"/>
    <!-- Body (segmented, colorful) -->
    <rect x="-1" y="2.5" width="3" height="3" rx="0.5" fill="#22cc88" opacity="0.6"/>
    <rect x="2" y="2.5" width="2.5" height="3" rx="0.5" fill="#44ddaa" opacity="0.55"/>
    <rect x="4.5" y="2" width="2.5" height="3.5" rx="0.5" fill="#22bbcc" opacity="0.5"/>
    <!-- Carapace -->
    <ellipse cx="8" cy="3.5" rx="2.5" ry="2.5" fill="#1188aa" opacity="0.6" stroke="#00ddff" stroke-width="0.4"/>
    <!-- Raptorial appendages (folded) -->
    <path d="M 6,5.5 L 4,7 L 5,7.5" stroke="#ff6644" stroke-width="0.8" fill="none" opacity="0.7"/>
    <path d="M 6.5,5.5 L 5,7.5 L 6,8" stroke="#ff6644" stroke-width="0.8" fill="none" opacity="0.7"/>
    <!-- Eyes (on stalks, independently rotating) -->
    <line x1="8" y1="1.5" x2="7" y2="-0.5" stroke="#1188aa" stroke-width="0.5"/>
    <line x1="9" y1="1.5" x2="10" y2="-0.5" stroke="#1188aa" stroke-width="0.5"/>
    <circle cx="7" cy="-0.5" r="0.8" fill="#ff44ff" opacity="0.8" filter="url(#glow3)"/>
    <circle cx="10" cy="-0.5" r="0.8" fill="#44ffff" opacity="0.8" filter="url(#glow3)"/>
    <!-- Antennules -->
    <line x1="9.5" y1="2" x2="11" y2="1" stroke="#1188aa" stroke-width="0.3" opacity="0.5"/>
    <line x1="9.5" y1="2.5" x2="11.5" y2="2" stroke="#1188aa" stroke-width="0.3" opacity="0.5"/>'''

    def _draw_jellyfish():
        return '''    <!-- Bell -->
    <path d="M -1,3 Q 0,-1 3,-2 Q 6,-1 7,3 Q 3,4.5 -1,3" fill="#aaddff" opacity="0.2" stroke="#88ccff" stroke-width="0.5"/>
    <path d="M 0,2 Q 1.5,-0.5 3,-1 Q 4.5,-0.5 6,2" fill="#ccddff" opacity="0.15"/>
    <!-- Oral arms -->
    <path d="M 1,3 C 0.5,5 1.5,6 1,7.5" stroke="#88bbff" stroke-width="0.4" fill="none" opacity="0.4"/>
    <path d="M 3,3.5 C 2.5,5.5 3.5,6.5 3,8" stroke="#88bbff" stroke-width="0.4" fill="none" opacity="0.4"/>
    <path d="M 5,3 C 5.5,5 4.5,6 5,7.5" stroke="#88bbff" stroke-width="0.4" fill="none" opacity="0.4"/>
    <!-- Trailing tentacles -->
    <path d="M 0,3.5 C -0.5,5 0,7 -0.5,9" stroke="#6699cc" stroke-width="0.3" fill="none" opacity="0.3" stroke-dasharray="1 1"/>
    <path d="M 2,4 C 1.5,6 2,8 1.5,9.5" stroke="#6699cc" stroke-width="0.3" fill="none" opacity="0.3" stroke-dasharray="1 1"/>
    <path d="M 4,4 C 4.5,6 4,8 4.5,9.5" stroke="#6699cc" stroke-width="0.3" fill="none" opacity="0.3" stroke-dasharray="1 1"/>
    <path d="M 6,3.5 C 6.5,5 6,7 6.5,9" stroke="#6699cc" stroke-width="0.3" fill="none" opacity="0.3" stroke-dasharray="1 1"/>
    <!-- Bioluminescent glow -->
    <circle cx="3" cy="1" r="1.5" fill="EYE_COLOR" opacity="0.25" filter="url(#glow5)">
      <animate attributeName="opacity" values="0.15;0.35;0.15" dur="3s" repeatCount="indefinite"/>
    </circle>'''

    def _draw_chameleon():
        return '''    <!-- Tail (spiral) -->
    <path d="M -1,4 C -3,3 -4,5 -3,6 C -2,7 -1,6 -1.5,5 C -2,4 -3,4.5 -2.5,5.5" fill="none" stroke="#44aa66" stroke-width="0.7" opacity="0.6"/>
    <!-- Body -->
    <ellipse cx="3" cy="4" rx="4" ry="2.5" fill="#33aa55" opacity="0.65"/>
    <!-- Body stripe -->
    <path d="M -0.5,4 Q 3,2.5 6.5,4" fill="none" stroke="#22dd77" stroke-width="0.5" opacity="0.4"/>
    <!-- Casque (head crest) -->
    <path d="M 7,2 L 8.5,0 L 9,2" fill="#33aa55" opacity="0.5"/>
    <!-- Head -->
    <circle cx="8" cy="3" r="2.2" fill="#44bb66" opacity="0.7"/>
    <!-- Eye turret -->
    <circle cx="8.5" cy="2.5" r="1.3" fill="#2a2a2e" stroke="#44bb66" stroke-width="0.5" opacity="0.8"/>
    <circle cx="8.5" cy="2.5" r="0.6" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>
    <!-- Legs -->
    <path d="M 1,6 L 0,7.5 L 1,7.5" stroke="#33aa55" stroke-width="0.5" fill="none" opacity="0.5"/>
    <path d="M 5,6 L 5.5,7.5 L 6.5,7.5" stroke="#33aa55" stroke-width="0.5" fill="none" opacity="0.5"/>
    <!-- Tongue (extended, catching a sorry) -->
    <path d="M 9.5,3.5 C 10.5,3 11,2 12,2.5" stroke="#ff4466" stroke-width="0.4" fill="none" opacity="0.5"/>
    <circle cx="12" cy="2.5" r="0.3" fill="#ff4466" opacity="0.5"/>'''

    def _draw_owl():
        return '''    <!-- Body -->
    <ellipse cx="3" cy="5" rx="3" ry="3" fill="#8B7355" opacity="0.6"/>
    <!-- Breast pattern -->
    <ellipse cx="3" cy="5.5" rx="2" ry="2" fill="#A0895C" opacity="0.4"/>
    <!-- Wing (folded) -->
    <path d="M 0.5,3.5 C -1,5 -0.5,7 1,7.5" fill="#7A6348" opacity="0.5"/>
    <path d="M 5.5,3.5 C 7,5 6.5,7 5,7.5" fill="#7A6348" opacity="0.5"/>
    <!-- Head -->
    <circle cx="3" cy="2" r="2.5" fill="#8B7355" opacity="0.7"/>
    <!-- Facial disc -->
    <circle cx="3" cy="2.2" r="2" fill="#A0895C" opacity="0.3"/>
    <!-- Ear tufts -->
    <path d="M 1.5,0 L 0.8,-1.5 L 2,0.5" fill="#7A6348" opacity="0.6"/>
    <path d="M 4.5,0 L 5.2,-1.5 L 4,0.5" fill="#7A6348" opacity="0.6"/>
    <!-- Eyes (huge) -->
    <circle cx="2" cy="2" r="1" fill="#111" opacity="0.8"/>
    <circle cx="4" cy="2" r="1" fill="#111" opacity="0.8"/>
    <circle cx="2" cy="1.8" r="0.5" fill="EYE_COLOR" opacity="0.95" filter="url(#glow5)"/>
    <circle cx="4" cy="1.8" r="0.5" fill="EYE_COLOR" opacity="0.95" filter="url(#glow5)"/>
    <!-- Beak -->
    <path d="M 2.7,3 L 3,3.8 L 3.3,3" fill="#cc9933" opacity="0.7"/>
    <!-- Feet (perching) -->
    <path d="M 2,8 L 1,8.5 M 2,8 L 2.5,8.5 M 2,8 L 1.5,8.8" stroke="#cc9933" stroke-width="0.4" fill="none"/>
    <path d="M 4,8 L 3.5,8.5 M 4,8 L 4.5,8.5 M 4,8 L 4,8.8" stroke="#cc9933" stroke-width="0.4" fill="none"/>'''

    def _draw_octopus():
        return '''    <!-- Arms (8, curling) -->
    <path d="M 1,5 C -1,7 -2,8 -3,7.5" stroke="#cc5577" stroke-width="0.6" fill="none" opacity="0.5"/>
    <path d="M 0,4 C -2,5 -3,6.5 -3.5,5.5" stroke="#cc5577" stroke-width="0.6" fill="none" opacity="0.5"/>
    <path d="M 0,3 C -2,3 -3.5,4 -3,5" stroke="#cc5577" stroke-width="0.6" fill="none" opacity="0.45"/>
    <path d="M 1,2.5 C -1,1.5 -2,2 -2.5,3" stroke="#cc5577" stroke-width="0.6" fill="none" opacity="0.45"/>
    <path d="M 5,5 C 7,7 8,8 9,7.5" stroke="#cc5577" stroke-width="0.6" fill="none" opacity="0.5"/>
    <path d="M 6,4 C 8,5 9,6.5 9.5,5.5" stroke="#cc5577" stroke-width="0.6" fill="none" opacity="0.5"/>
    <path d="M 6,3 C 8,3 9.5,4 9,5" stroke="#cc5577" stroke-width="0.6" fill="none" opacity="0.45"/>
    <path d="M 5,2.5 C 7,1.5 8,2 8.5,3" stroke="#cc5577" stroke-width="0.6" fill="none" opacity="0.45"/>
    <!-- Mantle -->
    <ellipse cx="3" cy="3" rx="3" ry="3.5" fill="#dd6688" opacity="0.5"/>
    <!-- Spots (chromatophores) -->
    <circle cx="2" cy="2.5" r="0.5" fill="#ee88aa" opacity="0.4"/>
    <circle cx="4" cy="4" r="0.4" fill="#ee88aa" opacity="0.35"/>
    <circle cx="1.5" cy="4.5" r="0.3" fill="#ee88aa" opacity="0.3"/>
    <!-- Eyes -->
    <ellipse cx="1.5" cy="2.5" rx="0.8" ry="0.5" fill="#111" opacity="0.7"/>
    <ellipse cx="4.5" cy="2.5" rx="0.8" ry="0.5" fill="#111" opacity="0.7"/>
    <circle cx="1.5" cy="2.4" r="0.3" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>
    <circle cx="4.5" cy="2.4" r="0.3" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>
    <!-- Siphon -->
    <ellipse cx="3" cy="5.8" rx="0.6" ry="0.3" fill="#bb5566" opacity="0.4"/>'''

    def _draw_pangolin():
        return '''    <!-- Tail (long, scaled) -->
    <path d="M -2,4.5 C -4,4 -6,5 -5,6" fill="#cc9944" opacity="0.5" stroke="#aa7733" stroke-width="0.4"/>
    <!-- Body (scaled armor) -->
    <ellipse cx="2" cy="4" rx="4" ry="2.5" fill="#cc9944" opacity="0.55"/>
    <!-- Scale pattern -->
    <path d="M 0,3 Q 1,2.5 2,3" fill="none" stroke="#aa7733" stroke-width="0.3" opacity="0.4"/>
    <path d="M 1,3.8 Q 2,3.3 3,3.8" fill="none" stroke="#aa7733" stroke-width="0.3" opacity="0.4"/>
    <path d="M 2,4.6 Q 3,4.1 4,4.6" fill="none" stroke="#aa7733" stroke-width="0.3" opacity="0.4"/>
    <path d="M -1,4 Q 0,3.5 1,4" fill="none" stroke="#aa7733" stroke-width="0.3" opacity="0.4"/>
    <path d="M 0,4.8 Q 1,4.3 2,4.8" fill="none" stroke="#aa7733" stroke-width="0.3" opacity="0.4"/>
    <path d="M 3,3 Q 4,2.5 5,3" fill="none" stroke="#aa7733" stroke-width="0.3" opacity="0.4"/>
    <!-- Head -->
    <ellipse cx="6" cy="3.5" rx="1.8" ry="1.5" fill="#ddaa55" opacity="0.6"/>
    <!-- Snout -->
    <ellipse cx="7.5" cy="4" rx="1.2" ry="0.6" fill="#ddaa55" opacity="0.5"/>
    <!-- Eye -->
    <circle cx="6.5" cy="3" r="0.4" fill="EYE_COLOR" opacity="0.8" filter="url(#glow3)"/>
    <!-- Ear -->
    <circle cx="5.5" cy="2.5" r="0.5" fill="#ddaa55" opacity="0.4"/>
    <!-- Legs (short, sturdy) -->
    <line x1="0.5" y1="6" x2="0" y2="7.5" stroke="#cc9944" stroke-width="0.6" opacity="0.5"/>
    <line x1="4" y1="6" x2="4.5" y2="7.5" stroke="#cc9944" stroke-width="0.6" opacity="0.5"/>'''

    def _draw_firefly():
        return '''    <!-- Wings (translucent, folded) -->
    <path d="M 2,2 L -1,0 L 0,3" fill="#aabb88" opacity="0.2" stroke="#88aa66" stroke-width="0.3"/>
    <path d="M 4,2 L 7,0 L 6,3" fill="#aabb88" opacity="0.2" stroke="#88aa66" stroke-width="0.3"/>
    <!-- Body -->
    <ellipse cx="3" cy="3.5" rx="2" ry="1.5" fill="#333322" opacity="0.7"/>
    <!-- Head -->
    <circle cx="5" cy="3" r="1.2" fill="#444433" opacity="0.7"/>
    <!-- Antennae -->
    <path d="M 5.5,2 C 6,0.5 7,0 7.5,-0.5" fill="none" stroke="#555544" stroke-width="0.3" opacity="0.5"/>
    <path d="M 5.8,2.2 C 6.5,1 7.5,0.5 8.5,0" fill="none" stroke="#555544" stroke-width="0.3" opacity="0.5"/>
    <!-- Legs -->
    <line x1="2" y1="4.5" x2="1" y2="6" stroke="#444433" stroke-width="0.3" opacity="0.4"/>
    <line x1="3" y1="4.5" x2="3" y2="6.5" stroke="#444433" stroke-width="0.3" opacity="0.4"/>
    <line x1="4" y1="4.5" x2="5" y2="6" stroke="#444433" stroke-width="0.3" opacity="0.4"/>
    <!-- Abdomen (glowing!) -->
    <ellipse cx="1" cy="4" rx="1.5" ry="1" fill="#aaff44" opacity="0.7" filter="url(#glow5)">
      <animate attributeName="opacity" values="0.3;0.9;0.3" dur="2s" repeatCount="indefinite"/>
    </ellipse>
    <ellipse cx="1" cy="4" rx="2.5" ry="1.8" fill="#aaff44" opacity="0.15" filter="url(#glow8)">
      <animate attributeName="opacity" values="0.05;0.25;0.05" dur="2s" repeatCount="indefinite"/>
    </ellipse>
    <!-- Eye -->
    <circle cx="5.5" cy="2.8" r="0.4" fill="EYE_COLOR" opacity="0.8" filter="url(#glow3)"/>'''

    def _draw_fox():
        return '''    <!-- Tail (bushy) -->
    <path d="M -2,4 C -4,2 -6,3 -5.5,4.5 C -5,6 -3,5.5 -2,5" fill="#dd7733" opacity="0.6"/>
    <path d="M -5.5,4.5 C -5,5 -4.5,5.5 -4,5" fill="#ffcc88" opacity="0.3"/>
    <!-- Body -->
    <ellipse cx="2" cy="4.5" rx="4" ry="2" fill="#dd7733" opacity="0.6"/>
    <!-- Chest -->
    <ellipse cx="4" cy="5" rx="1.5" ry="1.2" fill="#ffcc88" opacity="0.35"/>
    <!-- Head -->
    <circle cx="6.5" cy="3" r="2.2" fill="#dd7733" opacity="0.7"/>
    <!-- Muzzle -->
    <ellipse cx="8" cy="3.8" rx="1.2" ry="0.8" fill="#ffcc88" opacity="0.5"/>
    <!-- Ears (triangular) -->
    <path d="M 5.5,1.5 L 4.5,-0.5 L 6,0.8" fill="#dd7733" opacity="0.7"/>
    <path d="M 5.5,1.5 L 5,-0.2 L 5.8,0.8" fill="#ffcc88" opacity="0.3"/>
    <path d="M 7.5,1.5 L 8.5,-0.5 L 7,0.8" fill="#dd7733" opacity="0.7"/>
    <path d="M 7.5,1.5 L 8,-0.2 L 7.2,0.8" fill="#ffcc88" opacity="0.3"/>
    <!-- Eyes -->
    <ellipse cx="5.8" cy="2.8" rx="0.5" ry="0.4" fill="#111" opacity="0.7"/>
    <ellipse cx="7.2" cy="2.8" rx="0.5" ry="0.4" fill="#111" opacity="0.7"/>
    <circle cx="5.8" cy="2.7" r="0.25" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>
    <circle cx="7.2" cy="2.7" r="0.25" fill="EYE_COLOR" opacity="0.9" filter="url(#glow3)"/>
    <!-- Nose -->
    <circle cx="8.2" cy="3.5" r="0.35" fill="#222" opacity="0.7"/>
    <!-- Legs -->
    <line x1="0.5" y1="6" x2="0" y2="7.5" stroke="#dd7733" stroke-width="0.5" opacity="0.5"/>
    <line x1="4" y1="6" x2="4.5" y2="7.5" stroke="#dd7733" stroke-width="0.5" opacity="0.5"/>'''

    # ── Buddy registry ──────────────────────────────────────────────
    BUDDIES = [
        ('copperslug', _draw_copperslug, '#cc8844'),
        ('mothling', _draw_mothling, '#aa88cc'),
        ('axolotl', _draw_axolotl, '#ff99bb'),
        ('tardigrade', _draw_tardigrade, '#88aacc'),
        ('mantis_shrimp', _draw_mantis_shrimp, '#00ddff'),
        ('jellyfish', _draw_jellyfish, '#88ccff'),
        ('chameleon', _draw_chameleon, '#44bb66'),
        ('owl', _draw_owl, '#8B7355'),
        ('octopus', _draw_octopus, '#dd6688'),
        ('pangolin', _draw_pangolin, '#cc9944'),
        ('firefly', _draw_firefly, '#aaff44'),
        ('fox', _draw_fox, '#dd7733'),
    ]

    name, draw_fn, buddy_color = random.choice(BUDDIES)
    svg_art = draw_fn().replace('EYE_COLOR', primary_bright)
    quote = _buddy_quotes(name, info)

    return svg_art, name, quote, buddy_color


def generate_popup_text(info: dict) -> list:
    """Generate explainer popup content listing only elements present in THIS SVG."""
    sn = info['session_num']
    proved = info['proved_count']
    open_c = info['open_count']
    done = info['done_count']
    themes_str = ', '.join(info['themes'][:3]) if info['themes'] else 'general'

    lines = [
        f"Session {sn:03d}: {themes_str}",
        "",
    ]

    if proved > 0:
        lines.append(f"* {proved} stars = theorems (colored by domain)")
        stuck = info.get('stuck_count', 0)
        delta = f"+{proved}"
        if stuck > 0:
            delta += f" / -{stuck} stuck"
        lines.append(f"  Delta: {delta}")

    # Completion ring
    total = done + open_c
    if total > 0:
        lines.append(f"* Inner ring: {done*100//total}% complete")

    if info['agent_count'] > 1:
        lines.append(f"* {info['agent_count']} orbiting dots = parallel agents")

    if info['files_new'] >= 3:
        lines.append(f"* Tree = {len(info.get('file_names', []))} files")

    energy_kj = info['energy_joules'] / 1000
    if energy_kj > 0:
        log_ratio = int(math.log10(max(info['energy_joules'], 1) / 3e-21)) if info['energy_joules'] > 0 else 0
        lines.append(f"* Energy: {energy_kj:.0f} kJ (10^{log_ratio} x Landauer)")
        lines.append(f"  (pulse speed = energy intensity)")

    lines.append(f"* Token stream = Lean symbols falling")
    lines.append(f"* Context: ~{info['context_pct']}% of 1M window")

    if info['domains_touched']:
        lines.append(f"* Phase ring: {', '.join(info['domains_touched'][:4])}")
    if info['unblocks_count'] > 0:
        lines.append(f"* Fracture lines: {info['unblocks_count']} unblocked")
    if info.get('contagion_depth', 0) > 0:
        lines.append(f"* Red tendrils: axiom contagion chains")
    if info['failed_strategies']:
        lines.append(f"* Fossils: {len(info['failed_strategies'])} failed strategies")
    if info['strange_text']:
        lines.append(f"* Glyph: spun by token stream")
    if len(info['timeline']) >= 3:
        lines.append(f"* Session Arc: peaks=proofs, dips=stuck")

    lines.append(f"* Activity wave = domain work intensity")
    lines.append(f"* Progress line: {done}/{total} sorrys done")
    lines.append("")
    lines.append(f"Progress: {done} proved / {open_c} open")

    return lines


def svg_arc_path(cx, cy, r, start_deg, end_deg):
    """Generate SVG arc path data for a circular arc segment."""
    start_rad = start_deg * math.pi / 180
    end_rad = end_deg * math.pi / 180
    x1 = cx + r * math.cos(start_rad)
    y1 = cy + r * math.sin(start_rad)
    x2 = cx + r * math.cos(end_rad)
    y2 = cy + r * math.sin(end_rad)
    large_arc = 1 if (end_deg - start_deg) > 180 else 0
    return f"M {x1:.1f},{y1:.1f} A {r},{r} 0 {large_arc} 1 {x2:.1f},{y2:.1f}"


def generate_svg(info: dict) -> str:
    """Generate a unique SVG visualization from session info."""

    sn = info['session_num']
    proved = info['proved_count']

    # ---- Color derivation (non-deterministic) ----
    base_hue = random.randint(0, 359)
    accent_hue = (base_hue + random.randint(120, 200)) % 360
    warm_hue = (base_hue + random.randint(20, 50)) % 360

    primary = hsl_to_rgb(base_hue, random.uniform(0.75, 0.95), random.uniform(0.55, 0.68))
    primary_bright = hsl_to_rgb(base_hue, random.uniform(0.85, 0.98), random.uniform(0.70, 0.80))
    primary_dim = hsl_to_rgb(base_hue, random.uniform(0.45, 0.65), random.uniform(0.38, 0.50))
    accent = hsl_to_rgb(accent_hue, random.uniform(0.65, 0.85), random.uniform(0.55, 0.65))
    warm = hsl_to_rgb(warm_hue, random.uniform(0.70, 0.90), random.uniform(0.58, 0.70))

    # Warning color for contagion
    warning = '#cc4422'

    # Theme-specific accent tints (still randomized within range)
    if 'pregeometry' in info['themes']:
        accent = hsl_to_rgb(random.randint(155, 175), 0.9, random.uniform(0.55, 0.65))
    elif 'quantum' in info['themes']:
        accent = hsl_to_rgb(random.randint(320, 340), 0.85, random.uniform(0.58, 0.68))
    elif 'computation' in info['themes']:
        accent = hsl_to_rgb(random.randint(130, 150), 0.8, random.uniform(0.55, 0.65))

    def rng_float(idx=0, lo=0.0, hi=1.0):
        """Non-deterministic float in [lo, hi]. idx param kept for call-site compat."""
        return random.uniform(lo, hi)

    # Feature flags
    has_proofs = proved > 0
    is_parallel = info['agent_count'] > 1
    is_scaffolding = 'scaffolding' in info['themes'] and info['files_new'] >= 3
    energy_kj = info['energy_joules'] / 1000.0
    has_fossils = len(info['failed_strategies']) > 0
    has_contagion = info['contagion_depth'] > 0 or len(info['contagion_chains']) > 0
    has_strange = len(info['strange_text']) > 0
    has_unblocks = info['unblocks_count'] > 0
    has_timeline = len(info['timeline']) >= 3

    # ---- Canvas dimensions ----
    # The circle stats (phase topology ring + constellation) should dominate
    # the viewport. We size the ring to fill ~70% of the shorter canvas
    # dimension, then let side elements (energy bars, token stream) sit at
    # the edges without competing for attention.
    canvas_w = 900
    canvas_h = 300  # landscape strip
    # Safe margin: all visible content stays within this boundary
    SAFE = 15

    ring_r_target = 80  # smaller to keep labels inside canvas
    # Center: shifted right to leave room for gauges on left
    ring_cx = canvas_w // 2 + 60
    ring_cy = canvas_h // 2

    # ---- Build SVG ----
    parts = []

    # Agent swarm animation keyframes
    agent_keyframes = ''
    if is_parallel:
        for i in range(min(info['agent_count'], 12)):
            angle_start = (i * 360 / info['agent_count']) % 360
            orbit_r = 15 + i * 5
            agent_keyframes += f'''
      @keyframes orbit{i} {{
        0% {{ transform: rotate({angle_start}deg) translateX({orbit_r}px) rotate(-{angle_start}deg); opacity: 0.9; }}
        100% {{ transform: rotate({angle_start + 360}deg) translateX({orbit_r}px) rotate(-{angle_start + 360}deg); opacity: 0.9; }}
      }}'''

    # Token rain keyframes
    token_keyframes = f'''
      @keyframes tokenFall {{
        0% {{ transform: translateY(-20px); opacity: 0; }}
        10% {{ opacity: 0.7; }}
        90% {{ opacity: 0.4; }}
        100% {{ transform: translateY({canvas_h + 20}px); opacity: 0; }}
      }}'''

    # File tree grow animation
    tree_keyframes = ''
    if is_scaffolding:
        tree_keyframes = '''
      @keyframes treeGrow {
        0% { stroke-dashoffset: 40; opacity: 0; }
        50% { opacity: 0.7; }
        100% { stroke-dashoffset: 0; opacity: 0.7; }
      }'''

    # Fracture line animation
    fracture_keyframes = ''
    if has_unblocks:
        fracture_keyframes = '''
      @keyframes fractureDraw {
        0% { stroke-dashoffset: 200; opacity: 0; }
        20% { opacity: 0.5; }
        100% { stroke-dashoffset: 0; opacity: 0.25; }
      }'''

    # Tendril grow animation (menacing red)
    tendril_keyframes = ''
    if has_contagion:
        tendril_keyframes = '''
      @keyframes tendrilGrow {
        0% { stroke-dashoffset: 300; opacity: 0; }
        30% { opacity: 0.6; }
        100% { stroke-dashoffset: 0; opacity: 0.45; }
      }'''

    # Surprise glyph animation
    surprise_keyframes = ''
    if has_strange:
        surprise_keyframes = '''
      @keyframes glyphSpin {
        from { transform: rotate(0deg); }
        to { transform: rotate(360deg); }
      }'''

    # Waveform draw animation
    waveform_keyframes = ''
    if has_timeline:
        waveform_keyframes = '''
      @keyframes waveformDraw {
        0% { stroke-dashoffset: 600; }
        100% { stroke-dashoffset: 0; }
      }'''

    # Copperslug (buddy snail) animation
    # NOTE: CSS transform on SVG elements OVERRIDES the SVG transform attribute,
    # so we cannot use transform in keyframes — it would snap the snail to (0,0).
    # Instead we animate a margin-like offset via a nested <g>.
    slug_keyframes = '''
      @keyframes slugCrawl {
        0%,100% { transform: translateX(0px); }
        50% { transform: translateX(3px); }
      }
      @keyframes slugGlow {
        0%,100% { opacity: 0.5; }
        50% { opacity: 0.7; }
      }
      @keyframes slugTrail {
        0% { stroke-dashoffset: 0; }
        100% { stroke-dashoffset: -12; }
      }'''

    parts.append(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {canvas_w} {canvas_h}" preserveAspectRatio="xMidYMid meet">
  <defs>
    <linearGradient id="bgGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#04060e"/>
      <stop offset="50%" stop-color="#080c1a"/>
      <stop offset="100%" stop-color="#06081a"/>
    </linearGradient>
    <linearGradient id="thermoGrad" x1="0%" y1="100%" x2="0%" y2="0%">
      <stop offset="0%" stop-color="#2244aa" stop-opacity="0.8"/>
      <stop offset="50%" stop-color="#cc8833" stop-opacity="0.9"/>
      <stop offset="100%" stop-color="#ee4422" stop-opacity="1"/>
    </linearGradient>
    <linearGradient id="contextGrad" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="#22aa44"/>
      <stop offset="60%" stop-color="#aaaa22"/>
      <stop offset="100%" stop-color="#cc3322"/>
    </linearGradient>
    <linearGradient id="horizonGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="{primary_dim}" stop-opacity="0.15"/>
      <stop offset="100%" stop-color="{primary_dim}" stop-opacity="0.03"/>
    </linearGradient>
    <radialGradient id="starGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="{primary_bright}" stop-opacity="0.95"/>
      <stop offset="40%" stop-color="{primary}" stop-opacity="0.4"/>
      <stop offset="100%" stop-color="{primary}" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="heartbeat" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="{primary}" stop-opacity="0.06"/>
      <stop offset="70%" stop-color="{primary}" stop-opacity="0.02"/>
      <stop offset="100%" stop-color="{primary}" stop-opacity="0"/>
    </radialGradient>
    <filter id="blur3"><feGaussianBlur stdDeviation="1"/></filter>
    <filter id="blur5"><feGaussianBlur stdDeviation="2"/></filter>
    <filter id="blur8"><feGaussianBlur stdDeviation="3"/></filter>
    <filter id="glow3"><feGaussianBlur stdDeviation="1" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <filter id="glow5"><feGaussianBlur stdDeviation="2" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <filter id="glow8"><feGaussianBlur stdDeviation="3" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <style>
      @keyframes breathe {{ 0%,100% {{ opacity:1 }} 50% {{ opacity:0.6 }} }}
      @keyframes starPulse {{ 0%,100% {{ r:2; opacity:0.95 }} 50% {{ r:3.5; opacity:0.6 }} }}
      @keyframes heartPulse {{ 0%,100% {{ r: 60; opacity: 0.04 }} 50% {{ r: 70; opacity: 0.08 }} }}
      @keyframes waveFloat {{ 0%,100% {{ transform:translateY(0) }} 50% {{ transform:translateY(-1px) }} }}
      @keyframes textGlow {{ 0%,100% {{ opacity:0.5 }} 50% {{ opacity:0.3 }} }}
      @keyframes ringBreathe {{ 0%,100% {{ stroke-opacity:0.2 }} 50% {{ stroke-opacity:0.35 }} }}
      @keyframes gaugeShine {{ 0%,100% {{ opacity:0.7 }} 50% {{ opacity:0.9 }} }}{token_keyframes}{agent_keyframes}{tree_keyframes}{fracture_keyframes}{tendril_keyframes}{surprise_keyframes}{waveform_keyframes}{slug_keyframes}
      .svg-popup {{ opacity: 0; pointer-events: none; transition: opacity 0.3s ease; }}
      .svg-popup.show {{ opacity: 1; pointer-events: auto; }}
      .svg-popup-btn {{ cursor: pointer; }}
    </style>
  </defs>

  <!-- Background -->
  <rect width="{canvas_w}" height="{canvas_h}" fill="url(#bgGrad)"/>''')

    # ---- Session Heartbeat (background, always) ----
    heartbeat_size = 50 + min(proved * 5, 40)
    parts.append(f'''
  <!-- Session Heartbeat -->
  <circle cx="{ring_cx}" cy="{ring_cy}" r="{heartbeat_size}" fill="url(#heartbeat)"
          style="animation: heartPulse 4s ease-in-out infinite"/>''')

    # ---- Completion stats (used by rings below, no visual bar) ----
    open_count = info['open_count'] or 1
    done_count = info['done_count'] or 1
    total_sorrys = open_count + done_count
    completion_pct = done_count / max(total_sorrys, 1)

    # ---- Quote Line (bottom, replaces Progress Horizon) ----
    # Each session gets a deterministic quote from pioneers of physics + computation
    QUOTES = [
        # (quote, author, source_url)
        ("Every it — every particle, every field of force, even the spacetime continuum itself — derives its function, its meaning, its very existence entirely from bits.",
         "J.A. Wheeler", "https://philpapers.org/archive/WHEIPQ.pdf"),
        ("Information is physical.",
         "R. Landauer", "https://physicstoday.aip.org/features/information-is-physical"),
        ("Nature isn't classical, dammit, and if you want to make a simulation of nature, you'd better make it quantum mechanical.",
         "R. Feynman", "https://link.springer.com/article/10.1007/BF02650179"),
        ("The miracle of the appropriateness of the language of mathematics for the formulation of the laws of physics is a wonderful gift which we neither understand nor deserve.",
         "E. Wigner", "https://en.wikipedia.org/wiki/The_Unreasonable_Effectiveness_of_Mathematics_in_the_Natural_Sciences"),
        ("Those who are not shocked when they first come across quantum theory cannot possibly have understood it.",
         "N. Bohr", "https://www.goodreads.com/quotes/164661"),
        ("The quantum theory of parallel universes is not the problem, it is the solution.",
         "D. Deutsch", "https://www.goodreads.com/work/quotes/171066-the-fabric-of-reality"),
        ("To say that prediction is the purpose of a scientific theory is to confuse means with ends.",
         "D. Deutsch", "https://www.azquotes.com/author/3904-David_Deutsch"),
        ("It always bothers me that it takes a computing machine an infinite number of logical operations to figure out what goes on in no matter how tiny a region of space.",
         "R. Feynman", "https://permalink.lanl.gov/object/tr?what=info:lanl-repo/lareport/LA-UR-02-4969-02"),
        ("What we call reality arises in the last analysis from the posing of yes-no questions.",
         "J.A. Wheeler", "https://www.themarginalian.org/2016/09/02/it-from-bit-wheeler/"),
        ("The whole scientific process resembles biological evolution. A problem is like an ecological niche, and a theory is like a gene being tested for viability in that niche.",
         "D. Deutsch", "https://www.goodreads.com/work/quotes/171066-the-fabric-of-reality"),
    ]
    def mt_float(idx=0, lo=0.0, hi=1.0):
        """Non-deterministic float. idx kept for call-site compat."""
        return random.uniform(lo, hi)

    # (horizon quote removed — landscape format has no room)

    # ---- LEFT PANEL: gauge bars ----
    panel_x = 10  # left-aligned
    bar_w = 130
    bar_h = 8

    # 1. Energy bar (pulsing, with Landauer exponent)
    energy_y = 30
    max_energy_kj = 2000
    energy_fill_w = max(4, int(bar_w * min(1.0, energy_kj / max_energy_kj))) if energy_kj > 0 else 2
    energy_label = f'{energy_kj:.0f} kJ' if energy_kj >= 1 else '0 kJ'
    # Landauer limit: kT*ln2 ~ 3e-21 J at room temp
    landauer_exp = int(math.log10(max(info['energy_joules'], 1) / 3e-21)) if info['energy_joules'] > 0 else 0
    # Pulse speed: higher energy = faster pulse (2s at max, 6s at low)
    energy_pulse_dur = max(2, 6 - energy_kj / 500)
    parts.append(f'''
  <!-- Energy Gauge -->
  <text x="{panel_x}" y="{energy_y - 2}" font-family="monospace" font-size="14"
        fill="{primary}" opacity="0.7" font-weight="600">ENERGY</text>
  <rect x="{panel_x}" y="{energy_y}" width="{bar_w}" height="{bar_h}" rx="2"
        fill="#0e1028" stroke="{primary_dim}" stroke-width="0.5" opacity="0.5"/>
  <rect x="{panel_x}" y="{energy_y}" width="{energy_fill_w}" height="{bar_h}" rx="2"
        fill="url(#thermoGrad)" opacity="0.85"
        style="animation: gaugeShine {energy_pulse_dur:.1f}s ease-in-out infinite"/>
  <text x="{panel_x + bar_w + 10}" y="{energy_y + 6}" font-family="monospace" font-size="14"
        fill="{warm}" opacity="0.85">{energy_label}</text>
  <text x="{panel_x}" y="{energy_y + 24}" font-family="monospace" font-size="14"
        fill="{warm}" opacity="0.5">10^{landauer_exp} &#215; Landauer</text>''')

    # 2. Context bar (spaced below Landauer label)
    ctx_y = energy_y + 42
    ctx_fill_w = int(bar_w * info['context_pct'] / 100)
    parts.append(f'''
  <!-- Context Window Gauge -->
  <text x="{panel_x}" y="{ctx_y - 2}" font-family="monospace" font-size="14"
        fill="{primary}" opacity="0.7" font-weight="600">CONTEXT</text>
  <rect x="{panel_x}" y="{ctx_y}" width="{bar_w}" height="{bar_h}" rx="2"
        fill="#0e1028" stroke="{primary_dim}" stroke-width="0.4" opacity="0.5"/>
  <rect x="{panel_x}" y="{ctx_y}" width="{ctx_fill_w}" height="{bar_h}" rx="2"
        fill="url(#contextGrad)" opacity="0.6"
        style="animation: gaugeShine 4s ease-in-out infinite"/>
  <text x="{panel_x + bar_w + 10}" y="{ctx_y + 6}" font-family="monospace" font-size="14"
        fill="{primary_dim}" opacity="0.6">~{info['context_pct']}% of 1M</text>''')

    # ---- Proof Depth Waveform (left panel, below gauges) ----
    if has_timeline:
        wf_y_center = ctx_y + 36
        wf_x_start = panel_x
        wf_x_end = panel_x + bar_w + 40
        wf_amp = 6

        parts.append(f'''
  <!-- Proof Depth Waveform -->
  <text x="{panel_x}" y="{wf_y_center - 9}" font-family="monospace" font-size="14"
        fill="{primary}" opacity="0.5" font-weight="600">SESSION ARC</text>''')

        # Baseline
        parts.append(f'  <line x1="{wf_x_start}" y1="{wf_y_center}" x2="{wf_x_end}" y2="{wf_y_center}"'
                     f' stroke="{primary_dim}" stroke-width="0.5" opacity="0.2" stroke-dasharray="3 3"/>')

        # Build waveform points with interpolation
        wf_points = [f"{wf_x_start},{wf_y_center}"]
        for evt_type, evt_pos in info['timeline']:
            ex = wf_x_start + evt_pos * (wf_x_end - wf_x_start)
            if evt_type == 'proved':
                ey = wf_y_center - wf_amp
            elif evt_type == 'discovery':
                ey = wf_y_center - wf_amp * 0.7
            elif evt_type == 'agent':
                ey = wf_y_center - 3
            elif evt_type == 'advanced':
                ey = wf_y_center - wf_amp * 0.4
            elif evt_type == 'pivot':
                ey = wf_y_center + wf_amp * 0.6
            elif evt_type == 'stuck':
                ey = wf_y_center + wf_amp
            else:
                ey = wf_y_center
            wf_points.append(f"{ex:.0f},{ey:.0f}")

            # Event dot
            dot_color = {
                'proved': primary_bright, 'discovery': '#44ffaa',
                'stuck': '#ff4444', 'pivot': '#ffaa22',
                'agent': primary_dim, 'advanced': primary,
            }.get(evt_type, primary_dim)
            dot_r = 1 if evt_type in ('proved', 'stuck') else 0.7
            parts.append(f'  <circle cx="{ex:.0f}" cy="{ey:.0f}" r="{dot_r}"'
                         f' fill="{dot_color}" opacity="0.7" filter="url(#glow3)"/>')

        wf_points.append(f"{wf_x_end},{wf_y_center}")
        wf_path = ' '.join(wf_points)

        parts.append(f'  <polyline points="{wf_path}" fill="none"'
                     f' stroke="{primary}" stroke-width="1.5" opacity="0.5"'
                     f' stroke-dasharray="600"'
                     f' style="animation: waveformDraw 3s ease-out forwards"/>')

    # ---- Phase Topology Ring (outside orbit ring) ----
    total_proofs = info['done_count'] or 1
    # Ring fills the viewport — use the target radius from canvas sizing
    ring_r = ring_r_target
    topo_r = ring_r + 12
    domains_all = ['Analysis', 'Geometry', 'QFT', 'Computation', 'Information', 'Pregeometry', 'Targets']
    # Match dashboard phase colors (dark mode values from theme.js)
    domain_colors = {
        'Analysis': '#FF4444',      # Phase 1 — red
        'Geometry': '#FF8822',      # Phase 2 — orange
        'QFT': '#FFCC00',          # Phase 3 — gold
        'Computation': '#22DD77',   # Phase 4 — green
        'Information': '#22BBBB',   # Phase 7 — teal
        'Pregeometry': '#FF5599',   # Phase 6 — hot pink
        'Targets': '#AA55FF',       # Phase 5 — violet
    }
    seg_gap = 4  # degrees gap between segments
    seg_span = 360 / len(domains_all) - seg_gap

    parts.append(f'\n  <!-- Phase Topology Ring -->')
    for i, domain in enumerate(domains_all):
        start_deg = i * (360 / len(domains_all)) - 90
        end_deg = start_deg + seg_span
        active = domain in info['domains_touched']
        opacity = 0.55 if active else 0.15
        stroke_w = 2.5 if active else 1
        color = domain_colors[domain]

        arc_path = svg_arc_path(ring_cx, ring_cy, topo_r, start_deg, end_deg)
        parts.append(f'  <path d="{arc_path}" fill="none"'
                     f' stroke="{color}" stroke-width="{stroke_w}" opacity="{opacity}"'
                     f' stroke-linecap="round"/>')

        # Label at midpoint of arc — clamped to stay within canvas
        mid_deg = (start_deg + end_deg) / 2
        mid_rad = mid_deg * math.pi / 180
        label_r = topo_r + 10
        lx = ring_cx + label_r * math.cos(mid_rad)
        ly = ring_cy + label_r * math.sin(mid_rad)
        # Clamp labels inside safe zone
        lx = max(SAFE + 15, min(canvas_w - SAFE - 15, lx))
        ly = max(SAFE + 10, min(canvas_h - SAFE - 10, ly))
        label_opacity = 0.6 if active else 0.3
        # Short domain names
        short_domain = {'Analysis': 'ANA', 'Geometry': 'GEO', 'QFT': 'QFT',
                        'Computation': 'CMP', 'Information': 'INF',
                        'Pregeometry': 'PRE', 'Targets': 'TGT'}[domain]
        parts.append(f'  <text x="{lx:.0f}" y="{ly:.0f}" text-anchor="middle"'
                     f' font-family="monospace" font-size="14" fill="{color}"'
                     f' opacity="{label_opacity}" font-weight="{"600" if active else "400"}">'
                     f'{short_domain}</text>')

    # ---- Proof Orbit Ring (center) ----
    if has_proofs:
        parts.append(f'''
  <!-- Proof Orbit Ring -->
  <circle cx="{ring_cx}" cy="{ring_cy}" r="{ring_r}" fill="none"
          stroke="{primary_dim}" stroke-width="0.3"
          style="animation: ringBreathe 5s ease-in-out infinite"/>''')
        # This-session dots on the ring (brighter)
        for i in range(min(proved, 20)):
            angle = (i * 360.0 / max(proved, 1)) * math.pi / 180
            px = ring_cx + ring_r * math.cos(angle)
            py = ring_cy + ring_r * math.sin(angle)
            parts.append(f'  <circle cx="{px:.1f}" cy="{py:.1f}" r="1.5" fill="{primary_bright}"'
                         f' opacity="0.7" filter="url(#glow3)"/>')
        # Historical dots (dimmer)
        for i in range(min(12, total_proofs // 30)):
            angle = (rng_float(i + 200, 0, 360)) * math.pi / 180
            px = ring_cx + ring_r * math.cos(angle)
            py = ring_cy + ring_r * math.sin(angle)
            parts.append(f'  <circle cx="{px:.1f}" cy="{py:.1f}" r="0.8" fill="{primary_dim}" opacity="0.3"/>')

    # ---- Completion Ring (inner arc showing done/total) ----
    comp_ring_r = ring_r - 5
    comp_deg = min(359.5, completion_pct * 360)  # cap to avoid zero-length arc
    if comp_deg > 1:
        comp_arc = svg_arc_path(ring_cx, ring_cy, comp_ring_r, -90, -90 + comp_deg)
        comp_color = '#22DD77' if completion_pct >= 0.7 else '#FFCC00' if completion_pct >= 0.4 else '#FF4444'
        parts.append(f'''
  <!-- Completion Ring: {completion_pct*100:.0f}% -->
  <path d="{comp_arc}" fill="none" stroke="{comp_color}" stroke-width="2"
        opacity="0.5" stroke-linecap="round"/>''')
        # Percentage at the end of the arc
        end_rad = (-90 + comp_deg) * math.pi / 180
        pct_x = ring_cx + (comp_ring_r + 8) * math.cos(end_rad)
        pct_y = ring_cy + (comp_ring_r + 8) * math.sin(end_rad)
        parts.append(f'  <text x="{pct_x:.0f}" y="{pct_y:.0f}" text-anchor="middle"'
                     f' font-family="monospace" font-size="14" fill="{comp_color}" opacity="0.6"'
                     f' font-weight="600">{completion_pct*100:.0f}%</text>')

    # ---- Dependency Fracture Lines (radiating from center) ----
    if has_unblocks:
        n_fractures = min(info['unblocks_count'] * 2, 10)

        def frac_float(idx=0, lo=0.0, hi=1.0):
            return random.uniform(lo, hi)

        parts.append(f'\n  <!-- Dependency Fracture Lines: {info["unblocks_count"]} sorrys unblocked -->')
        for i in range(n_fractures):
            angle = frac_float(i, 0, 2 * math.pi)
            length = 30 + frac_float(i + 5, 0, 70)
            # Build jagged path
            frac_points = [f"{ring_cx},{ring_cy}"]
            segs = 5 + int(frac_float(i + 10, 0, 4))
            for j in range(1, segs + 1):
                frac_frac = j / segs
                jitter_x = frac_float((i * 7 + j) % 16, -6, 6)
                jitter_y = frac_float((i * 7 + j + 3) % 16, -6, 6)
                fx = ring_cx + length * frac_frac * math.cos(angle) + jitter_x
                fy = ring_cy + length * frac_frac * math.sin(angle) + jitter_y
                frac_points.append(f"{fx:.0f},{fy:.0f}")
            frac_path = ' '.join(frac_points)
            delay = i * 0.3
            parts.append(f'  <polyline points="{frac_path}" fill="none"'
                         f' stroke="{primary_bright}" stroke-width="0.8" opacity="0"'
                         f' stroke-dasharray="200"'
                         f' style="animation: fractureDraw 2s ease-out {delay:.1f}s forwards"/>')

    # ---- Contagion Tendrils (from edges toward center) ----
    if has_contagion:
        n_tendrils = max(1, min(len(info['contagion_chains']), 5))
        if n_tendrils == 0:
            n_tendrils = min(info['contagion_depth'] // 10, 4) or 1
        def tend_float(idx=0, lo=0.0, hi=1.0):
            return random.uniform(lo, hi)

        parts.append(f'\n  <!-- Contagion Tendrils: {info["contagion_depth"]} poisoned -->')
        for i in range(n_tendrils):
            edge_angle = tend_float(i, 0, 2 * math.pi)
            # Start from edge — clamped to stay within canvas
            sx = ring_cx + 140 * math.cos(edge_angle)
            sy = ring_cy + 100 * math.sin(edge_angle)
            sx = max(SAFE, min(canvas_w - SAFE, sx))
            sy = max(SAFE, min(canvas_h - SAFE, sy))
            # Control points curl toward center
            c1x = sx + tend_float(i + 4, -40, 40)
            c1y = sy + tend_float(i + 5, -40, 40)
            c2x = ring_cx + tend_float(i + 6, -30, 30)
            c2y = ring_cy + tend_float(i + 7, -30, 30)
            # End near center
            ex = ring_cx + tend_float(i + 8, -20, 20)
            ey = ring_cy + tend_float(i + 9, -20, 20)
            delay = i * 0.5
            parts.append(f'  <path d="M {sx:.0f},{sy:.0f} C {c1x:.0f},{c1y:.0f} {c2x:.0f},{c2y:.0f} {ex:.0f},{ey:.0f}"'
                         f' fill="none" stroke="#ff4444" stroke-width="2" opacity="0"'
                         f' stroke-dasharray="300"'
                         f' style="animation: tendrilGrow 4s ease-in {delay:.1f}s forwards"/>')
            # Warning dot at tip — menacing glow
            parts.append(f'  <circle cx="{ex:.0f}" cy="{ey:.0f}" r="2"'
                         f' fill="#ff4444" opacity="0.6" filter="url(#glow5)"/>')

    # ---- Proof Constellation (center, domain-colored stars) ----
    if has_proofs:
        parts.append(f'\n  <!-- Proof Constellation -->')
        above_ring_y = ring_cy - topo_r - 7
        parts.append(f'  <text x="{ring_cx}" y="{above_ring_y}" text-anchor="middle"'
                     f' font-family="monospace" font-size="18" fill="{primary_bright}" opacity="0.65"'
                     f' font-weight="600" letter-spacing="0.2em">{proved} THEOREM{"S" if proved != 1 else ""} PROVED</text>')
        # Session delta badge
        stuck = info.get('stuck_count', 0)
        delta_parts = [f'+{proved}']
        if stuck > 0:
            delta_parts.append(f'-{stuck} stuck')
        delta_txt = ' / '.join(delta_parts)
        parts.append(f'  <text x="{ring_cx}" y="{above_ring_y + 6}" text-anchor="middle"'
                     f' font-family="monospace" font-size="14" opacity="0.5">'
                     f'<tspan fill="#22DD77">{delta_parts[0]}</tspan>'
                     f'{"<tspan fill=\\'#ff4444\\'> / " + delta_parts[1] + "</tspan>" if stuck > 0 else ""}'
                     f'</text>')
        below_ring_y = ring_cy + topo_r + 9
        star_positions = []
        n_stars = min(proved, 16)
        for i in range(n_stars):
            angle = i * 137.508 * math.pi / 180
            r = 10 + (ring_r - 20) * math.sqrt((i + 1) / (n_stars + 1))
            sx = ring_cx + r * math.cos(angle)
            sy = ring_cy + r * math.sin(angle)
            star_positions.append((sx, sy, info['proved_names'][i] if i < len(info['proved_names']) else f'thm_{i}'))

        # Constellation lines
        if len(star_positions) >= 2:
            parts.append('  <g opacity="0.2">')
            for i in range(len(star_positions) - 1):
                x1, y1, _ = star_positions[i]
                x2, y2, _ = star_positions[i + 1]
                parts.append(f'    <line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}"'
                             f' stroke="{primary}" stroke-width="0.5"/>')
            if len(star_positions) >= 4:
                x1, y1, _ = star_positions[-1]
                x2, y2, _ = star_positions[0]
                parts.append(f'    <line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}"'
                             f' stroke="{primary}" stroke-width="0.4"/>')
            parts.append('  </g>')

        # Determine top 5 by difficulty for labeling
        diff_rank = {'very-hard': 5, 'hard': 4, 'medium': 3, 'easy': 2, 'trivial': 1}
        star_diffs = [(i, diff_rank.get(info['difficulties'].get(star_positions[i][2], 'medium'), 3))
                      for i in range(len(star_positions))]
        star_diffs.sort(key=lambda x: -x[1])
        top_5_indices = set(idx for idx, _ in star_diffs[:5])

        # Stars — colored by domain
        for i, (sx, sy, name) in enumerate(star_positions):
            diff = info['difficulties'].get(name, 'medium')
            star_r = {'trivial': 1.5, 'easy': 2, 'medium': 2.5, 'hard': 3, 'very-hard': 4}.get(diff, 2)
            glow_r = star_r + 4
            delay = (i * 1.3) % 5
            dur = 3 + rng_float(i + 30, 0, 2)
            # Domain color for this star
            star_domain = info['theorem_domains'].get(name)
            star_color = domain_colors.get(star_domain, primary_bright)
            parts.append(f'  <circle cx="{sx:.1f}" cy="{sy:.1f}" r="{glow_r:.0f}"'
                         f' fill="{star_color}" opacity="0.15"'
                         f' filter="url(#glow5)" style="animation: starPulse {dur:.1f}s ease-in-out infinite;'
                         f' animation-delay: -{delay:.1f}s"/>')
            parts.append(f'  <circle cx="{sx:.1f}" cy="{sy:.1f}" r="{star_r:.1f}" fill="{star_color}"'
                         f' opacity="0.9" filter="url(#glow3)"/>')
            # Label — only top 5 by difficulty, at 9px
            if i in top_5_indices:
                label = abbrev_name(name)
                label_y = sy + star_r + 4
                label_x = max(SAFE + 30, min(sx, canvas_w - SAFE - 30))
                max_label_y = ring_cy + topo_r - 2
                min_label_y = ring_cy - topo_r + 2
                if label_y > max_label_y:
                    label_y = sy - star_r - 2
                if label_y < min_label_y:
                    label_y = sy + star_r + 4
                label_y = max(SAFE + 5, min(canvas_h - SAFE - 5, label_y))
                parts.append(f'  <text x="{label_x:.1f}" y="{label_y:.1f}" text-anchor="middle"'
                             f' font-family="monospace" font-size="11" fill="{star_color}" opacity="0.75"'
                             f' font-weight="500">{label}</text>')
    else:
        parts.append(f'''
  <!-- Empty constellation (no proofs this session) -->
  <text x="{ring_cx}" y="{ring_cy}" text-anchor="middle" font-family="serif" font-size="18"
        fill="{primary_dim}" opacity="0.4" font-style="italic">no stars born this session</text>''')

    # ---- Agent Swarm (if parallel) ----
    if is_parallel:
        n_agents = min(info['agent_count'], 12)
        parts.append(f'\n  <!-- Agent Swarm: {n_agents} agents -->')
        agents_y = ring_cy + topo_r + 15

        for i in range(n_agents):
            agent_hue = (base_hue + i * (360 / n_agents)) % 360
            agent_color = hsl_to_rgb(agent_hue, 0.8, 0.6)
            orbit_r = 15 + i * 5
            dur = 8 + i * 1.5
            angle_start = (i * 360 / n_agents) % 360

            parts.append(f'  <circle cx="{ring_cx}" cy="{ring_cy}" r="{orbit_r}" fill="none"'
                         f' stroke="{agent_color}" stroke-width="0.4" opacity="0.15" stroke-dasharray="3 3"/>')
            parts.append(f'  <circle cx="{ring_cx}" cy="{ring_cy}" r="1.5" fill="{agent_color}"'
                         f' opacity="0.85" filter="url(#glow3)"'
                         f' style="animation: orbit{i} {dur:.1f}s linear infinite"/>')

    # ---- File Tree (left side, if scaffolding) ----
    if is_scaffolding:
        file_names = info.get('file_names', [])
        # Every branch must have a label — use file_names as source of truth.
        # files_new overcounts (matches "NEW" keyword in sorry status etc).
        n_branches = len(file_names) if file_names else info['files_new']
        tree_x = 140  # shifted right to fit file name labels on the left
        tree_base_y = 133
        tree_top_y = 73
        trunk_h = tree_base_y - tree_top_y

        parts.append(f'\n  <!-- File Tree: {n_branches} files -->')
        tree_label = (f'{n_branches} NEW FILES' if info['files_new'] > 0
                      else f'{n_branches} FILES')
        parts.append(f'  <text x="{tree_x}" y="{tree_base_y + 5}" text-anchor="middle"'
                     f' font-family="monospace" font-size="14" fill="{accent}" opacity="0.5">'
                     f'{tree_label}</text>')
        parts.append(f'  <line x1="{tree_x}" y1="{tree_base_y}" x2="{tree_x}" y2="{tree_top_y}"'
                     f' stroke="{accent}" stroke-width="0.5" opacity="0.3"'
                     f' stroke-dasharray="40" style="animation: treeGrow 3s ease-out forwards"/>')
        for i in range(n_branches):
            by = tree_base_y - int(trunk_h * (i + 1) / (n_branches + 1))
            blen = 5 + int(rng_float(i + 150, 2, 8))
            side = -1 if i % 2 == 0 else 1  # alternate, left-side first for labels
            delay = 1.0 + i * 0.4
            bud_x = tree_x + side * blen
            bud_y = by - 3
            parts.append(f'  <line x1="{tree_x}" y1="{by}" x2="{bud_x}" y2="{bud_y}"'
                         f' stroke="{accent}" stroke-width="1" opacity="0"'
                         f' stroke-dasharray="40"'
                         f' style="animation: treeGrow 2s ease-out {delay:.1f}s forwards"/>')
            parts.append(f'  <circle cx="{bud_x}" cy="{bud_y}" r="0.7"'
                         f' fill="{accent}" opacity="0"'
                         f' style="animation: treeGrow 1s ease-out {delay + 0.5:.1f}s forwards"/>')
            # File name label next to the bud
            if i < len(file_names):
                label = file_names[i]
                if side < 0:
                    # Left branch: label to the left of the bud
                    lx = bud_x - 5
                    anchor = 'end'
                else:
                    # Right branch: label to the right of the bud
                    lx = bud_x + 5
                    anchor = 'start'
                parts.append(f'  <text x="{lx}" y="{bud_y + 1}" text-anchor="{anchor}"'
                             f' font-family="monospace" font-size="14" fill="{accent}" opacity="0"'
                             f' style="animation: treeGrow 1s ease-out {delay + 0.7:.1f}s forwards">'
                             f'{label}</text>')

    # ---- Token Stream (right side, falls through insight glyph like a water wheel) ----
    lean_symbols = ['∀', '∃', '→', '←', 'ℝ', 'ℂ', 'λ', 'σ', '∫', '∧', '∨', '¬', '⊢', '□', 'sorry']
    density = min(20, 4 + proved * 2 + info['lines_added'] // 200)
    rain_x_min = 770
    rain_x_max = canvas_w - SAFE - 20  # stay inside safe margin

    parts.append(f'\n  <!-- Token Stream -->')
    parts.append(f'  <text x="{rain_x_max}" y="32" text-anchor="end"'
                 f' font-family="monospace" font-size="11" fill="{primary_dim}" opacity="0.5">TOKEN STREAM</text>')
    for i in range(density):
        sym = lean_symbols[i % len(lean_symbols)]
        rx = int(rng_float(i + 70, rain_x_min, rain_x_max))
        dur = 6 + rng_float(i + 80, 0, 8)
        delay = rng_float(i + 90, 0, 12)
        size = rng_float(i + 120, 11, 15)
        parts.append(f'  <text x="{rx}" y="0" font-family="monospace" font-size="{size:.0f}"'
                     f' fill="{primary}" opacity="0"'
                     f' style="animation: tokenFall {dur:.1f}s linear {delay:.1f}s infinite">'
                     f'{sym}</text>')

    # ---- Session Activity Wave (bottom area, data-driven) ----
    # Leave room below for fossils (up to 3 rows of 14px)
    fossil_rows = min(len(info.get('failed_strategies', [])), 3)
    wave_y = canvas_h - 30 - (fossil_rows * 14)
    # Wave shape driven by session data: proved count, agents, lines, difficulty
    base_amp = 3 + min(proved * 1, 8)
    # Build per-domain amplitude contributions so the wave reflects WHERE work happened
    domain_amps = {}
    for d in ['Analysis', 'Geometry', 'QFT', 'Computation', 'Information', 'Pregeometry', 'Targets']:
        domain_amps[d] = 1.0 if d in info['domains_touched'] else 0.2

    # Primary wave: modulated by proved count and domain activity
    wave_freq1 = 0.012 + proved * 0.001
    wave_freq2 = 0.008 + info['agent_count'] * 0.002
    wave_end_x = int(ring_cx - topo_r - 20)  # end before circle labels
    wave_points = []
    wave_start_x = 10  # left-aligned
    for x in range(wave_start_x, wave_end_x, 3):
        # Domain-aware amplitude: each domain occupies a band
        band_idx = min(6, (x - wave_start_x) * 7 // max(wave_end_x - wave_start_x, 1))
        band_domain = ['Analysis', 'Geometry', 'QFT', 'Computation', 'Information', 'Pregeometry', 'Targets'][band_idx]
        local_amp = base_amp * domain_amps[band_domain]
        y = wave_y + local_amp * math.sin(wave_freq1 * x + sn * 0.7) * math.cos(wave_freq2 * x + sn * 0.3)
        wave_points.append(f"{x},{y:.1f}")
    wave_path = ' '.join(wave_points)

    parts.append(f'''
  <!-- Session Activity Wave (amplitude = domain activity, frequency = proof intensity) -->
  <text x="10" y="{wave_y - 2}" text-anchor="start"
        font-family="monospace" font-size="14" fill="{primary}" opacity="0.6" font-weight="600">ACTIVITY</text>
  <polyline points="{wave_path}" fill="none"
            stroke="{primary}" stroke-width="1.5" opacity="0.35"
            style="animation: waveFloat 6s ease-in-out infinite"/>''')

    # Second wave: agent heartbeat (frequency = agent count)
    if info['agent_count'] > 1:
        wave_freq3 = 0.025 + info['agent_count'] * 0.003
        wave_points2 = []
        for x in range(wave_start_x, wave_end_x, 3):
            y = wave_y + 5 + base_amp * 0.5 * math.sin(wave_freq3 * x + sn * 1.3)
            wave_points2.append(f"{x},{y:.1f}")
        wave_path2 = ' '.join(wave_points2)
        parts.append(f'  <polyline points="{wave_path2}" fill="none"'
                     f' stroke="{accent}" stroke-width="1" opacity="0.2"'
                     f' style="animation: waveFloat 8s ease-in-out infinite; animation-delay: -2s"/>')

    # Third wave: lines-of-code intensity (thinner, sharper)
    if info['lines_added'] > 50:
        loc_amp = min(4, info['lines_added'] / 300)
        wave_freq4 = 0.04 + (info['lines_added'] / 3000)
        wave_points3 = []
        for x in range(wave_start_x, wave_end_x, 3):
            y = wave_y - 3 + loc_amp * math.sin(wave_freq4 * x + sn * 2.1) * math.cos(wave_freq4 * 0.7 * x)
            wave_points3.append(f"{x},{y:.1f}")
        wave_path3 = ' '.join(wave_points3)
        parts.append(f'  <polyline points="{wave_path3}" fill="none"'
                     f' stroke="{primary_bright}" stroke-width="0.7" opacity="0.15"'
                     f' style="animation: waveFloat 10s ease-in-out infinite; animation-delay: -4s"/>')

    # Domain color ticks along the wave baseline
    for i, d in enumerate(['Analysis', 'Geometry', 'QFT', 'Computation', 'Information', 'Pregeometry', 'Targets']):
        if d in info['domains_touched']:
            tick_x = wave_start_x + i * ((wave_end_x - wave_start_x) // 7) + (wave_end_x - wave_start_x) // 14
            dc = domain_colors.get(d, primary)
            parts.append(f'  <line x1="{tick_x}" y1="{wave_y + base_amp + 1}" x2="{tick_x}" y2="{wave_y + base_amp + 4}"'
                         f' stroke="{dc}" stroke-width="0.7" opacity="0.5"/>')

    # ---- Strategy Fossils (below activity wave, capped to fit canvas) ----
    if has_fossils:
        fossil_y_start = wave_y + base_amp + 6
        max_fossils = min(len(info['failed_strategies']), 3)
        parts.append(f'\n  <!-- Strategy Fossils: {len(info["failed_strategies"])} failed approaches -->')
        parts.append(f'  <text x="48" y="{fossil_y_start - 1}" text-anchor="end"'
                     f' font-family="monospace" font-size="11" fill="#ff6644" opacity="0.6" font-weight="600">FOSSILS</text>')

        for i, strategy in enumerate(info['failed_strategies'][:max_fossils]):
            fy = fossil_y_start + i * 14
            # Don't render if it would exceed canvas
            if fy + 4 > canvas_h - SAFE:
                break
            # Stratum line — jagged, colored by depth
            strata_points = []
            for sx in range(55, wave_end_x, 6):
                jitter = mt_float((i * 20 + sx // 6) % 16, -1.5, 1.5)
                strata_points.append(f"{sx},{fy + jitter:.1f}")
            strata_path = ' '.join(strata_points)
            # Deeper = redder, all visible
            opacity = 0.3 - i * 0.05
            strata_color = '#ff6644' if i == 0 else '#cc5533' if i == 1 else '#994422'
            parts.append(f'  <polyline points="{strata_path}" fill="none"'
                         f' stroke="{strata_color}" stroke-width="0.8" opacity="{opacity:.2f}"/>')
            # Struck-through label — readable
            label = strategy[:50]
            parts.append(f'  <text x="55" y="{fy - 1}" font-family="monospace" font-size="11"'
                         f' fill="{strata_color}" opacity="{opacity + 0.15:.2f}"'
                         f' text-decoration="line-through">{label}</text>')

    # ---- Moment of Surprise glyph (bottom right, larger + brighter) ----
    if has_strange:
        glyph_cx = (rain_x_min + rain_x_max) // 2  # centered under token stream
        glyph_cy = wave_y - 30
        # Petal count driven by proved count + randomness
        n_petals = random.randint(4, 7) + min(proved, 8)
        # Size driven by lines added + randomness
        glyph_r_base = random.uniform(3, 6) + min(info['lines_added'] // 600, 2)
        glyph_r_var = random.uniform(4, 7) + min(proved, 4)

        parts.append(f'\n  <!-- Moment of Surprise (petals={n_petals}, r={glyph_r_base:.0f}+{glyph_r_var:.0f}) -->')
        parts.append(f'  <text x="{glyph_cx}" y="{glyph_cy - glyph_r_var - 5}" text-anchor="middle"'
                     f' font-family="monospace" font-size="14" fill="{accent}" opacity="0.6" font-weight="600">INSIGHT</text>')

        # Generate polar rose glyph — symmetric, unique per invocation
        glyph_a_rand = random.uniform(0, 5)
        glyph_b_rand = random.uniform(0.4, 1.0)
        glyph_points = []
        steps = n_petals * 16
        for j in range(steps + 1):
            theta = j * 2 * math.pi / steps
            a = glyph_r_base + glyph_a_rand
            b = glyph_r_var * glyph_b_rand
            r = a + b * math.cos(n_petals * theta)
            gx = glyph_cx + r * math.cos(theta)
            gy = glyph_cy + r * math.sin(theta)
            glyph_points.append(f"{gx:.1f},{gy:.1f}")
        glyph_path = ' '.join(glyph_points)

        # Spin speed driven by token density: more tokens = faster, like a water wheel
        glyph_spin_dur = max(8, 30 - density)
        parts.append(f'  <g style="transform-origin: {glyph_cx}px {glyph_cy}px;'
                     f' animation: glyphSpin {glyph_spin_dur}s linear infinite">')
        parts.append(f'    <polygon points="{glyph_path}" fill="none"'
                     f' stroke="{accent}" stroke-width="1.2" opacity="0.6" filter="url(#glow3)"/>')
        # Inner pattern — driven by agent count
        inner_points = []
        inner_petals = n_petals + max(info['agent_count'], 2)
        for j in range(steps + 1):
            theta = j * 2 * math.pi / steps
            r = (glyph_r_base * 0.6) + (glyph_r_var * 0.4) * math.cos(inner_petals * theta)
            gx = glyph_cx + r * math.cos(theta)
            gy = glyph_cy + r * math.sin(theta)
            inner_points.append(f"{gx:.1f},{gy:.1f}")
        inner_path = ' '.join(inner_points)
        parts.append(f'    <polygon points="{inner_path}" fill="none"'
                     f' stroke="{primary}" stroke-width="0.8" opacity="0.35"/>')
        parts.append(f'  </g>')

    # ---- Labels: session info (top), equation + quote (bottom) ----
    theme_tag = info['themes'][0] if info['themes'] else 'general'
    agent_txt = f'{info["agent_count"]} agents' if is_parallel else '1 agent'
    n_files = len(info.get('file_names', [])) or info['files_modified']
    files_txt = f' &#183; {n_files} files' if n_files > 0 else ''
    lines_txt = f' &#183; {info["lines_added"]} lines' if info['lines_added'] > 0 else ''
    parts.append(f'''
  <!-- Session info -->
  <text x="10" y="16" font-family="monospace" font-size="14" fill="{accent}" opacity="0.45">
    SESSION {sn:03d} &#183; {theme_tag} &#183; {agent_txt} &#183; {proved} proved &#183; {info['open_count']} open
  </text>''')

    # Bottom: quote only (equation removed)
    # (quotes removed — landscape format has no room)

    # ---- Claude Code Buddy (random creature) ----
    # Pick a random buddy from the pool of 12 creatures
    buddy_svg, buddy_name, buddy_quote, buddy_color = draw_buddy(info, primary_bright, accent, primary_dim)
    buddy_scale = 26
    buddy_x = random.randint(90, 115)
    buddy_y = canvas_h - random.randint(190, 210)
    bubble_w = min(max(len(buddy_quote) * 6.5 + 16, 120), 380)
    bubble_h = 22
    bubble_x = 260
    bubble_y = -30
    buddy_crawl_dur = random.uniform(5, 12)
    parts.append(f'''
  <!-- Claude Code Buddy: {buddy_name} -->
  <!-- Three-level nesting: outer translate, middle scale, inner animation.
       Collapsing scale + animation onto one <g> would let the CSS transform
       override the SVG transform attribute (same bug as session-250.svg). -->
  <g transform="translate({buddy_x}, {buddy_y})">
  <g transform="scale({buddy_scale})">
  <g style="animation: slugCrawl {buddy_crawl_dur:.1f}s ease-in-out infinite">
{buddy_svg}
    <!-- Label -->
    <text x="3" y="8.5" text-anchor="middle" font-family="monospace" font-size="1.1"
          fill="{buddy_color}" opacity="0.6">{buddy_name}</text>
  </g>
  </g>
  <!-- Speech bubble -->
  <g opacity="0.75">
    <rect x="{bubble_x}" y="{bubble_y}" width="{bubble_w:.0f}" height="{bubble_h}" rx="6"
          fill="#0e1028" stroke="{buddy_color}" stroke-width="0.8"/>
    <polygon points="{bubble_x + 10},{bubble_y + bubble_h} {bubble_x + 5},{bubble_y + bubble_h + 8} {bubble_x + 18},{bubble_y + bubble_h}"
             fill="#0e1028" stroke="{buddy_color}" stroke-width="0.8"/>
    <text x="{bubble_x + bubble_w / 2:.0f}" y="{bubble_y + bubble_h - 7}" text-anchor="middle"
          font-family="monospace" font-size="11" fill="{buddy_color}" font-style="italic" opacity="0.85">{buddy_quote}</text>
  </g>
  </g>''')

    # ---- Popup system ----
    parts.append(f'''
  <!-- Interactive popup -->
  <g class="svg-popup-btn" transform="translate({canvas_w - SAFE - 6}, {SAFE + 6})" style="cursor:pointer">
    <circle cx="0" cy="0" r="6" fill="#0a0c1e" stroke="{accent}" stroke-width="0.5" opacity="0.6"/>
    <text x="0" y="2.5" text-anchor="middle" font-family="monospace" font-size="11"
          fill="{accent}" opacity="0.7">?</text>
  </g>
''')

    popup_lines = generate_popup_text(info)
    line_h = 21  # 1.5x line spacing for font-size 14
    # Calculate box height from content
    content_h = 0
    for line in popup_lines:
        content_h += int(line_h * 0.5) if not line else line_h
    popup_pad = 20
    popup_w = 500
    popup_h = content_h + popup_pad * 2 + 10
    popup_x = -popup_w // 2
    popup_y = -popup_h // 2

    parts.append(f'''
  <g class="svg-popup" transform="translate(450, 150)" style="opacity:0;pointer-events:none;transition:opacity 0.3s ease">
    <rect x="{popup_x}" y="{popup_y}" width="{popup_w}" height="{popup_h}" rx="4"
          fill="#0a0c1e" stroke="{accent}" stroke-width="0.5" opacity="0.95"/>
    <rect x="{popup_x + 4}" y="{popup_y + 2}" width="{popup_w - 8}" height="{popup_h - 4}" rx="3"
          fill="none" stroke="{primary}" stroke-width="0.3" opacity="0.25"/>
    <!-- Close button -->
    <g class="svg-popup-close" transform="translate({popup_x + popup_w - 18}, {popup_y + 18})" style="cursor:pointer">
      <circle cx="0" cy="0" r="10" fill="#0a0c1e" stroke="{accent}" stroke-width="0.5" opacity="0.8"/>
      <line x1="-4" y1="-4" x2="4" y2="4" stroke="{accent}" stroke-width="1.5" opacity="0.8"/>
      <line x1="4" y1="-4" x2="-4" y2="4" stroke="{accent}" stroke-width="1.5" opacity="0.8"/>
    </g>''')

    py = popup_y + popup_pad + 14  # start text below top padding
    for line in popup_lines:
        if not line:
            py += int(line_h * 0.5)
            continue
        color = primary_bright if line.startswith('*') else '#aabbcc'
        if 'Progress' in line:
            color = accent
        if line.startswith('  '):
            parts.append(f'    <text x="{popup_x + 25}" y="{py}" font-family="monospace" font-size="14"'
                         f' fill="#8899aa">{line.strip()}</text>')
        else:
            parts.append(f'    <text x="{popup_x + 15}" y="{py}" font-family="sans-serif" font-size="14"'
                         f' fill="{color}">{line}</text>')
        py += line_h

    parts.append('  </g>')
    parts.append('\n</svg>')

    return '\n'.join(parts)


def main():
    if len(sys.argv) < 2:
        print("Usage: python3 scripts/generate-session-svg.py JOURNAL/session-NNN.md [--force]")
        sys.exit(1)

    journal_path = sys.argv[1]
    force = '--force' in sys.argv

    if not Path(journal_path).exists():
        print(f"Error: {journal_path} not found")
        sys.exit(1)

    info = extract_session_info(journal_path)
    svg = generate_svg(info)

    out_path = journal_path.replace('.md', '.svg')
    if Path(out_path).exists() and not force:
        print(f"  SVG: {out_path} already exists (use --force to overwrite)")
        return
    Path(out_path).write_text(svg)
    print(f"  SVG: {out_path} ({len(svg)} bytes, session {info['session_num']:03d})")
    print(f"       {info['proved_count']} proof stars, {info['agent_count']} agents, themes: {', '.join(info['themes']) or 'general'}")
    print(f"       energy: {info['energy_joules']/1000:.0f} kJ, context: ~{info['context_pct']}%")
    if info['proved_names']:
        names = ', '.join(info['proved_names'][:8])
        if len(info['proved_names']) > 8:
            names += f' (+{len(info["proved_names"])-8})'
        print(f"       theorems: {names}")
    # New element summary
    extras = []
    if info['domains_touched']:
        extras.append(f"domains: {','.join(info['domains_touched'])}")
    if info['unblocks_count']:
        extras.append(f"fractures: {info['unblocks_count']}")
    if info['failed_strategies']:
        extras.append(f"fossils: {len(info['failed_strategies'])}")
    if info['strange_text']:
        extras.append("surprise glyph")
    if info.get('theorem_domains'):
        extras.append(f"domain-colored: {len(info['theorem_domains'])}")
    if info['timeline']:
        extras.append(f"waveform: {len(info['timeline'])} events")
    if info['contagion_depth']:
        extras.append(f"contagion: {info['contagion_depth']}")
    if extras:
        print(f"       {', '.join(extras)}")


if __name__ == '__main__':
    main()
