#!/usr/bin/env python3
"""Generate creative, non-deterministic session briefing SVGs.

Usage: python3 scripts/generate-briefing-svg.py SESSION_ID BUILD_LABEL TOTAL DONE READY STUCK COMPLETION_PCT LAST_SCORE
Outputs SVG to stdout.

Each invocation produces a unique visualization of session state.
8 visual metaphors, randomized composition and color.
"""

import sys
import random
import math


PALETTES = [
    {'bg': '#1a1a2e', 'primary': '#8be9fd', 'accent': '#bd93f9', 'warm': '#50fa7b', 'dim': '#6272a4', 'text': '#f8f8f2'},
    {'bg': '#0d1117', 'primary': '#50fa7b', 'accent': '#ff79c6', 'warm': '#ffb86c', 'dim': '#44475a', 'text': '#f8f8f2'},
    {'bg': '#0a0e1a', 'primary': '#44ddbb', 'accent': '#ff5599', 'warm': '#ffcc44', 'dim': '#3d5577', 'text': '#f8f8f2'},
    {'bg': '#12081e', 'primary': '#bd93f9', 'accent': '#50fa7b', 'warm': '#ff6655', 'dim': '#4d3377', 'text': '#f8f8f2'},
    {'bg': '#0e1008', 'primary': '#88ff44', 'accent': '#ff8844', 'warm': '#44aaff', 'dim': '#335533', 'text': '#f8f8f2'},
    {'bg': '#1a0a0a', 'primary': '#ff8866', 'accent': '#88ccff', 'warm': '#ffcc44', 'dim': '#553333', 'text': '#f8f8f2'},
]


def hsl_hex(h, s, l):
    c = (1 - abs(2 * l - 1)) * s
    x = c * (1 - abs((h / 60) % 2 - 1))
    m = l - c / 2
    if h < 60: r, g, b = c, x, 0
    elif h < 120: r, g, b = x, c, 0
    elif h < 180: r, g, b = 0, c, x
    elif h < 240: r, g, b = 0, x, c
    elif h < 300: r, g, b = x, 0, c
    else: r, g, b = c, 0, x
    return f"#{int((r+m)*255):02x}{int((g+m)*255):02x}{int((b+m)*255):02x}"


# ── Visual metaphor generators ──────────────────────────────────────

def metaphor_terrain(session_id, build_ok, total, done, ready, stuck, pct, score, pal):
    """Mountain range with elevation = completion %. Peaks are proved, valleys are open."""
    parts = []
    # Generate mountain silhouette
    n_peaks = random.randint(8, 15)
    sky_points = [f"0,70"]
    for i in range(n_peaks):
        x = i * (900 / (n_peaks - 1))
        # Height proportional to completion, with randomness
        base_height = 70 - (pct / 100 * 50)
        height = base_height + random.uniform(-12, 12)
        height = max(8, min(62, height))
        sky_points.append(f"{x:.0f},{height:.0f}")
    sky_points.append("900,70")
    # Mountain fill
    color = pal['primary'] if build_ok else '#ff4444'
    parts.append(f'<polygon points="{" ".join(sky_points)}" fill="{color}" opacity="0.12"/>')
    parts.append(f'<polyline points="{" ".join(sky_points[1:-1])}" fill="none" stroke="{color}" stroke-width="1.5" opacity="0.4"/>')
    # Snow caps on highest peaks (proved theorems)
    for pt in sky_points[1:-1]:
        x, y = pt.split(',')
        if float(y) < 25:
            parts.append(f'<circle cx="{x}" cy="{y}" r="{random.uniform(1,3):.1f}" fill="#ffffff" opacity="0.4"/>')
    # Stars in sky
    for _ in range(random.randint(5, 15)):
        sx = random.uniform(10, 890)
        sy = random.uniform(5, 30)
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{random.uniform(0.3,1):.1f}" fill="{pal["text"]}" opacity="{random.uniform(0.2,0.5):.2f}"/>')
    return '\n'.join(parts)


def metaphor_ocean(session_id, build_ok, total, done, ready, stuck, pct, score, pal):
    """Ocean depth — sorry creatures at different depths. Surface = done, deep = open."""
    parts = []
    # Water gradient layers
    for i in range(5):
        y = 10 + i * 12
        opacity = 0.05 + i * 0.03
        color = pal['primary']
        parts.append(f'<rect x="0" y="{y}" width="900" height="12" fill="{color}" opacity="{opacity:.2f}"/>')
    # Surface waves
    wave_points = []
    for x in range(0, 901, 8):
        y = 12 + random.uniform(-2, 2) + 3 * math.sin(x * 0.02 + random.uniform(0, 3))
        wave_points.append(f"{x},{y:.1f}")
    parts.append(f'<polyline points="{" ".join(wave_points)}" fill="none" stroke="{pal["primary"]}" stroke-width="1" opacity="0.3"/>')
    # Bubbles rising (ready sorrys)
    for _ in range(min(ready, 12)):
        bx = random.uniform(20, 880)
        by = random.uniform(25, 65)
        br = random.uniform(1, 3)
        dur = random.uniform(3, 8)
        parts.append(f'<circle cx="{bx:.0f}" cy="{by:.0f}" r="{br:.1f}" fill="none" stroke="{pal["accent"]}" stroke-width="0.5" opacity="0.3">')
        parts.append(f'  <animate attributeName="cy" values="{by:.0f};{by-15:.0f};{by:.0f}" dur="{dur:.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Fish (done proofs) near surface
    for _ in range(min(done // 50, 6)):
        fx = random.uniform(50, 850)
        fy = random.uniform(15, 30)
        parts.append(f'<path d="M {fx:.0f},{fy:.0f} l 8,-3 l -3,3 l 3,3 z" fill="{pal["warm"]}" opacity="0.4"/>')
    return '\n'.join(parts)


def metaphor_starchart(session_id, build_ok, total, done, ready, stuck, pct, score, pal):
    """Constellation map of the session ahead."""
    parts = []
    # Grid lines
    for x in range(0, 901, 100):
        parts.append(f'<line x1="{x}" y1="0" x2="{x}" y2="70" stroke="{pal["dim"]}" stroke-width="0.3" opacity="0.15"/>')
    for y in range(0, 71, 14):
        parts.append(f'<line x1="0" y1="{y}" x2="900" y2="{y}" stroke="{pal["dim"]}" stroke-width="0.3" opacity="0.15"/>')
    # Constellation of ready targets
    stars = []
    for _ in range(min(ready, 20)):
        sx = random.uniform(200, 880)
        sy = random.uniform(8, 62)
        sr = random.uniform(1, 2.5)
        stars.append((sx, sy))
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{sr:.1f}" fill="{pal["accent"]}" opacity="{random.uniform(0.3,0.7):.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="{random.uniform(0.3,0.5):.1f};{random.uniform(0.6,0.9):.1f};{random.uniform(0.3,0.5):.1f}" dur="{random.uniform(2,6):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Constellation lines between nearby stars
    for i, (x1, y1) in enumerate(stars):
        for x2, y2 in stars[i+1:i+3]:
            if math.hypot(x2-x1, y2-y1) < 120:
                parts.append(f'<line x1="{x1:.0f}" y1="{y1:.0f}" x2="{x2:.0f}" y2="{y2:.0f}" stroke="{pal["primary"]}" stroke-width="0.3" opacity="0.2"/>')
    # Bright guide star (session identity)
    gx, gy = random.uniform(100, 200), random.uniform(20, 50)
    parts.append(f'<circle cx="{gx:.0f}" cy="{gy:.0f}" r="4" fill="{pal["primary"]}" opacity="0.8" filter="url(#briefGlow)"/>')
    return '\n'.join(parts)


def metaphor_circuit(session_id, build_ok, total, done, ready, stuck, pct, score, pal):
    """Circuit board with sorry counts as nodes."""
    parts = []
    # Traces
    for _ in range(random.randint(8, 15)):
        x1 = random.uniform(10, 890)
        y1 = random.choice([15, 25, 35, 45, 55])
        x2 = x1 + random.uniform(40, 200)
        y2 = random.choice([15, 25, 35, 45, 55])
        color = random.choice([pal['primary'], pal['dim']])
        parts.append(f'<path d="M {x1:.0f},{y1} L {(x1+x2)/2:.0f},{y1} L {(x1+x2)/2:.0f},{y2} L {x2:.0f},{y2}" fill="none" stroke="{color}" stroke-width="0.8" opacity="0.25"/>')
    # Nodes
    node_types = [('done', pal['warm'], done), ('open', pal['accent'], total), ('ready', pal['primary'], ready)]
    for label, color, count in node_types:
        for _ in range(min(count // 20 + 1, 5)):
            nx = random.uniform(50, 850)
            ny = random.choice([15, 25, 35, 45, 55])
            parts.append(f'<rect x="{nx-3:.0f}" y="{ny-3:.0f}" width="6" height="6" fill="{color}" opacity="0.5" rx="1"/>')
    # Stuck nodes (warning)
    for _ in range(min(stuck, 4)):
        nx = random.uniform(50, 850)
        ny = random.choice([15, 25, 35, 45, 55])
        parts.append(f'<rect x="{nx-4:.0f}" y="{ny-4:.0f}" width="8" height="8" fill="#ff4444" opacity="0.6" rx="1">')
        parts.append(f'  <animate attributeName="opacity" values="0.6;0.2;0.6" dur="2s" repeatCount="indefinite"/>')
        parts.append('</rect>')
    return '\n'.join(parts)


def metaphor_rings(session_id, build_ok, total, done, ready, stuck, pct, score, pal):
    """Concentric growth rings showing completion."""
    cx, cy = random.uniform(60, 120), 35
    parts = []
    n_rings = random.randint(5, 10)
    for i in range(n_rings):
        r = 5 + i * random.uniform(4, 7)
        filled = (i / n_rings) <= (pct / 100)
        color = pal['warm'] if filled else pal['dim']
        opacity = 0.4 if filled else 0.15
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy}" r="{r:.0f}" fill="none" stroke="{color}" stroke-width="{random.uniform(0.8,2):.1f}" opacity="{opacity:.2f}"/>')
    # Center glow
    core_color = pal['warm'] if build_ok else '#ff4444'
    parts.append(f'<circle cx="{cx:.0f}" cy="{cy}" r="4" fill="{core_color}" opacity="0.7" filter="url(#briefGlow)"/>')
    # Age label
    parts.append(f'<text x="{cx:.0f}" y="{cy + n_rings * 6 + 10:.0f}" text-anchor="middle" font-family="monospace" font-size="7" fill="{pal["dim"]}" opacity="0.5">{pct}%</text>')
    return '\n'.join(parts)


def metaphor_weather(session_id, build_ok, total, done, ready, stuck, pct, score, pal):
    """Weather system based on project state. Clear = good, stormy = stuck."""
    parts = []
    if build_ok and stuck == 0 and pct > 60:
        # Clear sky with sun
        sun_x = random.uniform(40, 120)
        parts.append(f'<circle cx="{sun_x:.0f}" cy="20" r="12" fill="{pal["warm"]}" opacity="0.5"/>')
        for i in range(8):
            angle = i * math.pi / 4
            rx = sun_x + 18 * math.cos(angle)
            ry = 20 + 18 * math.sin(angle)
            parts.append(f'<line x1="{sun_x + 14*math.cos(angle):.0f}" y1="{20 + 14*math.sin(angle):.0f}" x2="{rx:.0f}" y2="{ry:.0f}" stroke="{pal["warm"]}" stroke-width="1" opacity="0.3"/>')
    elif stuck > 2:
        # Storm clouds with lightning
        for _ in range(random.randint(2, 4)):
            cx = random.uniform(30, 150)
            cy = random.uniform(10, 25)
            parts.append(f'<ellipse cx="{cx:.0f}" cy="{cy:.0f}" rx="{random.uniform(15,30):.0f}" ry="{random.uniform(6,12):.0f}" fill="{pal["dim"]}" opacity="0.3"/>')
        # Lightning bolt
        lx = random.uniform(50, 120)
        parts.append(f'<path d="M {lx:.0f},25 l 3,8 l -5,0 l 4,12" fill="none" stroke="{pal["warm"]}" stroke-width="1.5" opacity="0.6">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.8;0;0.6;0" dur="3s" repeatCount="indefinite"/>')
        parts.append('</path>')
    else:
        # Partly cloudy
        for _ in range(random.randint(1, 3)):
            cx = random.uniform(30, 140)
            cy = random.uniform(12, 28)
            parts.append(f'<ellipse cx="{cx:.0f}" cy="{cy:.0f}" rx="{random.uniform(12,22):.0f}" ry="{random.uniform(5,9):.0f}" fill="{pal["dim"]}" opacity="0.2"/>')
    # Ground/horizon
    parts.append(f'<line x1="0" y1="58" x2="900" y2="58" stroke="{pal["dim"]}" stroke-width="0.5" opacity="0.15"/>')
    return '\n'.join(parts)


def metaphor_strata(session_id, build_ok, total, done, ready, stuck, pct, score, pal):
    """Geological strata layers — proved = deep foundation, open/stuck = surface, fossils = ready/stuck."""
    parts = []
    # Both open and stuck belong above the proved foundation
    surface_count = total + stuck
    total_all = done + surface_count
    if total_all == 0:
        total_all = 1
    # Done layer (deep, solid)
    done_h = max(5, int(55 * done / total_all))
    done_y = 70 - done_h
    parts.append(f'<rect x="0" y="{done_y}" width="900" height="{done_h}" fill="{pal["warm"]}" opacity="0.14"/>')
    # Striation lines in done layer — varied amplitude/opacity/width per layer for rock texture
    n_strata = max(1, done_h // 6)
    for i in range(n_strata):
        ly = done_y + 3 + i * 6
        amp = random.uniform(0.8, 2.5)
        op = random.uniform(0.10, 0.28)
        sw = random.uniform(0.3, 0.7)
        jitter_points = []
        for x in range(0, 901, 8):
            jy = ly + random.uniform(-amp, amp)
            jitter_points.append(f"{x},{jy:.1f}")
        parts.append(f'<polyline points="{" ".join(jitter_points)}" fill="none" stroke="{pal["warm"]}" stroke-width="{sw:.1f}" opacity="{op:.2f}"/>')
    # Open surface layer — minimum 6px so it remains visible at near-done state
    open_h = max(6, int(55 * surface_count / total_all))
    open_y = max(5, done_y - open_h)
    parts.append(f'<rect x="0" y="{open_y}" width="900" height="{open_h}" fill="{pal["accent"]}" opacity="0.10"/>')
    # Irregular top edge — the unconsolidated surface
    surface_points = [f"0,{open_y}"]
    for x in range(20, 900, 20):
        sy = open_y + random.uniform(-1.5, 1.5)
        surface_points.append(f"{x},{sy:.1f}")
    surface_points.append(f"900,{open_y}")
    parts.append(f'<polyline points="{" ".join(surface_points)}" fill="none" stroke="{pal["accent"]}" stroke-width="0.6" opacity="0.45"/>')
    # Fossil markers (ready) — round circles in the foundation
    for _ in range(min(ready, 6)):
        fx = random.uniform(50, 850)
        fy = random.uniform(done_y + 2, 68)
        parts.append(f'<circle cx="{fx:.0f}" cy="{fy:.0f}" r="{random.uniform(1,2.2):.1f}" fill="{pal["primary"]}" opacity="0.45"/>')
    # Stuck markers — small X marks (intractable, exposed at the surface)
    for _ in range(min(stuck, 5)):
        fx = random.uniform(60, 840)
        fy = random.uniform(done_y + 4, 66)
        parts.append(f'<line x1="{fx-2.2:.0f}" y1="{fy-2.2:.0f}" x2="{fx+2.2:.0f}" y2="{fy+2.2:.0f}" stroke="{pal["warm"]}" stroke-width="0.9" opacity="0.55"/>')
        parts.append(f'<line x1="{fx-2.2:.0f}" y1="{fy+2.2:.0f}" x2="{fx+2.2:.0f}" y2="{fy-2.2:.0f}" stroke="{pal["warm"]}" stroke-width="0.9" opacity="0.55"/>')
    # Occasional fault line — a diagonal cut through the strata
    if random.random() < 0.5:
        fx = random.uniform(120, 780)
        fx2 = fx + random.uniform(-25, 25)
        parts.append(f'<line x1="{fx:.0f}" y1="{open_y}" x2="{fx2:.0f}" y2="68" stroke="{pal["text"]}" stroke-width="0.4" opacity="0.18"/>')
    return '\n'.join(parts)


def metaphor_compass(session_id, build_ok, total, done, ready, stuck, pct, score, pal):
    """Compass rose with direction = project heading."""
    cx, cy = random.uniform(60, 100), 35
    parts = []
    # Compass circle
    r = 22
    parts.append(f'<circle cx="{cx:.0f}" cy="{cy}" r="{r}" fill="none" stroke="{pal["primary"]}" stroke-width="0.8" opacity="0.3"/>')
    # Cardinal points
    dirs = [('N', 0, 'open'), ('E', 90, 'ready'), ('S', 180, 'done'), ('W', 270, 'stuck')]
    for label, deg, _kind in dirs:
        rad = (deg - 90) * math.pi / 180
        lx = cx + (r + 6) * math.cos(rad)
        ly = cy + (r + 6) * math.sin(rad)
        parts.append(f'<text x="{lx:.0f}" y="{ly + 2:.0f}" text-anchor="middle" font-family="monospace" font-size="6" fill="{pal["dim"]}" opacity="0.5">{label}</text>')
    # Needle pointing toward completion direction
    needle_angle = -90 + (pct / 100 * 180)  # N=0%, E=50%, S=100%
    needle_rad = needle_angle * math.pi / 180
    nx = cx + r * 0.8 * math.cos(needle_rad)
    ny = cy + r * 0.8 * math.sin(needle_rad)
    parts.append(f'<line x1="{cx:.0f}" y1="{cy}" x2="{nx:.0f}" y2="{ny:.0f}" stroke="{pal["warm"]}" stroke-width="2" opacity="0.6"/>')
    parts.append(f'<circle cx="{cx:.0f}" cy="{cy}" r="3" fill="{pal["primary"]}" opacity="0.7"/>')
    # Tick marks
    for i in range(12):
        a = i * 30 * math.pi / 180
        t1x = cx + (r - 2) * math.cos(a)
        t1y = cy + (r - 2) * math.sin(a)
        t2x = cx + r * math.cos(a)
        t2y = cy + r * math.sin(a)
        parts.append(f'<line x1="{t1x:.0f}" y1="{t1y:.0f}" x2="{t2x:.0f}" y2="{t2y:.0f}" stroke="{pal["dim"]}" stroke-width="0.5" opacity="0.3"/>')
    return '\n'.join(parts)


METAPHORS = {
    'terrain': metaphor_terrain,
    'ocean': metaphor_ocean,
    'starchart': metaphor_starchart,
    'circuit': metaphor_circuit,
    'rings': metaphor_rings,
    'weather': metaphor_weather,
    'strata': metaphor_strata,
    'compass': metaphor_compass,
}


# ── Greetings ────────────────────────────────────────────────────────
GREETINGS = [
    "another session begins",
    "the proof engine awakens",
    "resuming the search",
    "back to the frontier",
    "context loaded, ready",
    "the sorry graph awaits",
    "picking up where we left off",
    "fresh eyes on old sorrys",
    "the type checker is warm",
    "let the proofs flow",
    "one session closer",
    "the gap narrows",
    "reality check in progress",
    "formalization continues",
    "from bits to theorems",
]


def generate_briefing_svg(session_id, build_label, total, done, ready, stuck, completion_pct, last_score):
    pal = random.choice(PALETTES)
    metaphor_name = random.choice(list(METAPHORS.keys()))
    metaphor_fn = METAPHORS[metaphor_name]
    greeting = random.choice(GREETINGS)

    build_ok = build_label.upper() == "CLEAN"
    build_color = pal['warm'] if build_ok else '#ff5555'

    art = metaphor_fn(session_id, build_ok, total, done, ready, stuck, completion_pct, last_score, pal)

    # Progress bar
    bar_w = min(completion_pct * 3, 300)

    import datetime
    timestamp = datetime.datetime.now().strftime('%Y-%m-%d %H:%M')

    svg = f'''<svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <filter id="briefGlow"><feGaussianBlur stdDeviation="2" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
  </defs>
  <rect width="900" height="70" fill="{pal['bg']}" rx="4"/>

  <!-- Art: {metaphor_name} -->
  {art}

  <!-- Data overlay -->
  <text x="180" y="14" fill="{pal['primary']}" font-size="9" font-family="monospace" font-weight="bold">SESSION {session_id}</text>
  <text x="310" y="14" fill="{build_color}" font-size="7" font-family="monospace">BUILD: {build_label}</text>
  <text x="180" y="30" fill="{pal['accent']}" font-size="7" font-family="monospace">open: {total} | done: {done} | ready: {ready} | stuck: {stuck}</text>

  <!-- Progress bar -->
  <rect x="180" y="38" width="300" height="7" fill="{pal['bg']}" rx="2" stroke="{pal['dim']}" stroke-width="0.3" opacity="0.5"/>
  <rect x="180" y="38" width="{bar_w:.0f}" height="7" fill="{pal['warm']}" rx="2" opacity="0.65"/>
  <text x="490" y="44" fill="{pal['dim']}" font-size="7" font-family="monospace">{completion_pct}% complete</text>

  <text x="700" y="14" fill="{pal['dim']}" font-size="7" font-family="monospace">compliance: {last_score}/100</text>
  <text x="180" y="58" fill="{pal['text']}" font-size="7" font-family="monospace" opacity="0.4">{timestamp}</text>
  <text x="700" y="58" fill="{pal['dim']}" font-size="7" font-family="monospace" opacity="0.35" font-style="italic">{greeting}</text>
</svg>'''
    return svg


def main():
    if len(sys.argv) < 9:
        print("Usage: generate-briefing-svg.py SESSION_ID BUILD_LABEL TOTAL DONE READY STUCK COMPLETION_PCT LAST_SCORE", file=sys.stderr)
        sys.exit(1)
    session_id = int(sys.argv[1])
    build_label = sys.argv[2]
    total = int(sys.argv[3])
    done = int(sys.argv[4])
    ready = int(sys.argv[5])
    stuck = int(sys.argv[6])
    completion_pct = int(sys.argv[7])
    last_score = sys.argv[8]
    print(generate_briefing_svg(session_id, build_label, total, done, ready, stuck, completion_pct, last_score))


if __name__ == '__main__':
    main()
