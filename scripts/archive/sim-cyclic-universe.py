#!/usr/bin/env python3
"""sim-cyclic-universe.py

Independent numerical reproduction of Figure 1/2 of

    S. M. Carroll, A. Diachenko & A. Dulani,
    "Toward a Phenomenologically Acceptable Quantum Cyclic Universe",
    arXiv:2605.30405v1 (2026).

The paper describes a finite-dimensional Hilbert-space quantum cosmology that
is *exactly* periodic (not merely Poincare-recurrent), and that avoids the
Boltzmann-Brain (BB) problem, provided the energy eigenvalues are
*commensurable* — all integer multiples of a single fiducial scale omega_*.

Physics modelled here
---------------------
  * State:           |psi(t)> = sum_k a_k e^{-i E_k t} |k>          (energy basis)
  * Commensurability E_k = n_k * omega_*,  n_k in Z  =>  exact period T_* = 2*pi/omega_*
  * Macrostates:     a partition of the D-dim Hilbert space into coarse-grained
                     subspaces of dimension d_a, with projectors Pi_a.
  * Quantum Boltzmann entropy:
                     S_QB(t) = sum_a p_a(t) * log(d_a),   p_a(t) = ||Pi_a psi(t)||^2
  * Quantum Past Hypothesis: psi(0) lives in the 1-dimensional macrostate,
                     so p_1(0)=1 and S_QB(0)=0 (the "bang/crunch" of lowest entropy).

Because every E_k is an integer multiple of omega_* (= 1 here), e^{-i E_k T_*}
= 1 for T_* = 2*pi, so the evolution returns *exactly* to psi(0): S_QB(t)
dips back to ~0 once per cycle — one enormous low-entropy excursion per period,
the geometric heart of the cyclic cosmology.

This script is self-contained: it depends only on numpy and the standard
library. It writes the sampled curve to scripts/.cyclic-universe-sim.json and
hand-rolls an SVG (no matplotlib) to
Papers/quantum-cyclic-universe/figures/fig2-entropy-excursion.svg in the
PhysProof companion-paper house style.
"""

import json
import math
import os

import numpy as np

# --------------------------------------------------------------------------
# Paths
# --------------------------------------------------------------------------
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(HERE)
JSON_OUT = os.path.join(HERE, ".cyclic-universe-sim.json")
SVG_OUT = os.path.join(
    REPO, "Papers", "quantum-cyclic-universe", "figures", "fig2-entropy-excursion.svg"
)

# --------------------------------------------------------------------------
# Simulation parameters (match the paper's Fig. 1 caption)
# --------------------------------------------------------------------------
SEED = 20260603
OMEGA_STAR = 1.0                  # fiducial energy scale; integer spectrum => T_* = 2*pi
DIMS = [1, 10, 100]               # three macrostate dimensions
D = sum(DIMS)                     # 111
N_MIN, N_MAX = 1, 1000            # integer quantum numbers n_k in [1, 1000]
T_REC = 2.0 * math.pi / OMEGA_STAR  # exact recurrence period
T_LO, T_HI = -0.4 * T_REC, 2.4 * T_REC  # ~3 cycles
N_SAMPLES = 4000


def haar_unitary(n, rng):
    """Draw an n x n Haar-random unitary.

    Standard recipe (Mezzadri 2007): take a complex standard-normal matrix Z,
    QR-decompose Z = Q R, then fix the column phases by Q * diag(R)/|diag(R)|
    so the result is genuinely uniform on U(n) (otherwise QR's sign convention
    biases the measure).
    """
    z = (rng.standard_normal((n, n)) + 1j * rng.standard_normal((n, n))) / math.sqrt(2.0)
    q, r = np.linalg.qr(z)
    diag = np.diagonal(r)
    ph = diag / np.abs(diag)
    return q * ph  # broadcasts over columns


def build_model(rng):
    """Construct the commensurable spectrum, Haar macrostate projectors,
    and the Quantum-Past-Hypothesis initial state."""
    # Commensurable spectrum: E_k = n_k * omega_*, n_k integer in [N_MIN, N_MAX].
    n_k = rng.integers(N_MIN, N_MAX + 1, size=D)        # integers => exact periodicity
    E = n_k.astype(float) * OMEGA_STAR

    # Haar-random unitary w.r.t. the energy eigenbasis. Macrostate a is spanned
    # by a contiguous block of columns of U.
    U = haar_unitary(D, rng)

    blocks = []
    start = 0
    for d in DIMS:
        blocks.append((start, start + d))
        start += d

    projectors = []
    for (lo, hi) in blocks:
        cols = U[:, lo:hi]                 # D x d_a
        projectors.append(cols @ cols.conj().T)

    # Quantum Past Hypothesis: psi(0) = the single column spanning the
    # 1-dimensional macrostate => p_1(0) = 1, S_QB(0) = 0.
    psi0 = U[:, 0].copy()                  # the d=1 block is column 0
    psi0 = psi0 / np.linalg.norm(psi0)

    return E, projectors, psi0, n_k


def s_qb_series(E, projectors, psi0, dims, t_grid):
    """Compute S_QB(t) and per-macrostate p_a(t) over the time grid."""
    log_d = np.array([math.log(d) for d in dims])       # log d_1 = log 1 = 0
    n_a = len(dims)
    nt = len(t_grid)

    S = np.empty(nt)
    P = np.empty((nt, n_a))
    for i, t in enumerate(t_grid):
        phase = np.exp(-1j * E * t)
        psi_t = psi0 * phase                            # |psi(t)>
        p = np.empty(n_a)
        for a in range(n_a):
            v = projectors[a] @ psi_t
            p[a] = float(np.real(np.vdot(v, v)))        # ||Pi_a psi||^2
        P[i] = p
        S[i] = float(np.dot(p, log_d))
    return S, P


def main():
    rng = np.random.default_rng(SEED)
    E, projectors, psi0, n_k = build_model(rng)

    # Uniform sampling grid. The low-entropy excursions at integer cycles are
    # razor-sharp, so we *also* splice in the exact recurrence times t = m*T_rec
    # (and points immediately around them) to guarantee the rendered curve and
    # the diagnostics resolve the dips to ~0 rather than skipping over them.
    t_uniform = np.linspace(T_LO, T_HI, N_SAMPLES)
    cycle_lo = math.ceil(T_LO / T_REC)
    cycle_hi = math.floor(T_HI / T_REC)
    eps = T_REC * 1e-4
    t_exact = []
    for mcyc in range(cycle_lo, cycle_hi + 1):
        tc = mcyc * T_REC
        t_exact.extend([tc - eps, tc, tc + eps])
    t_grid = np.unique(np.concatenate([t_uniform, np.array(t_exact)]))
    t_grid = t_grid[(t_grid >= T_LO) & (t_grid <= T_HI)]
    S, P = s_qb_series(E, projectors, psi0, DIMS, t_grid)

    # Equilibrium reference lines and the time-average of S_QB.
    log100 = math.log(100.0)   # 4.60517...
    log10 = math.log(10.0)     # 2.30259...
    s_avg = float(np.mean(S))
    s_max = float(np.max(S))
    s_min = float(np.min(S))

    # Sanity: probabilities sum to 1 (psi stays normalized under unitary flow).
    prob_sum_err = float(np.max(np.abs(P.sum(axis=1) - 1.0)))
    # Sanity: S_QB(0) == 0 (Quantum Past Hypothesis) and S returns to ~0 at
    # t = T_REC (exact recurrence). Evaluate at the *exact* times — the dips are
    # razor-sharp so nearest-grid-sample readouts overstate them.
    S_t0 = float(s_qb_series(E, projectors, psi0, DIMS, [0.0])[0][0])
    S_T1 = float(s_qb_series(E, projectors, psi0, DIMS, [T_REC])[0][0])

    # ----------------------------------------------------------------------
    # (a) Reproducibility JSON
    # ----------------------------------------------------------------------
    data = {
        "paper": "Carroll, Diachenko & Dulani, arXiv:2605.30405v1 (2026)",
        "figure": "Fig. 1/2 — quantum Boltzmann entropy excursion",
        "seed": SEED,
        "params": {
            "D": D,
            "dims": DIMS,
            "omega_star": OMEGA_STAR,
            "n_range": [N_MIN, N_MAX],
            "T_rec": T_REC,
            "t_range": [T_LO, T_HI],
            "n_samples": N_SAMPLES,
        },
        "references": {"log100": log100, "log10": log10, "S_QB_time_avg": s_avg},
        "summary": {
            "S_QB_max": s_max,
            "S_QB_min": s_min,
            "S_QB_time_avg": s_avg,
            "S_QB_at_t0": S_t0,
            "S_QB_at_T_rec": S_T1,
            "prob_sum_max_error": prob_sum_err,
        },
        # store as t/T_rec for plotting convenience
        "t_over_Trec": (t_grid / T_REC).tolist(),
        "S_QB": S.tolist(),
    }
    with open(JSON_OUT, "w") as f:
        json.dump(data, f)

    # ----------------------------------------------------------------------
    # (b) Hand-rolled SVG (no matplotlib)
    # ----------------------------------------------------------------------
    svg = render_svg(t_grid / T_REC, S, log100, log10, s_avg, s_max)
    os.makedirs(os.path.dirname(SVG_OUT), exist_ok=True)
    with open(SVG_OUT, "w") as f:
        f.write(svg)

    print(f"S_QB time-average : {s_avg:.6f}")
    print(f"S_QB max          : {s_max:.6f}")
    print(f"S_QB min          : {s_min:.6f}")
    print(f"S_QB(t=0)         : {S_t0:.6e}  (Quantum Past Hypothesis: ~0)")
    print(f"S_QB(t=T_rec)     : {S_T1:.6e}  (exact recurrence: ~0)")
    print(f"max |sum_a p_a -1|: {prob_sum_err:.3e}  (unitarity check)")
    print(f"log(100)          : {log100:.6f}")
    print(f"log(10)           : {log10:.6f}")
    print(f"JSON written      : {JSON_OUT}")
    print(f"SVG written       : {SVG_OUT}")


# --------------------------------------------------------------------------
# SVG rendering — PhysProof companion-paper house style
# --------------------------------------------------------------------------
# palette
BG = "#fbf9f3"
PANEL_EDGE = "#f2efe4"
PANEL_FILL = "#fefdf8"
INK = "#1a1a1a"
INK_SOFT = "#3a3a3a"
INK_DIM = "#6a6a6a"
HAIRLINE = "#c8c0aa"
GOLD = "#8b6914"
GREEN = "#1f6e43"
RED = "#b23a2b"
AMBER = "#b5860b"
SERIF = "'Crimson Pro','EB Garamond',Georgia,serif"
MONO = "'JetBrains Mono',monospace"


def render_svg(x, S, log100, log10, s_avg, s_max):
    W, H = 900, 460
    # plot frame
    PL, PR, PT, PB = 78, 40, 96, 70   # left/right/top/bottom margins
    px0, px1 = PL, W - PR
    py0, py1 = PT, H - PB             # py0 = top, py1 = bottom

    x_lo, x_hi = float(x[0]), float(x[-1])
    y_lo, y_hi = 0.0, max(log100 * 1.06, float(s_max) * 1.06)

    def sx(t):
        return px0 + (t - x_lo) / (x_hi - x_lo) * (px1 - px0)

    def sy(v):
        return py1 - (v - y_lo) / (y_hi - y_lo) * (py1 - py0)

    # curve polyline (downsample slightly for SVG size; keep shape crisp)
    step = max(1, len(x) // 1400)
    pts = []
    for i in range(0, len(x), step):
        pts.append(f"{sx(float(x[i])):.2f},{sy(float(S[i])):.2f}")
    if (len(x) - 1) % step != 0:  # ensure last point present
        pts.append(f"{sx(float(x[-1])):.2f},{sy(float(S[-1])):.2f}")
    curve = " ".join(pts)

    # x ticks at integer cycles within range
    xticks = []
    t = math.ceil(x_lo)
    while t <= math.floor(x_hi) + 1e-9:
        xticks.append(t)
        t += 1
    # also mark 0 explicitly if not present
    if 0 not in xticks and x_lo <= 0 <= x_hi:
        xticks.append(0)
    xticks = sorted(set(xticks))

    # y ticks
    yticks = [0.0, 1.0, 2.0, log10, 3.0, 4.0, log100]

    parts = []
    parts.append('<?xml version="1.0" encoding="UTF-8"?>')
    parts.append(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
        f'font-family="{SERIF}">'
    )
    # defs: arrow markers + soft drop for crunch markers
    parts.append("<defs>")
    parts.append(
        f'<marker id="arr" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="7" '
        f'markerHeight="7" orient="auto-start-reverse">'
        f'<path d="M0,0 L10,5 L0,10 z" fill="{INK}"/></marker>'
    )
    parts.append("</defs>")
    # style block
    parts.append(
        "<style>"
        f".ttl{{font-weight:600;font-size:18px;fill:{INK};}}"
        f".sub{{font-size:12px;fill:{INK_SOFT};font-style:italic;}}"
        f".axl{{font-size:12px;fill:{INK_SOFT};}}"
        f".tk{{font-size:10px;fill:{INK_DIM};font-family:{MONO};}}"
        f".lg{{font-size:11px;fill:{INK_SOFT};}}"
        f".cap{{font-size:11px;fill:{INK_DIM};font-style:italic;}}"
        f".mono{{font-family:{MONO};font-size:10px;fill:{INK_DIM};}}"
        "</style>"
    )

    # full-bleed background
    parts.append(f'<rect width="{W}" height="{H}" fill="{BG}"/>')

    # title + subtitle
    parts.append(
        f'<text x="{W/2:.0f}" y="34" text-anchor="middle" class="ttl">'
        "Quantum Boltzmann entropy over three recurrence periods</text>"
    )
    parts.append(
        f'<text x="{W/2:.0f}" y="54" text-anchor="middle" class="sub">'
        "D=111, macrostates d=1,10,100; integer energies in [1,1000] "
        "&#8212; independent PhysProof reproduction</text>"
    )

    # panel fill behind plot
    parts.append(
        f'<rect x="{px0:.0f}" y="{py0:.0f}" width="{px1-px0:.0f}" '
        f'height="{py1-py0:.0f}" fill="{PANEL_FILL}" stroke="{PANEL_EDGE}" '
        'stroke-width="1"/>'
    )

    # gridlines at integer cycles (faint), drawn first
    for tk in xticks:
        gx = sx(tk)
        parts.append(
            f'<line x1="{gx:.2f}" y1="{py0:.2f}" x2="{gx:.2f}" y2="{py1:.2f}" '
            f'stroke="{HAIRLINE}" stroke-width="0.5" stroke-opacity="0.5"/>'
        )

    # reference lines (dashed)
    def refline(v, color, dash, label, lab_dx=0):
        yy = sy(v)
        parts.append(
            f'<line x1="{px0:.2f}" y1="{yy:.2f}" x2="{px1:.2f}" y2="{yy:.2f}" '
            f'stroke="{color}" stroke-width="1.1" stroke-dasharray="{dash}"/>'
        )

    # equilibrium line log(100): dashed gold
    refline(log100, GOLD, "6 4", "log 100")
    # secondary equilibrium log(10): dashed amber, lighter
    refline(log10, AMBER, "4 4", "log 10")
    # time-average: dashed green
    refline(s_avg, GREEN, "2 3", "time avg")

    # the S_QB curve (thin ink polyline)
    parts.append(
        f'<polyline points="{curve}" fill="none" stroke="{INK}" '
        'stroke-width="1.2" stroke-linejoin="round" stroke-linecap="round"/>'
    )

    # mark the low-entropy excursions (bounces) at integer cycles inside [0, ...]
    for tk in xticks:
        if tk < 0:
            continue
        bx, by = sx(tk), sy(0.0)
        parts.append(
            f'<circle cx="{bx:.2f}" cy="{by:.2f}" r="2.4" fill="{RED}" '
            f'stroke="{BG}" stroke-width="0.8"/>'
        )

    # axes (drawn over panel)
    parts.append(
        f'<line x1="{px0:.2f}" y1="{py1:.2f}" x2="{px1:.2f}" y2="{py1:.2f}" '
        f'stroke="{INK}" stroke-width="1.3"/>'
    )
    parts.append(
        f'<line x1="{px0:.2f}" y1="{py0:.2f}" x2="{px0:.2f}" y2="{py1:.2f}" '
        f'stroke="{INK}" stroke-width="1.3"/>'
    )

    # x ticks + labels
    for tk in xticks:
        gx = sx(tk)
        parts.append(
            f'<line x1="{gx:.2f}" y1="{py1:.2f}" x2="{gx:.2f}" y2="{py1+5:.2f}" '
            f'stroke="{INK}" stroke-width="1"/>'
        )
        parts.append(
            f'<text x="{gx:.2f}" y="{py1+18:.2f}" text-anchor="middle" '
            f'class="tk">{tk}</text>'
        )
    parts.append(
        f'<text x="{(px0+px1)/2:.0f}" y="{H-22:.0f}" text-anchor="middle" '
        'class="axl">t / T_* &#160;&#160;(T_* = 2&#960;/&#969;_*, exact period)</text>'
    )

    # y ticks + labels
    ylabels = {
        0.0: "0",
        1.0: "1",
        2.0: "2",
        round(log10, 5): "log 10",
        3.0: "3",
        4.0: "4",
        round(log100, 5): "log 100",
    }
    seen_y = []
    for v in yticks:
        yy = sy(v)
        # avoid label collisions
        if any(abs(yy - s) < 9 for s in seen_y):
            continue
        seen_y.append(yy)
        parts.append(
            f'<line x1="{px0-5:.2f}" y1="{yy:.2f}" x2="{px0:.2f}" y2="{yy:.2f}" '
            f'stroke="{INK}" stroke-width="1"/>'
        )
        lab = ylabels.get(round(v, 5), f"{v:.2f}")
        parts.append(
            f'<text x="{px0-9:.2f}" y="{yy+3.5:.2f}" text-anchor="end" '
            f'class="tk">{lab}</text>'
        )
    # y axis title (rotated)
    yc = (py0 + py1) / 2
    parts.append(
        f'<text x="22" y="{yc:.0f}" text-anchor="middle" class="axl" '
        f'transform="rotate(-90 22 {yc:.0f})">S_QB(t) = &#931;_a p_a log d_a</text>'
    )

    # legend (mid-right inside panel, clear of the near-equilibrium curve)
    lx = px1 - 188
    ly = py0 + 118
    parts.append(
        f'<rect x="{lx-10:.0f}" y="{ly-13:.0f}" width="186" height="70" '
        f'rx="3" fill="{BG}" stroke="{PANEL_EDGE}" stroke-width="1" '
        'fill-opacity="0.92"/>'
    )

    def leg(dy, color, dash, text, swatch="line"):
        yy = ly + dy
        if swatch == "line":
            parts.append(
                f'<line x1="{lx:.0f}" y1="{yy:.0f}" x2="{lx+26:.0f}" y2="{yy:.0f}" '
                f'stroke="{color}" stroke-width="1.4" stroke-dasharray="{dash}"/>'
            )
        elif swatch == "curve":
            parts.append(
                f'<line x1="{lx:.0f}" y1="{yy:.0f}" x2="{lx+26:.0f}" y2="{yy:.0f}" '
                f'stroke="{color}" stroke-width="1.4"/>'
            )
        elif swatch == "dot":
            parts.append(
                f'<circle cx="{lx+13:.0f}" cy="{yy:.0f}" r="2.4" fill="{color}"/>'
            )
        parts.append(
            f'<text x="{lx+34:.0f}" y="{yy+3.5:.0f}" class="lg">{text}</text>'
        )

    leg(0, INK, "0", "S_QB(t)", swatch="curve")
    leg(16, GOLD, "6 4", f"log 100 = {log100:.3f}")
    leg(32, AMBER, "4 4", f"log 10 = {log10:.3f}")
    leg(48, GREEN, "2 3", f"time avg = {s_avg:.3f}")

    # annotation: the bounce / crunch
    bx = sx(1.0)
    parts.append(
        f'<text x="{bx+6:.0f}" y="{py1-8:.0f}" class="cap" fill="{RED}">'
        "bounce: S_QB &#8594; 0</text>"
    )

    # caption
    parts.append(
        f'<text x="{W/2:.0f}" y="{H-6:.0f}" text-anchor="middle" class="cap">'
        "Commensurable spectrum E_k = n_k&#969;_* makes exp(&#8722;i E_k T_*) = 1 "
        "for every k: one exact low-entropy excursion per cycle "
        "(no Boltzmann brains).</text>"
    )

    parts.append("</svg>")
    return "\n".join(parts)


if __name__ == "__main__":
    main()
