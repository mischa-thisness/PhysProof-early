#!/usr/bin/env python3
"""Session 917 Mercury repair stager: apply the published-page repairs.

Reads the TRACKED page and the TRACKED .papers-db record (read-only), applies
the same exact-string replacements to both, and writes STAGED copies:

  staging/mercury/Papers/modules/PhysProof_Validation_CosmologyGravity_ClassicalAndPTATest.html
  staging/mercury/papers-db.ClassicalAndPTATest.record.json   ({lean path: record})

Every replacement must match exactly once in each target, or the script fails.
Nothing in the tracked tree is written.
"""
import json
import pathlib
import sys

ROOT = pathlib.Path("/home/mischa/projects/PhysProof")
STAGE = ROOT / "META/schmidhuber-scope-2026-10-04/staging/mercury"
PAGE = "Papers/modules/PhysProof_Validation_CosmologyGravity_ClassicalAndPTATest.html"
KEY = "PhysProof/Validation/CosmologyGravity/ClassicalAndPTATest.lean"

R = [
    # P1 (reader R11 line 98, with skeptic adjustments)
    (
        "The modern measurement, from ranging to the MESSENGER orbiter, pins the residual at $42.9799 \\pm 0.0009$ arcsec/century (Park et al. 2017), an order-of-magnitude improvement on Le Verrier and a confirmation of GR at the $10^{-5}$ relative level.",
        "The modern analysis (Park et al. 2017) fits JPL's planetary ephemeris, in parametrized post-Newtonian (PPN) form, to radiometric ranging to the MESSENGER orbiter. It reports a total perihelion precession of $575.3100 \\pm 0.0015$ arcsec/century (the uncertainty is the root-sum-square of the component uncertainties) and a breakdown, its Table 3, in which the general-relativistic \"Gravitoelectric (Schwarzschild-like)\" term is $42.9799 \\pm 0.0009$. That term is computed inside the fitted model at the fitted PPN parameters, and its uncertainty comes from the PPN parameters $\\beta$ and $\\gamma$ alone; it is not a re-measurement of the residual left after subtracting computed planetary effects from the measured total, a method (Clemence's) that Park et al. explicitly contrast with their own. Its agreement with $42.98''$ therefore checks $(2-\\beta+2\\gamma)/3 \\approx 1$ together with evaluation conventions. The direct test of GR in the same paper is $\\beta - 1 = (-2.7 \\pm 3.9)\\times 10^{-5}$ (Table 1 prints $-2.6 \\pm 3.9$), consistent with GR's $\\beta = 1$, with $\\gamma$ constrained to the Cassini value.",
    ),
    # P2 (skeptic: line 118 "residual" mislabel; both readers agree "residual" is a mislabel)
    (
        "Mercury's residual is <code>429799 / 10000</code>",
        "Mercury's gravitoelectric term is <code>429799 / 10000</code>",
    ),
    # P3 (skeptic: line 131)
    (
        "The GR prediction window $[42.5, 43.5]$ arcsec/century contains the MESSENGER residual: <code>MercuryPerihelionTest</code> is consistent.",
        "The GR prediction window $[42.5, 43.5]$ arcsec/century contains the whole uncertainty interval of Park et al.'s fitted gravitoelectric term: <code>MercuryPerihelionTest</code> is consistent.",
    ),
    # P4 (line 159, falsifier preamble; same misdescription as R8)
    (
        "A purely Newtonian celestial mechanics predicts <em>zero</em> anomalous precession from relativistic effects; any theory whose prediction window tops out below the measured value is refuted by the data.",
        "A purely Newtonian celestial mechanics predicts <em>zero</em> precession from relativistic effects; any prediction window for the relativistic term that tops out below its fitted value is excluded.",
    ),
    # P5 (reader R11 line 161)
    (
        "The MESSENGER residual is <em>not</em> consistent with any theory predicting a perihelion advance in $[0, 30]$ arcsec/century.",
        "The fitted gravitoelectric term of Park et al. is <em>not</em> consistent with any prediction window in $[0, 30]$ arcsec/century for that term.",
    ),
    # P6 (reader R11 line 168, with skeptic adjustment on the 42.9779 bookkeeping)
    (
        "<p>The window $[0, 30]$ generously brackets every Newtonian and sub-relativistic prediction — it comfortably exceeds the largest plausible classical contribution while still excluding the relativistic $43''$. The lemma is therefore a faithful encoding of the historical fact that Newtonian gravity, even with all known perturbers, cannot account for Mercury's perihelion: the measured value lies more than ten standard deviations outside any such bound, and the formal proof certifies the exclusion at the level of exact arithmetic.</p>",
        "<p>The term is the difference between the fitted ephemeris integrated with a finite and with an essentially infinite speed of light, so Newtonian gravity contributes zero to it by construction; Newtonian theory's prediction for the <em>total</em> precession is about $532''$ per century, not a value in $[0, 30]$. The lemma is therefore the in-model form of the historical fact that Newtonian gravity cannot account for Mercury's perihelion, and the formal proof certifies the exclusion as exact arithmetic. The data-side evidence is the PPN fit itself. Park et al.'s Table 3 rows sum exactly to its total, so subtracting the non-relativistic rows from the total returns the relativistic terms, $575.3100 - 532.3321 = 42.9779$ arcsec/century, identically; the paper prints no independent residual and no uncertainty for that difference.</p>",
    ),
    # P7 (bundle paragraph; reader: "1859 classical" minor mislabel)
    (
        "that a single physical theory passes three independent tests drawn from 1859, 2017, and 2023, across the weak-field, strong-field, and stochastic regimes, while simultaneously rejecting the principal historical alternative.",
        "that a single physical theory passes three independent tests with data from 2017 (Mercury, GW170817) and 2023 (NANOGrav), across the weak-field, strong-field, and stochastic regimes, together with the $[0, 30]$ exclusion for the Mercury term, the in-model form of the historical rejection of Newtonian gravity.",
    ),
    # P8 (scope section: the Mercury value is not a measured value)
    (
        "that the published GR-consistent prediction windows do in fact contain the published measured values, encoded in exact arithmetic",
        "that the published GR-consistent prediction windows do in fact contain the published values (for Mercury, a term computed in Park et al.'s fitted ephemeris rather than a directly measured value), encoded in exact arithmetic",
    ),
]


def apply(text: str, where: str) -> str:
    for i, (old, new) in enumerate(R, 1):
        n = text.count(old)
        if n != 1:
            sys.exit(f"P{i}: expected exactly 1 match in {where}, found {n}")
        text = text.replace(old, new)
    return text


def main() -> None:
    page = (ROOT / PAGE).read_text(encoding="utf-8")
    out = STAGE / PAGE
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(apply(page, PAGE), encoding="utf-8")

    db = json.loads((ROOT / ".papers-db").read_text(encoding="utf-8"))
    rec = dict(db["files"][KEY])
    rec["paper"] = apply(rec["paper"], ".papers-db[" + KEY + "].paper")
    (STAGE / "papers-db.ClassicalAndPTATest.record.json").write_text(
        json.dumps({KEY: rec}, ensure_ascii=False, indent=1) + "\n", encoding="utf-8"
    )
    print(f"ok: {len(R)} replacements applied to page and .papers-db record")


if __name__ == "__main__":
    main()
