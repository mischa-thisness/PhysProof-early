#!/usr/bin/env python3
"""Generate a small, non-interactive, educational SVG header for a session
journal — one graphic per session, picked to teach a single concept that
the session produced or advanced.

Sizes match the existing `generate-session-svg.py` output (900x300 landscape
strip) so it drops into the dashboard's session-card header without layout
changes.

Usage:
  python3 scripts/generate-teaching-svg.py JOURNAL/session-NNN.md [--force]
  python3 scripts/generate-teaching-svg.py JOURNAL/session-NNN.md --kind audit
  python3 scripts/generate-teaching-svg.py JOURNAL/session-NNN.md --dry-run

The script:
  1. Reads the session journal markdown
  2. Reads related databases (.proof-kind-summary.json, .sorry-db) for hard
     numbers
  3. Picks a "character" for the session based on what happened:
         audit       → the session ran structural detectors / found cheats
         proved      → the session proved a nontrivial theorem
         scaffolding → the session added new modules / infrastructure
         stuck       → the session attempted but hit a blocker
         debugging   → the session fixed a bug or regression
         generic     → fallback
  4. Emits a small SVG teaching one concept tied to that character

Design goals (per user feedback):
  * Same size as existing SVG (900 x 300)
  * Non-interactive (no clicks, no popups)
  * Creative per session
  * Educational at the undergrad level (includes enough context that a reader
    new to formal proof / physics learns something from a single image)
  * Light subtle animation via SVG/CSS; no looping vertigo

Each renderer is a pure function from session data → SVG string, kept in
this file so the whole pipeline is one readable script.
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Dict, Any


# ============================================================================
# Data extraction
# ============================================================================

def parse_session_journal(journal_path: Path) -> Dict[str, Any]:
    """Pull a compact set of facts from a session journal markdown file."""
    text = journal_path.read_text()

    info: Dict[str, Any] = {
        'journal_path': str(journal_path),
        'session_num': 0,
        'title': '',
        'date': '',
        'agents': 1,
        'proved': 0,
        'open': 0,
        'done': 0,
        'themes': [],
        'proved_names': [],
        'files_new': 0,
        'files_modified': 0,
        'stuck_count': 0,
        'bug_fixes': [],
        'new_tools': [],
    }

    m = re.search(r'Session\s+(\d+)', text)
    if m: info['session_num'] = int(m.group(1))

    m = re.search(r'^#\s+(.+)', text, re.M)
    if m: info['title'] = m.group(1).strip()

    # date (YYYY-MM-DD anywhere in first 500 chars)
    m = re.search(r'(\d{4}-\d{2}-\d{2})', text[:500])
    if m: info['date'] = m.group(1)

    # agents
    m = re.search(r'(\d+)\s+agents?\b', text[:1500], re.I)
    if m: info['agents'] = int(m.group(1))

    # proved — count things explicitly marked PROVED/done in "What we proved"
    proved_names = set()
    for m in re.finditer(r'`(\w+)`\s*[—:]\s*\*\*(?:PROVED|done|proved)\*\*', text):
        proved_names.add(m.group(1))
    info['proved_names'] = sorted(proved_names)
    info['proved'] = len(proved_names)

    # scanner counts
    m = re.search(r'Scanner:\s*(\d+)\s+open.*?(\d+)\s+done', text)
    if m:
        info['open'], info['done'] = int(m.group(1)), int(m.group(2))

    # stuck
    info['stuck_count'] = len(re.findall(r'\b(?:STUCK|stuck)\b', text))

    # bug fixes — lines mentioning "fix", "fixed", "bug"
    for m in re.finditer(r'^-\s+\*?\*?([^`]*?(fix|bug|regression|broken)[^`\n]*?)\*?\*?\s*$',
                          text, re.M | re.I):
        info['bug_fixes'].append(m.group(1).strip()[:90])
    info['bug_fixes'] = info['bug_fixes'][:5]

    # new tools — python scripts mentioned as "new" in "What we built" or similar
    for m in re.finditer(r'(\w+[-_]\w+[-_]?\w*)\.py', text):
        nm = m.group(1)
        if nm not in info['new_tools'] and 'detect' in nm.lower() or 'generate' in nm.lower():
            info['new_tools'].append(nm)
    info['new_tools'] = info['new_tools'][:6]

    # files modified (.lean count)
    files = re.findall(r'`([^`]*?\.lean)`', text)
    info['files_modified'] = len(set(files))
    info['files_new'] = len(re.findall(r'\bNEW\b', text))

    # themes
    title_lower = info['title'].lower()
    combined = title_lower + ' ' + text[:3000].lower()
    themes = []
    for theme, keys in [
        ('audit',       ['audit', 'honest-count', 'detector', 'detect-']),
        ('debugging',   ['bug', 'fix', 'regression', 'broken', 'phantom']),
        ('scaffolding', ['scaffold', 'new files', 'new modules', 'new lean files']),
        ('qft',         ['wightman', 'fock', 'lattice gauge', 'yang-mills', 'qft']),
        ('analysis',    ['spectral', 'operator', 'unbounded', 'adjoint']),
        ('computation', ['kolmogorov', 'solomonoff', 'algorithmic', 'turing']),
    ]:
        if any(k in combined for k in keys):
            themes.append(theme)
    info['themes'] = themes

    return info


def load_proof_kind_summary(root: Path) -> Dict[str, Any]:
    """Read .proof-kind-summary.json if present, else synthesize reasonable defaults."""
    p = root / '.proof-kind-summary.json'
    if p.exists():
        return json.loads(p.read_text())
    return {
        'counts': {'genuine': 0, 'specified': 0, 'axiom_discharged': 0,
                   'vacuous': 0, 'stuck': 0, 'open': 0},
        'total_declarations': 0,
        'headline_done': 0,
        'honest_genuine_count': 0,
    }


# ============================================================================
# Character detection
# ============================================================================

def detect_character(info: Dict[str, Any]) -> str:
    """Pick which teaching template to use based on session character."""
    themes = info['themes']
    if 'audit' in themes:
        return 'audit'
    if info['proved'] >= 3:
        return 'proved'
    if 'debugging' in themes and info['proved'] == 0:
        return 'debugging'
    if 'scaffolding' in themes and info['files_new'] >= 3:
        return 'scaffolding'
    if info['proved'] == 0 and info['stuck_count'] > 0:
        return 'stuck'
    if info['proved'] >= 1:
        return 'proved'
    return 'generic'


# ============================================================================
# SVG building blocks
# ============================================================================

# ---- Common palette + frame pieces ----

PALETTE = {
    'bg_top':    '#070a14',
    'bg_bot':    '#030509',
    'accent':    '#71e1f7',
    'text1':     '#e5ebf5',
    'text2':     '#9ab0cc',
    'text3':     '#5e7091',
    'green':     '#52c986',
    'green_d':   '#3a7a5a',
    'amber':     '#e8bc5a',
    'orange':    '#e89060',
    'red':       '#e06070',
    'blue':      '#5078b0',
    'purple':    '#b388ff',
    'warm':      '#ffd070',
}

COMMON_DEFS = f'''
    <linearGradient id="bgT" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="{PALETTE['bg_top']}"/>
      <stop offset="1" stop-color="{PALETTE['bg_bot']}"/>
    </linearGradient>
    <linearGradient id="segGenuine" x1="0" x2="1">
      <stop offset="0" stop-color="#2a9a5e"/>
      <stop offset="1" stop-color="#52c986"/>
    </linearGradient>
    <linearGradient id="segSpec" x1="0" x2="1">
      <stop offset="0" stop-color="#d89a2a"/>
      <stop offset="1" stop-color="#e8bc5a"/>
    </linearGradient>
    <linearGradient id="segAxiom" x1="0" x2="1">
      <stop offset="0" stop-color="#d46a30"/>
      <stop offset="1" stop-color="#e89060"/>
    </linearGradient>
    <linearGradient id="segVac" x1="0" x2="1">
      <stop offset="0" stop-color="#c4404c"/>
      <stop offset="1" stop-color="#e06070"/>
    </linearGradient>
    <linearGradient id="segOpen" x1="0" x2="1">
      <stop offset="0" stop-color="#3a5a8a"/>
      <stop offset="1" stop-color="#5078b0"/>
    </linearGradient>
    <linearGradient id="barSheen" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0"   stop-color="#ffffff" stop-opacity="0.12"/>
      <stop offset="0.5" stop-color="#ffffff" stop-opacity="0.02"/>
      <stop offset="1"   stop-color="#000000" stop-opacity="0.15"/>
    </linearGradient>
    <filter id="softGlow"><feGaussianBlur stdDeviation="1.1"/></filter>
'''

COMMON_STYLE = '''
      @keyframes sweepIn {
        from { clip-path: inset(0 100% 0 0); }
        to   { clip-path: inset(0 0% 0 0); }
      }
      @keyframes fadeInA { from { opacity: 0; } to { opacity: 0.9; } }
      @keyframes fadeInB { from { opacity: 0; } to { opacity: 0.7; } }
      @keyframes fadeInC { from { opacity: 0; } to { opacity: 0.55; } }
'''

# Small tasteful owl (slate-gray) — reused by all templates
OWL_SMALL = '''
  <g transform="translate(860, 48) scale(0.75)" opacity="0" style="animation: fadeInA 0.8s 1s forwards">
    <ellipse cx="0" cy="0" rx="13" ry="16" fill="#7a8aa0" opacity="0.7"/>
    <ellipse cx="0" cy="-2" rx="10" ry="12" fill="#92a3b8" opacity="0.55"/>
    <circle cx="0" cy="-13" r="10" fill="#7a8aa0" opacity="0.85"/>
    <circle cx="0" cy="-13" r="8"  fill="#92a3b8" opacity="0.7"/>
    <path d="M -7,-21 L -5,-25 L -3,-21" fill="#4e5668" opacity="0.85"/>
    <path d="M  7,-21 L  5,-25 L  3,-21" fill="#4e5668" opacity="0.85"/>
    <circle cx="-3.5" cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="3.5"  cy="-14" r="3"   fill="#e5ebf5"/>
    <circle cx="-3.5" cy="-14" r="1.6" fill="#0a0e18"/>
    <circle cx="3.5"  cy="-14" r="1.6" fill="#0a0e18"/>
    <path d="M -1.5,-11 L 1.5,-11 L 0,-8 Z" fill="#c89040"/>
  </g>
'''


def header_strip(info: Dict[str, Any]) -> str:
    """Top metadata strip, always present."""
    sn = info['session_num']
    date = info['date'] or 'unknown-date'
    agents = info['agents']
    proved = info['proved']
    return (
        f'<text x="24" y="22" font-family="ui-monospace, monospace" '
        f'font-size="10" fill="{PALETTE["accent"]}" letter-spacing="2.5" opacity="0.85">'
        f'SESSION {sn}  ·  {date}  ·  {agents} AGENT  ·  {proved} PROVED'
        f'</text>'
    )


# ============================================================================
# TEMPLATES — one per session character
# ============================================================================

# ----------------------------------------------------------------------------
# AUDIT template — "The Honest Count"
# ----------------------------------------------------------------------------

def render_audit(info: Dict[str, Any], kinds: Dict[str, Any]) -> str:
    sn = info['session_num']
    c = kinds.get('counts', {})
    genuine  = c.get('genuine', 0)
    specified = c.get('specified', 0)
    axiom    = c.get('axiom_discharged', 0)
    vacuous  = c.get('vacuous', 0)
    open_    = c.get('open', 0)
    stuck    = c.get('stuck', 0)
    headline = kinds.get('headline_done', genuine + specified + axiom + vacuous)
    honest   = kinds.get('honest_genuine_count', genuine)
    delta    = headline - honest

    # Segment widths for the bottom bar (total ~683 px for 708 decls)
    total = max(1, genuine + specified + axiom + vacuous + open_ + stuck)
    bar_px = 683
    # Enforce minimum widths so tiny categories remain visible
    def seg(n, minw):
        w = max(minw, int(n / total * bar_px))
        return w
    w_gen  = seg(genuine, 50)
    w_spec = seg(specified, 14) if specified else 0
    w_ax   = seg(axiom, 12) if axiom else 0
    w_vac  = seg(vacuous, 5) if vacuous else 0
    w_open = seg(open_, 18) if open_ else 0
    w_stk  = seg(stuck, 4) if stuck else 0
    # Normalize so they fit exactly
    tot_seg = w_gen + w_spec + w_ax + w_vac + w_open + w_stk
    scale = bar_px / tot_seg if tot_seg else 1
    w_gen, w_spec, w_ax = int(w_gen * scale), int(w_spec * scale), int(w_ax * scale)
    w_vac, w_open, w_stk = int(w_vac * scale), int(w_open * scale), int(w_stk * scale)
    x_gen = 111
    x_spec = x_gen + w_gen
    x_ax = x_spec + w_spec
    x_vac = x_ax + w_ax
    x_open = x_vac + w_vac
    x_stk = x_open + w_open

    # Top bar: HEADLINE shows everything that typechecked as one solid green bar
    head_bar_w = w_gen + w_spec + w_ax + w_vac  # 690

    legend = (
      ('SPECIFIED', specified, 'segSpec', '#e8bc5a', 'hypothesis repackaged',
       '(h : P) : ∃ x, P := ⟨_, h⟩'),
      ('AXIOM',     axiom,     'segAxiom', '#e89060', 'axiom IS conclusion',
       'theorem foo := foo_axiom'),
      ('VACUOUS',   vacuous,   'segVac', '#e06070', 'false → anything',
       'exfalso from ∀ x ∈ ∅, P x'),
      ('HONEST OPEN', open_ + stuck, 'segOpen', '#5078b0', 'sorry / stuck',
       'honest admission of gap'),
    )
    legend_svgs = []
    for i, (tag, n, fill, color, desc, syntax) in enumerate(legend):
        x = 110 + i * 180
        legend_svgs.append(f'''
    <g transform="translate({x}, 240)">
      <rect x="0" y="0" width="12" height="10" fill="url(#{fill})"/>
      <text x="18" y="9" font-family="ui-monospace, monospace" font-size="10"
            fill="{color}" letter-spacing="1">{tag}</text>
      <text x="18" y="22" font-family="ui-monospace, monospace" font-size="8.5"
            fill="#7a7060" opacity="0.9">{n}  {desc}</text>
      <text x="18" y="34" font-family="ui-monospace, monospace" font-size="8"
            fill="#5a5a4a" opacity="0.75">{syntax}</text>
    </g>''')

    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>{COMMON_DEFS}
    <style>{COMMON_STYLE}</style>
  </defs>

  <rect width="900" height="300" fill="url(#bgT)"/>

  {header_strip(info)}

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="{PALETTE['text1']}" font-weight="500" letter-spacing="0.3">The Honest Count</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="{PALETTE['text2']}" font-style="italic" opacity="0">
    <animate attributeName="opacity" from="0" to="0.9" dur="1.2s" begin="0.3s" fill="freeze"/>
    Token scanners count <tspan font-family="ui-monospace, monospace" font-size="11"
        fill="#c5d8ed">sorry</tspan>. We count structure.
  </text>

  <!-- TOP ROW: HEADLINE -->
  <text x="24" y="108" font-family="ui-monospace, monospace" font-size="11"
        fill="{PALETTE['text2']}" letter-spacing="2">HEADLINE</text>
  <text x="24" y="122" font-family="ui-monospace, monospace" font-size="10"
        fill="{PALETTE['text3']}" letter-spacing="1.2">token scan</text>
  <rect x="110" y="98" width="685" height="24" rx="2.5" fill="#0f1422"
        stroke="#2a3550" stroke-width="0.5"/>
  <g style="animation: sweepIn 1.4s cubic-bezier(0.2,0.1,0.3,1) 0.5s both">
    <rect x="111" y="99" width="{head_bar_w}" height="22" rx="2" fill="url(#segGenuine)"/>
    <rect x="111" y="99" width="{head_bar_w}" height="22" rx="2" fill="url(#barSheen)"/>
  </g>
  <text x="815" y="116" font-family="ui-monospace, monospace" font-size="15"
        fill="{PALETTE['green']}" font-weight="600" opacity="0">
    <animate attributeName="opacity" from="0" to="1" dur="0.5s" begin="2s" fill="freeze"/>{headline}</text>
  <text x="815" y="128" font-family="ui-monospace, monospace" font-size="8"
        fill="{PALETTE['green_d']}" opacity="0">
    <animate attributeName="opacity" from="0" to="0.9" dur="0.5s" begin="2.1s" fill="freeze"/>done</text>

  <!-- DELTA CALLOUT -->
  <g opacity="0" style="animation: fadeInA 1s 2.6s forwards">
    <path d="M 500,130 L 500,170 L 496,166 M 500,170 L 504,166"
          stroke="{PALETTE['text3']}" stroke-width="1.1" fill="none"/>
    <text x="495" y="150" text-anchor="end" font-family="ui-monospace, monospace"
          font-size="10" fill="{PALETTE['orange']}" letter-spacing="1.2">− {delta} cheats</text>
    <text x="506" y="150" font-family="ui-monospace, monospace" font-size="10"
          fill="{PALETTE['text2']}" letter-spacing="1.2">detected this session</text>
  </g>

  <!-- BOTTOM ROW: HONEST -->
  <text x="24" y="200" font-family="ui-monospace, monospace" font-size="11"
        fill="{PALETTE['text1']}" letter-spacing="2">HONEST</text>
  <text x="24" y="214" font-family="ui-monospace, monospace" font-size="10"
        fill="{PALETTE['text3']}" letter-spacing="1.2">structural audit</text>
  <rect x="110" y="190" width="685" height="24" rx="2.5" fill="#0f1422"
        stroke="#2a3550" stroke-width="0.5"/>
  <g>
    <g style="animation: sweepIn 1.2s cubic-bezier(0.2,0.1,0.3,1) 3.2s both">
      <rect x="{x_gen}" y="191" width="{w_gen}" height="22" fill="url(#segGenuine)"/>
      <rect x="{x_gen}" y="191" width="{w_gen}" height="22" fill="url(#barSheen)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 4.5s forwards">
      <rect x="{x_spec}" y="191" width="{w_spec}" height="22" fill="url(#segSpec)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 4.7s forwards">
      <rect x="{x_ax}" y="191" width="{w_ax}" height="22" fill="url(#segAxiom)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 4.9s forwards">
      <rect x="{x_vac}" y="191" width="{w_vac}" height="22" fill="url(#segVac)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 5.1s forwards">
      <rect x="{x_open}" y="191" width="{w_open}" height="22" fill="url(#segOpen)"/>
    </g>
    <g opacity="0" style="animation: fadeInA 0.45s 5.3s forwards">
      <rect x="{x_stk}" y="191" width="{w_stk}" height="22" fill="#6a3a4a"/>
    </g>
  </g>
  <text x="815" y="208" font-family="ui-monospace, monospace" font-size="15"
        fill="{PALETTE['green']}" font-weight="600" opacity="0">
    <animate attributeName="opacity" from="0" to="1" dur="0.5s" begin="4.4s" fill="freeze"/>{honest}</text>
  <text x="815" y="220" font-family="ui-monospace, monospace" font-size="8"
        fill="{PALETTE['green_d']}" opacity="0">
    <animate attributeName="opacity" from="0" to="0.9" dur="0.5s" begin="4.5s" fill="freeze"/>genuine</text>

  <g opacity="0" style="animation: fadeInA 1s 5.6s forwards">{''.join(legend_svgs)}
  </g>

  <g opacity="0" style="animation: fadeInB 1.2s 6.2s forwards">
    <text x="24" y="286" font-family="Georgia, serif" font-size="11"
          fill="#8ea5c0" font-style="italic">
      a foundations library whose headline lies is worthless — so this session audited every theorem.
    </text>
  </g>

{OWL_SMALL}
  <text x="877" y="82" text-anchor="end" font-family="Georgia, serif" font-size="9"
        fill="#8ea5c0" opacity="0" font-style="italic">
    <animate attributeName="opacity" from="0" to="0.75" dur="0.8s" begin="1.8s" fill="freeze"/>
    {delta} were pretending
  </text>
</svg>'''


# ----------------------------------------------------------------------------
# PROVED template — "What we learned"
# Illustrates the theorem(s) proved, what they unblock, and one undergrad note.
# ----------------------------------------------------------------------------

def render_proved(info: Dict[str, Any], kinds: Dict[str, Any]) -> str:
    sn = info['session_num']
    names = info['proved_names'][:5]  # top few
    count = info['proved']

    # Each proved theorem → a node with name label. Lay them out horizontally.
    node_svgs = []
    x0 = 140
    spacing = (760 - x0) / max(1, len(names))
    for i, nm in enumerate(names):
        x = int(x0 + i * spacing)
        y = 160
        node_svgs.append(f'''
    <g opacity="0" style="animation: fadeInA 0.6s {0.8 + i*0.25}s forwards">
      <circle cx="{x}" cy="{y}" r="14" fill="#1a3a26" stroke="#52c986" stroke-width="1.4"/>
      <circle cx="{x}" cy="{y}" r="6"  fill="#52c986" opacity="0.9"/>
      <circle cx="{x}" cy="{y}" r="22" fill="none" stroke="#52c986" stroke-width="0.5" opacity="0.3"/>
      <text x="{x}" y="{y + 40}" text-anchor="middle"
            font-family="ui-monospace, monospace" font-size="9.5" fill="#c5d8ed">{nm[:28]}</text>
    </g>''')

    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>{COMMON_DEFS}<style>{COMMON_STYLE}</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  {header_strip(info)}

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="{PALETTE['text1']}" font-weight="500">+ {count} {'theorem' if count == 1 else 'theorems'} proved</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="{PALETTE['text2']}" font-style="italic">
    A proved theorem is a permanent object — it survives every /clear.
  </text>

  <line x1="110" y1="160" x2="790" y2="160" stroke="#2a3550" stroke-width="0.5" stroke-dasharray="2 4"/>
  {''.join(node_svgs)}

  <g opacity="0" style="animation: fadeInB 1.2s 2.2s forwards">
    <text x="24" y="260" font-family="Georgia, serif" font-size="11.5"
          fill="#8ea5c0" font-style="italic">
      Each green node is a lemma now in the trusted kernel. Future sessions can <tspan fill="#c5d8ed">use</tspan> them without reproving.
    </text>
    <text x="24" y="280" font-family="Georgia, serif" font-size="10.5" fill="#5e7091">
      The formalization graph grew by {count} node{'' if count == 1 else 's'} today.
    </text>
  </g>

{OWL_SMALL}
</svg>'''


# ----------------------------------------------------------------------------
# SCAFFOLDING — new modules added
# ----------------------------------------------------------------------------

def render_scaffolding(info: Dict[str, Any], kinds: Dict[str, Any]) -> str:
    new_count = info['files_new']
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>{COMMON_DEFS}<style>{COMMON_STYLE}</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  {header_strip(info)}

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="{PALETTE['text1']}" font-weight="500">Scaffolding — + {new_count} new modules</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="{PALETTE['text2']}" font-style="italic">
    A new module is a new vocabulary. Scaffolding sessions pay off later.
  </text>

  <!-- A small isometric stack of "blocks" to represent new files -->
  <g transform="translate(450, 180)" opacity="0"
     style="animation: fadeInA 1s 0.8s forwards">
    {''.join(
      f'<g transform="translate({(i % 3) * 42 - 42}, {-((i // 3) * 26)})">'
      f'  <path d="M 0,-12 L 26,-4 L 26,10 L 0,18 L -26,10 L -26,-4 Z" '
      f'        fill="#1a2438" stroke="#5078b0" stroke-width="0.8"/>'
      f'  <path d="M 0,-12 L 26,-4 L 0,4 L -26,-4 Z" fill="#2a3858" stroke="#5078b0" stroke-width="0.6"/>'
      f'  <path d="M -26,-4 L 0,4 L 0,18 L -26,10 Z" fill="#0e1624" stroke="#5078b0" stroke-width="0.4"/>'
      f'</g>'
      for i in range(min(new_count, 6))
    )}
  </g>

  <text x="24" y="270" font-family="Georgia, serif" font-size="11.5"
        fill="#8ea5c0" font-style="italic" opacity="0"
        style="animation: fadeInB 1.2s 1.8s forwards">
    Infrastructure is invisible until it bears the weight of the next proof.
  </text>
{OWL_SMALL}
</svg>'''


# ----------------------------------------------------------------------------
# STUCK — attempts + blocker
# ----------------------------------------------------------------------------

def render_stuck(info: Dict[str, Any], kinds: Dict[str, Any]) -> str:
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>{COMMON_DEFS}<style>{COMMON_STYLE}</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  {header_strip(info)}

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="{PALETTE['text1']}" font-weight="500">Stuck, honestly.</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="{PALETTE['text2']}" font-style="italic">
    When a proof resists, we log what didn't work. Tomorrow's attempt starts informed.
  </text>

  <!-- Attempt-ladder: 5 rungs, some X-struck -->
  <g transform="translate(450, 180)">
    {''.join(
      f'<g transform="translate(0, {i*20 - 40})" opacity="0" style="animation: fadeInA 0.4s {0.4 + i*0.3}s forwards">'
      f'  <line x1="-110" y1="0" x2="110" y2="0" stroke="#5e7091" stroke-width="1"/>'
      f'  <line x1="-115" y1="-5" x2="-105" y2="5" stroke="#e06070" stroke-width="1.5"/>'
      f'  <line x1="-115" y1="5"  x2="-105" y2="-5" stroke="#e06070" stroke-width="1.5"/>'
      f'  <text x="130" y="4" font-family="ui-monospace, monospace" font-size="10" fill="#8ea5c0">'
      f'  attempt {i+1} — {["exact?", "apply spectral", "induct on n", "by contradiction", "hand construction"][i]}</text>'
      f'</g>'
      for i in range(5)
    )}
  </g>

  <text x="24" y="270" font-family="Georgia, serif" font-size="11.5"
        fill="#8ea5c0" font-style="italic" opacity="0"
        style="animation: fadeInB 1.2s 2.2s forwards">
    Every failed attempt narrows the search. A log of dead ends is knowledge too.
  </text>
{OWL_SMALL}
</svg>'''


# ----------------------------------------------------------------------------
# DEBUGGING — a bug is fixed
# ----------------------------------------------------------------------------

def render_debugging(info: Dict[str, Any], kinds: Dict[str, Any]) -> str:
    bug = info['bug_fixes'][0] if info['bug_fixes'] else 'phantom-session loop bug'
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>{COMMON_DEFS}<style>{COMMON_STYLE}</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  {header_strip(info)}

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="{PALETTE['text1']}" font-weight="500">Bug → fix</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="{PALETTE['text2']}" font-style="italic">
    A debugging session closes a loop that was silently open for sessions.
  </text>

  <!-- Before/after flow -->
  <g transform="translate(0, 160)">
    <!-- BEFORE -->
    <g opacity="0" style="animation: fadeInA 0.8s 0.5s forwards">
      <text x="130" y="-30" text-anchor="middle" font-family="ui-monospace, monospace"
            font-size="11" fill="{PALETTE['red']}" letter-spacing="2">BEFORE</text>
      <rect x="40" y="-10" width="180" height="60" rx="4" fill="#1e0a10" stroke="#c4404c" stroke-width="1"/>
      <text x="130" y="10" text-anchor="middle" font-family="ui-monospace, monospace" font-size="9"
            fill="#e06070">{bug[:40]}</text>
      <text x="130" y="26" text-anchor="middle" font-family="ui-monospace, monospace" font-size="8" fill="#8a5055">
        silent failure in production
      </text>
    </g>
    <!-- arrow -->
    <g opacity="0" style="animation: fadeInA 0.6s 1.2s forwards">
      <path d="M 240,20 L 310,20 L 300,15 M 310,20 L 300,25"
            stroke="#9ab0cc" stroke-width="1.2" fill="none"/>
    </g>
    <!-- AFTER -->
    <g opacity="0" style="animation: fadeInA 0.8s 1.6s forwards">
      <text x="420" y="-30" text-anchor="middle" font-family="ui-monospace, monospace"
            font-size="11" fill="{PALETTE['green']}" letter-spacing="2">AFTER</text>
      <rect x="330" y="-10" width="180" height="60" rx="4" fill="#0a1e12" stroke="#52c986" stroke-width="1"/>
      <text x="420" y="10" text-anchor="middle" font-family="ui-monospace, monospace" font-size="9"
            fill="{PALETTE['green']}">guard added + regression test</text>
      <text x="420" y="26" text-anchor="middle" font-family="ui-monospace, monospace" font-size="8" fill="#3a7a5a">
        problem can no longer recur
      </text>
    </g>
  </g>

  <text x="24" y="270" font-family="Georgia, serif" font-size="11.5" fill="#8ea5c0"
        font-style="italic" opacity="0" style="animation: fadeInB 1.2s 2.4s forwards">
    A bug's cost is counted in the sessions it ran before anyone noticed.
  </text>
{OWL_SMALL}
</svg>'''


# ----------------------------------------------------------------------------
# GENERIC — a clean "state of formalization" header when no character dominates
# ----------------------------------------------------------------------------

def render_generic(info: Dict[str, Any], kinds: Dict[str, Any]) -> str:
    honest = kinds.get('honest_genuine_count', 0)
    open_  = kinds.get('counts', {}).get('open', 0)
    total  = max(1, honest + open_)
    pct    = int(100 * honest / total)

    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 300" preserveAspectRatio="xMidYMid meet">
  <defs>{COMMON_DEFS}<style>{COMMON_STYLE}</style></defs>
  <rect width="900" height="300" fill="url(#bgT)"/>
  {header_strip(info)}

  <text x="24" y="52" font-family="Georgia, serif" font-size="22"
        fill="{PALETTE['text1']}" font-weight="500">State of the library</text>
  <text x="24" y="72" font-family="Georgia, serif" font-size="12"
        fill="{PALETTE['text2']}" font-style="italic">
    {honest} genuine proofs · {open_} honest open sorrys · {pct}% complete
  </text>

  <!-- Simple progress bar -->
  <rect x="110" y="140" width="685" height="22" rx="2.5" fill="#0f1422"
        stroke="#2a3550" stroke-width="0.5"/>
  <g style="animation: sweepIn 1.4s cubic-bezier(0.2,0.1,0.3,1) 0.5s both">
    <rect x="111" y="141" width="{int(683 * honest / total)}" height="20" rx="2"
          fill="url(#segGenuine)"/>
    <rect x="111" y="141" width="{int(683 * honest / total)}" height="20" rx="2"
          fill="url(#barSheen)"/>
  </g>

  <text x="24" y="210" font-family="Georgia, serif" font-size="11.5"
        fill="#8ea5c0" font-style="italic">
    A formalization is complete when every sorry is honestly closed. Each session removes a few.
  </text>

{OWL_SMALL}
</svg>'''


# ============================================================================
# Main
# ============================================================================

RENDERERS = {
    'audit':       render_audit,
    'proved':      render_proved,
    'scaffolding': render_scaffolding,
    'stuck':       render_stuck,
    'debugging':   render_debugging,
    'generic':     render_generic,
}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('journal', type=Path)
    ap.add_argument('--kind', choices=list(RENDERERS.keys()),
                    help='force template (default: auto-detect)')
    ap.add_argument('--out', type=Path,
                    help='output path (default: JOURNAL/session-NNN.svg)')
    ap.add_argument('--force', action='store_true',
                    help='overwrite existing')
    ap.add_argument('--dry-run', action='store_true')
    args = ap.parse_args()

    if not args.journal.exists():
        print(f'error: journal not found: {args.journal}')
        return 2

    info = parse_session_journal(args.journal)
    kinds = load_proof_kind_summary(Path.cwd())

    kind = args.kind or detect_character(info)
    print(f'[session {info["session_num"]}] character: {kind}')

    render = RENDERERS[kind]
    svg = render(info, kinds)

    out = args.out or args.journal.with_suffix('.svg')
    if args.dry_run:
        print(f'[dry-run] would write {len(svg)} bytes to {out}')
        print(svg[:500] + ('...' if len(svg) > 500 else ''))
        return 0
    if out.exists() and not args.force:
        print(f'[skip] exists: {out}  (pass --force to overwrite)')
        return 0

    out.write_text(svg)
    print(f'[wrote] {out}  ({len(svg)} bytes, kind={kind})')
    return 0


if __name__ == '__main__':
    import sys
    sys.exit(main())
