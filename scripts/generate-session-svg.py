#!/usr/bin/env python3
"""Generate a unique animated SVG visualization for each session journal.

Usage: python3 scripts/generate-session-svg.py JOURNAL/session-NNN.md [--force]

Every visual element is a METAPHOR for something real:
  - Energy Thermometer (left) = Landauer energy cost of proving theorems
  - Proof Constellation (center) = stars born this session (each proved theorem)
  - Agent Swarm (center, parallel only) = electrons orbiting the orchestrator
  - Token Rain (right) = the stream of consciousness (Lean symbols falling)
  - Context Gauge (bottom) = working memory capacity
  - Proof Orbit Ring (center) = expanding frontier of knowledge
  - Entropy Wave (bottom edge) = Shannon entropy of the session
  - Session Heartbeat (background) = the computational organism's pulse
  - File Tree (left, scaffolding only) = code growing like a tree
  - Difficulty Spectrum (top, if proofs) = resistance overcome
"""

import sys
import re
import math
import hashlib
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
        # Find all subsection headers with "proved" in them
        # Then capture all bullet-backtick names until the next ### or ## header
        for block_m in re.finditer(r'###[^\n]*proved[^\n]*\n((?:(?!###|##)[^\n]*\n)*)', psec, re.I):
            block = block_m.group(1)
            for line_m in re.finditer(r'^\s*-\s+`(\w+)`', block, re.M):
                name = line_m.group(1)
                # Get the full line to check for exclusions
                line_start = line_m.start()
                line_end = block.find('\n', line_start)
                if line_end == -1:
                    line_end = len(block)
                full_line = block[line_start:line_end]
                # Exclude lines that indicate NOT proved
                if re.search(r"sorry'd|sorry|placeholder|blocked|stuck|remains sorry|upgraded.*sorry", full_line, re.I):
                    continue
                proved.add(name)

    # Pattern 6: backtick names after a bullet that end with "PROVED" or "sorry-free"
    for m in re.finditer(r'^\s*-\s+`(\w+)`.*?(?:PROVED|sorry.free|done)', text, re.M | re.I):
        proved.add(m.group(1))

    # Pattern 7: comma-separated backtick names on a single line (e.g. `a`, `b` — description)
    if proved_section:
        psec = proved_section.group(1)
        for block_m in re.finditer(r'###[^\n]*proved[^\n]*\n((?:(?!###|##)[^\n]*\n)*)', psec, re.I):
            block = block_m.group(1)
            for line in block.split('\n'):
                if not line.strip().startswith('-'):
                    continue
                if re.search(r"sorry|placeholder|blocked|stuck", line, re.I):
                    continue
                # Find all backtick names on this line
                names_on_line = re.findall(r'`(\w+)`', line)
                for name in names_on_line:
                    proved.add(name)

    info['proved_names'] = sorted(proved)
    info['proved_count'] = len(proved)

    # Scanner counts — try most specific pattern first
    m = re.search(r'Scanner:\s*(\d+)\s+open.*?(\d+)\s+done', text)
    if m:
        info['open_count'] = int(m.group(1))
        info['done_count'] = int(m.group(2))
    else:
        # "NNN open ... NNN done" anywhere in sorry status section
        sorry_changes = re.search(r'## Sorry status changes(.*?)(?:\n## |\Z)', text, re.S)
        if sorry_changes:
            m2 = re.search(r'(\d+)\s+open.*?(\d+)\s+done', sorry_changes.group(1))
            if m2:
                info['open_count'] = int(m2.group(1))
                info['done_count'] = int(m2.group(2))
    # Fallback: "~NNN open" pattern
    if info['open_count'] == 0:
        m = re.search(r'~?(\d+)\s+open', text)
        if m:
            info['open_count'] = int(m.group(1))

    # Files modified — count from table or bullet list
    info['files_modified'] = len(re.findall(r'`[^`]*\.lean`',
        re.search(r'## Files modified(.*?)(?:\n## |\Z)', text, re.S).group(1) if re.search(r'## Files modified', text) else ''))
    if info['files_modified'] == 0:
        info['files_modified'] = len(re.findall(r'\.lean', text[:]))  # rough fallback
        info['files_modified'] = min(info['files_modified'], 30)  # cap

    # New files
    info['files_new'] = len(re.findall(r'\bNEW\b', text))

    # Lines added — try "+N/-M" format first (e.g. "+635/-421 lines"), then fallbacks
    files_section = re.search(r'## Files modified(.*?)(?:\n## |\Z)', text, re.S)
    fsec = files_section.group(1) if files_section else ''
    for m in re.finditer(r'\+(\d+)/-\d+', fsec):
        info['lines_added'] += int(m.group(1))
    if info['lines_added'] == 0:
        # Try "N lines" or "N new lines" patterns
        for m in re.finditer(r'(\d{2,})\s+(?:new\s+)?lines', fsec):
            info['lines_added'] += int(m.group(1))
    if info['lines_added'] == 0:
        # Try "(+N" patterns
        for m in re.finditer(r'\(\+(\d+)', fsec):
            info['lines_added'] += int(m.group(1))
    if info['lines_added'] == 0:
        # Try table format: | `file.lean` | 256 | NEW |
        for m in re.finditer(r'\|\s*\+?(\d+)\s*\|\s*(?:NEW|new|modified)', fsec):
            info['lines_added'] += int(m.group(1))
    if info['lines_added'] == 0:
        # Last resort: "Total: NNNN new"
        m = re.search(r'Total:?\s*(\d+)\s+new', fsec)
        if m:
            info['lines_added'] = int(m.group(1))

    # FILE SORRY-FREE mentions
    info['sorry_free_files'] = len(re.findall(r'SORRY.FREE', text, re.I))

    # Statement bugs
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
    # Skip header rows (Target, Expected, Actual are column headers)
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


def difficulty_color(diff):
    """Return a color for difficulty level."""
    return {
        'trivial': '#44cc66',
        'easy': '#66dd44',
        'medium': '#ddcc22',
        'hard': '#ee8822',
        'very-hard': '#ee3333',
        'blocked': '#888888',
    }.get(diff, '#aaaaaa')


def difficulty_width(diff):
    """Return relative width weight for difficulty."""
    return {
        'trivial': 1,
        'easy': 1.5,
        'medium': 2.5,
        'hard': 4,
        'very-hard': 6,
        'blocked': 0,
    }.get(diff, 2)


def abbrev_name(name, max_len=12):
    """Abbreviate a theorem name for labeling."""
    if len(name) <= max_len:
        return name
    # Try to keep meaningful parts
    # Remove common prefixes
    for prefix in ['hamilton_', 'dispatch', 'spectral', 'proof_', 'theorem_']:
        if name.startswith(prefix) and len(name) - len(prefix) >= 4:
            name = name[len(prefix):]
            break
    if len(name) <= max_len:
        return name
    # Split on underscore, take first+last
    parts = name.split('_')
    if len(parts) >= 3:
        result = parts[0][:4] + '_' + parts[-1][:6]
        return result[:max_len]
    return name[:max_len-1] + '.'


def theme_equation(themes):
    """Return a physics equation relevant to the session's theme."""
    if 'quantum' in themes:
        return 'S = 2 - 2&#8730;2 &#8776; -0.83'  # Bell/CHSH
    if 'pregeometry' in themes:
        return 'G&#x1D707;&#x1D708; = 8&#960;G T&#x1D707;&#x1D708;'  # Einstein
    if 'computation' in themes:
        return 'K(x) = min{|p| : U(p)=x}'  # Kolmogorov
    if 'analysis' in themes:
        return 'T = &#8747; &#955; dE(&#955;)'  # Spectral theorem
    if 'qft' in themes:
        return 'S = &#8747; tr(F &#8743; &#8902;F)'  # Yang-Mills
    if 'darwinism' in themes:
        return '&#961; = &#8721; p&#x1D62; |&#x1D6F9;&#x1D62;&#10217;&#10216;&#x1D6F9;&#x1D62;|'
    if 'information' in themes:
        return 'S &#8804; 2&#960;RE / &#8463;c'  # Bekenstein
    if 'scaffolding' in themes:
        return 'lake build &#10003;'
    if 'debugging' in themes:
        return '#check &#8230; error'
    return 'T = &#8747; &#955; dE(&#955;)'


def theme_quote(themes, sn):
    """Return a relevant quote rotated by session number."""
    quotes = []
    if 'quantum' in themes:
        quotes += [
            '"No elementary phenomenon is a phenomenon until it is a recorded phenomenon." &#8212; Wheeler',
            '"God does not play dice." "Stop telling God what to do." &#8212; Einstein & Bohr',
        ]
    if 'pregeometry' in themes:
        quotes += [
            '"Spacetime tells matter how to move; matter tells spacetime how to curve." &#8212; Wheeler',
            '"The boundary of a boundary is zero." &#8212; Wheeler',
        ]
    if 'computation' in themes:
        quotes += [
            '"A proof is a program; the formula it proves is the type." &#8212; Curry-Howard',
            '"The complexity of a string is the length of its shortest description." &#8212; Kolmogorov',
        ]
    if 'analysis' in themes:
        quotes += [
            '"The spectrum is the shadow the operator casts on the real line." &#8212; Reed &amp; Simon',
        ]
    if not quotes:
        quotes = [
            '"It from Bit." &#8212; J.A. Wheeler',
            '"Every it &#8212; every particle, every field &#8212; derives from bits." &#8212; Wheeler',
            '"The universe is a self-excited circuit." &#8212; Wheeler',
        ]
    return quotes[sn % len(quotes)]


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
        names = ', '.join(info['proved_names'][:6])
        if len(info['proved_names']) > 6:
            names += f' (+{len(info["proved_names"])-6})'
        lines.append(f"* {proved} stars = {proved} theorems proved")
        lines.append(f"  ({names})")

    if info['agent_count'] > 1:
        lines.append(f"* {info['agent_count']} orbiting dots = parallel agents")

    if info['files_new'] >= 3:
        lines.append(f"* Tree = {info['files_new']} new files created")

    energy_kj = info['energy_joules'] / 1000
    if energy_kj > 0:
        log_ratio = int(math.log10(max(info['energy_joules'], 1) / 1e-15)) if info['energy_joules'] > 0 else 0
        lines.append(f"* Energy: {energy_kj:.0f} kJ (10^{log_ratio} x Landauer floor)")
    else:
        lines.append(f"* Energy: 0 kJ (no proofs = no heat)")

    lines.append(f"* Token rain density = computation intensity")
    lines.append(f"* Context: ~{info['context_pct']}% of 1M window")
    lines.append(f"* Entropy wave = information content")
    lines.append("")
    lines.append(f"Progress: {done} proved / {open_c} open")

    return lines


def generate_svg(info: dict) -> str:
    """Generate a unique SVG visualization from session info."""

    sn = info['session_num']
    proved = info['proved_count']

    # ---- Color derivation ----
    hue_pool = [30, 40, 50, 60, 160, 170, 180, 190, 200, 210, 270, 280, 290, 320, 330, 340]
    base_hue = hue_pool[sn % len(hue_pool)]
    accent_hue = (base_hue + 160) % 360
    warm_hue = (base_hue + 30) % 360

    primary = hsl_to_rgb(base_hue, 0.85, 0.62)
    primary_bright = hsl_to_rgb(base_hue, 0.95, 0.75)
    primary_dim = hsl_to_rgb(base_hue, 0.6, 0.45)
    accent = hsl_to_rgb(accent_hue, 0.75, 0.60)
    warm = hsl_to_rgb(warm_hue, 0.8, 0.65)

    # Theme-specific accent overrides
    if 'pregeometry' in info['themes']:
        accent = '#00ffcc'  # cosmic teal
    elif 'quantum' in info['themes']:
        accent = '#ff6eb4'  # quantum pink
    elif 'computation' in info['themes']:
        accent = '#44ff88'  # digital green

    # Deterministic RNG from session number
    rng = hashlib.md5(f"physproof-{sn}".encode()).digest()

    def rng_float(idx, lo=0.0, hi=1.0):
        """Deterministic float in [lo, hi] from index."""
        return lo + (rng[idx % 16] / 255.0) * (hi - lo)

    # Feature flags
    has_proofs = proved > 0
    is_parallel = info['agent_count'] > 1
    is_scaffolding = 'scaffolding' in info['themes'] and info['files_new'] >= 3
    energy_kj = info['energy_joules'] / 1000.0

    # ---- Build SVG ----
    parts = []

    # Agent swarm animation keyframes (per-agent, with hardcoded orbit radii)
    agent_keyframes = ''
    if is_parallel:
        for i in range(min(info['agent_count'], 12)):
            angle_start = (i * 360 / info['agent_count']) % 360
            orbit_r = 30 + i * 8
            agent_keyframes += f'''
      @keyframes orbit{i} {{
        0% {{ transform: rotate({angle_start}deg) translateX({orbit_r}px) rotate(-{angle_start}deg); opacity: 0.9; }}
        100% {{ transform: rotate({angle_start + 360}deg) translateX({orbit_r}px) rotate(-{angle_start + 360}deg); opacity: 0.9; }}
      }}'''

    # Token rain keyframes
    token_keyframes = '''
      @keyframes tokenFall {
        0% { transform: translateY(-20px); opacity: 0; }
        10% { opacity: 0.7; }
        90% { opacity: 0.4; }
        100% { transform: translateY(520px); opacity: 0; }
      }'''

    # File tree grow animation
    tree_keyframes = ''
    if is_scaffolding:
        tree_keyframes = '''
      @keyframes treeGrow {
        0% { stroke-dashoffset: 40; opacity: 0; }
        50% { opacity: 0.7; }
        100% { stroke-dashoffset: 0; opacity: 0.7; }
      }'''

    parts.append(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 500" preserveAspectRatio="xMidYMid meet">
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
    <filter id="blur3"><feGaussianBlur stdDeviation="3"/></filter>
    <filter id="blur5"><feGaussianBlur stdDeviation="5"/></filter>
    <filter id="blur8"><feGaussianBlur stdDeviation="8"/></filter>
    <filter id="glow3"><feGaussianBlur stdDeviation="3" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <filter id="glow5"><feGaussianBlur stdDeviation="5" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <filter id="glow8"><feGaussianBlur stdDeviation="8" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <style>
      @keyframes breathe {{ 0%,100% {{ opacity:1 }} 50% {{ opacity:0.6 }} }}
      @keyframes starPulse {{ 0%,100% {{ r:3; opacity:0.95 }} 50% {{ r:5; opacity:0.6 }} }}
      @keyframes heartPulse {{ 0%,100% {{ r: 120; opacity: 0.04 }} 50% {{ r: 140; opacity: 0.08 }} }}
      @keyframes waveFloat {{ 0%,100% {{ transform:translateY(0) }} 50% {{ transform:translateY(-3px) }} }}
      @keyframes textGlow {{ 0%,100% {{ opacity:0.5 }} 50% {{ opacity:0.3 }} }}
      @keyframes ringBreathe {{ 0%,100% {{ stroke-opacity:0.2 }} 50% {{ stroke-opacity:0.35 }} }}
      @keyframes gaugeShine {{ 0%,100% {{ opacity:0.7 }} 50% {{ opacity:0.9 }} }}{token_keyframes}{agent_keyframes}{tree_keyframes}
      .svg-popup {{ opacity: 0; pointer-events: none; transition: opacity 0.3s ease; }}
      .svg-popup.show {{ opacity: 1; pointer-events: auto; }}
      .svg-popup-btn {{ cursor: pointer; }}
    </style>
  </defs>

  <!-- Background -->
  <rect width="900" height="500" fill="url(#bgGrad)"/>''')

    # ---- 8. Session Heartbeat (background, always) ----
    heartbeat_size = 100 + min(proved * 8, 80)
    parts.append(f'''
  <!-- Session Heartbeat -->
  <circle cx="450" cy="250" r="{heartbeat_size}" fill="url(#heartbeat)"
          style="animation: heartPulse 4s ease-in-out infinite"/>''')

    # ---- Background star field (faint, unique per session) ----
    parts.append('  <g opacity="0.2">')
    for i in range(12):
        sx = int(rng_float(i, 30, 870))
        sy = int(rng_float(i + 50, 20, 180))
        sr = rng_float(i + 100, 0.3, 0.9)
        parts.append(f'    <circle cx="{sx}" cy="{sy}" r="{sr:.1f}" fill="#fff"/>')
    parts.append('  </g>')

    # ---- 1. Energy Thermometer (left edge, always) ----
    thermo_x = 22
    thermo_top = 50
    thermo_bot = 440
    thermo_h = thermo_bot - thermo_top
    max_energy_kj = 2000  # cap for display
    fill_frac = min(1.0, energy_kj / max_energy_kj) if energy_kj > 0 else 0.02
    fill_h = max(8, int(thermo_h * fill_frac))
    fill_top = thermo_bot - fill_h

    parts.append(f'''
  <!-- Energy Thermometer -->
  <rect x="{thermo_x}" y="{thermo_top}" width="14" height="{thermo_h}" rx="7"
        fill="#0a0c1e" stroke="{primary_dim}" stroke-width="0.5" opacity="0.6"/>
  <rect x="{thermo_x+1}" y="{fill_top}" width="12" height="{fill_h}" rx="6"
        fill="url(#thermoGrad)" opacity="0.85"
        style="animation: breathe 6s ease-in-out infinite"/>
  <!-- Landauer floor tick -->
  <line x1="{thermo_x}" y1="{thermo_bot-1}" x2="{thermo_x+14}" y2="{thermo_bot-1}"
        stroke="#2244aa" stroke-width="0.5" opacity="0.5"/>
  <text x="{thermo_x+18}" y="{thermo_bot+3}" font-family="monospace" font-size="7"
        fill="#5577aa" opacity="0.5">10&#x207B;&#xB9;&#x2075; J</text>
  <!-- Thermometer label -->
  <text x="{thermo_x+7}" y="{thermo_bot+14}" text-anchor="middle"
        font-family="monospace" font-size="9" fill="{primary_dim}" opacity="0.6"
        writing-mode="lr">ENERGY</text>''')

    # Energy label
    if energy_kj >= 1:
        parts.append(f'''  <text x="{thermo_x+7}" y="{thermo_top-6}" text-anchor="middle"
        font-family="monospace" font-size="10" fill="{warm}" opacity="0.85">{energy_kj:.0f} kJ</text>''')
    else:
        parts.append(f'''  <text x="{thermo_x+7}" y="{thermo_top-6}" text-anchor="middle"
        font-family="monospace" font-size="9" fill="#5577aa" opacity="0.6">0 kJ</text>''')

    # ---- 10. Difficulty Spectrum Bar (vertical, left side, if proofs > 0) ----
    if has_proofs:
        spec_x = 44
        spec_top = 50
        spec_h = 390
        # Compute segment heights
        segments = []
        for name in info['proved_names'][:20]:
            diff = info['difficulties'].get(name, 'medium')
            if diff == 'blocked':
                continue
            segments.append((name, diff, difficulty_width(diff)))
        if segments:
            total_weight = sum(w for _, _, w in segments)
            parts.append(f'\n  <!-- Difficulty Spectrum (vertical) -->')
            parts.append(f'  <text x="{spec_x + 4}" y="{spec_top - 6}"'
                         f' font-family="monospace" font-size="9" fill="{primary_dim}" opacity="0.6">DIFFICULTY</text>')
            cy = spec_top
            for name, diff, weight in segments:
                seg_h = max(4, int(spec_h * weight / total_weight))
                color = difficulty_color(diff)
                parts.append(f'  <rect x="{spec_x}" y="{cy}" width="8" height="{seg_h}" rx="3"'
                             f' fill="{color}" opacity="0.6"/>')
                cy += seg_h
            # Legend: easy at top, hard at bottom
            parts.append(f'  <text x="{spec_x + 12}" y="{spec_top + 8}" font-family="monospace" font-size="7"'
                         f' fill="#44bb66" opacity="0.5">easy</text>')
            parts.append(f'  <text x="{spec_x + 12}" y="{spec_top + spec_h - 2}"'
                         f' font-family="monospace" font-size="7" fill="#ff4444" opacity="0.5">hard</text>')

    # ---- 6. Proof Orbit Ring (center, if proofs > 0) ----
    total_proofs = info['done_count'] or 1
    ring_r = min(150, 50 + int(math.sqrt(total_proofs) * 5))
    ring_cx, ring_cy = 470, 260

    if has_proofs:
        parts.append(f'''
  <!-- Proof Orbit Ring -->
  <circle cx="{ring_cx}" cy="{ring_cy}" r="{ring_r}" fill="none"
          stroke="{primary_dim}" stroke-width="0.8"
          style="animation: ringBreathe 5s ease-in-out infinite"/>
  <text x="{ring_cx + ring_r + 8}" y="{ring_cy - 4}"
        font-family="monospace" font-size="8" fill="{primary_dim}" opacity="0.5"
        transform="rotate(90, {ring_cx + ring_r + 8}, {ring_cy - 4})"
        >&#8730;{total_proofs} PROOFS</text>''')
        # This-session dots on the ring (brighter)
        for i in range(min(proved, 20)):
            angle = (i * 360.0 / max(proved, 1)) * math.pi / 180
            px = ring_cx + ring_r * math.cos(angle)
            py = ring_cy + ring_r * math.sin(angle)
            parts.append(f'  <circle cx="{px:.1f}" cy="{py:.1f}" r="2.5" fill="{primary_bright}"'
                         f' opacity="0.7" filter="url(#glow3)"/>')
        # Historical dots (dimmer, fewer)
        for i in range(min(12, total_proofs // 30)):
            angle = (rng_float(i + 200, 0, 360)) * math.pi / 180
            px = ring_cx + ring_r * math.cos(angle)
            py = ring_cy + ring_r * math.sin(angle)
            parts.append(f'  <circle cx="{px:.1f}" cy="{py:.1f}" r="1.2" fill="{primary_dim}" opacity="0.3"/>')

    # ---- 2. Proof Constellation (center, if proofs > 0) ----
    if has_proofs:
        parts.append(f'\n  <!-- Proof Constellation -->')
        parts.append(f'  <text x="{ring_cx}" y="{ring_cy - ring_r - 12}" text-anchor="middle"'
                     f' font-family="monospace" font-size="10" fill="{primary}" opacity="0.45"'
                     f' letter-spacing="0.15em">{proved} THEOREM{"S" if proved != 1 else ""} PROVED</text>')
        star_positions = []
        n_stars = min(proved, 16)
        # Spiral placement within the orbit ring
        for i in range(n_stars):
            # Golden angle spiral
            angle = i * 137.508 * math.pi / 180
            r = 20 + (ring_r - 40) * math.sqrt((i + 1) / (n_stars + 1))
            sx = ring_cx + r * math.cos(angle)
            sy = ring_cy + r * math.sin(angle)
            star_positions.append((sx, sy, info['proved_names'][i] if i < len(info['proved_names']) else f'thm_{i}'))

        # Constellation lines (connect adjacent stars)
        if len(star_positions) >= 2:
            parts.append('  <g opacity="0.12">')
            for i in range(len(star_positions) - 1):
                x1, y1, _ = star_positions[i]
                x2, y2, _ = star_positions[i + 1]
                parts.append(f'    <line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}"'
                             f' stroke="{primary}" stroke-width="0.6"/>')
            # Close the loop if 4+ stars
            if len(star_positions) >= 4:
                x1, y1, _ = star_positions[-1]
                x2, y2, _ = star_positions[0]
                parts.append(f'    <line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}"'
                             f' stroke="{primary}" stroke-width="0.4"/>')
            parts.append('  </g>')

        # Stars
        for i, (sx, sy, name) in enumerate(star_positions):
            diff = info['difficulties'].get(name, 'medium')
            # Brighter for harder theorems
            star_r = {'trivial': 2.5, 'easy': 3, 'medium': 4, 'hard': 5, 'very-hard': 6}.get(diff, 3.5)
            glow_r = star_r + 8
            delay = (i * 1.3) % 5
            dur = 3 + rng_float(i + 30, 0, 2)
            parts.append(f'  <circle cx="{sx:.1f}" cy="{sy:.1f}" r="{glow_r:.0f}" fill="url(#starGlow)"'
                         f' filter="url(#glow5)" style="animation: starPulse {dur:.1f}s ease-in-out infinite;'
                         f' animation-delay: -{delay:.1f}s"/>')
            parts.append(f'  <circle cx="{sx:.1f}" cy="{sy:.1f}" r="{star_r:.1f}" fill="{primary_bright}"'
                         f' opacity="0.9" filter="url(#glow3)"/>')
            # Label (abbreviated name)
            label = abbrev_name(name)
            label_y = sy + star_r + 10
            # Adjust label position to stay within bounds
            label_x = max(50, min(sx, 850))
            if label_y > 440:
                label_y = sy - star_r - 4
            parts.append(f'  <text x="{label_x:.1f}" y="{label_y:.1f}" text-anchor="middle"'
                         f' font-family="monospace" font-size="9" fill="{primary}" opacity="0.55">'
                         f'{label}</text>')
    else:
        # Empty sky
        parts.append(f'''
  <!-- Empty constellation (no proofs this session) -->
  <text x="450" y="255" text-anchor="middle" font-family="serif" font-size="14"
        fill="{primary_dim}" opacity="0.4" font-style="italic">no stars born this session</text>''')

    # ---- 3. Agent Swarm (if parallel) ----
    if is_parallel:
        n_agents = min(info['agent_count'], 12)
        # Agent colors — spread around hue wheel
        parts.append(f'\n  <!-- Agent Swarm: {n_agents} agents -->')
        parts.append(f'  <text x="{ring_cx}" y="{ring_cy + 4}" text-anchor="middle"'
                     f' font-family="monospace" font-size="9" fill="{accent}" opacity="0.55">&#9650; orchestrator</text>')
        parts.append(f'  <text x="{ring_cx}" y="{ring_cy + 14}" text-anchor="middle"'
                     f' font-family="monospace" font-size="8" fill="{accent}" opacity="0.45">'
                     f'{n_agents} PARALLEL AGENTS</text>')

        for i in range(n_agents):
            agent_hue = (base_hue + i * (360 / n_agents)) % 360
            agent_color = hsl_to_rgb(agent_hue, 0.8, 0.6)
            orbit_r = 30 + i * 8
            dur = 8 + i * 1.5
            angle_start = (i * 360 / n_agents) % 360

            # Calculate initial position for the orbit
            rad = angle_start * math.pi / 180
            ix = ring_cx + orbit_r * math.cos(rad)
            iy = ring_cy + orbit_r * math.sin(rad)

            # Trail (faint circle suggesting orbit path)
            parts.append(f'  <circle cx="{ring_cx}" cy="{ring_cy}" r="{orbit_r}" fill="none"'
                         f' stroke="{agent_color}" stroke-width="0.3" opacity="0.1"/>')
            # Orbiting dot
            parts.append(f'  <circle cx="{ring_cx}" cy="{ring_cy}" r="3" fill="{agent_color}"'
                         f' opacity="0.85" filter="url(#glow3)"'
                         f' style="animation: orbit{i} {dur:.1f}s linear infinite"/>')

    # ---- 9. File Tree (left side, if scaffolding) ----
    if is_scaffolding:
        n_branches = min(info['files_new'], 8)
        tree_x = 60
        tree_base_y = 380
        tree_top_y = 150
        trunk_h = tree_base_y - tree_top_y

        parts.append(f'\n  <!-- File Tree: {info["files_new"]} new files -->')
        parts.append(f'  <text x="{tree_x}" y="{tree_base_y + 14}" text-anchor="middle"'
                     f' font-family="monospace" font-size="9" fill="{accent}" opacity="0.5">'
                     f'{info["files_new"]} NEW FILES</text>')
        # Trunk
        parts.append(f'  <line x1="{tree_x}" y1="{tree_base_y}" x2="{tree_x}" y2="{tree_top_y}"'
                     f' stroke="{accent}" stroke-width="1.5" opacity="0.3"'
                     f' stroke-dasharray="40" style="animation: treeGrow 3s ease-out forwards"/>')
        # Branches
        for i in range(n_branches):
            by = tree_base_y - int(trunk_h * (i + 1) / (n_branches + 1))
            blen = 15 + int(rng_float(i + 150, 5, 25))
            side = 1 if i % 2 == 0 else -1
            delay = 1.0 + i * 0.4
            parts.append(f'  <line x1="{tree_x}" y1="{by}" x2="{tree_x + side * blen}" y2="{by - 8}"'
                         f' stroke="{accent}" stroke-width="1" opacity="0"'
                         f' stroke-dasharray="40"'
                         f' style="animation: treeGrow 2s ease-out {delay:.1f}s forwards"/>')
            # Leaf dot
            parts.append(f'  <circle cx="{tree_x + side * blen}" cy="{by - 8}" r="2"'
                         f' fill="{accent}" opacity="0"'
                         f' style="animation: treeGrow 1s ease-out {delay + 0.5:.1f}s forwards"/>')

    # ---- 4. Token Rain (right side, always) ----
    symbols = list('!="(){}.<>|')
    lean_symbols = ['∀', '∃', '→', '←', 'ℝ', 'ℂ', 'λ', 'σ', '∫', '∧', '∨', '¬', '⊢', '□', 'sorry']
    # Density proportional to work done
    density = min(20, 4 + proved * 2 + info['lines_added'] // 200)
    rain_x_min = 855
    rain_x_max = 890

    parts.append(f'\n  <!-- Token Rain -->')
    parts.append(f'  <text x="{(rain_x_min + rain_x_max) // 2}" y="42" text-anchor="middle"'
                 f' font-family="monospace" font-size="9" fill="{primary_dim}" opacity="0.5"'
                 f' writing-mode="lr">TOKEN STREAM</text>')
    for i in range(density):
        sym = lean_symbols[i % len(lean_symbols)]
        rx = int(rng_float(i + 70, rain_x_min, rain_x_max))
        dur = 6 + rng_float(i + 80, 0, 8)
        delay = rng_float(i + 90, 0, 12)
        opacity = rng_float(i + 110, 0.3, 0.7)
        size = rng_float(i + 120, 10, 14)
        parts.append(f'  <text x="{rx}" y="0" font-family="monospace" font-size="{size:.0f}"'
                     f' fill="{primary}" opacity="0"'
                     f' style="animation: tokenFall {dur:.1f}s linear {delay:.1f}s infinite">'
                     f'{sym}</text>')

    # ---- 7. Entropy Wave (bottom edge, always) ----
    # Frequency from session number, amplitude from proof count
    wave_y = 460
    wave_freq = 0.015 + (sn % 20) * 0.002  # unique per session
    wave_amp = 5 + min(proved * 2, 20)
    wave_points = []
    for x in range(50, 860, 4):
        y = wave_y + wave_amp * math.sin(wave_freq * x + sn * 0.7) * math.cos(wave_freq * x * 0.7 + sn * 0.3)
        wave_points.append(f"{x},{y:.1f}")
    wave_path = ' '.join(wave_points)
    parts.append(f'''
  <!-- Entropy Wave -->
  <text x="48" y="{wave_y + 3}" text-anchor="end"
        font-family="monospace" font-size="9" fill="{primary_dim}" opacity="0.5">ENTROPY</text>
  <polyline points="{wave_path}" fill="none"
            stroke="{primary}" stroke-width="1" opacity="0.15"
            style="animation: waveFloat 6s ease-in-out infinite"/>''')
    # Second harmonic (phase shifted)
    wave_points2 = []
    for x in range(50, 860, 4):
        y = wave_y + 4 + wave_amp * 0.6 * math.sin(wave_freq * 1.5 * x + sn * 1.1)
        wave_points2.append(f"{x},{y:.1f}")
    wave_path2 = ' '.join(wave_points2)
    parts.append(f'  <polyline points="{wave_path2}" fill="none"'
                 f' stroke="{accent}" stroke-width="0.6" opacity="0.08"'
                 f' style="animation: waveFloat 8s ease-in-out infinite; animation-delay: -2s"/>')

    # ---- 5. Context Window Gauge (vertical, left side, always) ----
    ctx_x = 56 if has_proofs else 42  # shift left if no difficulty bar
    ctx_top = 50
    ctx_h = 390
    ctx_fill_h = int(ctx_h * info['context_pct'] / 100)
    ctx_fill_top = ctx_top + ctx_h - ctx_fill_h

    parts.append(f'''
  <!-- Context Window Gauge (vertical) -->
  <text x="{ctx_x + 4}" y="{ctx_top - 6}"
        font-family="monospace" font-size="9" fill="{primary_dim}" opacity="0.6">CONTEXT</text>
  <rect x="{ctx_x}" y="{ctx_top}" width="8" height="{ctx_h}" rx="3"
        fill="#0e1028" stroke="{primary_dim}" stroke-width="0.4" opacity="0.5"/>
  <rect x="{ctx_x}" y="{ctx_fill_top}" width="8" height="{ctx_fill_h}" rx="3"
        fill="url(#contextGrad)" opacity="0.6"
        style="animation: gaugeShine 4s ease-in-out infinite"/>
  <text x="{ctx_x + 12}" y="{ctx_top + ctx_h + 12}" font-family="monospace" font-size="8"
        fill="{primary_dim}" opacity="0.55">~{info['context_pct']}%</text>''')

    # ---- Labels: session info (top), equation + quote (bottom) ----
    # Top info bar
    theme_tag = info['themes'][0] if info['themes'] else 'general'
    agent_txt = f'{info["agent_count"]} agents' if is_parallel else '1 agent'
    files_txt = f' &#183; {info["files_new"]} new files' if info['files_new'] > 0 else ''
    lines_txt = f' &#183; {info["lines_added"]} lines' if info['lines_added'] > 0 else ''
    parts.append(f'''
  <!-- Session info -->
  <text x="50" y="12" font-family="monospace" font-size="10" fill="{accent}" opacity="0.4">
    SESSION {sn:03d} &#183; {theme_tag} &#183; {agent_txt} &#183; {proved} proved &#183; {info['open_count']} open{files_txt}{lines_txt}
  </text>''')

    # Bottom: equation + quote
    eq = theme_equation(info['themes'])
    quote = theme_quote(info['themes'], sn)
    parts.append(f'''
  <!-- Equation -->
  <text x="450" y="475" text-anchor="middle" font-family="monospace" font-size="11"
        fill="{primary}" opacity="0.4" style="animation: textGlow 8s ease-in-out infinite">
    {eq}
  </text>''')

    # Quote (right-aligned, small)
    parts.append(f'''  <text x="790" y="495" text-anchor="end" font-family="serif" font-size="8"
        fill="{primary_dim}" opacity="0.3" font-style="italic">
    {quote}
  </text>''')

    # ---- Popup system (exact same class pattern as dashboard JS expects) ----
    parts.append(f'''
  <!-- Interactive popup -->
  <g class="svg-popup-btn" transform="translate(875, 12)" style="cursor:pointer">
    <circle cx="0" cy="0" r="10" fill="#0e1028" stroke="{accent}" stroke-width="1" opacity="0.6"/>
    <text x="0" y="4" text-anchor="middle" font-family="monospace" font-size="11"
          fill="{accent}" opacity="0.6">?</text>
  </g>
  <g class="svg-popup" transform="translate(450, 250)" style="opacity:0;pointer-events:none;transition:opacity 0.3s ease">
    <rect x="-200" y="-120" width="400" height="240" rx="12"
          fill="#0a0c1e" stroke="{accent}" stroke-width="1" opacity="0.95"/>
    <rect x="-196" y="-116" width="392" height="232" rx="10"
          fill="none" stroke="{primary}" stroke-width="0.5" opacity="0.25"/>''')

    popup_lines = generate_popup_text(info)
    py = -100
    for line in popup_lines:
        if not line:
            py += 8
            continue
        color = primary_bright if line.startswith('*') else '#aabbcc'
        if 'Progress' in line:
            color = accent
        if line.startswith('  '):
            # Indented continuation
            parts.append(f'    <text x="-175" y="{py}" font-family="monospace" font-size="8"'
                         f' fill="#8899aa">{line.strip()}</text>')
        else:
            parts.append(f'    <text x="-180" y="{py}" font-family="sans-serif" font-size="10"'
                         f' fill="{color}">{line}</text>')
        py += 14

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


if __name__ == '__main__':
    main()
