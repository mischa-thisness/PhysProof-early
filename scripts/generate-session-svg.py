#!/usr/bin/env python3
"""Generate an animated SVG visualization for a session journal.

Usage: python3 scripts/generate-session-svg.py JOURNAL/session-NNN.md

Reads the journal to extract:
  - Session number (hue seed)
  - Proved count, open count, agent count
  - Key themes from section headers
  - Proved theorem names (for proof-point placement)

Produces JOURNAL/session-NNN.svg — an energy-level diagram where:
  - Energy levels = eigenvalues (spectral decomposition motif)
  - Gap between E₀ and E₁ = mass gap (project's central target)
  - Glowing dots = proved theorems
  - Drifting particles = agents at work
  - Cauchy convergence dots = computation → real number bridge
  - Colors shift slightly per session (hue rotation from session number)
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
        'lines_added': 0,
        'themes': [],
    }

    # Session number
    m = re.search(r'Session\s+(\d+)', text)
    if m:
        info['session_num'] = int(m.group(1))

    # Agent count
    m = re.search(r'Parallel:\s*(\d+)\s*agent', text)
    if m:
        info['agent_count'] = int(m.group(1))

    # Proved theorems (lines with **PROVED** or **DEFINED**)
    for m in re.finditer(r'`(\w+)`.*?\*\*(?:PROVED|DEFINED)\*\*', text):
        info['proved_names'].append(m.group(1))

    # Scanner counts
    m = re.search(r'(\d+)\s+open.*?(\d+)\s+done', text)
    if m:
        info['open_count'] = int(m.group(1))
        info['done_count'] = int(m.group(2))

    # Files modified count
    info['files_modified'] = len(re.findall(r'^\-\s+`.*\.lean`', text, re.M))
    if info['files_modified'] == 0:
        info['files_modified'] = len(re.findall(r'\.lean.*\(\+\d+', text))

    # Lines added
    for m in re.finditer(r'\+(\d+)/-\d+', text):
        info['lines_added'] += int(m.group(1))

    # FILE SORRY-FREE mentions
    info['sorry_free_files'] = len(re.findall(r'SORRY.FREE', text, re.I))

    # Statement bugs
    info['statement_bugs'] = len(re.findall(r'STATEMENT\s+BUG', text, re.I))

    info['proved_count'] = len(info['proved_names'])

    return info


def hsl_to_rgb(h, s, l):
    """Convert HSL to RGB hex string."""
    c = (1 - abs(2 * l - 1)) * s
    x = c * (1 - abs((h / 60) % 2 - 1))
    m = l - c / 2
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
    return f"#{int((r+m)*255):02x}{int((g+m)*255):02x}{int((b+m)*255):02x}"


def generate_popup_text(info: dict) -> list:
    """Generate explainer popup content based on session themes."""
    sn = info['session_num']
    proved = info['proved_count']
    open_c = info['open_count']
    done = info['done_count']

    lines = [
        f"Session {sn:03d} Energy Spectrum",
        "",
        f"This animated diagram visualizes the spectral",
        f"decomposition T = int lambda dE(lambda) that is",
        f"central to PhysProof's Yang-Mills mass gap proof.",
        "",
        f"* Bright horizontal lines = energy eigenvalues",
        f"* Gap between E0 and E1 = the MASS GAP (Delta)",
        f"* Glowing dots = theorems proved this session ({proved})",
        f"* Drifting particles = proof agents at work",
        f"* Converging dots (lower-right) = Cauchy sequence",
        f"  (computation converging to real analysis)",
        "",
        f"Progress: {done} proved / {open_c} open",
    ]
    return lines


def generate_svg(info: dict) -> str:
    """Generate the SVG string from session info."""

    sn = info['session_num']
    # Derive colors from session number — brighter, more saturated
    hue_pool = [30, 40, 50, 60, 160, 170, 180, 190, 200, 210, 270, 280, 290, 320, 330, 340]
    base_hue = hue_pool[sn % len(hue_pool)]
    accent_hue = (base_hue + 160) % 360  # near-complementary
    gap_hue = 250  # always blue-purple for the gap (physically meaningful)

    primary = hsl_to_rgb(base_hue, 0.85, 0.62)
    primary_bright = hsl_to_rgb(base_hue, 0.95, 0.75)
    accent = hsl_to_rgb(accent_hue, 0.75, 0.60)
    gap_color = hsl_to_rgb(gap_hue, 0.6, 0.68)

    # Number of energy levels based on open sorrys (log scale)
    n_levels = min(12, max(5, int(math.log2(max(info['open_count'], 1)) * 2)))

    # Gap size proportional to done/(done+open) ratio
    total = info['done_count'] + info['open_count']
    ratio = info['done_count'] / max(total, 1)
    gap_size = int(60 + ratio * 60)  # 60-120px gap

    # Place energy levels
    vacuum_y = 420
    first_excited_y = vacuum_y - gap_size
    # Remaining levels get progressively closer (harmonic spacing)
    levels = [vacuum_y, first_excited_y]
    y = first_excited_y
    for i in range(2, n_levels):
        spacing = max(12, int(50 / (i * 0.8)))
        y -= spacing
        if y < 70:
            break
        levels.append(y)

    # Place proof points on levels
    proof_points = []
    rng_seed = hashlib.md5(str(sn).encode()).digest()
    for i, name in enumerate(info['proved_names'][:12]):
        level_idx = i % len(levels)
        # Pseudo-random x position
        x = 120 + ((rng_seed[i % 16] * 5 + i * 67) % 600)
        proof_points.append((x, levels[level_idx], name))

    # Build SVG
    svg_parts = []

    svg_parts.append(f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 900 500" preserveAspectRatio="xMidYMid meet">
  <defs>
    <radialGradient id="gapGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="{gap_color}" stop-opacity="0.2"/>
      <stop offset="100%" stop-color="{gap_color}" stop-opacity="0"/>
    </radialGradient>
    <radialGradient id="proofGlow" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="{primary_bright}" stop-opacity="0.8"/>
      <stop offset="50%" stop-color="{primary}" stop-opacity="0.3"/>
      <stop offset="100%" stop-color="{primary}" stop-opacity="0"/>
    </radialGradient>
    <linearGradient id="lvlGrad" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="{primary}" stop-opacity="0"/>
      <stop offset="15%" stop-color="{primary}" stop-opacity="0.7"/>
      <stop offset="85%" stop-color="{primary}" stop-opacity="0.7"/>
      <stop offset="100%" stop-color="{primary}" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="lvlDim" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="{primary}" stop-opacity="0"/>
      <stop offset="15%" stop-color="{primary}" stop-opacity="0.45"/>
      <stop offset="85%" stop-color="{primary}" stop-opacity="0.45"/>
      <stop offset="100%" stop-color="{primary}" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="vacGrad" x1="0%" y1="0%" x2="100%" y2="0%">
      <stop offset="0%" stop-color="{primary_bright}" stop-opacity="0"/>
      <stop offset="15%" stop-color="{primary_bright}" stop-opacity="0.9"/>
      <stop offset="85%" stop-color="{primary_bright}" stop-opacity="0.9"/>
      <stop offset="100%" stop-color="{primary_bright}" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="bgGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#04060e"/>
      <stop offset="50%" stop-color="#080c1a"/>
      <stop offset="100%" stop-color="#06081a"/>
    </linearGradient>
    <filter id="blur3"><feGaussianBlur stdDeviation="3"/></filter>
    <filter id="blur5"><feGaussianBlur stdDeviation="5"/></filter>
    <filter id="blur8"><feGaussianBlur stdDeviation="8"/></filter>
    <filter id="glow3"><feGaussianBlur stdDeviation="3" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <filter id="glow5"><feGaussianBlur stdDeviation="5" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <filter id="glow8"><feGaussianBlur stdDeviation="8" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <style>
      @keyframes breathe {{ 0%,100% {{ opacity:1 }} 50% {{ opacity:0.6 }} }}
      @keyframes breatheSlow {{ 0%,100% {{ opacity:1 }} 50% {{ opacity:0.7 }} }}
      @keyframes gapShimmer {{ 0%,100% {{ opacity:0.15 }} 33% {{ opacity:0.25 }} 66% {{ opacity:0.1 }} }}
      @keyframes proofPulse {{ 0%,100% {{ r:3; opacity:0.95 }} 50% {{ r:6; opacity:0.5 }} }}
      @keyframes drift {{
        0% {{ transform:translateX(80px); opacity:0 }}
        5% {{ opacity:0.8 }} 95% {{ opacity:0.8 }}
        100% {{ transform:translateX(820px); opacity:0 }}
      }}
      @keyframes textGlow {{ 0%,100% {{ opacity:0.55 }} 50% {{ opacity:0.3 }} }}
      @keyframes waveOsc {{ 0%,100% {{ transform:translateY(0) }} 25% {{ transform:translateY(-4px) }}
        75% {{ transform:translateY(3px) }} }}
      .svg-popup {{ opacity: 0; pointer-events: none; transition: opacity 0.3s ease; }}
      .svg-popup.show {{ opacity: 1; pointer-events: auto; }}
      .svg-popup-btn {{ cursor: pointer; }}
    </style>
  </defs>

  <!-- Background gradient -->
  <rect width="900" height="500" fill="url(#bgGrad)"/>

  <!-- Star field -->
  <g opacity="0.25">
    <circle cx="120" cy="40" r="0.8" fill="#fff"/><circle cx="340" cy="75" r="0.5" fill="#adf"/>
    <circle cx="560" cy="25" r="0.7" fill="#fff"/><circle cx="780" cy="60" r="0.4" fill="#cdf"/>
    <circle cx="200" cy="90" r="0.6" fill="#fff"/><circle cx="650" cy="45" r="0.5" fill="#fff"/>
    <circle cx="50" cy="150" r="0.4" fill="#acf"/><circle cx="870" cy="120" r="0.6" fill="#fff"/>
  </g>

  <!-- Faint grid -->
  <g opacity="0.06">''')

    for gx in range(150, 800, 150):
        svg_parts.append(f'    <line x1="{gx}" y1="0" x2="{gx}" y2="500" stroke="{accent}" stroke-width="0.5"/>')
    for gy in range(80, 450, 80):
        svg_parts.append(f'    <line x1="0" y1="{gy}" x2="900" y2="{gy}" stroke="{accent}" stroke-width="0.5"/>')

    svg_parts.append('  </g>')

    # Gap glow
    gap_center = (vacuum_y + first_excited_y) / 2
    svg_parts.append(f'''
  <!-- Mass gap region -->
  <ellipse cx="450" cy="{gap_center}" rx="350" ry="{gap_size//2 + 10}" fill="url(#gapGlow)"
           style="animation: gapShimmer 7s ease-in-out infinite" filter="url(#blur8)"/>''')

    # Vacuum fluctuation waves
    svg_parts.append(f'''
  <g opacity="0.06">
    <path d="M80,{gap_center-5} Q250,{gap_center-15} 450,{gap_center} Q650,{gap_center+15} 820,{gap_center-5}"
          stroke="{gap_color}" fill="none" stroke-width="1"
          style="animation: waveOsc 8s ease-in-out infinite"/>
    <path d="M80,{gap_center+8} Q200,{gap_center+18} 400,{gap_center+5} Q600,{gap_center-5} 820,{gap_center+8}"
          stroke="{gap_color}" fill="none" stroke-width="0.7"
          style="animation: waveOsc 6s ease-in-out infinite; animation-delay: -2s"/>
  </g>''')

    # Energy levels
    for i, y in enumerate(levels):
        if i == 0:
            # Vacuum
            svg_parts.append(f'''
  <line x1="80" y1="{y}" x2="820" y2="{y}" stroke="url(#vacGrad)" stroke-width="2.8"
        style="animation: breatheSlow 8s ease-in-out infinite"/>
  <line x1="80" y1="{y}" x2="820" y2="{y}" stroke="{primary_bright}" stroke-width="12"
        opacity="0.12" filter="url(#blur5)"/>
  <text x="35" y="{y+4}" font-family="monospace" font-size="10" fill="{primary_bright}" opacity="0.6">E&#x2080;</text>''')
        elif i == 1:
            # First excited
            svg_parts.append(f'''
  <line x1="80" y1="{y}" x2="820" y2="{y}" stroke="url(#lvlGrad)" stroke-width="2"
        style="animation: breathe 6s ease-in-out infinite; animation-delay: -1s"/>
  <line x1="80" y1="{y}" x2="820" y2="{y}" stroke="{primary}" stroke-width="8"
        opacity="0.08" filter="url(#blur3)"/>
  <text x="35" y="{y+4}" font-family="monospace" font-size="10" fill="{primary}" opacity="0.5">E&#x2081;</text>''')
        else:
            opacity = max(0.25, 0.7 - i * 0.06)
            width = max(0.6, 1.6 - i * 0.1)
            delay = (i * 1.3) % 7
            svg_parts.append(f'''
  <line x1="80" y1="{y}" x2="820" y2="{y}" stroke="url(#lvlDim)" stroke-width="{width:.1f}"
        opacity="{opacity:.2f}" style="animation: breathe {4+i*0.5:.1f}s ease-in-out infinite; animation-delay: -{delay:.1f}s"/>''')

    # Gap bracket
    svg_parts.append(f'''
  <g opacity="0.2">
    <line x1="855" y1="{first_excited_y+5}" x2="855" y2="{vacuum_y-5}" stroke="{gap_color}" stroke-width="1" stroke-dasharray="3,3"/>
    <line x1="850" y1="{first_excited_y+5}" x2="860" y2="{first_excited_y+5}" stroke="{gap_color}" stroke-width="1"/>
    <line x1="850" y1="{vacuum_y-5}" x2="860" y2="{vacuum_y-5}" stroke="{gap_color}" stroke-width="1"/>
  </g>
  <text x="860" y="{gap_center+4}" font-family="serif" font-size="18" fill="{gap_color}" opacity="0.35"
        font-style="italic">&#916;</text>''')

    # Proof points — bright glowing orbs
    for i, (x, y, name) in enumerate(proof_points):
        delay = (i * 1.7) % 6
        sz = 6 if i < 3 else 5
        svg_parts.append(f'''
  <circle cx="{x}" cy="{y}" r="{sz+5}" fill="url(#proofGlow)" filter="url(#glow8)"
          style="animation: proofPulse {3.5+i*0.3:.1f}s ease-in-out infinite; animation-delay: -{delay:.1f}s"/>
  <circle cx="{x}" cy="{y}" r="{sz/2+1:.1f}" fill="{primary_bright}" opacity="0.95" filter="url(#glow3)"/>''')

    # Drifting particles (one per agent or per 2 agents)
    n_particles = min(6, max(2, info['agent_count'] // 2))
    for i in range(n_particles):
        level_idx = i % len(levels)
        dur = 16 + i * 3
        delay = i * 4
        svg_parts.append(f'''
  <circle cx="0" cy="{levels[level_idx]}" r="1.3" fill="{accent}" opacity="0"
          style="animation: drift {dur}s linear infinite; animation-delay: -{delay}s"/>''')

    # Cauchy convergence dots (bottom right)
    svg_parts.append(f'''
  <g transform="translate(680, 460)" opacity="0.3">''')
    for i in range(6):
        amp = max(0.3, 4 - i * 0.7)
        svg_parts.append(f'''    <circle cx="{i*16}" cy="0" r="1.8" fill="{accent}"
            style="animation: waveOsc {4-i*0.3:.1f}s ease-in-out infinite; animation-delay: -{i*0.5}s"/>''')
    svg_parts.append(f'''    <circle cx="96" cy="0" r="2.2" fill="{accent}" opacity="0.9"/>
    <text x="102" y="4" font-family="serif" font-size="11" fill="{accent}" opacity="0.6">&#8594; &#8477;</text>
  </g>''')

    # Labels
    svg_parts.append(f'''
  <!-- Spectral theorem -->
  <text x="450" y="490" text-anchor="middle" font-family="monospace" font-size="11"
        fill="{primary}" opacity="0.35" style="animation: textGlow 8s ease-in-out infinite">
    T = &#8747; &#955; dE(&#955;)
  </text>

  <!-- Session info -->
  <text x="80" y="34" font-family="monospace" font-size="9" fill="{accent}" opacity="0.2">
    session {sn:03d} &#183; {info['agent_count'] or '?'} agents &#183; {info['done_count']} proved &#183; {info['open_count']} open
  </text>

  <!-- Proved count highlight -->
  <text x="820" y="34" text-anchor="end" font-family="monospace" font-size="9" fill="{primary_bright}" opacity="0.4"
        filter="url(#glow3)">
    {info['proved_count']} theorems this session
  </text>

  <!-- Interactive popup explainer (click "?" to show, click popup to dismiss) -->
  <g class="svg-popup-btn" onclick="var p=this.parentNode.querySelector('.svg-popup');p.classList.toggle('show')" transform="translate(862, 472)">
    <circle cx="0" cy="0" r="14" fill="#10122a" stroke="{accent}" stroke-width="1.5" opacity="0.85"/>
    <circle cx="0" cy="0" r="14" fill="none" stroke="{accent}" stroke-width="4" opacity="0.15" filter="url(#glow5)"/>
    <text x="0" y="5" text-anchor="middle" font-family="serif" font-size="15" fill="{accent}" font-weight="bold">?</text>
  </g>
  <g class="svg-popup" transform="translate(450, 250)" onclick="this.classList.remove('show')">
    <rect x="-195" y="-115" width="390" height="230" rx="12" fill="#0a0c1e" stroke="{accent}" stroke-width="1" opacity="0.95"/>
    <rect x="-191" y="-111" width="382" height="222" rx="10" fill="none" stroke="{primary}" stroke-width="0.5" opacity="0.25"/>''')

    # Popup content
    popup_lines = generate_popup_text(info)
    py = -95
    for line in popup_lines:
        if not line:
            py += 8
            continue
        color = primary_bright if line.startswith('*') else '#aabbcc'
        if 'Progress' in line:
            color = accent
        svg_parts.append(
            f'    <text x="-175" y="{py}" font-family="sans-serif" font-size="10" fill="{color}">{line}</text>')
        py += 15

    svg_parts.append('  </g>')
    svg_parts.append('\n</svg>')

    return '\n'.join(svg_parts)


def main():
    if len(sys.argv) < 2:
        print("Usage: python3 scripts/generate-session-svg.py JOURNAL/session-NNN.md")
        sys.exit(1)

    journal_path = sys.argv[1]
    if not Path(journal_path).exists():
        print(f"Error: {journal_path} not found")
        sys.exit(1)

    info = extract_session_info(journal_path)
    svg = generate_svg(info)

    out_path = journal_path.replace('.md', '.svg')
    if Path(out_path).exists():
        print(f"  SVG: {out_path} already exists (skipped)")
        return
    Path(out_path).write_text(svg)
    print(f"  SVG: {out_path} ({len(svg)} bytes, session {info['session_num']:03d})")
    print(f"       {info['proved_count']} proof points, {len(info.get('proved_names', []))} named theorems")


if __name__ == '__main__':
    main()
