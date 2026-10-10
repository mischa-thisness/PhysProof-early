#!/usr/bin/env python3
"""Generate analytic figures and data for the compassionate-intelligence paper.

Mathematical illustration only: no empirical biological or SI data.
Requires Python >=3.10, numpy, matplotlib. No random sampling or network calls.
Run from any directory; products are written alongside this file.
"""
from __future__ import annotations

import csv
import json
import math
import platform
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch, FancyBboxPatch
import numpy as np

OUT = Path(__file__).resolve().parent
INK = "#253442"
BLUE = "#0072B2"
TEAL = "#00856A"
ORANGE = "#C46700"
GREY = "#687782"
LIGHT = "#DCE8ED"

plt.rcParams.update({
    "font.family": "DejaVu Sans", "font.size": 8,
    "axes.labelsize": 8, "axes.titlesize": 9, "axes.titleweight": "bold",
    "xtick.labelsize": 7.2, "ytick.labelsize": 7.2,
    "legend.fontsize": 7, "axes.spines.top": False,
    "axes.spines.right": False, "axes.edgecolor": GREY,
    "axes.labelcolor": INK, "text.color": INK,
    "xtick.color": GREY, "ytick.color": GREY,
    "axes.linewidth": 0.65, "lines.linewidth": 1.6,
    "pdf.fonttype": 42, "svg.fonttype": "none",
    "svg.hashsalt": "physproof-compassion-analytic-figures-v1",
})


def quantities(r: float) -> dict[str, float]:
    """Exact closed-form definitions evaluated in double precision."""
    assert 0.5 <= r <= 1.0
    def xlogx(x: float) -> float:
        return 0.0 if x == 0.0 else x * math.log(x)
    info = max(0.0, math.log(2) + xlogx(r) + xlogx(1-r))
    tv = r - 0.5
    pinsker = math.sqrt(info / 2)
    return {
        "r": r, "harm_h": 1.0, "care_cost_c": 0.5,
        "no_cue_risk": 0.5, "cue_risk": 0.75 - 0.5*r,
        "decision_gain": 0.5*r - 0.25,
        "mutual_information_nats": info,
        "joint_product_tv": tv, "pinsker_bound": pinsker,
        "combined_bound": min(tv, pinsker),
    }


def save_vector(fig: plt.Figure, stem: str) -> None:
    metadata = {"Creator": "PhysProof make_figures.py", "CreationDate": None,
                "ModDate": None, "Title": stem.replace("-", " ")}
    fig.savefig(OUT / f"{stem}.pdf", metadata=metadata)
    fig.savefig(OUT / f"{stem}.svg", metadata={"Date": None})
    fig.savefig(OUT / f"{stem}.png", dpi=220)
    plt.close(fig)


def write_data(rows: list[dict[str, float]]) -> None:
    with (OUT / "binary-model.csv").open("w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        for row in rows:
            writer.writerow({k: format(v, ".16g") for k, v in row.items()})
    spec = {
        "kind": "analytic illustration; no measured biological or SI data",
        "model": "fair binary state and symmetric binary cue with Pr(M=S)=r",
        "loss": "ignore: S; care: c=1/2; harm h=1",
        "policy": "care iff M=1; ignore iff M=0",
        "domain": {"r_min": .5, "r_max": 1, "grid_size": len(rows)},
        "logarithm": "natural; 0*ln(0)=0 by continuity",
        "formulas": {
            "no_cue_risk": "1/2", "cue_risk": "3/4-r/2",
            "decision_gain": "r/2-1/4",
            "mutual_information_nats": "ln(2)+r*ln(r)+(1-r)*ln(1-r)",
            "joint_product_tv": "r-1/2",
            "pinsker_bound": "sqrt(I/2)",
            "combined_bound": "min(r-1/2, sqrt(I/2)); equals r-1/2 here",
        },
        "selected_values": [quantities(r) for r in [.5, .6, .75, .9, 1.0]],
        "verification": {
            "grid_gain_nonnegative": True,
            "grid_gain_at_most_combined_bound": True,
            "grid_tv_at_most_pinsker_bound": True,
            "endpoint_and_three_quarter_exact_arithmetic": True,
            "status": "Python arithmetic checks, not a Lean proof receipt",
        },
        "figure_width_inches": 6,
        "software": {"python": platform.python_version(),
                     "matplotlib": matplotlib.__version__, "numpy": np.__version__},
    }
    (OUT / "binary-model.json").write_text(json.dumps(spec, indent=2) + "\n")


def analytic_plot(rows: list[dict[str, float]]) -> None:
    r = np.array([p["r"] for p in rows])
    info = np.array([p["mutual_information_nats"] for p in rows])
    gain = np.array([p["decision_gain"] for p in rows])
    bound = np.array([p["combined_bound"] for p in rows])
    pinsker = np.array([p["pinsker_bound"] for p in rows])
    fig, (ax, bx) = plt.subplots(1, 2, figsize=(6, 3.2))
    fig.subplots_adjust(left=.12, right=.98, bottom=.22, top=.74, wspace=.48)
    fig.text(.5, .955, "Binary decision model: mathematical illustration", ha="center",
             va="top", fontsize=9.5, fontweight="bold")
    fig.text(.5, .89, r"Fair state; symmetric cue; $h=1$, $c=1/2$; no measured biology or SI", 
             ha="center", va="top", fontsize=7.3, color=GREY)
    ax.set_title("A   Memory and decision risk", loc="left", pad=9, fontsize=8.5)
    ax.plot(r, np.full_like(r, .5), color=GREY, ls="--", label=r"No cue: $R_0=1/2$")
    ax.plot(r, .75-.5*r, color=BLUE, label=r"Cue: $R_1=3/4-r/2$")
    ax.fill_between(r, .75-.5*r, .5, color=BLUE, alpha=.08)
    ax.set(xlim=(.5, 1), ylim=(.2, .54), xlabel=r"Cue accuracy $r$",
           ylabel="Expected loss")
    ax.set_xticks([.5, .6, .7, .8, .9, 1])
    ax.set_yticks([.25, .375, .5], ["0.250", "0.375", "0.500"])
    ax.grid(axis="y", color=LIGHT, lw=.6)
    ax.legend(loc="lower left", frameon=False, borderaxespad=.5)
    ax.plot([.75], [.375], "o", color=BLUE, ms=4)
    ax.annotate(r"$r=.75$: gain $=.125$", (.75,.375), (.59,.415),
                fontsize=7, arrowprops={"arrowstyle":"-", "color":GREY, "lw":.6})

    bx.set_title("B   Information and value", loc="left", pad=9, fontsize=8.5)
    bx.plot(info, pinsker, color=ORANGE, ls="--", label=r"Pinsker: $\sqrt{I/2}$")
    bx.plot(info, bound, color=TEAL, label=r"Combined bound: $r-1/2$")
    bx.plot(info, gain, color=BLUE, label=r"Decision gain: $r/2-1/4$")
    bx.fill_between(info, 0, gain, color=BLUE, alpha=.08)
    bx.set(xlim=(0, math.log(2)), ylim=(0,.74), xlabel=r"Mutual information $I(S;M)$ (nats)",
           ylabel="Expected-loss units")
    bx.set_xticks([0,.2,.4,.6], ["0", "0.2", "0.4", "0.6"])
    bx.set_yticks([0,.2,.4,.6])
    bx.grid(axis="y", color=LIGHT, lw=.6)
    bx.legend(loc="upper left", frameon=False, borderaxespad=.15, labelspacing=.3)
    q = quantities(.75)
    bx.plot([q["mutual_information_nats"]], [.125], "o", color=BLUE, ms=4)
    fig.text(.5, .035, r"$I(r)=\ln 2+r\ln r+(1-r)\ln(1-r)$; combined bound $=\min\{\mathrm{TV},\sqrt{I/2}\}$.",
             ha="center", fontsize=7.4, color=INK)
    save_vector(fig, "binary-information-value")


def architecture_plot() -> None:
    fig, ax = plt.subplots(figsize=(6,3.7))
    fig.subplots_adjust(left=.025,right=.975,bottom=.025,top=.98)
    ax.set(xlim=(-.35,14.65),ylim=(-1.8,7.15))
    ax.axis("off")
    ax.text(7.15,6.95,"A proposed architecture for responsive care",ha="center",
            va="top",fontweight="bold",fontsize=10)
    ax.text(7.15,6.32,"Biological and electronic realizations need separate validation",ha="center",
            va="top",fontsize=8,color=GREY)
    nodes = {
        "signal": (2,4.55,"Signals","Sensation, observation,\nand testimony"),
        "memory": (7.15,4.55,"Physical memory","Neural / synaptic states\nRegisters / RRAM / PCM"),
        "belief": (12.3,4.55,"Belief and inference","Human estimation\nElectronic numerical kernels"),
        "policy": (12.3,1.9,"Welfare-constrained\npolicy","Explicit values and agency\nSelect an admissible action"),
        "outcome": (7.15,1.9,"Outcome","Reported experience,\nburden, and agency"),
        "correction": (2,1.9,"Correction","Recipient feedback,\ncorrection, and refusal"),
    }
    for key,(x,y,title,body) in nodes.items():
        color = ORANGE if key=="policy" else BLUE
        patch=FancyBboxPatch((x-2.1,y-.86),4.2,1.72,boxstyle="round,pad=0,rounding_size=.13",
                            facecolor="#FFF8EE" if key=="policy" else "#F2F7FA",
                            edgecolor=color,lw=.8)
        ax.add_patch(patch)
        ax.text(x,y+.36,title,ha="center",va="center",fontweight="bold",fontsize=8.1)
        ax.text(x,y-.32 if key=="policy" else y-.23,body,ha="center",va="center",fontsize=7.5,linespacing=1.5)
    def arrow(p,q,label=None,xy=None):
        ax.add_patch(FancyArrowPatch(p,q,arrowstyle="-|>",mutation_scale=10,lw=.8,color=INK))
        if label: ax.text(*xy,label,ha="center",va="center",fontsize=7,color=GREY)
    arrow((4.12,4.55),(5.02,4.55))
    arrow((9.27,4.55),(10.17,4.55))
    arrow((12.3,3.65),(12.3,2.8))
    arrow((10.17,1.9),(9.27,1.9))
    arrow((5.02,1.9),(4.12,1.9))
    arrow((2,2.8),(2,3.65),"update",(.87,3.23))
    ax.text(7.15,.25,"Functional validation: memory, calibration, action, and human outcome",
            ha="center",va="center",fontsize=8,color=TEAL,fontweight="bold")
    ax.add_patch(FancyBboxPatch((-.1,-1.37),14.5,.94,boxstyle="round,pad=0,rounding_size=.1",
                              edgecolor=GREY,facecolor="white",lw=.7,linestyle="--"))
    ax.text(7.15,-.9,"Phenomenology: subjective experience requires separate evidence",
            ha="center",va="center",fontsize=8,color=GREY)
    save_vector(fig,"physical-care-loop")


def write_analytic_tikz(rows: list[dict[str,float]]) -> None:
    """Write plain TikZ, static coordinates only; no pgfplots or file dependencies."""
    def points(xs,ys):
        return " ".join(f"({x:.6f},{y:.6f})" for x,y in zip(xs,ys))
    r=np.array([p["r"] for p in rows]); info=np.array([p["mutual_information_nats"] for p in rows])
    # Coordinate system is centimetres, drawing width 15.24 cm = 6 inches.
    xa=1.3+5.15*(r-.5)/.5
    ya=lambda v: 1.4+4.0*(np.asarray(v)-.2)/.34
    xb=9.1+5.55*info/math.log(2)
    yb=lambda v: 1.4+4.0*np.asarray(v)/.74
    gain=np.array([p["decision_gain"] for p in rows]); bound=np.array([p["combined_bound"] for p in rows])
    pk=np.array([p["pinsker_bound"] for p in rows])
    lines=[r"% Self-contained static coordinates. Requires only \usepackage{tikz}.",
           r"% Paste inside a figure; do not input external data or pgfplots.",
           r"\begin{tikzpicture}[x=1cm,y=1cm,font=\fontsize{8}{10}\selectfont]",
           r"\definecolor{ciBlue}{HTML}{0072B2}",r"\definecolor{ciTeal}{HTML}{00856A}",
           r"\definecolor{ciOrange}{HTML}{C46700}",r"\definecolor{ciGrey}{HTML}{687782}",
           r"\path[use as bounding box] (0,0) rectangle (15.24,7.05);",
           r"\node[font=\bfseries\fontsize{10}{12}\selectfont] at (7.62,6.82) {Binary decision model: mathematical illustration};",
           r"\node[text=ciGrey] at (7.62,6.32) {Fair state; symmetric cue; $h=1$, $c=1/2$; no measured biology or SI};",
           r"\node[anchor=west,font=\bfseries] at (1.3,5.77) {A\quad Memory and decision risk};",
           r"\node[anchor=west,font=\bfseries] at (9.1,5.77) {B\quad Information and value};",
           r"\draw[ciGrey,line width=.45pt] (1.3,5.4)--(1.3,1.4)--(6.45,1.4);",
           r"\draw[ciGrey,line width=.45pt] (9.1,5.4)--(9.1,1.4)--(14.65,1.4);",
           r"\node[rotate=90] at (.1,3.4) {Expected loss};",
           r"\node[rotate=90] at (8.25,3.4) {Expected-loss units};",
           r"\node at (3.875,.6) {Cue accuracy $r$};",
           r"\node at (11.88,.6) {Mutual information $I(S;M)$ (nats)};",
           r"\node[font=\fontsize{7.4}{9}\selectfont] at (7.62,.05) {$I(r)=\ln2+r\ln r+(1-r)\ln(1-r)$; combined bound $=\min\{\mathrm{TV},\sqrt{I/2}\}$.};"]
    for v in [.5,.6,.7,.8,.9,1]:
        x=1.3+5.15*(v-.5)/.5
        lines.append(rf"\draw[ciGrey] ({x:.6f},1.4)--({x:.6f},1.32);\node[anchor=north,text=ciGrey] at ({x:.6f},1.25) {{{v:.1f}}};")
    for v in [.25,.375,.5]:
        y=float(ya(v))
        lines.append(rf"\draw[ciGrey!20] (1.3,{y:.6f})--(6.45,{y:.6f});\node[anchor=east,text=ciGrey] at (1.18,{y:.6f}) {{{v:.3f}}};")
    for v in [0,.2,.4,.6]:
        x=9.1+5.55*v/math.log(2)
        lines.append(rf"\draw[ciGrey] ({x:.6f},1.4)--({x:.6f},1.32);\node[anchor=north,text=ciGrey] at ({x:.6f},1.25) {{{v:g}}};")
        y=float(yb(v))
        lines.append(rf"\draw[ciGrey!20] (9.1,{y:.6f})--(14.65,{y:.6f});\node[anchor=east,text=ciGrey] at (8.98,{y:.6f}) {{{v:g}}};")
    lines += [rf"\draw[ciGrey,dashed,line width=1.05pt] plot coordinates {{{points(xa,ya(np.full_like(r,.5)))}}};",
              rf"\draw[ciBlue,line width=1.1pt] plot coordinates {{{points(xa,ya(.75-.5*r))}}};",
              rf"\draw[ciOrange,dashed,line width=1.05pt] plot coordinates {{{points(xb,yb(pk))}}};",
              rf"\draw[ciTeal,line width=1.1pt] plot coordinates {{{points(xb,yb(bound))}}};",
              rf"\draw[ciBlue,line width=1.1pt] plot coordinates {{{points(xb,yb(gain))}}};",
              r"\draw[ciGrey,dashed,line width=1pt] (1.55,2.23)--(2,2.23);\node[anchor=west] at (2.08,2.23) {No cue: $R_0=1/2$};",
              r"\draw[ciBlue,line width=1.1pt] (1.55,1.86)--(2,1.86);\node[anchor=west] at (2.08,1.86) {Cue: $R_1=3/4-r/2$};",
              r"\draw[ciOrange,dashed,line width=1pt] (9.35,5.05)--(9.8,5.05);\node[anchor=west] at (9.88,5.05) {Pinsker: $\sqrt{I/2}$};",
              r"\draw[ciTeal,line width=1.1pt] (9.35,4.66)--(9.8,4.66);\node[anchor=west] at (9.88,4.66) {Combined bound: $r-1/2$};",
              r"\draw[ciBlue,line width=1.1pt] (9.35,4.27)--(9.8,4.27);\node[anchor=west] at (9.88,4.27) {Decision gain: $r/2-1/4$};",
              r"\fill[ciBlue] (3.875,3.458824) circle (1.6pt);",
              r"\node[font=\fontsize{7}{9}\selectfont] at (3.4,4.02) {$r=.75$: gain $=.125$};",
              r"\draw[ciGrey,line width=.4pt] (3.76,3.88)--(3.875,3.52);",
              rf"\fill[ciBlue] ({9.1+5.55*quantities(.75)['mutual_information_nats']/math.log(2):.6f},{float(yb(.125)):.6f}) circle (1.6pt);",
              r"\end{tikzpicture}"]
    (OUT/"binary-information-value.tikz.tex").write_text("\n".join(lines)+"\n")


def verify(rows: list[dict[str,float]]) -> None:
    for p in rows:
        assert p["decision_gain"] >= -1e-14
        assert p["decision_gain"] <= p["combined_bound"]+1e-12
        assert p["joint_product_tv"] <= p["pinsker_bound"]+1e-12
        assert abs(p["no_cue_risk"]-p["cue_risk"]-p["decision_gain"]) < 1e-14
        r=p["r"]
        joint=np.array([[r/2,(1-r)/2],[(1-r)/2,r/2]])
        assert abs(.5*np.abs(joint-.25).sum()-p["joint_product_tv"])<1e-14
    assert quantities(.5)["cue_risk"]==.5
    assert quantities(.75)["cue_risk"]==.375
    assert quantities(.75)["decision_gain"]==.125
    assert quantities(1.)["cue_risk"]==.25
    assert quantities(1.)["decision_gain"]==.25
    assert quantities(1.)["mutual_information_nats"]==math.log(2)


def main() -> None:
    rows=[quantities(.5+i/200) for i in range(101)]
    verify(rows)
    write_data(rows)
    analytic_plot(rows)
    architecture_plot()
    write_analytic_tikz(rows)
    print("Verified 101 analytic rows, endpoints, r=3/4, joint/product TV, and inequalities.")
    print("Generated PDF, SVG, PNG previews, CSV, JSON, and static TikZ in",OUT)


if __name__=="__main__":
    main()
