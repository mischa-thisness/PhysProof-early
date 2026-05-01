#!/usr/bin/env python3
"""Generate creative, non-deterministic celebration SVGs for proved theorems.

Usage: python3 scripts/generate-celebration-svg.py TARGET UNBLOCK_COUNT DIFF_LABEL
Outputs SVG to stdout.

Each invocation produces a unique, never-repeated visualization celebrating
a proved theorem. 10 visual styles, 8 color palettes, randomized geometry.

Layout: art fills the full 900x70 canvas. The text overlay sits in a compact
bottom-left card so the graphic owns the whole frame.
"""

import sys
import random
import math


# ── Canvas constants ─────────────────────────────────────────────────
W = 900
H = 70
CY = H / 2  # 35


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
# Every style spans the full 900x70 frame. Focal points are distributed
# across the width; secondary features fill the empty regions.

def style_supernova(target, unblocks, diff, pal):
    """Supernova chain — exploding stars across the full canvas with massive shockwaves."""
    parts = []
    # 5 explosion centers spaced across the canvas
    n_centers = 5
    centers = []
    for i in range(n_centers):
        cx = (i + 0.5) * (W / n_centers) + random.uniform(-30, 30)
        cy = random.uniform(15, 55)
        centers.append((cx, cy))
    main_idx = n_centers // 2
    for ci, (cx, cy) in enumerate(centers):
        is_main = (ci == main_idx)
        star_r = (min(8 + unblocks, 22) if is_main else random.uniform(4, 10))
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{star_r:.1f}" fill="{pal["primary"]}" opacity="0.95" filter="url(#celebGlow)">')
        parts.append(f'  <animate attributeName="r" values="{star_r:.1f};{star_r+6:.1f};{star_r:.1f}" dur="{random.uniform(1.5,3):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
        # Big shockwave rings — radii up to 60-90px
        for i in range(random.randint(3, 5)):
            ring_r_max = star_r + 30 + i * 22
            dur = random.uniform(2.5, 4.5)
            parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{star_r:.1f}" fill="none" stroke="{pal["accent"]}" stroke-width="1.0" opacity="0">')
            parts.append(f'  <animate attributeName="r" values="{star_r:.1f};{ring_r_max:.0f}" dur="{dur:.1f}s" begin="{i*0.6:.1f}s" repeatCount="indefinite"/>')
            parts.append(f'  <animate attributeName="opacity" values="0.7;0" dur="{dur:.1f}s" begin="{i*0.6:.1f}s" repeatCount="indefinite"/>')
            parts.append('</circle>')
        # Radial spokes shooting outward
        for k in range(random.randint(6, 12)):
            ang = random.uniform(0, 2 * math.pi)
            spoke_len = random.uniform(20, 60)
            ex = max(3, min(W - 3, cx + spoke_len * math.cos(ang)))
            ey = max(3, min(H - 3, cy + spoke_len * math.sin(ang) * 0.5))
            color = random.choice([pal['primary'], pal['glow']])
            parts.append(f'<line x1="{cx:.0f}" y1="{cy:.0f}" x2="{ex:.0f}" y2="{ey:.0f}" stroke="{color}" stroke-width="{random.uniform(0.5,1.5):.1f}" opacity="0">')
            parts.append(f'  <animate attributeName="opacity" values="0;0.7;0" dur="{random.uniform(1.5,3.5):.1f}s" begin="{random.uniform(0,1.5):.1f}s" repeatCount="indefinite"/>')
            parts.append('</line>')
    # Dense uniform particle field across the entire canvas (200+ particles)
    n_particles = random.randint(180, 260)
    for _ in range(n_particles):
        px = random.uniform(5, W - 5)
        py = random.uniform(3, H - 3)
        pr = random.uniform(0.3, 1.6)
        dur = random.uniform(2, 5)
        color = random.choice([pal['primary'], pal['accent'], pal['glow']])
        parts.append(f'<circle cx="{px:.0f}" cy="{py:.0f}" r="{pr:.1f}" fill="{color}" opacity="{random.uniform(0.2,0.6):.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.7;0" dur="{dur:.1f}s" begin="{random.uniform(0,2):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Connection beams chaining all centers together
    for i in range(len(centers) - 1):
        x1, y1 = centers[i]
        x2, y2 = centers[i + 1]
        parts.append(f'<line x1="{x1:.0f}" y1="{y1:.0f}" x2="{x2:.0f}" y2="{y2:.0f}" stroke="{pal["glow"]}" stroke-width="0.5" opacity="0.3" stroke-dasharray="4 6">')
        parts.append(f'  <animate attributeName="opacity" values="0.15;0.5;0.15" dur="{random.uniform(3,6):.1f}s" repeatCount="indefinite"/>')
        parts.append('</line>')
    return '\n'.join(parts)


def style_aurora(target, unblocks, diff, pal):
    """Flowing aurora bands across the full sky with shimmering particles below."""
    parts = []
    # Many bands spanning the full vertical range
    n_bands = random.randint(6, 11)
    for i in range(n_bands):
        y_base = random.uniform(8, 62)
        amplitude = random.uniform(5, 18)  # bigger waves
        freq = random.uniform(0.008, 0.025)
        phase = random.uniform(0, 2 * math.pi)
        points = []
        for x in range(0, W + 1, 4):
            y = y_base + amplitude * math.sin(freq * x + phase) + amplitude * 0.4 * math.cos(freq * 1.7 * x + phase * 2)
            y = max(2, min(H - 2, y))
            points.append(f"{x},{y:.1f}")
        points_str = ' '.join(points)
        color = random.choice([pal['primary'], pal['accent'], pal['glow']])
        opacity = random.uniform(0.15, 0.45)
        dur = random.uniform(4, 10)
        parts.append(f'<polyline points="{points_str}" fill="none" stroke="{color}" stroke-width="{random.uniform(1.5,4.5):.1f}" opacity="{opacity:.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="{opacity:.2f};{opacity*2:.2f};{opacity:.2f}" dur="{dur:.1f}s" repeatCount="indefinite"/>')
        parts.append('</polyline>')
    # Star points scattered across the entire frame
    n_stars = random.randint(25, 45)
    for _ in range(n_stars):
        sx = random.uniform(10, W - 10)
        sy = random.uniform(4, H - 4)
        sr = random.uniform(0.5, 2.0)
        color = random.choice([pal['glow'], pal['primary']])
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{sr:.1f}" fill="{color}" opacity="{random.uniform(0.3,0.8):.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="0.2;0.9;0.2" dur="{random.uniform(2,6):.1f}s" begin="{random.uniform(0,3):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Bright proof anchor stars at three positions
    for cx in [W * 0.15, W * 0.5, W * 0.85]:
        cy = random.uniform(20, 50)
        anchor_r = min(5 + unblocks, 12) if cx == W * 0.5 else random.uniform(3, 6)
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{anchor_r}" fill="{pal["primary"]}" opacity="0.9" filter="url(#celebGlow)"/>')
    return '\n'.join(parts)


def style_crystal(target, unblocks, diff, pal):
    """Crystal lattice — multiple geometric crystals spread across the frame."""
    parts = []
    # 6-8 overlapping crystals so the lattice fills horizontally
    n_crystals = random.randint(6, 8)
    main_idx = n_crystals // 2
    for ci in range(n_crystals):
        cx = (ci + 0.5) * (W / n_crystals) + random.uniform(-20, 20)
        cy = CY + random.uniform(-12, 12)
        n_facets = random.randint(5, 9)
        is_main = (ci == main_idx)
        size_mult = 1.6 if is_main else random.uniform(0.9, 1.3)
        for layer in range(random.randint(3, 5)):
            r = (10 + layer * random.uniform(8, 14)) * size_mult
            opacity = 0.6 - layer * 0.10
            points = []
            for i in range(n_facets):
                angle = (i * 2 * math.pi / n_facets) + random.uniform(-0.1, 0.1) + layer * 0.3
                jitter_r = r + random.uniform(-3, 3)
                px = cx + jitter_r * math.cos(angle)
                py = cy + jitter_r * math.sin(angle) * 0.55
                px = max(2, min(W - 2, px))
                py = max(2, min(H - 2, py))
                points.append(f"{px:.1f},{py:.1f}")
            color = random.choice([pal['primary'], pal['accent'], pal['glow']])
            parts.append(f'<polygon points="{" ".join(points)}" fill="none" stroke="{color}" stroke-width="{random.uniform(0.6,1.6):.1f}" opacity="{opacity:.2f}">')
            dur = random.uniform(3, 8)
            parts.append(f'  <animate attributeName="opacity" values="0;{opacity:.2f}" dur="{dur:.1f}s" begin="{ci*0.15:.1f}s" fill="freeze"/>')
            parts.append('</polygon>')
            for pt in random.sample(points, min(4, len(points))):
                px_s, py_s = pt.split(',')
                parts.append(f'<line x1="{cx:.0f}" y1="{cy:.0f}" x2="{px_s}" y2="{py_s}" stroke="{color}" stroke-width="0.3" opacity="{opacity*0.5:.2f}"/>')
        # Core gem — biggest at the main crystal
        core_r = (min(4 + unblocks, 12) if is_main else random.uniform(3, 6))
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{core_r:.1f}" fill="{pal["primary"]}" opacity="0.85" filter="url(#celebGlow)"/>')
    # Connect adjacent crystals with thin lattice lines
    for ci in range(n_crystals - 1):
        x1 = (ci + 0.5) * (W / n_crystals)
        x2 = (ci + 1.5) * (W / n_crystals)
        parts.append(f'<line x1="{x1:.0f}" y1="{CY:.0f}" x2="{x2:.0f}" y2="{CY:.0f}" stroke="{pal["glow"]}" stroke-width="0.3" opacity="0.2" stroke-dasharray="2 4"/>')
    # Pollen-like sparkle field across the canvas
    for _ in range(random.randint(40, 80)):
        sx = random.uniform(5, W - 5)
        sy = random.uniform(3, H - 3)
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{random.uniform(0.3,1.2):.1f}" fill="{pal["glow"]}" opacity="{random.uniform(0.2,0.5):.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="0.1;0.5;0.1" dur="{random.uniform(2,5):.1f}s" begin="{random.uniform(0,3):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    return '\n'.join(parts)


def style_ripple(target, unblocks, diff, pal):
    """Ripple field — multiple impact points sending concentric rings across the canvas."""
    parts = []
    n_sources = random.randint(3, 5)
    sources = []
    for i in range(n_sources):
        cx = (i + 0.5) * (W / n_sources) + random.uniform(-50, 50)
        cy = random.uniform(10, H - 10)
        sources.append((cx, cy))
    for si, (cx, cy) in enumerate(sources):
        is_main = (si == n_sources // 2)
        n_rings = random.randint(6, 14)
        for i in range(n_rings):
            r_start = 2
            r_end = (25 + i * random.uniform(8, 16)) * (1.3 if is_main else 1.0)
            dur = random.uniform(2, 5)
            delay = i * random.uniform(0.2, 0.6)
            color = pal['primary'] if i % 2 == 0 else pal['accent']
            parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{r_start}" fill="none" stroke="{color}" stroke-width="{random.uniform(0.5,2):.1f}" opacity="0">')
            parts.append(f'  <animate attributeName="r" values="{r_start};{r_end:.0f}" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
            parts.append(f'  <animate attributeName="opacity" values="0.7;0" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
            parts.append('</circle>')
        # Impact dot
        dot_r = (min(5 + unblocks, 12) if is_main else random.uniform(2, 5))
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{dot_r:.1f}" fill="{pal["glow"]}" opacity="0.9" filter="url(#celebGlow)">')
        parts.append(f'  <animate attributeName="r" values="{dot_r:.1f};{dot_r+2:.1f};{dot_r:.1f}" dur="1.5s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    return '\n'.join(parts)


def style_constellation_birth(target, unblocks, diff, pal):
    """Constellation across the full sky — dense star field with bright new star center-stage."""
    parts = []
    # Dense star field across the entire frame
    stars = []
    n_stars = random.randint(40, 80)
    for _ in range(n_stars):
        sx = random.uniform(8, W - 8)
        sy = random.uniform(4, H - 4)
        sr = random.uniform(0.4, 1.8)
        stars.append((sx, sy))
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{sr:.1f}" fill="{pal["accent"]}" opacity="{random.uniform(0.25,0.6):.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="0.2;0.7;0.2" dur="{random.uniform(2,5):.1f}s" begin="{random.uniform(0,3):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # The new bright star — placed in the upper-right region for visual balance
    nx = random.uniform(W * 0.4, W * 0.85)
    ny = random.uniform(15, 55)
    new_r = min(5 + unblocks, 14)
    # Connection lines to nearest 6-10 neighbors
    nearest = sorted(stars, key=lambda s: math.hypot(s[0] - nx, s[1] - ny))[:max(6, unblocks + 4)]
    for sx, sy in nearest:
        dur = random.uniform(1, 3)
        parts.append(f'<line x1="{nx:.0f}" y1="{ny:.0f}" x2="{sx:.0f}" y2="{sy:.0f}" stroke="{pal["primary"]}" stroke-width="0.6" opacity="0" stroke-dasharray="3 2">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.55;0.4" dur="{dur:.1f}s" fill="freeze"/>')
        parts.append('</line>')
    # Secondary bright stars in other regions to balance
    for sec_x in [W * 0.15, W * 0.85 if nx < W * 0.6 else W * 0.15]:
        sec_y = random.uniform(20, 50)
        sec_r = random.uniform(3, 6)
        parts.append(f'<circle cx="{sec_x:.0f}" cy="{sec_y:.0f}" r="{sec_r:.1f}" fill="{pal["glow"]}" opacity="0.7" filter="url(#celebGlow)"/>')
    # The new star itself with halo
    parts.append(f'<circle cx="{nx:.0f}" cy="{ny:.0f}" r="0" fill="{pal["primary"]}" opacity="0.95" filter="url(#celebGlow)">')
    parts.append(f'  <animate attributeName="r" values="0;{new_r+5};{new_r}" dur="2s" fill="freeze"/>')
    parts.append('</circle>')
    parts.append(f'<circle cx="{nx:.0f}" cy="{ny:.0f}" r="0" fill="{pal["glow"]}" opacity="0.3">')
    parts.append(f'  <animate attributeName="r" values="0;{new_r+15};{new_r+10}" dur="2.5s" fill="freeze"/>')
    parts.append('</circle>')
    return '\n'.join(parts)


def style_firework(target, unblocks, diff, pal):
    """Firework barrage — five big burst patterns chained across the canvas."""
    parts = []
    n_bursts = 5
    centers = []
    for i in range(n_bursts):
        cx = (i + 0.5) * (W / n_bursts) + random.uniform(-30, 30)
        cy = random.uniform(15, 50)
        centers.append((cx, cy))
    main_idx = n_bursts // 2
    for ci, (cx, cy) in enumerate(centers):
        is_main = (ci == main_idx)
        n_arms = random.randint(16, 28) if is_main else random.randint(10, 18)
        burst_r = random.uniform(45, 75) if is_main else random.uniform(28, 50)
        for i in range(n_arms):
            angle = (i * 2 * math.pi / n_arms) + random.uniform(-0.15, 0.15)
            length = burst_r * random.uniform(0.7, 1.2)
            ex = max(3, min(W - 3, cx + length * math.cos(angle)))
            ey = max(3, min(H - 3, cy + length * math.sin(angle) * 0.55))
            color = random.choice([pal['primary'], pal['accent'], pal['glow']])
            mid_x = cx + length * 0.6 * math.cos(angle) + random.uniform(-3, 3)
            mid_y = cy + length * 0.6 * math.sin(angle) * 0.55 + random.uniform(-3, 3)
            dur = random.uniform(1.5, 3)
            delay = ci * 0.3 + random.uniform(0, 0.8)
            parts.append(f'<path d="M {cx:.0f},{cy:.0f} Q {mid_x:.0f},{mid_y:.0f} {ex:.0f},{ey:.0f}" fill="none" stroke="{color}" stroke-width="{random.uniform(0.6,1.8):.1f}" opacity="0">')
            parts.append(f'  <animate attributeName="opacity" values="0;0.9;0.1" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
            parts.append('</path>')
            parts.append(f'<circle cx="{ex:.0f}" cy="{ey:.0f}" r="{random.uniform(0.8,2.4):.1f}" fill="{color}" opacity="0">')
            parts.append(f'  <animate attributeName="opacity" values="0;0.95;0" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
            parts.append('</circle>')
        # Center flash
        core_r = (min(4 + unblocks, 12) if is_main else random.uniform(3, 6))
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{core_r:.1f}" fill="{pal["primary"]}" opacity="0.9" filter="url(#celebGlow)">')
        parts.append(f'  <animate attributeName="opacity" values="1;0.5;1" dur="1s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Falling sparks across the entire frame
    for _ in range(random.randint(40, 70)):
        sx = random.uniform(5, W - 5)
        sy = random.uniform(5, H - 5)
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{random.uniform(0.3,1.2):.1f}" fill="{pal["glow"]}" opacity="{random.uniform(0.3,0.7):.2f}">')
        parts.append(f'  <animate attributeName="cy" values="{sy:.0f};{min(H-2,sy+10):.0f}" dur="{random.uniform(2,4):.1f}s" repeatCount="indefinite"/>')
        parts.append(f'  <animate attributeName="opacity" values="0.7;0" dur="{random.uniform(2,4):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    return '\n'.join(parts)


def style_galaxy(target, unblocks, diff, pal):
    """Triple galaxy cluster — left + center + right galaxies fill the canvas with stars between."""
    parts = []
    galaxy_centers = [(W * 0.18, CY), (W * 0.5, CY), (W * 0.82, CY)]
    for gi, (cx, cy) in enumerate(galaxy_centers):
        is_main = (gi == 1)
        spiral_group = []
        n_arms_spiral = random.randint(3, 5) if is_main else random.randint(2, 3)
        size_mult = 1.2 if is_main else 0.85
        for arm in range(n_arms_spiral):
            arm_offset = arm * (2 * math.pi / n_arms_spiral)
            n_dots = random.randint(40, 70) if is_main else random.randint(20, 40)
            for i in range(n_dots):
                t = i / n_dots * 4 * math.pi
                r_h = (5 + t * random.uniform(4, 7)) * size_mult
                r_v = (3 + t * random.uniform(1.5, 2.5)) * size_mult
                angle = t + arm_offset
                px = cx + r_h * math.cos(angle) + random.uniform(-2, 2)
                py = cy + r_v * math.sin(angle) + random.uniform(-1, 1)
                if px < 2 or px > W - 2 or py < 2 or py > H - 2:
                    continue
                dot_r = random.uniform(0.5, 1.6)
                color = random.choice([pal['primary'], pal['accent'], pal['glow']])
                spiral_group.append(f'<circle cx="{px:.0f}" cy="{py:.0f}" r="{dot_r:.1f}" fill="{color}" opacity="{random.uniform(0.3,0.75):.2f}"/>')
        # Bright core for this galaxy
        core_r = min(5 + unblocks, 12) if is_main else random.uniform(3, 6)
        spiral_group.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{core_r:.1f}" fill="{pal["primary"]}" opacity="0.85" filter="url(#celebGlow)">')
        spiral_group.append(f'  <animate attributeName="r" values="{core_r:.1f};{core_r+2:.1f};{core_r:.1f}" dur="3s" repeatCount="indefinite"/>')
        spiral_group.append('</circle>')
        # Each galaxy rotates at its own rate
        dur = random.uniform(40, 90)
        direction = '' if gi % 2 == 0 else 'reverse'
        parts.append(f'<g style="transform-origin:{cx}px {cy}px; animation: celebSpin {dur:.0f}s linear infinite {direction}">')
        parts.extend(spiral_group)
        parts.append('</g>')
    # Dense intergalactic star field
    for _ in range(random.randint(80, 150)):
        sx = random.uniform(5, W - 5)
        sy = random.uniform(3, H - 3)
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{random.uniform(0.3,1.2):.1f}" fill="{pal["glow"]}" opacity="{random.uniform(0.2,0.55):.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="0.1;0.5;0.1" dur="{random.uniform(2,5):.1f}s" begin="{random.uniform(0,3):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    return '\n'.join(parts)


def style_lightning(target, unblocks, diff, pal):
    """Lightning storm — multiple bolts striking down across the entire canvas."""
    parts = []
    def branch(x, y, angle, length, depth, width):
        if depth <= 0 or length < 3:
            return
        ex = max(3, min(W - 3, x + length * math.cos(angle)))
        ey = max(3, min(H - 3, y + length * math.sin(angle)))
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
        delay = random.uniform(0, 1.5)
        parts.append(f'<path d="{path_d}" fill="none" stroke="{color}" stroke-width="{width:.1f}" opacity="0">')
        parts.append(f'  <animate attributeName="opacity" values="0;0.95;0.3;0.7;0.2" dur="{dur:.1f}s" begin="{delay:.1f}s" repeatCount="indefinite"/>')
        parts.append('</path>')
        # Branch children
        for _ in range(random.randint(1, 3)):
            child_angle = angle + random.uniform(-0.8, 0.8)
            child_length = length * random.uniform(0.4, 0.7)
            branch(ex, ey, child_angle, child_length, depth - 1, width * 0.6)
    # 5-8 main strikes spread across the width
    n_main = random.randint(5, 8)
    for i in range(n_main):
        start_x = (i + 0.5) * (W / n_main) + random.uniform(-30, 30)
        start_y = random.uniform(2, 8)
        angle = random.uniform(1.0, 2.1)  # downward
        length = random.uniform(35, 60)
        is_main = (i == n_main // 2)
        width = random.uniform(1.5, 3) if is_main else random.uniform(0.8, 1.8)
        branch(start_x, start_y, angle, length, random.randint(2, 4), width)
        # Source point at top
        src_r = (min(3 + unblocks, 8) if is_main else random.uniform(1.5, 3))
        parts.append(f'<circle cx="{start_x:.0f}" cy="{start_y:.0f}" r="{src_r:.1f}" fill="{pal["primary"]}" opacity="0.9" filter="url(#celebGlow)"/>')
    # Ground glow at bottom
    for _ in range(random.randint(15, 25)):
        gx = random.uniform(10, W - 10)
        gy = random.uniform(60, 68)
        parts.append(f'<circle cx="{gx:.0f}" cy="{gy:.0f}" r="{random.uniform(0.5,1.8):.1f}" fill="{pal["accent"]}" opacity="{random.uniform(0.2,0.5):.2f}">')
        parts.append(f'  <animate attributeName="opacity" values="0.1;0.6;0.1" dur="{random.uniform(2,4):.1f}s" begin="{random.uniform(0,2):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    return '\n'.join(parts)


def style_bloom(target, unblocks, diff, pal):
    """Garden of blooms — multiple flowers across the frame with petals fanning out."""
    parts = []
    n_blooms = random.randint(4, 6)
    for bi in range(n_blooms):
        cx = (bi + 0.5) * (W / n_blooms) + random.uniform(-30, 30)
        cy = CY + random.uniform(-15, 15)
        is_main = (bi == n_blooms // 2)
        n_petals = random.randint(6, 14) if is_main else random.randint(5, 9)
        size_mult = 1.4 if is_main else random.uniform(0.7, 1.1)
        for i in range(n_petals):
            angle = i * 2 * math.pi / n_petals + random.uniform(-0.1, 0.1)
            petal_len = random.uniform(14, 28) * size_mult
            tip_x = cx + petal_len * math.cos(angle)
            tip_y = cy + petal_len * math.sin(angle) * 0.55  # vertically squished for the 70px height
            tip_x = max(3, min(W - 3, tip_x))
            tip_y = max(3, min(H - 3, tip_y))
            ctrl1_x = cx + petal_len * 0.5 * math.cos(angle - 0.3)
            ctrl1_y = cy + petal_len * 0.5 * math.sin(angle - 0.3) * 0.55
            ctrl2_x = cx + petal_len * 0.5 * math.cos(angle + 0.3)
            ctrl2_y = cy + petal_len * 0.5 * math.sin(angle + 0.3) * 0.55
            color = random.choice([pal['primary'], pal['accent'], pal['glow']])
            opacity = random.uniform(0.15, 0.45)
            parts.append(f'<path d="M {cx:.0f},{cy:.0f} Q {ctrl1_x:.0f},{ctrl1_y:.0f} {tip_x:.0f},{tip_y:.0f} Q {ctrl2_x:.0f},{ctrl2_y:.0f} {cx:.0f},{cy:.0f}" fill="{color}" opacity="{opacity:.2f}" stroke="{color}" stroke-width="0.5">')
            dur = random.uniform(3, 6)
            parts.append(f'  <animate attributeName="opacity" values="0;{opacity:.2f}" dur="{dur:.1f}s" begin="{bi*0.3:.1f}s" fill="freeze"/>')
            parts.append('</path>')
        # Center
        core_r = (min(3 + unblocks, 8) if is_main else random.uniform(2, 4))
        parts.append(f'<circle cx="{cx:.0f}" cy="{cy:.0f}" r="{core_r:.1f}" fill="{pal["primary"]}" opacity="0.9" filter="url(#celebGlow)"/>')
    # Floating pollen across the frame
    for _ in range(random.randint(20, 40)):
        px = random.uniform(10, W - 10)
        py = random.uniform(5, H - 5)
        parts.append(f'<circle cx="{px:.0f}" cy="{py:.0f}" r="{random.uniform(0.3,1.2):.1f}" fill="{pal["glow"]}" opacity="{random.uniform(0.3,0.7):.2f}">')
        parts.append(f'  <animate attributeName="cy" values="{py:.0f};{py-3:.0f};{py:.0f}" dur="{random.uniform(3,6):.1f}s" begin="{random.uniform(0,3):.1f}s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    return '\n'.join(parts)


def style_interference(target, unblocks, diff, pal):
    """Wave interference — many sources spread across the canvas, big concentric ring patterns."""
    parts = []
    n_sources = random.randint(4, 7)
    sources = []
    for i in range(n_sources):
        sx = (i + 0.5) * (W / n_sources) + random.uniform(-40, 40)
        sy = random.uniform(8, H - 8)
        sources.append((sx, sy))
    for si, (sx, sy) in enumerate(sources):
        is_main = (si == n_sources // 2)
        n_rings = random.randint(5, 10)
        color = random.choice([pal['primary'], pal['accent']])
        for i in range(n_rings):
            r = (6 + i * random.uniform(6, 12)) * (1.3 if is_main else 1.0)
            parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{r:.0f}" fill="none" stroke="{color}" stroke-width="0.6" opacity="{random.uniform(0.1,0.35):.2f}">')
            dur = random.uniform(3, 7)
            parts.append(f'  <animate attributeName="r" values="{r:.0f};{r+10:.0f};{r:.0f}" dur="{dur:.1f}s" repeatCount="indefinite"/>')
            parts.append('</circle>')
        # Source dot
        src_r = (min(4 + unblocks, 10) if is_main else random.uniform(1.5, 3.5))
        parts.append(f'<circle cx="{sx:.0f}" cy="{sy:.0f}" r="{src_r:.1f}" fill="{pal["glow"]}" opacity="0.85" filter="url(#celebGlow)">')
        parts.append(f'  <animate attributeName="opacity" values="0.5;1;0.5" dur="2s" repeatCount="indefinite"/>')
        parts.append('</circle>')
    # Connection beams between adjacent sources to suggest coupling
    for i in range(len(sources) - 1):
        x1, y1 = sources[i]
        x2, y2 = sources[i + 1]
        parts.append(f'<line x1="{x1:.0f}" y1="{y1:.0f}" x2="{x2:.0f}" y2="{y2:.0f}" stroke="{pal["glow"]}" stroke-width="0.3" opacity="0.2" stroke-dasharray="2 4"/>')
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
    display_name = target if len(target) <= 50 else target[:47] + '...'

    # Compact text card at the bottom-left so the art owns the full frame.
    # The card is ~280px wide; the remaining 620px on the right is pure art.
    svg = f'''<svg viewBox="0 0 {W} {H}" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <filter id="celebGlow"><feGaussianBlur stdDeviation="2" result="b"/><feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
    <linearGradient id="celebTextFade" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="{pal['bg']}" stop-opacity="0.85"/>
      <stop offset="0.7" stop-color="{pal['bg']}" stop-opacity="0.5"/>
      <stop offset="1" stop-color="{pal['bg']}" stop-opacity="0"/>
    </linearGradient>
    <linearGradient id="celebMsgFade" x1="0" y1="0" x2="1" y2="0">
      <stop offset="0" stop-color="{pal['bg']}" stop-opacity="0"/>
      <stop offset="0.4" stop-color="{pal['bg']}" stop-opacity="0.5"/>
      <stop offset="1" stop-color="{pal['bg']}" stop-opacity="0.85"/>
    </linearGradient>
    <style>
      @keyframes celebSpin {{ from {{ transform: rotate(0deg); }} to {{ transform: rotate(360deg); }} }}
    </style>
  </defs>
  <rect width="{W}" height="{H}" fill="{pal['bg']}" rx="4"/>

  <!-- Art ({style_name}) — fills the entire {W}x{H} canvas -->
  {art}

  <!-- Text overlay: subtle gradient backdrops keep labels legible without blocking the art -->
  <rect x="0" y="0" width="320" height="{H}" fill="url(#celebTextFade)"/>
  <text x="12" y="16" fill="{pal['primary']}" font-size="11" font-family="monospace" font-weight="bold" letter-spacing="1.5" opacity="0.95">PROVED</text>
  <text x="12" y="34" fill="{pal['text']}" font-size="10" font-family="monospace" opacity="0.92">{display_name}</text>
  <text x="12" y="52" fill="{pal['accent']}" font-size="8" font-family="monospace" opacity="0.78">{diff_label} · unblocks {unblock_count} {'sorry' if unblock_count == 1 else 'sorrys'}</text>

  <rect x="{W-280}" y="0" width="280" height="{H}" fill="url(#celebMsgFade)"/>
  <text x="{W-12}" y="40" fill="{pal['glow']}" font-size="10" font-family="monospace" opacity="0.7" font-style="italic" text-anchor="end">{message}</text>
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
