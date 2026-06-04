#!/usr/bin/env python3
"""sim-commensurability-density.py

Numerical evidential validation for the just-proved Lean theorem

    commensurable_dense :
        for ANY spectrum E and tolerance eps > 0, rounding each E_k to the
        nearest integer multiple of omega := eps gives a commensurable
        spectrum E' with  |E_k - E'_k| <= eps/2.

Context
-------
We formalized the Carroll-Diachenko-Dulani quantum cyclic universe

    S. M. Carroll, A. Diachenko & A. Dulani,
    "Toward a Phenomenologically Acceptable Quantum Cyclic Universe",
    arXiv:2605.30405 (2026).

Their exact-periodicity mechanism needs a *commensurable* spectrum: every
energy E_k an integer multiple of one fiducial scale omega, so that
exp(-i E_k T_*) = 1 simultaneously for all k at T_* = 2*pi/omega and the state
returns *exactly* to psi(0).

A generic (incommensurable, irrational-ratio) spectrum is only quasi-periodic:
the orbit fills a torus and never returns exactly. The point of `commensurable_dense`
-- and of this figure -- is that commensurability is *dense*: for any generic
spectrum there is a commensurable one within eps/2 of it. That nearby
commensurable spectrum IS exactly periodic and tracks the true evolution closely
over a bounded horizon. So the "fine-tuning" of commensurability is an artifact
of demanding EXACT equality; an arbitrarily small perturbation buys exact
periodicity.

This script is self-contained (numpy + stdlib only). It writes the sampled data
to scripts/.cyclic-density-sim.json and hand-rolls a cream-theme SVG (no
matplotlib) to
Papers/quantum-cyclic-universe/figures/fig5-density-approximation.svg
in the PhysProof companion-paper house style.

Three evidential numbers are computed and printed:
  (1) max_k |E_k - E'_k|  -- the density bound, must be <= eps/2 = 0.25;
  (2) recurrence residual ||psi(T_*) - psi(0)||  for TRUE (nonzero -- only an
      approximate return) vs APPROX (~1e-15 -- exact return);
  (3) max_t |S_QB(t) - S_QB'(t)| over a BOUNDED HORIZON (small -- the
      commensurable approximation tracks the generic truth as long as the
      accumulated phase drift |E_k - E'_k| t stays small).

Bounded-horizon caveat (honest physics)
---------------------------------------
The relative phase between the true and approximate evolutions of mode k is
(E_k - E'_k) t, bounded by (eps/2) t. Over a horizon T_h this is at most
(eps/2) T_h radians. For T_h = T_*/4 = pi/omega this is (eps/2)(pi/omega) =
pi/4 radians, so the two curves track to within a small entropy difference.
By the end of a *full* period the drift reaches ~pi and the curves decorrelate
-- exact recurrence is bought everywhere, but close *pointwise* tracking is a
bounded-horizon statement. The figure plots the full range so this honest
limitation is visible; the headline tracking number is reported on the
bounded horizon where it is the quantity of interest.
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
JSON_OUT = os.path.join(HERE, ".cyclic-density-sim.json")
SVG_OUT = os.path.join(
    REPO, "Papers", "quantum-cyclic-universe", "figures",
    "fig5-density-approximation.svg",
)

# --------------------------------------------------------------------------
# Simulation parameters
# --------------------------------------------------------------------------
SEED = 20260603
DIMS = [1, 9, 50]                 # three macrostate dimensions
D = sum(DIMS)                     # 60
E_SCALE = 100.0                   # generic spectrum E_k = 100 * Uniform(0,1)
OMEGA = 0.5                       # = eps; fiducial scale for the approximation
EPS = OMEGA                       # tolerance; density bound is eps/2 = 0.25
T_STAR = 2.0 * math.pi / OMEGA    # exact period of the APPROX spectrum = 4*pi
T_LO, T_HI = 0.0, 2.5 * T_STAR    # sample a few cycles
N_SAMPLES = 4000


def haar_unitary(n, rng):
    """Draw an n x n Haar-random unitary (Mezzadri 2007).

    Complex standard-normal matrix Z; QR-decompose Z = Q R; fix the column
    phases by Q * diag(R)/|diag(R)| so the result is uniform on U(n)
    (QR's sign convention otherwise biases the measure).
    """
    z = (rng.standard_normal((n, n)) + 1j * rng.standard_normal((n, n))) / math.sqrt(2.0)
    q, r = np.linalg.qr(z)
    diag = np.diagonal(r)
    ph = diag / np.abs(diag)
    return q * ph  # broadcasts over columns


def build_model(rng):
    """Construct the generic spectrum, its commensurable approximation,
    Haar macrostate projectors, and the Quantum-Past-Hypothesis state."""
    # TRUE spectrum: generic, incommensurable (irrational ratios w.p. 1).
    u = rng.random(D)                       # i.i.d. Uniform(0,1)
    E = E_SCALE * u

    # APPROX spectrum: the construction from `commensurable_dense`.
    # E'_k = round(E_k / omega) * omega is an integer multiple of omega,
    # hence commensurable; the rounding error is at most omega/2 = eps/2.
    E_approx = np.round(E / OMEGA) * OMEGA

    # Haar-random unitary w.r.t. the energy eigenbasis; macrostate a is spanned
    # by a contiguous block of columns of U.
    U = haar_unitary(D, rng)

    blocks = []
    start = 0
    for d in DIMS:
        blocks.append((start, start + d))
        start += d

    projectors = []
    for (lo, hi) in blocks:
        cols = U[:, lo:hi]                  # D x d_a
        projectors.append(cols @ cols.conj().T)

    # Quantum Past Hypothesis: psi(0) = the single column spanning the
    # 1-dimensional macrostate => p_1(0) = 1, S_QB(0) = 0.
    psi0 = U[:, 0].copy()                   # the d=1 block is column 0
    psi0 = psi0 / np.linalg.norm(psi0)

    return E, E_approx, projectors, psi0


def s_qb_series(E, projectors, psi0, dims, t_grid):
    """Compute S_QB(t) = sum_a p_a(t) log d_a over the time grid,
    with p_a(t) = ||Pi_a psi(t)||^2 and psi(t)_k = psi0_k * exp(-i E_k t)."""
    log_d = np.array([math.log(d) for d in dims])   # log d_1 = log 1 = 0
    n_a = len(dims)
    nt = len(t_grid)

    S = np.empty(nt)
    for i, t in enumerate(t_grid):
        psi_t = psi0 * np.exp(-1j * E * t)          # |psi(t)>
        p = np.empty(n_a)
        for a in range(n_a):
            v = projectors[a] @ psi_t
            p[a] = float(np.real(np.vdot(v, v)))    # ||Pi_a psi||^2
        S[i] = float(np.dot(p, log_d))
    return S


def psi_at(E, psi0, t):
    return psi0 * np.exp(-1j * E * t)


def main():
    rng = np.random.default_rng(SEED)
    E, E_approx, projectors, psi0 = build_model(rng)

    # ----------------------------------------------------------------------
    # Evidential number (1): the density bound from `commensurable_dense`.
    # ----------------------------------------------------------------------
    max_approx_err = float(np.max(np.abs(E - E_approx)))
    bound = EPS / 2.0
    assert max_approx_err <= bound + 1e-12, (
        f"density bound violated: {max_approx_err} > {bound}")

    # ----------------------------------------------------------------------
    # Evidential number (2): recurrence residual ||psi(T_*) - psi(0)||.
    #   APPROX returns exactly (every E'_k an integer multiple of omega, so
    #   exp(-i E'_k T_*) = exp(-i 2*pi n_k) = 1); TRUE returns only approximately.
    # ----------------------------------------------------------------------
    psi0n = psi0  # already normalized
    rec_true = float(np.linalg.norm(psi_at(E, psi0n, T_STAR) - psi0n))
    rec_approx = float(np.linalg.norm(psi_at(E_approx, psi0n, T_STAR) - psi0n))

    # ----------------------------------------------------------------------
    # Time grid (splice in exact recurrence times so the razor-sharp APPROX
    # dips at t/T_* = 0,1,2 resolve to ~0 rather than being skipped).
    # ----------------------------------------------------------------------
    t_uniform = np.linspace(T_LO, T_HI, N_SAMPLES)
    cyc_hi = math.floor(T_HI / T_STAR)
    deps = T_STAR * 1e-4
    t_exact = []
    for m in range(0, cyc_hi + 1):
        tc = m * T_STAR
        t_exact.extend([tc - deps, tc, tc + deps])
    t_grid = np.unique(np.concatenate([t_uniform, np.array(t_exact)]))
    t_grid = t_grid[(t_grid >= T_LO) & (t_grid <= T_HI)]

    S_true = s_qb_series(E, projectors, psi0, DIMS, t_grid)
    S_approx = s_qb_series(E_approx, projectors, psi0, DIMS, t_grid)

    # ----------------------------------------------------------------------
    # Evidential number (3): max tracking error over a BOUNDED HORIZON.
    #   The accumulated phase drift is (eps/2) t; over T_h = T_*/4 = pi/omega
    #   this is at most pi/4 rad, so the curves track to a small entropy
    #   difference. (Over a full period the drift reaches ~pi and they
    #   decorrelate -- the plot shows the full range so that is visible.)
    # ----------------------------------------------------------------------
    HORIZON_FRAC = 0.25
    T_HORIZON = HORIZON_FRAC * T_STAR
    within = t_grid <= T_HORIZON + 1e-9
    max_track_err = float(np.max(np.abs(S_true[within] - S_approx[within])))
    # also report the full-period tracking error for honest comparison
    first = t_grid <= T_STAR + 1e-9
    max_track_err_full_period = float(np.max(np.abs(S_true[first] - S_approx[first])))

    # Reference: equilibrium entropy and sanity values.
    log50 = math.log(50.0)
    log9 = math.log(9.0)
    S_true_t0 = float(s_qb_series(E, projectors, psi0, DIMS, [0.0])[0])

    # ----------------------------------------------------------------------
    # (a) Reproducibility JSON
    # ----------------------------------------------------------------------
    data = {
        "paper": "Carroll, Diachenko & Dulani, arXiv:2605.30405 (2026)",
        "theorem": "commensurable_dense (PhysProof, Lean)",
        "figure": "Fig. 5 -- commensurable spectra are dense (density approximation)",
        "seed": SEED,
        "params": {
            "D": D,
            "dims": DIMS,
            "E_scale": E_SCALE,
            "omega": OMEGA,
            "eps": EPS,
            "density_bound_eps_over_2": bound,
            "T_star": T_STAR,
            "t_range": [T_LO, T_HI],
            "n_samples": N_SAMPLES,
        },
        "evidence": {
            "max_approx_error": max_approx_err,
            "density_bound": bound,
            "density_bound_satisfied": bool(max_approx_err <= bound + 1e-12),
            "recurrence_residual_true": rec_true,
            "recurrence_residual_approx": rec_approx,
            "tracking_horizon_frac_of_Tstar": HORIZON_FRAC,
            "max_tracking_error_bounded_horizon": max_track_err,
            "max_tracking_error_full_period": max_track_err_full_period,
        },
        "references": {
            "log50": log50,
            "log9": log9,
            "S_QB_true_at_t0": S_true_t0,
        },
        "t_over_Tstar": (t_grid / T_STAR).tolist(),
        "S_QB_true": S_true.tolist(),
        "S_QB_approx": S_approx.tolist(),
    }
    with open(JSON_OUT, "w") as f:
        json.dump(data, f)

    # ----------------------------------------------------------------------
    # (b) Hand-rolled SVG
    # ----------------------------------------------------------------------
    svg = render_svg(
        t_grid / T_STAR, S_true, S_approx, log50, log9,
        max_approx_err, bound, rec_true, rec_approx, max_track_err,
        HORIZON_FRAC,
    )
    os.makedirs(os.path.dirname(SVG_OUT), exist_ok=True)
    with open(SVG_OUT, "w") as f:
        f.write(svg)

    print(f"max |E_k - E'_k|            : {max_approx_err:.6f}   "
          f"(density bound eps/2 = {bound:.3f}; satisfied: "
          f"{max_approx_err <= bound + 1e-12})")
    print(f"recurrence residual TRUE    : {rec_true:.6e}   "
          "(incommensurable: returns only approximately)")
    print(f"recurrence residual APPROX  : {rec_approx:.6e}   "
          "(commensurable: returns exactly)")
    print(f"max |S_QB - S_QB'| (t<={HORIZON_FRAC}T*): {max_track_err:.6f}   "
          "(bounded horizon: approximation tracks the truth)")
    print(f"max |S_QB - S_QB'| (1 period): {max_track_err_full_period:.6f}   "
          "(full period: phase drift ~pi decorrelates -- honest limitation)")
    print(f"log(50)                     : {log50:.6f}")
    print(f"log(9)                      : {log9:.6f}")
    print(f"S_QB true(t=0)              : {S_true_t0:.6e}  (Quantum Past Hypothesis: ~0)")
    print(f"JSON written                : {JSON_OUT}")
    print(f"SVG written                 : {SVG_OUT}")


# --------------------------------------------------------------------------
# SVG rendering -- PhysProof companion-paper CREAM house style
# --------------------------------------------------------------------------
BG = "#fbf9f3"
PANEL_EDGE = "#f2efe4"
PANEL_FILL = "#fefdf8"
INK = "#1a1a1a"
INK_SOFT = "#3a3a3a"
INK_DIM = "#6a6a6a"
HAIRLINE = "#c8c0aa"
GOLD = "#8b6914"
GREEN = "#1f6e43"
SERIF = "'Crimson Pro','EB Garamond',Georgia,serif"
MONO = "'JetBrains Mono',monospace"


def render_svg(x, S_true, S_approx, log50, log9,
               max_err, bound, rec_true, rec_approx, track_err, horizon_frac):
    W, H = 900, 460
    PL, PR, PT, PB = 84, 40, 100, 74     # margins
    px0, px1 = PL, W - PR
    py0, py1 = PT, H - PB                 # py0 = top, py1 = bottom

    x_lo, x_hi = float(x[0]), float(x[-1])
    y_lo = 0.0
    y_hi = max(log50 * 1.08, float(np.max(S_true)) * 1.08, float(np.max(S_approx)) * 1.08)

    def sx(t):
        return px0 + (t - x_lo) / (x_hi - x_lo) * (px1 - px0)

    def sy(v):
        return py1 - (v - y_lo) / (y_hi - y_lo) * (py1 - py0)

    def polyline(xs, ys):
        step = max(1, len(xs) // 1500)
        pts = []
        for i in range(0, len(xs), step):
            pts.append(f"{sx(float(xs[i])):.2f},{sy(float(ys[i])):.2f}")
        if (len(xs) - 1) % step != 0:
            pts.append(f"{sx(float(xs[-1])):.2f},{sy(float(ys[-1])):.2f}")
        return " ".join(pts)

    curve_true = polyline(x, S_true)
    curve_approx = polyline(x, S_approx)

    # x ticks at integer cycles
    xticks = list(range(0, int(math.floor(x_hi)) + 1))

    # y ticks
    yticks = [0.0, 1.0, 2.0, log9, 3.0, log50]

    parts = []
    parts.append('<?xml version="1.0" encoding="UTF-8"?>')
    parts.append(
        f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" '
        f'width="{W}" height="{H}" font-family="{SERIF}">'
    )
    parts.append(
        "<style>"
        f".ttl{{font-weight:600;font-size:16px;fill:{INK};}}"
        f".sub{{font-size:11.5px;fill:{INK_SOFT};font-style:italic;}}"
        f".axl{{font-size:12px;fill:{INK_SOFT};}}"
        f".tk{{font-size:10px;fill:{INK_DIM};font-family:{MONO};}}"
        f".lg{{font-size:11px;fill:{INK_SOFT};}}"
        f".cap{{font-size:10.5px;fill:{INK_DIM};font-style:italic;}}"
        "</style>"
    )

    # full-bleed background
    parts.append(f'<rect width="{W}" height="{H}" fill="{BG}"/>')

    # title (two lines) + subtitle
    parts.append(
        f'<text x="{W/2:.0f}" y="28" text-anchor="middle" class="ttl">'
        "Commensurable spectra are dense:</text>"
    )
    parts.append(
        f'<text x="{W/2:.0f}" y="48" text-anchor="middle" class="ttl">'
        "a nearby commensurable spectrum tracks a generic one and recurs "
        "exactly</text>"
    )
    parts.append(
        f'<text x="{W/2:.0f}" y="68" text-anchor="middle" class="sub">'
        "D=60; generic spectrum E_k in [0,100] vs its nearest commensurable "
        "approximation at &#969;=0.5 (|E&#8722;E&#8242;| &#8804; 0.25)</text>"
    )

    # panel fill behind plot
    parts.append(
        f'<rect x="{px0:.0f}" y="{py0:.0f}" width="{px1-px0:.0f}" '
        f'height="{py1-py0:.0f}" fill="{PANEL_FILL}" stroke="{PANEL_EDGE}" '
        'stroke-width="1"/>'
    )

    # shaded bounded-horizon band [0, horizon_frac] where the curves track
    hx0, hx1 = sx(0.0), sx(horizon_frac)
    parts.append(
        f'<rect x="{hx0:.2f}" y="{py0:.2f}" width="{hx1-hx0:.2f}" '
        f'height="{py1-py0:.2f}" fill="{GOLD}" fill-opacity="0.06"/>'
    )
    parts.append(
        f'<line x1="{hx1:.2f}" y1="{py0:.2f}" x2="{hx1:.2f}" y2="{py1:.2f}" '
        f'stroke="{GOLD}" stroke-width="0.8" stroke-dasharray="3 3" '
        'stroke-opacity="0.55"/>'
    )
    parts.append(
        f'<text x="{(hx0+hx1)/2:.1f}" y="{py0+13:.1f}" text-anchor="middle" '
        f'class="cap" fill="{GOLD}">tracking horizon</text>'
    )

    # faint gridlines at integer cycles
    for tk in xticks:
        gx = sx(tk)
        parts.append(
            f'<line x1="{gx:.2f}" y1="{py0:.2f}" x2="{gx:.2f}" y2="{py1:.2f}" '
            f'stroke="{HAIRLINE}" stroke-width="0.5" stroke-opacity="0.5"/>'
        )

    # equilibrium reference line log(50) (dashed, faint green)
    yeq = sy(log50)
    parts.append(
        f'<line x1="{px0:.2f}" y1="{yeq:.2f}" x2="{px1:.2f}" y2="{yeq:.2f}" '
        f'stroke="{GREEN}" stroke-width="1.0" stroke-dasharray="2 4" '
        'stroke-opacity="0.7"/>'
    )

    # the TWO curves -- generic (ink) under, commensurable (gold) over
    parts.append(
        f'<polyline points="{curve_true}" fill="none" stroke="{INK}" '
        'stroke-width="1.2" stroke-linejoin="round" stroke-linecap="round"/>'
    )
    parts.append(
        f'<polyline points="{curve_approx}" fill="none" stroke="{GOLD}" '
        'stroke-width="1.4" stroke-linejoin="round" stroke-linecap="round" '
        'stroke-opacity="0.92"/>'
    )

    # mark the EXACT recurrences of the commensurable curve at t/T*=0,1,2
    for tk in xticks:
        if tk * T_STAR > x_hi * T_STAR + 1e-9:
            continue
        bx, by = sx(tk), sy(0.0)
        parts.append(
            f'<circle cx="{bx:.2f}" cy="{by:.2f}" r="2.6" fill="{GOLD}" '
            f'stroke="{BG}" stroke-width="0.9"/>'
        )

    # axes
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
        f'<text x="{(px0+px1)/2:.0f}" y="{H-30:.0f}" text-anchor="middle" '
        'class="axl">t / T_* &#160;&#160;(T_* = 2&#960;/&#969; = 4&#960;, exact '
        'period of the commensurable spectrum)</text>'
    )

    # y ticks + labels
    ylabels = {
        0.0: "0",
        1.0: "1",
        2.0: "2",
        round(log9, 5): "log 9",
        3.0: "3",
        round(log50, 5): "log 50",
    }
    seen_y = []
    for v in yticks:
        yy = sy(v)
        if any(abs(yy - s) < 10 for s in seen_y):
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
    yc = (py0 + py1) / 2
    parts.append(
        f'<text x="24" y="{yc:.0f}" text-anchor="middle" class="axl" '
        f'transform="rotate(-90 24 {yc:.0f})">'
        'S_QB(t) = &#931;_a p_a log d_a</text>'
    )

    # legend (upper-right, inside panel, clear of the curves)
    lx = px1 - 322
    ly = py0 + 18
    parts.append(
        f'<rect x="{lx-12:.0f}" y="{ly-14:.0f}" width="324" height="56" '
        f'rx="3" fill="{BG}" stroke="{PANEL_EDGE}" stroke-width="1" '
        'fill-opacity="0.94"/>'
    )

    def leg(dy, color, text, dot=False):
        yy = ly + dy
        parts.append(
            f'<line x1="{lx:.0f}" y1="{yy:.0f}" x2="{lx+26:.0f}" y2="{yy:.0f}" '
            f'stroke="{color}" stroke-width="1.5"/>'
        )
        if dot:
            parts.append(
                f'<circle cx="{lx+13:.0f}" cy="{yy:.0f}" r="2.6" fill="{color}" '
                f'stroke="{BG}" stroke-width="0.8"/>'
            )
        parts.append(
            f'<text x="{lx+34:.0f}" y="{yy+3.5:.0f}" class="lg">{text}</text>'
        )

    leg(0, INK, "generic (incommensurable) &#8212; returns only approximately")
    leg(18, GOLD, "commensurable approximation &#8212; returns exactly", dot=True)

    # caption (measured recurrence residuals)
    parts.append(
        f'<text x="{W/2:.0f}" y="{H-12:.0f}" text-anchor="middle" class="cap">'
        f'recurrence residual &#8214;&#968;(T_*)&#8722;&#968;(0)&#8214;: '
        f'generic = {rec_true:.3f} (no exact return) &#160;vs&#160; '
        f'commensurable = {rec_approx:.1e} (exact); '
        f'max |E&#8722;E&#8242;| = {max_err:.3f} &#8804; {bound:.2f}; '
        f'tracking error &#8804; {track_err:.3f} on t &#8804; {horizon_frac:g}T_*.</text>'
    )

    parts.append("</svg>")
    return "\n".join(parts)


if __name__ == "__main__":
    main()
