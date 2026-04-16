#!/usr/bin/env python3
"""Generate creative, non-deterministic celebration SVGs for proved theorems.

Usage: python3 scripts/generate-celebration-svg.py TARGET UNBLOCK_COUNT DIFF_LABEL
Outputs SVG to stdout.

Each invocation produces a unique, never-repeated visualization celebrating
a proved theorem. 10 visual styles, 8 color palettes, randomized geometry.
"""

import sys
import random
import math


# ── Color palettes ───────────────────────────────────────────────────
PALETTES = [
    {'bg': '#0d1117', 'primary': '#50fa7b', 'accent': '#ff79c6', 'glow': '#88ffaa', 'text': '#f8f8f2', 'name': 'emerald'},
    {'bg': '#0a0e1a', 'primary': '#8be9fd', 'accent': '#ffb86c', 'glow': '#aaeeff', 'text': '#f8f8f2', 'name': 'arctic'},
    {'bg': '#0d0a17', 'primary': '#bd93f9', 'accent': '#50fa7b', 'glow': '#ddaaff', 'text': '#f8f8f2', 'name': 'violet'},
    {'bg': '#1a0a0a', 'primary': '#ff6655', 'accent': '#ffcc44', 'glow': '#ff9988', 'text': '#f8f8f2', 'name': 'ember'},
    {'bg': '#0a1a1a', 'primary': '#44ddbb', 'accent': '#ff5599', 'glow': '#77ffdd', 'text': '#f8f8f2', 'name': 'teal'},
    {'bg': '#0d1117', 'primary': '#f1fa8c', 'accent': '#ff79c6', 'glow': '#ffffaa', 'text': '#f8f8f2', 'name': 'solar'},
    {'bg': '#0a0a1e', 'primary': '#ff88cc', 'accent': '#88ccff', 'glow': '#ffaadd', 'text': '#f8f8f2', 'name': 'rose'},
    {'bg': '#0e1008', 'primary': '#88ff44', 'accent': '#ff8844', 'glow': '#bbff77', 'text': '#f8f8f2', 'name': 'verdant'},
]


def hsl_to_hex(h, s, l):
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


# ── Style generators ────────────────────────────────────────────────

def style_supernova(target, unblocks, diff, pal):
    """Exploding star with radiating particle rings."""
    cx, cy = 60, 35
    star_r = min(4 + unblocks, 14)
    parts = [f'<circle cx="{cx}" cy="{cy}" r="{star_r}" fill="{pal["primary"]}" opacity="0.95">',
             f'  <animate attributeName="r" values="{star_r};{star_r+6};{star_r}" dur="{random.uniform(1.5,3):.1f}s" repeatCount="indefinite"/>',
             '</circle>',
             f'<circle cx="{cx}" cy="{cy}" r="{star_r+2}" fill="none" stroke="{pal["glow"]}" stroke-width="0.5" opacity="0.4">',
             f'  <animate attributeName="r" values="{star_r+2};{star_r+20};{star_r+2}" dur="3s" repeatCount="indefinite"/>',
             f'  <animate attributeName="opacity" values="0.6;0;0.6" dur="3s" repeatCount="indefinite"/>',
             '</circle>']
    # Radiating particles
    n_particles = random.randint(8, 20)
    for i in range(n_particles):
        angle = random.uniform(0, 2 * math.pi)
        dist = random.uniform(15, 55)
        px = cx + dist * math.cos(angle)
        py = cy + dist * math.sin(angle)
        pr = random.uniform(0.5, 2.0)
        dur = random.uniform(2, 5)
        color = random.choice([pal['primary'], pal['accent'], pal['glow']])
        parts.append(f'<circle cx="{px:.1f}" cy="{py:.1f}" r="{pr:.1f}" fill="{color}" opacity="{random.uniform(0.3,0.8):.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.8;0" dur="{dur:.1f}s" begin="{random.uniform(0,2):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Shockwave rings
    for i in range(random.randint(2, 4)):
        ring_r = star_r + 8 + i * 12
        parts.append(f'<circle cx="{cx}" cy="{cy}" r="{ring_r}" fill="none" stroke="{pal["accent"]}" stroke-width="0.8" opacity="0">')
        parts.append(f'  <animate attributeName="r" values="{star_r};{ring_r + 20}" dur="{random.uniform(2,4):.1f}s" begin="{i*0.5:.1f}s" repeatCount="indefinite"/>')
        parts.append(f'  <animate attributeName="opacity" values="0.5;0" dur="{random.uniform(2,4):.1f}s" begin="{i*0.5:.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    return '\n'.join(parts)


def style_aurora(target, unblocks, diff, pal):
    """Flowing aurora bands with shimmer."""
    parts = []
    n_bands = random.randint(3, 7)
    for i in range(n_bands):
        y_base = random.uniform(5, 60)
        amplitude = random.uniform(3, 12)
        freq = random.uniform(0.01, 0.04)
        phase = random.uniform(0, 2 * math.pi)
        points = []
        for x in range(0, 901, 5):
            y = y_base + amplitude * math.sin(freq * x + phase) + amplitude * 0.5 * math.cos(freq * 1.7 * x + phase * 2)
            points.append(f"{x},{y:.1f}")
        points_str = ' '.join(points)
        color = random.choice([pal['primary'], pal['accent'], pal['glow']])
        opacity = random.uniform(0.1, 0.35)
        dur = random.uniform(4, 10)
        parts.append(f'<polyline points="{points_str}" fill="none" stroke="{color}" stroke-width="{random.uniform(1.5,4):.1f}" opacity="{opacity:.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="{opacity:.2f};{opacity*2:.2f};{opacity:.2f}" dur="{dur:.1f}s" repeatCount="indefinite"/>')
        parts.append('</polyline>')
    # Bright proof star
    sx = random.uniform(30, 80)
    parts.append(f'<circle cx="{sx:.0f}" cy="35" r="{min(5+unblocks,12)}" fill="{pal["primary"]}" opacity="0.9" filter="url(#celebGlow)"/>')
    return '\n'.join(parts)


def style_crystal(target, unblocks, diff, pal):
    """Geometric crystal growing from the proved name."""
    parts = []
    cx, cy = 55, 35
    n_facets = random.randint(5, 9)
    for layer in range(random.randint(2, 4)):
        r = 8 + layer * random.uniform(6, 12)
        opacity = 0.6 - layer * 0.12
        points = []
        for i in range(n_facets):
            angle = (i * 2 * math.pi / n_facets) + random.uniform(-0.1, 0.1) + layer * 0.3
            jitter_r = r + random.uniform(-2, 2)
            px = cx + jitter_r * math.cos(angle)
            py = cy + jitter_r * math.sin(angle) * 0.7  # squish vertically
            points.append(f"{px:.1f},{py:.1f}")
        color = random.choice([pal['primary'], pal['accent'], pal['glow']])
        parts.append(f'<polygon points="{" ".join(points)}" fill="none" stroke="{color}" stroke-width="{random.uniform(0.5,1.5):.1f}" opacity="{opacity:.2f}">')
        dur = random.uniform(3, 8)
        parts.append(f'  <animate attributeName="opacity" values="0;{opacity:.2f}" dur="{dur:.1f}s" fill="freeze"/>')
        parts.append('</polygon>')
        # Internal lines from center to vertices
        for pt in random.sample(points, min(3, len(points))):
            parts.append(f'<line x1="{cx}" y1="{cy}" x2="{pt.split(",")[0]}" y2="{pt.split(",")[1]}" stroke="{color}" stroke-width="0.3" opacity="{opacity*0.5:.2f}"/>')
    # Core gem
    parts.append(f'<circle cx="{cx}" cy="{cy}" r="{min(3+unblocks,10)}" fill="{pal["primary"]}" opacity="0.85" filter="url(#celebGlow)"/>')
    return '\n'.join(parts)


def style_ripple(target, unblocks, diff, pal):
    """Concentric ripple rings expanding from impact point."""
    cx = random.uniform(40, 80)
    cy = random.uniform(20, 50)
    parts = []
    n_rings = random.randint(5, 12)
    for i in range(n_rings):
        r_start = 2
        r_end = 15 + i * random.uniform(6, 12)
        dur = random.uniform(2, 5)
        delay = i * random.uniform(0.2, 0.6)
        color = pal['primary'] if i % 2 == 0 else pal['accent']
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r_start}" fill="none" stroke="{color}" stroke-width="{random.uniform(0.5,2):.1f}" opacity="0">')
        parts.append(f'  <animate attributeName="r" values="{r_start};{r_end:.0f}" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
        parts.append(f'  <animate attributeName="opacity" values="0.7;0" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Impact dot
    parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{min(4+unblocks,10)}" fill="{pal["glow"]}" opacity="0.9">')
    parts.append(f'  <animate attributeName="r" values="{min(4+unblocks,10)};{min(6+unblocks,14)};{min(4+unblocks,10)}" dur="1.5s" repeatCount="indefinite"/>')
    parts.append('</circle>')
    return '\n'.join(parts)


def style_constellation_birth(target, unblocks, diff, pal):
    """New star appearing and connecting to neighbors."""
    parts = []
    # Existing dim stars
    stars = []
    for _ in range(random.randint(5, 15)):
        sx = random.uniform(15, 120)
        sy = random.uniform(8, 62)
        sr = random.uniform(0.5, 1.5)
        stars.append((sx, sy))
        parts.append(f'<circle cx="{sx:.1f}" cy="{sy:.1f}" r="{sr:.1f}" fill="{pal["accent"]}" opacity="{random.uniform(0.2,0.5):.2f}"/>')
    # New bright star
    nx, ny = random.uniform(35, 85), random.uniform(15, 55)
    new_r = min(4 + unblocks, 12)
    # Connection lines to nearby stars
    for sx, sy in sorted(stars, key=lambda s: math.hypot(s[0]-nx, s[1]-ny))[:unblocks+2]:
        dur = random.uniform(1, 3)
        parts.append(f'<line x1="{nx:.1f}" y1="{ny:.1f}" x2="{sx:.1f}" y2="{sy:.1f}" stroke="{pal["primary"]}" stroke-width="0.5" opacity="0" stroke-dasharray="3 2">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.4;0.3" dur="{dur:.1f}s" fill="freeze"/>')
        parts.append('</line>')
    # The new star itself
    parts.append(f'<circle cx="{nx:.1f}" cy="{ny:.1f}" r="0" fill="{pal["primary"]}" opacity="0.95" filter="url(#celebGlow)">')
    parts.append(f'  <animate attributeName="r" values="0;{new_r+4};{new_r}" dur="2s" fill="freeze"/>')
    parts.append('</circle>')
    parts.append(f'<circle cx="{nx:.1f}" cy="{ny:.1f}" r="0" fill="{pal["glow"]}" opacity="0.3">')
    parts.append(f'  <animate attributeName="r" values="0;{new_r+12};{new_r+8}" dur="2.5s" fill="freeze"/>')
    parts.append('</circle>')
    return '\n'.join(parts)


def style_firework(target, unblocks, diff, pal):
    """Burst pattern with trailing sparks."""
    cx = random.uniform(35, 75)
    cy = random.uniform(15, 45)
    parts = []
    n_arms = random.randint(8, 20)
    for i in range(n_arms):
        angle = (i * 2 * math.pi / n_arms) + random.uniform(-0.15, 0.15)
        length = random.uniform(15, 45)
        ex = cx + length * math.cos(angle)
        ey = cy + length * math.sin(angle)
        color = random.choice([pal['primary'], pal['accent'], pal['glow']])
        # Trail
        mid_x = cx + length * 0.6 * math.cos(angle) + random.uniform(-3, 3)
        mid_y = cy + length * 0.6 * math.sin(angle) + random.uniform(-3, 3)
        dur = random.uniform(1.5, 3)
        delay = random.uniform(0, 0.8)
        parts.append(f'<path d="M {cx:.0f},{cy:.0f} Q {mid_x:.0f},{mid_y:.0f} {ex:.0f},{ey:.0f}" fill="none" stroke="{color}" stroke-width="{random.uniform(0.5,1.5):.1f}" opacity="0">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.8;0.1" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
        parts.append('</path>')
        # Spark at tip
        parts.append(f'<circle cx="{ex:.0f}" cy="{ey:.0f}" r="{random.uniform(0.5,2):.1f}" fill="{color}" opacity="0">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.9;0" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Center flash
    parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{min(3+unblocks,10)}" fill="{pal["primary"]}" opacity="0.9" filter="url(#celebGlow)">')
    parts.append(f'  <animate attributeName="opacity" values="1;0.5;1" dur="1s" repeatCount="indefinite"/>')
    parts.append('</circle>')
    return '\n'.join(parts)


def style_galaxy(target, unblocks, diff, pal):
    """Spiral galaxy forming around the theorem."""
    cx, cy = 55, 35
    parts = []
    n_arms_spiral = random.randint(2, 4)
    for arm in range(n_arms_spiral):
        arm_offset = arm * (2 * math.pi / n_arms_spiral)
        n_dots = random.randint(12, 25)
        for i in range(n_dots):
            t = i / n_dots * 3 * math.pi
            r = 3 + t * random.uniform(2.5, 4.5)
            angle = t + arm_offset
            px = cx + r * math.cos(angle) + random.uniform(-1, 1)
            py = cy + r * math.sin(angle) * 0.6 + random.uniform(-0.5, 0.5)
            dot_r = random.uniform(0.3, 1.2)
            color = random.choice([pal['primary'], pal['accent'], pal['glow']])
            parts.append(f'<circle cx="{px:.1f}" cy="{py:.1f}" r="{dot_r:.1f}" fill="{color}" opacity="{random.uniform(0.2,0.7):.2f}"/>')
    # Bright core
    parts.append(f'<circle cx="{cx}" cy="{cy}" r="{min(4+unblocks,10)}" fill="{pal["primary"]}" opacity="0.85" filter="url(#celebGlow)">')
    parts.append(f'  <animate attributeName="r" values="{min(4+unblocks,10)};{min(6+unblocks,14)};{min(4+unblocks,10)}" dur="3s" repeatCount="indefinite"/>')
    parts.append('</circle>')
    # Slow rotation on the whole arm group
    dur = random.uniform(30, 60)
    parts = [f'<g style="transform-origin:{cx}px {cy}px; animation: celebSpin {dur:.0f}s linear infinite">'] + parts + ['</g>']
    return '\n'.join(parts)


def style_lightning(target, unblocks, diff, pal):
    """Branching lightning from the proof point."""
    parts = []
    start_x, start_y = 50, 10
    def branch(x, y, angle, length, depth, width):
        if depth <= 0 or length < 3:
            return
        ex = x + length * math.cos(angle)
        ey = y + length * math.sin(angle)
        # Jagged path
        segments = random.randint(2, 4)
        path_parts = [f"M {x:.0f},{y:.0f}"]
        for s in range(1, segments + 1):
            frac = s / segments
            mx = x + (ex - x) * frac + random.uniform(-4, 4)
            my = y + (ey - y) * frac + random.uniform(-2, 2)
            path_parts.append(f"L {mx:.0f},{my:.0f}")
        path_d = ' '.join(path_parts)
        color = random.choice([pal['primary'], pal['glow']])
        dur = random.uniform(0.5, 2)
        delay = random.uniform(0, 1)
        parts.append(f'<path d="{path_d}" fill="none" stroke="{color}" stroke-width="{width:.1f}" opacity="0">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.9;0.3;0.7;0.2" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
        parts.append('</path>')
        # Branch children
        for _ in range(random.randint(1, 3)):
            child_angle = angle + random.uniform(-0.8, 0.8)
            child_length = length * random.uniform(0.4, 0.7)
            branch(ex, ey, child_angle, child_length, depth - 1, width * 0.6)
    n_main = random.randint(2, 4)
    for _ in range(n_main):
        angle = random.uniform(0.8, 2.3)  # downward-ish
        length = random.uniform(20, 40)
        branch(start_x + random.uniform(-15, 15), start_y, angle, length, random.randint(2, 4), random.uniform(1, 2.5))
    # Source point
    parts.append(f'<circle cx="{start_x}" cy="{start_y}" r="{min(3+unblocks,8)}" fill="{pal["primary"]}" opacity="0.9" filter="url(#celebGlow)"/>')
    return '\n'.join(parts)


def style_bloom(target, unblocks, diff, pal):
    """Flower blooming open from the proof."""
    cx, cy = 55, 35
    parts = []
    n_petals = random.randint(5, 12)
    for i in range(n_petals):
        angle = i * 2 * math.pi / n_petals + random.uniform(-0.1, 0.1)
        petal_len = random.uniform(12, 25)
        petal_width = random.uniform(4, 8)
        # Bezier petal
        tip_x = cx + petal_len * math.cos(angle)
        tip_y = cy + petal_len * math.sin(angle)
        ctrl1_x = cx + petal_len * 0.5 * math.cos(angle - 0.3)
        ctrl1_y = cy + petal_len * 0.5 * math.sin(angle - 0.3)
        ctrl2_x = cx + petal_len * 0.5 * math.cos(angle + 0.3)
        ctrl2_y = cy + petal_len * 0.5 * math.sin(angle + 0.3)
        color = random.choice([pal['primary'], pal['accent'], pal['glow']])
        opacity = random.uniform(0.15, 0.4)
        parts.append(f'<path d="M {cx},{cy} Q {ctrl1_x:.0f},{ctrl1_y:.0f} {tip_x:.0f},{tip_y:.0f} Q {ctrl2_x:.0f},{ctrl2_y:.0f} {cx},{cy}" fill="{color}" opacity="{opacity:.2f}" stroke="{color}" stroke-width="0.5">')
        dur = random.uniform(3, 6)
        parts.append(f'  <animate attributeName="opacity" values="0;{opacity:.2f}" dur="{dur:.1f}s" fill="freeze"/>')
        parts.append('</path>')
    # Stamen dots
    for _ in range(random.randint(3, 8)):
        sa = random.uniform(0, 2 * math.pi)
        sr = random.uniform(2, 6)
        parts.append(f'<circle cx="{cx + sr*math.cos(sa):.1f}" cy="{cy + sr*math.sin(sa):.1f}" r="{random.uniform(0.5,1.5):.1f}" fill="{pal["glow"]}" opacity="{random.uniform(0.4,0.8):.2f}"/>')
    # Center
    parts.append(f'<circle cx="{cx}" cy="{cy}" r="{min(3+unblocks,8)}" fill="{pal["primary"]}" opacity="0.9" filter="url(#celebGlow)"/>')
    return '\n'.join(parts)


def style_interference(target, unblocks, diff, pal):
    """Overlapping wave patterns creating interference."""
    parts = []
    n_sources = random.randint(2, 4)
    sources = [(random.uniform(20, 100), random.uniform(10, 60)) for _ in range(n_sources)]
    # Draw concentric rings from each source
    for sx, sy in sources:
        n_rings = random.randint(4, 8)
        color = random.choice([pal['primary'], pal['accent']])
        for i in range(n_rings):
            r = 5 + i * random.uniform(5, 10)
            parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{r:.0f}" fill="none" stroke="{color}" stroke-width="0.5" opacity="{random.uniform(0.1,0.3):.2f}">')
            dur = random.uniform(3, 7)
            parts.append(f'  <animate attributeName="r" values="{r:.0f};{r+8:.0f};{r:.0f}" dur="{dur:.1f}s" repeatCount="indefinite"/>')
            parts.append('</circle>')
        # Source dot
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{random.uniform(1,3):.1f}" fill="{pal["glow"]}" opacity="0.7"/>')
    # Bright node at primary intersection
    mx = sum(s[0] for s in sources) / len(sources)
    my = sum(s[1] for s in sources) / len(sources)
    parts.append(f'<circle cx="{mx:.0f}" cy="{my:.0f}" r="{min(4+unblocks,10)}" fill="{pal["primary"]}" opacity="0.85" filter="url(#celebGlow)">')
    parts.append(f'  <animate attributeName="opacity" values="0.5;1;0.5" dur="2s" repeatCount="indefinite"/>')
    parts.append('</circle>')
    return '\n'.join(parts)


# ── Celebration messages ─────────────────────────────────────────────
MESSAGES = [
    "cascade ripple",
    "proof cascades outward",
    "the frontier expands",
    "knowledge propagates",
    "a theorem is born",
    "the sorry graph shrinks",
    "axioms tremble",
    "the type checker smiles",
    "QED",
    "sorry no more",
    "one less gap in reality",
    "the constellation grows",
    "certainty crystallizes",
    "from conjecture to truth",
    "the proof is complete",
]


# ── Main SVG assembly ───────────────────────────────────────────────

STYLES = {
    'supernova': style_supernova,
    'aurora': style_aurora,
    'crystal': style_crystal,
    'ripple': style_ripple,
    'constellation': style_constellation_birth,
    'firework': style_firework,
    'galaxy': style_galaxy,
    'lightning': style_lightning,
    'bloom': style_bloom,
    'interference': style_interference,
}


def generate_celebration_svg(target, unblock_count, diff_label):
    pal = random.choice(PALETTES)
    style_name = random.choice(list(STYLES.keys()))
    style_fn = STYLES[style_name]
    message = random.choice(MESSAGES)

    art = style_fn(target, unblock_count, diff_label, pal)

    # Abbreviate target for display
    display_name = target if len(target) <= 40 else target[:37] + '...'

    svg = f'''<svg viewBox="0 0 900 70" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <filter id="celebGlow"><feGaussianBlur stdDeviation="2" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <style>
      @keyframes celebSpin {{ from {{ transform: rotate(0deg); }} to {{ transform: rotate(360deg); }} }}
    </style>
  </defs>
  <rect width="900" height="70" fill="{pal['bg']}" rx="4"/>

  <!-- Art: {style_name} -->
  {art}

  <!-- Text overlay -->
  <text x="135" y="20" fill="{pal['primary']}" font-size="10" font-family="monospace" font-weight="bold" opacity="0.9">PROVED</text>
  <text x="135" y="36" fill="{pal['text']}" font-size="9" font-family="monospace" opacity="0.85">{display_name}</text>
  <text x="135" y="52" fill="{pal['accent']}" font-size="8" font-family="monospace" opacity="0.7">{diff_label} | unblocks {unblock_count} sorrys</text>

  <line x1="450" y1="8" x2="450" y2="62" stroke="{pal['accent']}" stroke-width="0.3" opacity="0.2"/>
  <text x="470" y="38" fill="{pal['glow']}" font-size="8" font-family="monospace" opacity="0.5" font-style="italic">{message}</text>
</svg>'''
    return svg


def main():
    if len(sys.argv) < 2:
        print("Usage: generate-celebration-svg.py TARGET [UNBLOCK_COUNT] [DIFF_LABEL]", file=sys.stderr)
        sys.exit(1)
    target = sys.argv[1]
    unblock_count = int(sys.argv[2]) if len(sys.argv) > 2 else 0
    diff_label = sys.argv[3] if len(sys.argv) > 3 else "UNKNOWN"
    print(generate_celebration_svg(target, unblock_count, diff_label))


if __name__ == '__main__':
    main()
