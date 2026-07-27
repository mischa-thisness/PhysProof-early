#!/usr/bin/env python3
"""
detect-dimensional-inconsistency.py — DIMENSIONAL HOMOGENEITY audit.

Lean typechecks everything in this repository, but Lean does **not** check
units. PhysProof carries a 7-exponent `Dimension` record
(`PhysProof/Foundations/Units.lean`) and every `Measurement`
(`PhysProof/Validation/Measurement.lean`) carries a `dimension : Dimension`
field — but the field is plain data. Nothing in the kernel enforces that the
tag is *correct*, and nothing enforces that a theorem comparing two
`Measurement`s compares like with like. A `Measurement` mis-tagged
`Dimension.dimensionless` typechecks exactly as well as a correctly tagged
one; a theorem asserting `length.value < energy.value` typechecks too, because
both sides are just `ℚ`.

This detector is the units-layer counterpart of the honest-count detectors:
`detect-vacuous.py` asks "does this statement say anything?", this asks "does
this statement say anything *physical*?" (PROTOCOLS.md, "Physical Realism
Principle": *a definition that typechecks but doesn't match the physics is
worse than a sorry with the right type signature*).

Five checks
-----------
1. NAMED-DIMENSION ARITHMETIC AUDIT  (severity: critical)
   Every `def Dimension.<name> : Dimension := ⟨l, m, t, i, θ, n, j⟩` is parsed
   and compared against the built-in SI exponent table below. A typo in the
   base table is the worst possible defect here: it is invisible (it
   typechecks), it is inherited by every downstream tag, and it silently
   invalidates every dimensional argument built on it. Aliases
   (`def Dimension.angularMomentum : Dimension := Dimension.action`) are
   resolved transitively. Two derived sub-checks ride along:
     1b. component simp lemmas — `Dimension.energy.time = -2 := rfl` — are
         evaluated against the resolved tuple;
     1c. arithmetic lemmas — `Dimension.force + Dimension.velocity =
         Dimension.power`, `Dimension.frequency + Dimension.time_ = 0`,
         including `n • d` scalings — are evaluated on both sides.
   A named dimension absent from the SI table is reported `informational`
   (`unaudited-named-dimension`), never critical: the table is this script's
   claim about physics, and an unknown name means the table needs extending,
   not that the Lean is wrong.

2. MIS-TAGGED MEASUREMENTS  (severity: high / medium)
   Each `def <name> : Measurement where …` block is parsed together with its
   docstring, `experimentName`, `source`, and the trailing `--` comments on
   its `value` / `uncertainty` / `dimension` lines. That context string is
   matched against a lexicon of DIMENSIONFUL cues (unit tokens and physical
   nouns) and an explicit ALLOWLIST of genuinely dimensionless quantities.
     - dimensionful cue, no allowlist cue, tag is `dimensionless`
           -> `mistagged-dimensionless`, high
     - dimensionful cue AND allowlist cue (e.g. "frequency/voltage ratio")
           -> `mistagged-dimensionless-ambiguous`, medium
     - tag is a *named* dimension that contradicts the cue, outside the
       documented compatibility classes
           -> `mistagged-wrong-dimension`, high
   The confirmed live instances that motivated the check are the
   `Dimension.dimensionless -- temperature (K), not in our dimension system`
   sites. That excuse is stale: `Dimension.temperature_` has existed in
   `Units.lean` since the file was written.

   WHY THE ALLOWLIST IS WHAT IT IS. The following are genuinely
   dimensionless *in SI*, and tagging them `Dimension.dimensionless` is
   correct, not lazy: pure ratios and fractions of same-dimension quantities
   (branching fractions, efficiencies, visibilities, abundances, density
   parameters Ω, gap ratios); plane and solid angle (SI treats radian and
   steradian as derived units of dimension 1 — so "angular size in
   microarcseconds" is *correctly* dimensionless, and is deliberately NOT
   flagged); statistical quantities (σ-significance, χ², p-values, degrees
   of freedom); counts and information measures (bits, nats, number of
   events, orders of magnitude); dimensionless coupling constants (α, α_s,
   sin²θ_W); anomalous magnetic moments (a_e = (g−2)/2); refractive and
   spectral indices; redshift; eccentricity; fidelity/purity/concurrence.
   Everything on that list is a *quotient of like dimensions* or a *pure
   number by definition*; nothing on it is a unit-bearing quantity that was
   merely inconvenient to type.

3. COMPARISON HOMOGENEITY  (severity: high / medium)
   Every theorem/lemma *statement* (the conclusion, not the proof body) is
   split into top-level conjuncts, and each conjunct is scanned for
   references to two or more distinct known `Measurement`s
   (`m.value`, `m.uncertainty`, `m.interval`, `m.consistentWith`, and
   `addValues`/`subValues`/`scaleValue` calls). Where the referenced
   measurements carry different `Dimension` tags, the conjunct is
   inhomogeneous: it relates apples to seconds. Two documented compatibility
   classes are exempt: `{energy, mass_}` (the natural-units convention
   E = mc², used throughout `Validation/ParticlePhysics/`) and
   `{action, angularMomentum}` (definitionally equal in `Units.lean`).
   `{energy, frequency}` is flagged at *medium* rather than high, because
   ℏ = 1 makes the identification conventional (see the `LambShiftTest.lean`
   MHz-tagged-as-energy site, which is deliberate and says so).

4. BOUND-VS-MEASUREMENT PROVENANCE  (severity: informational, ADVISORY)
   For each `TestablePrediction` instance, the `theoreticalBound` expression
   and the paired `measurement`'s tag are recorded. When the bound is a bare
   numeric interval (`Set.Icc (350/100) (356/100)`) it carries no dimensional
   provenance at all, so a dimensionful measurement is being compared to a
   naked number — reported, not accused, because the numbers are in the
   measurement's implicit unit. When the bound mentions *another* known
   Measurement (or a `Dimension`-carrying identifier) with a different tag,
   that is reported as `bound-measurement-dimension-mismatch`. This check is
   BEST-EFFORT and marked `advisory: true` on every finding; it cannot see
   through the unit conventions the bound literals silently assume.

5. COVERAGE  (statistics only, no findings)
   Measurements per `Dimension` tag, and the dimensionless fraction. The
   live number is the point: if ~⅔ of a physics library's measurements claim
   to be pure numbers, either the library really is mostly about ratios, or
   the tag has become a default. This check quantifies which, and splits the
   dimensionless population into `allowlisted` (an explicit reason was
   found), `flagged`, and `unclassified` (no cue either way).

Suppression
-----------
A `dimensionless-by-design` comment within 4 lines above (or on) the
declaration suppresses every finding for that declaration — mirroring
`detect-vacuous.py`'s `vacuous-by-design` and `detect-degenerate-witness.py`'s
`degenerate-by-design`. Use it when the tag is a considered decision and the
surrounding prose says why. Suppressions are counted in `stats` so the
suppression budget itself stays visible.

False-positive profile (documented honestly)
--------------------------------------------
This detector reads English prose with regular expressions and infers physics
from it. That is a genuinely lossy channel, and the following legitimate code
WILL be wrongly flagged:

- **Natural / reduced / scaled units.** A measurement legitimately expressed
  in units where the dimension has been divided out (ℏ = c = k_B = 1; "energy
  in units of Λ_QCD"; "time in Planck times") is *correctly* dimensionless,
  but its prose still says "energy" or "time". Check 2 will flag it. This is
  the single largest expected FP class. The right response is
  `dimensionless-by-design` plus one sentence saying which convention.
- **Compound and quotient units.** A quotient of units is not the dimension of
  either operand: "km/s/Mpc" is a frequency, not a length; "Hz/V" (the
  Josephson constant) is neither a frequency nor a voltage. Named rules cover
  the specific compounds live in this tree (H₀, K_J, R_K, Φ₀, m⁻¹); every
  *other* quotient unit will either mis-*suggest* a dimension (the finding is
  real, the suggestion is wrong) or, if an allowlist word such as "ratio" is
  also present, land in the `ambiguous` medium bucket.
- **Homonyms and case-folded collisions.** "power" (of a statistical test),
  "current" (as an adjective), "charge" (of a fractional-charge experiment
  measured *in units of e*, hence dimensionless), "mass" inside "mass ratio".
  Two collisions found during live calibration are now handled explicitly and
  are worth knowing about because the same shape will recur: **GHZ**
  (Greenberger-Horne-Zeilinger) case-folds onto **GHz** (gigahertz), which
  flagged `MerminGHZTest.lean`'s dimensionless correlator as a frequency; and
  a bare "delay" flagged the PPN γ parameter (Shapiro *delay* test) and the
  HBT g⁽²⁾(0) correlator (measured at zero *delay*). The allowlist vetoes the
  common homonyms into `ambiguous`; it does not and cannot catch them all.
- **Docstring bleed — the live residual FP.** The context string includes the
  docstring, which often mentions the *theory* around a measurement rather
  than the measured quantity. The live example, left in the output on purpose
  rather than special-cased away: `immirzi_dreyer_2003` is the (dimensionless)
  Immirzi-Barbero parameter, flagged as a frequency because its docstring
  explains that Dreyer derived it by matching a "quasinormal-mode frequency".
  One `high` finding in fifteen, as of the 2026-07-26 calibration run.
- **Check 3 cross-file resolution is by BASE NAME.** Two `Measurement`s in
  different namespaces sharing a base name are ambiguous; when their tags
  differ, the name is dropped from the map entirely (counted in
  `stats.ambiguous_measurement_names`) rather than guessed at. That is a
  deliberate false-*negative* trade.
- **Check 3 sees statements, not proofs.** A dimensionally incoherent step
  *inside* a proof body is invisible to it.
- **Check 4 is advisory by construction** and will report bare-numeric bounds
  for every honestly-stated dimensionful prediction in the library. It is a
  provenance inventory, not an accusation.
- Known false NEGATIVES: `Measurement` literals not written as
  `def <name> : Measurement where` (inline record literals, `example`s,
  values produced by functions) are not parsed; a wrong tag whose prose gives
  no cue at all is silently `unclassified`; and the SI table only knows the
  names listed in it.
- **The scanner reads prose; the author carries the physics.** (Core
  Principle 5.) A green run is not a claim that the library is dimensionally
  sound — only that this heuristic found nothing.

Live calibration, 2026-07-26
----------------------------
341 files, 21 named dimensions, 257 `Measurement` literals, 5585 statements,
201 `TestablePrediction` instances; ~2 s wall clock. Result: **0 critical,
16 high, 35 medium, 59 informational.**
  - Check 1 found NOTHING, which is the intended answer: all 21 named
    dimensions in `Units.lean` match the SI table, and every `Dimension`
    arithmetic and component lemma in the file evaluates true. The check
    exists to keep it that way.
  - Of the 15 high measurement findings, 14 were confirmed by reading the
    source and 1 (`immirzi_dreyer_2003`) is the docstring-bleed FP described
    above. The 14 fall into three families: SI electrical units tagged as
    pure numbers (Ω, GHz/V, fWb, µV — 8 sites, three of them carrying an
    explicit in-source excuse comment), kelvin tagged as a pure number
    (3 sites, two of them citing the stale "not in our dimension system"
    reason), and rate-like quantities (H₀ in km/s/Mpc, ops/s) tagged
    dimensionless in contradiction of the project's own V4 rate-tag standard
    (`SolarComputeTest.lean`, `SpectralTest.lean:197`).
  - 69.7 % of `Measurement`s are tagged `dimensionless` (179/257). The split
    is 100 allowlisted / 46 flagged / 33 unclassified — so the majority of
    the dimensionless population really is ratios, angles, couplings and
    counts, and the tag has not simply become a default.

Output: `.dimensional-consistency-report.json`
    {generated, root, base_table_findings, measurement_findings,
     comparison_findings, bound_findings, coverage, stats}

Usage:
    python3 scripts/detect-dimensional-inconsistency.py             # report
    python3 scripts/detect-dimensional-inconsistency.py --summary   # counts
    python3 scripts/detect-dimensional-inconsistency.py --json      # JSON
    python3 scripts/detect-dimensional-inconsistency.py --gate      # exit 1 on
        critical/high findings; exit 2 fail-closed if nothing was scanned
    python3 scripts/detect-dimensional-inconsistency.py --self-test # fixture
    python3 scripts/detect-dimensional-inconsistency.py \
        --root tests/honesty-fraud-corpus                           # corpus mode
        (skips writing the production report file)

Exit codes: 0 clean (or non-gate mode), 1 findings with --gate / self-test
failure, 2 fail-closed empty scan with --gate.
"""

import argparse
import json
import os
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _lean_decl_re import ATTRS, DECL_PREFIX, MODIFIERS  # noqa: E402

PROJECT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEAN_DIR = os.path.join(PROJECT_DIR, "PhysProof")
REPORT_PATH = os.path.join(PROJECT_DIR, ".dimensional-consistency-report.json")
FIXTURE_PATH = os.path.join(PROJECT_DIR, "tests", "honesty-fraud-corpus",
                            "dimensional_fixture.lean")

SUPPRESS_MARKER = "dimensionless-by-design"

# Field order of `structure Dimension` in PhysProof/Foundations/Units.lean.
COMPONENTS = ("length", "mass", "time", "current",
              "temperature", "amount", "luminosity")

# ============================================================
# The SI exponent table — THIS SCRIPT'S CLAIM ABOUT PHYSICS.
#
# (length, mass, time, current, temperature, amount, luminosity)
#
# Each entry is derivable from the defining equation named beside it. A
# mismatch against Units.lean is a `critical` finding precisely because one
# of the two is wrong and neither the kernel nor the build can tell you which.
# ============================================================
SI_TABLE = {
    "dimensionless":   (0, 0, 0, 0, 0, 0, 0),   # pure number
    "length_":         (1, 0, 0, 0, 0, 0, 0),   # metre
    "mass_":           (0, 1, 0, 0, 0, 0, 0),   # kilogram
    "time_":           (0, 0, 1, 0, 0, 0, 0),   # second
    "current_":        (0, 0, 0, 1, 0, 0, 0),   # ampere
    "temperature_":    (0, 0, 0, 0, 1, 0, 0),   # kelvin
    "amount_":         (0, 0, 0, 0, 0, 1, 0),   # mole
    "luminosity_":     (0, 0, 0, 0, 0, 0, 1),   # candela
    "area":            (2, 0, 0, 0, 0, 0, 0),   # L²
    "volume":          (3, 0, 0, 0, 0, 0, 0),   # L³
    "frequency":       (0, 0, -1, 0, 0, 0, 0),  # hertz = 1/s
    "velocity":        (1, 0, -1, 0, 0, 0, 0),  # L/T
    "acceleration":    (1, 0, -2, 0, 0, 0, 0),  # L/T²
    "momentum":        (1, 1, -1, 0, 0, 0, 0),  # M·v
    "force":           (1, 1, -2, 0, 0, 0, 0),  # newton = M·a
    "energy":          (2, 1, -2, 0, 0, 0, 0),  # joule = force·length
    "action":          (2, 1, -1, 0, 0, 0, 0),  # J·s = energy·time
    "angularMomentum": (2, 1, -1, 0, 0, 0, 0),  # = action
    "power":           (2, 1, -3, 0, 0, 0, 0),  # watt = energy/time
    "pressure":        (-1, 1, -2, 0, 0, 0, 0),  # pascal = force/area
    "charge":          (0, 0, 1, 1, 0, 0, 0),   # coulomb = current·time
}

# Dimension tags that may legitimately stand in for each other, with the
# convention that licenses it. Used by checks 2 and 3.
COMPAT_CLASSES = [
    ({"energy", "mass_"},
     "natural units E = mc² — particle masses are quoted in eV throughout "
     "Validation/ParticlePhysics/"),
    ({"action", "angularMomentum"},
     "definitionally equal in Units.lean (angularMomentum := action)"),
]
# Softer identification: flagged, but at medium, with the convention named.
SOFT_COMPAT = [
    ({"energy", "frequency"},
     "ℏ = 1 convention — E = ℏω identifies energy with frequency "
     "(see LambShiftTest.lean, MHz tagged as energy by design)"),
]


def compat_note(tags):
    """Return (exempt, severity, note) for a set of >1 distinct tags."""
    for cls, why in COMPAT_CLASSES:
        if tags <= cls:
            return True, None, why
    for cls, why in SOFT_COMPAT:
        if tags <= cls:
            return False, "medium", why
    return False, "high", None


# ============================================================
# Prose lexicon for check 2.
#
# Each rule is (regex, suggested Dimension name or None, strength, why).
# Ordered: the FIRST matching rule supplies the suggested dimension; every
# matching rule is recorded in the finding so a wrong suggestion is auditable.
#
# STRENGTH matters because the allowlist has to be able to veto. A "strong"
# cue is a spelled-out physical noun or unit word ("temperature", "voltage",
# "nanometre") — prose that names the measured quantity. A "weak" cue is a
# bare symbol ("T_c", "H₀", "Φ₀") which routinely appears inside the
# *description of a ratio* ("2Δ/(k_B T_c)") where the quantity itself is a
# pure number. A weak cue alone never produces a `high` finding.
# ============================================================
STRONG, WEAK = "strong", "weak"
DIMENSIONFUL_CUES = [
    # --- compound / quotient units, handled before their component tokens ---
    (r"km\s*/\s*s\s*/\s*mpc|hubble\s+(?:constant|parameter)",
     "frequency", STRONG, "expansion rate H₀ (km/s/Mpc) is dimensionally T⁻¹"),
    (r"\bh_?0\b|\bh₀\b", "frequency", WEAK, "H₀ symbol (expansion rate, T⁻¹)"),
    (r"\bjosephson\s+constant\b|frequency\s*/\s*voltage",
     None, STRONG, "Hz/V — compound unit, no named Dimension covers it"),
    (r"\bresistance\b|\bohms?\b|\bkilohms?\b|\bmegohms?\b|\bvon klitzing\b",
     None, STRONG, "resistance L²MT⁻³I⁻² has no named Dimension in Units.lean"),
    (r"\bmagnetic\s+flux\b|\bflux\s+quantum\b|\bwebers?\b|\bfwb\b",
     None, STRONG, "magnetic flux L²MT⁻²I⁻¹ has no named Dimension in Units.lean"),
    (r"\bvoltage\b|\bvolts?\b|\bmicrov\b|\bμv\b|\bµv\b|\bnanovolts?\b",
     None, STRONG,
     "electric potential L²MT⁻³I⁻¹ has no named Dimension in Units.lean"),
    # --- straightforward named dimensions ---
    (r"\btemperatures?\b|\bkelvins?\b|\bcritical\s+temp",
     "temperature_", STRONG, "thermodynamic temperature Θ"),
    (r"\bt_?c\b|\bt_?cmb\b", "temperature_", WEAK, "T_c / T_CMB symbol"),
    (r"\bpressures?\b|\bpascals?\b", "pressure", STRONG, "pressure L⁻¹MT⁻²"),
    (r"m\^\{?-1\}?|\bm⁻¹|cm\^\{?-1\}?|\bcm⁻¹|\binverse\s+met(?:re|er)"
     r"|\bwavenumbers?\b|\bper\s+met(?:re|er)\b",
     None, STRONG,
     "inverse length L⁻¹ has no named Dimension in Units.lean"),
    # The metric ABBREVIATIONS are deliberately NOT listed here, and the
    # omission cost a measured experiment. Adding `\d\s*(?:nm|fm|km|µm|Å)\b`
    # does clear a real false positive — a `Dimension.length_`-tagged proton
    # charge radius written "0.84087 fm ... Lamb shift transition energy of
    # 202.3 meV" is otherwise accused of being an energy — but on the live
    # corpus the same tokens promoted `hensen2015` (a dimensionless CHSH
    # S = 2.42) to `high` because its docstring says the NV centres were
    # "separated by 1.3 km", and pushed three more pure ratios into `medium`.
    # A distance BETWEEN PARTS OF THE APPARATUS is not a cue about the
    # measured quantity, and no regex distinguishes the two. So only cues that
    # NAME the quantity are listed; the abbreviation asymmetry stays a known
    # residual FP class for length-tagged measurements instead.
    (r"\bpenetration\s+depth\b|\bcoherence\s+length\b|\bwavelengths?\b"
     r"|\bnanomet(?:re|er)s?\b|\bmicromet(?:re|er)s?\b|\bfemtomet(?:re|er)s?\b"
     r"|\bangstroms?\b|\bkilomet(?:re|er)s?\b|\bcharge\s+radius\b",
     "length_", STRONG, "a length"),
    (r"\blifetimes?\b|\bhalf-?lives?\b|\bhalf-?life\b|\bdurations?\b"
     r"|\bnanoseconds?\b|\bmicroseconds?\b|\bpicoseconds?\b|\bfemtoseconds?\b"
     # `\bdelays?\b` alone was too broad during calibration: it flagged the
     # PPN γ parameter (Shapiro *delay* test, dimensionless) and the HBT
     # g⁽²⁾(0) correlator (measured at zero *delay*). Only the compounds.
     r"|\bmean\s+life\b|\btime[- ]lags?\b|\btime[- ]delays?\b"
     r"|\barrival[- ]times?\b",
     "time_", STRONG, "a time"),
    (r"\bwatts?\b|\bpower\s+output\b|\bradiated\s+power\b|\bsolar\s+luminosity\b",
     "power", STRONG, "power L²MT⁻³"),
    (r"\benergy\b|\benergies\b|\belectron-?volts?\b|\bgevs?\b|\bmevs?\b"
     r"|\bkevs?\b|\btevs?\b|\bjoules?\b",
     "energy", STRONG, "an energy"),
    (r"\bmass(?:es)?\b|\bkilograms?\b|\bsolar\s+mass", "mass_", STRONG, "a mass"),
    # NOTE the digit requirement on the hertz abbreviations. On a case-folded
    # context `\bghz\b` also matches **GHZ** (Greenberger-Horne-Zeilinger),
    # which is how MerminGHZTest.lean's dimensionless correlator was flagged
    # as a frequency during calibration. "10 GHz" is a frequency; "GHZ state"
    # is not.
    (r"\bfrequenc(?:y|ies)\b|\bhertz\b|\d\s*(?:ghz|mhz|khz|thz|hz)\b"
     r"|\bops\s*/\s*s(?:ec)?\b|\bops\s+per\s+sec|\bper\s+second\b",
     "frequency", STRONG, "a frequency T⁻¹ (a rate)"),
    (r"\brates?\b", "frequency", WEAK,
     "the word 'rate' (the project's own V4 rate-tag standard treats ops/s "
     "and Hz as frequency, SolarComputeTest / SpectralTest)"),
]

# The named dimensions this lexicon is capable of *suggesting* — and therefore
# the only ones it is entitled to *contradict* (see check 2's named-tag branch).
SUPPORTABLE_TAGS = {s for _p, s, _st, _w in DIMENSIONFUL_CUES if s}

# Genuinely dimensionless in SI — see the docstring for the justification of
# every family here. A hit vetoes a `high` down to `ambiguous`/medium.
DIMENSIONLESS_ALLOW = [
    (r"\bratios?\b|\bfractions?\b|\bquotients?\b", "a ratio of like quantities"),
    (r"\bdimensionless\b|\bpure\s+number\b|\bunitless\b", "stated dimensionless"),
    (r"\bangular\s+size\b|\bangles?\b|\bangular\b|\bradians?\b|\bsteradians?\b"
     r"|\barcsec|\bdegrees?\b|\bmilliarcsec|\bmicroarcsec",
     "SI treats plane/solid angle as dimension 1"),
    (r"\bsigma\b|\bσ\b|\bsignificance\b|\bchi-?squared\b|\bχ²|\bp-?value\b"
     r"|\bdegrees\s+of\s+freedom\b|\bconfidence\s+level\b",
     "a statistical quantity"),
    (r"\bchsh\b|\bs-?value\b|\bbell\s+parameter\b", "CHSH S is a correlator sum"),
    (r"\bvisibilit(?:y|ies)\b|\bfidelit(?:y|ies)\b|\bpurit(?:y|ies)\b"
     r"|\bconcurrence\b|\bcontrast\b",
     "a normalised quantum figure of merit"),
    (r"\bfine[- ]structure\b|\balpha_?s\b|\bα_?s\b|\bcoupling\s+constant\b"
     r"|\bsin.?2.?θ_?w\b|\bweak\s+mixing\b|\bgauge\s+coupling\b",
     "a dimensionless coupling"),
    (r"\bbranching\s+(?:fraction|ratio)\b|\befficienc(?:y|ies)\b"
     r"|\byields?\b|\babundances?\b|\bprobabilit(?:y|ies)\b",
     "a fraction of unity"),
    (r"\bbits?\b|\bnats?\b|\bshannons?\b|\bcounts?\b|\bnumber\s+of\b"
     r"|\borders?\s+of\s+magnitude\b|\bexponents?\b|\bdigits?\b",
     "a count or information measure"),
    (r"\bg\s*-\s*2\b|\bg-?factor\b|\banomalous\s+magnetic\s+moment\b"
     r"|\banomaly\b|\ba_?e\b|\ba_?μ\b|\ba_?mu\b",
     "(g−2)/2 is dimensionless by construction"),
    (r"\bindex\b|\bindices\b|\bredshifts?\b|\beccentricit(?:y|ies)\b"
     r"|\bω_?[λmb]\b|\bomega_?[λmb]\b|\bdensity\s+parameter\b|\bn_?s\b",
     "an index / density parameter"),
    (r"\blog_?10\b|\blog\b|\blogarithm|\bdex\b|\bdecades?\b",
     "the logarithm of a quantity is a pure number"),
    (r"\bcoefficients?\b|\bprefactors?\b|\bmultipliers?\b",
     "a coefficient / prefactor"),
    (r"\bcorrelations?\b|\basymmetr(?:y|ies)\b|\bpolarisations?\b"
     r"|\bpolarizations?\b|\bper\s*cent\b|\bpercent\b|\bppm\b|\bppb\b",
     "a normalised or relative quantity"),
    (r"\brelative\b|\bnormalis|\bnormaliz|\bin\s+units\s+of\b"
     r"|\bnatural\s+units\b|\bplanck\s+units\b|\bscaled\s+by\b",
     "explicitly relative / in units of another quantity"),
]

# ============================================================
# Lean text utilities
# ============================================================


def strip_comments(s):
    """Strip block (/- -/) and line (--) comments, preserving line layout."""
    out = []
    depth = 0
    i = 0
    while i < len(s):
        if depth == 0 and s[i:i + 2] == "/-":
            depth = 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "/-":
            depth += 1
            i += 2
            continue
        if depth > 0 and s[i:i + 2] == "-/":
            depth -= 1
            i += 2
            continue
        if depth == 0:
            out.append(s[i])
        else:
            out.append("\n" if s[i] == "\n" else " ")
        i += 1
    s = "".join(out)
    return re.sub(r"--.*$", "", s, flags=re.MULTILINE)


def find_lean_files(root):
    result = []
    for dirpath, _dirs, files in os.walk(root):
        for f in files:
            if f.endswith(".lean"):
                result.append(os.path.join(dirpath, f))
    return sorted(result)


def read_file(fp):
    try:
        with open(fp, "r", encoding="utf-8", errors="replace") as fh:
            return fh.read()
    except OSError as e:
        print(f"WARNING: skipped unreadable file {fp}: {e}", file=sys.stderr)
        return None


def is_suppressed(raw_lines, decl_line):
    """`dimensionless-by-design` within 4 lines above (or on) `decl_line`
    (1-indexed)."""
    return any(
        SUPPRESS_MARKER in raw_lines[j]
        for j in range(max(0, decl_line - 5), min(decl_line, len(raw_lines)))
    )


OPEN_BR = "([{⟨⦃"
CLOSE_BR = ")]}⟩⦄"


def split_top_level(text, seps):
    """Split `text` on any separator in `seps` at bracket depth 0."""
    parts, buf, depth = [], [], 0
    i = 0
    while i < len(text):
        c = text[i]
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth = max(0, depth - 1)
        if depth == 0 and c in seps:
            parts.append("".join(buf))
            buf = []
        else:
            buf.append(c)
        i += 1
    parts.append("".join(buf))
    return parts


def find_split(sig):
    """(first depth-0 ':', first depth-0 ':=') — either may be None."""
    depth = 0
    colon = None
    i = 0
    while i < len(sig):
        c = sig[i]
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth = max(0, depth - 1)
        elif c == ":" and depth == 0:
            if sig[i:i + 2] == ":=":
                return colon, i
            if colon is None:
                colon = i
        i += 1
    return colon, None


# ============================================================
# CHECK 1 — named-dimension arithmetic audit
# ============================================================

# The DEFINITION HEADER is matched first, and the body is parsed separately,
# because the body is routinely written on the NEXT line:
#     def Dimension.dimensionless : Dimension :=
#       ⟨0, 0, 0, 0, 0, 0, 0⟩
# is exactly how `Units.lean` writes the single most load-bearing dimension in
# the tree (179 of 257 Measurements carry it). A single-line-only pattern
# skipped it SILENTLY — not even an `unparsed-dimension-literal` row — so the
# base-table audit was covering 20 of 21 names while reporting nothing. Any
# header that reaches this code and still fails to parse is now recorded with
# `tuple = None`, which surfaces as an informational finding; the check can no
# longer go partially dead without saying so.
DIM_DEF_HEAD_RE = re.compile(
    r"^[ \t]*" + DECL_PREFIX + r"def\s+Dimension\.(?P<name>[A-Za-z_][\w']*)"
    r"\s*:\s*Dimension\s*:=\s*(?P<body>.*)$")
DIM_BODY_TUPLE_RE = re.compile(r"^⟨(?P<tuple>[^⟩]*)⟩")
DIM_BODY_ALIAS_RE = re.compile(r"^Dimension\.(?P<target>[A-Za-z_][\w']*)\s*$")
# How many following lines to absorb while the body is still empty.
DIM_BODY_LOOKAHEAD = 3
# Bare (binder-free) theorem/lemma header: `theorem Dimension.foo :`. Lemmas
# with binders are deliberately not matched — the Dimension algebra lemmas
# this check audits are all closed statements over named dimensions.
DIM_LEMMA_HEAD_RE = re.compile(
    r"^[ \t]*" + ATTRS + MODIFIERS + r"(?:theorem|lemma)\s+"
    r"(?P<lname>[\w'.₀-₉]+)\s*:\s*(?P<rest>.*)$")
COMPONENT_CONCL_RE = re.compile(
    r"^Dimension\.(?P<dim>[A-Za-z_][\w']*)\."
    r"(?P<comp>" + "|".join(COMPONENTS) + r")\s*=\s*(?P<rhs>-?\d+)$")


def parse_int(tok):
    tok = tok.strip().replace("−", "-").replace("(", "").replace(")", "")
    m = re.fullmatch(r"-?\d+", tok)
    return int(m.group(0)) if m else None


def resolve_dim_defs(file_cache):
    """Return {name: {'tuple': tuple|None, 'alias': str|None, 'file', 'line'}}."""
    defs = {}
    for fp, (raw, _clean) in sorted(file_cache.items()):
        lines = raw.split("\n")
        for idx, line in enumerate(lines):
            m = DIM_DEF_HEAD_RE.match(line)
            if not m:
                continue
            body = m.group("body").strip()
            k = idx
            while not body and k + 1 < len(lines) and k - idx < DIM_BODY_LOOKAHEAD:
                k += 1
                body = lines[k].strip()
            entry = {"tuple": None, "alias": None, "file": fp, "line": idx + 1,
                     "raw": (line.strip() if m.group("body").strip()
                             else f"{line.strip()} {body}")[:200]}
            tm = DIM_BODY_TUPLE_RE.match(body)
            am = DIM_BODY_ALIAS_RE.match(body)
            if tm:
                vals = [parse_int(t) for t in tm.group("tuple").split(",")]
                if len(vals) == 7 and None not in vals:
                    entry["tuple"] = tuple(vals)
            elif am:
                entry["alias"] = am.group("target")
            defs[m.group("name")] = entry
    # Resolve aliases transitively (depth-capped against cycles).
    for name in defs:
        seen, cur = set(), name
        for _ in range(8):
            e = defs.get(cur)
            if e is None or e["tuple"] is not None or e["alias"] is None:
                break
            if cur in seen:
                break
            seen.add(cur)
            cur = e["alias"]
        tgt = defs.get(cur)
        if defs[name]["tuple"] is None and tgt and tgt["tuple"] is not None:
            defs[name]["tuple"] = tgt["tuple"]
    return defs


def eval_dim_expr(expr, resolved):
    """Evaluate a sum/difference of `Dimension.<name>` / `0` / `n • d`.
    Returns a 7-tuple, or None when the expression is not in the fragment."""
    expr = expr.strip()
    if not expr:
        return None
    total = [0] * 7
    # Split into signed terms at depth 0.
    terms, sign, buf, depth = [], 1, [], 0
    i = 0
    while i < len(expr):
        c = expr[i]
        if c in OPEN_BR:
            depth += 1
        elif c in CLOSE_BR:
            depth = max(0, depth - 1)
        if depth == 0 and c in "+-" and buf and "".join(buf).strip():
            terms.append((sign, "".join(buf)))
            sign = 1 if c == "+" else -1
            buf = []
            i += 1
            continue
        buf.append(c)
        i += 1
    terms.append((sign, "".join(buf)))
    for sgn, term in terms:
        t = term.strip().strip("()").strip()
        if not t:
            return None
        if t in ("0", "(0 : Dimension)", "0 : Dimension"):
            continue
        m = re.fullmatch(r"(?:\((-?\d+)\s*:\s*ℤ\)|(-?\d+))\s*[•·]\s*(.+)", t)
        scale = 1
        if m:
            scale = int(m.group(1) if m.group(1) is not None else m.group(2))
            t = m.group(3).strip()
        m = re.fullmatch(r"Dimension\.([A-Za-z_][\w']*)", t)
        if not m:
            return None
        entry = resolved.get(m.group(1))
        if entry is None or entry["tuple"] is None:
            return None
        for k in range(7):
            total[k] += sgn * scale * entry["tuple"][k]
    return tuple(total)


def check_base_table(file_cache):
    """Checks 1 / 1b / 1c."""
    findings = []
    resolved = resolve_dim_defs(file_cache)
    raws = {fp: raw.split("\n") for fp, (raw, _c) in file_cache.items()}

    def rel(fp):
        return (os.path.relpath(fp, PROJECT_DIR)
                if fp.startswith(PROJECT_DIR) else fp)

    # --- 1: tuples vs the SI table ---
    for name, e in sorted(resolved.items()):
        if is_suppressed(raws[e["file"]], e["line"]):
            continue
        expected = SI_TABLE.get(name)
        if e["tuple"] is None:
            findings.append({
                "decl": f"Dimension.{name}", "file": rel(e["file"]),
                "line": e["line"], "check": "unparsed-dimension-literal",
                "severity": "informational",
                "detail": "definition body is not a literal 7-tuple or a "
                          "`Dimension.<name>` alias — not audited",
                "source": e["raw"][:160]})
            continue
        if expected is None:
            findings.append({
                "decl": f"Dimension.{name}", "file": rel(e["file"]),
                "line": e["line"], "check": "unaudited-named-dimension",
                "severity": "informational",
                "detail": f"no SI reference tuple for `{name}` in this "
                          f"script's table — extend SI_TABLE to audit it",
                "source": e["raw"][:160]})
            continue
        if tuple(e["tuple"]) != expected:
            diff = ", ".join(
                f"{COMPONENTS[k]} {e['tuple'][k]} vs {expected[k]}"
                for k in range(7) if e["tuple"][k] != expected[k])
            findings.append({
                "decl": f"Dimension.{name}", "file": rel(e["file"]),
                "line": e["line"], "check": "si-table-mismatch",
                "severity": "critical",
                "detail": f"declared {tuple(e['tuple'])} but SI says "
                          f"{expected} ({diff}) — every downstream tag and "
                          f"every dimensional argument inherits this",
                "source": e["raw"][:160]})

    # --- 1b: component simp lemmas / 1c: arithmetic lemmas ---
    # Both shapes are routinely written across two lines in Units.lean
    # (`theorem Dimension.frequency_add_time :` / newline / the equation), so
    # continuation lines are joined BEFORE any pattern is applied. Getting
    # this wrong makes the whole sub-check silently dead.
    for fp, (raw, clean) in sorted(file_cache.items()):
        raw_lines = raws[fp]
        clean_lines = clean
        for i, line in enumerate(clean_lines):
            m = DIM_LEMMA_HEAD_RE.match(line)
            if not m:
                continue
            body = m.group("rest")
            j = i
            while ":=" not in body and j + 1 < len(clean_lines) and j < i + 6:
                j += 1
                body += " " + clean_lines[j].strip()
            if ":=" not in body:
                continue
            concl = re.sub(r"\s+", " ", body.split(":=")[0]).strip()
            if "Dimension." not in concl:
                continue
            if concl.count("=") != 1 or "∀" in concl or "→" in concl:
                continue
            if is_suppressed(raw_lines, i + 1):
                continue
            lname = m.group("lname")

            cm = COMPONENT_CONCL_RE.match(concl)
            if cm:
                entry = resolved.get(cm.group("dim"))
                if entry is None or entry["tuple"] is None:
                    continue
                idx = COMPONENTS.index(cm.group("comp"))
                claimed = int(cm.group("rhs"))
                if entry["tuple"][idx] != claimed:
                    findings.append({
                        "decl": lname, "file": rel(fp), "line": i + 1,
                        "check": "component-lemma-mismatch",
                        "severity": "critical",
                        "detail": f"asserts Dimension.{cm.group('dim')}."
                                  f"{cm.group('comp')} = {claimed}, but the "
                                  f"definition gives {entry['tuple'][idx]}",
                        "source": concl[:160]})
                continue

            lhs, rhs = concl.split("=")
            lv = eval_dim_expr(lhs, resolved)
            rv = eval_dim_expr(rhs, resolved)
            if lv is None or rv is None or lv == rv:
                continue
            findings.append({
                "decl": lname, "file": rel(fp), "line": i + 1,
                "check": "dimension-lemma-false",
                "severity": "critical",
                "detail": f"asserted equality evaluates to {lv} = {rv} on the "
                          f"parsed definitions — the lemma is dimensionally "
                          f"false (or one of the definitions is wrong)",
                "source": concl[:160]})
    return findings, resolved


# ============================================================
# CHECK 2 — Measurement literal parsing + tag classification
# ============================================================

MEAS_HEADER_RE = re.compile(
    r"^(?P<indent>[ \t]*)" + DECL_PREFIX +
    r"def\s+(?P<name>[A-Za-z_][\w'.₀-₉]*)\s*:\s*Measurement\b")
TOP_DECL_RE = re.compile(
    r"^(?:/-|@\[|" + MODIFIERS +
    r"(?:def|theorem|lemma|abbrev|axiom|instance|class|structure|inductive"
    r"|opaque|example|namespace|end|open|section|#)\b)")
FIELD_RE = re.compile(r"^\s*(?P<field>[A-Za-z_][\w']*)\s*:=\s*(?P<val>.*)$")
DIM_TAG_RE = re.compile(r"Dimension\.(?P<tag>[A-Za-z_][\w']*)")


def collect_docstring(raw_lines, header_idx):
    """Gather the `/-- … -/` docstring immediately above `header_idx`."""
    j = header_idx - 1
    while j >= 0 and raw_lines[j].strip().startswith("@["):
        j -= 1
    if j < 0 or not raw_lines[j].rstrip().endswith("-/"):
        return ""
    end = j
    while j >= 0 and "/--" not in raw_lines[j]:
        j -= 1
        if end - j > 40:
            return ""
    if j < 0:
        return ""
    return " ".join(x.strip() for x in raw_lines[j:end + 1])


def parse_measurements(file_cache):
    """Parse `def <name> : Measurement where/:= {…}` blocks."""
    records = []
    for fp, (raw, _clean) in sorted(file_cache.items()):
        raw_lines = raw.split("\n")
        rel = (os.path.relpath(fp, PROJECT_DIR)
               if fp.startswith(PROJECT_DIR) else fp)
        for i, line in enumerate(raw_lines):
            m = MEAS_HEADER_RE.match(line)
            if not m:
                continue
            rec = {"name": m.group("name"), "file": rel, "line": i + 1,
                   "fields": {}, "field_comments": {}, "block_comments": [],
                   "dimension": None, "dimension_line": None,
                   "docstring": collect_docstring(raw_lines, i)}
            for k in range(i + 1, min(len(raw_lines), i + 45)):
                ln = raw_lines[k]
                if ln.strip() and TOP_DECL_RE.match(ln):
                    break
                body, _, comment = ln.partition("--")
                fm = FIELD_RE.match(body)
                if not fm:
                    # A standalone comment line inside the literal. These
                    # carry the author's own dimensional reasoning
                    # ("-- V4: watts is power.") and are the most reliable
                    # evidence in the block, so they belong in the context.
                    if comment.strip() and not body.strip():
                        rec["block_comments"].append(comment.strip())
                    continue
                fname = fm.group("field")
                rec["fields"][fname] = fm.group("val").strip()
                if comment.strip():
                    rec["field_comments"][fname] = comment.strip()
                if fname == "dimension":
                    dm = DIM_TAG_RE.search(fm.group("val"))
                    rec["dimension"] = dm.group("tag") if dm else None
                    rec["dimension_line"] = k + 1
                    break
            if rec["dimension"] is not None:
                records.append(rec)
    return records


def context_string(rec):
    """The prose the classifier reads: def name + docstring + citation
    fields + every trailing `--` comment in the literal."""
    parts = [rec["name"].replace("_", " "), rec["docstring"]]
    for f in ("experimentName", "source"):
        parts.append(rec["fields"].get(f, ""))
    parts.extend(rec["field_comments"].values())
    parts.extend(rec.get("block_comments", []))
    return re.sub(r"\s+", " ", " ".join(parts)).lower()


def classify_context(ctx):
    """Return (dimensionful_hits, allow_hits): hits are (suggested, strength,
    why) triples, allow_hits are reason strings."""
    dimensionful = [(sug, strength, why)
                    for pat, sug, strength, why in DIMENSIONFUL_CUES
                    if re.search(pat, ctx)]
    allow = [why for pat, why in DIMENSIONLESS_ALLOW if re.search(pat, ctx)]
    return dimensionful, allow


def check_measurements(records, file_cache):
    findings = []
    coverage = {}
    dimensionless_split = {"allowlisted": 0, "flagged": 0, "unclassified": 0,
                           "suppressed": 0}
    suppressed = 0
    raws = {}
    for fp, (raw, _c) in file_cache.items():
        key = (os.path.relpath(fp, PROJECT_DIR)
               if fp.startswith(PROJECT_DIR) else fp)
        raws[key] = raw.split("\n")

    for rec in records:
        tag = rec["dimension"]
        coverage[tag] = coverage.get(tag, 0) + 1
        lines = raws.get(rec["file"], [])
        supp = (is_suppressed(lines, rec["line"])
                or (rec["dimension_line"] is not None
                    and is_suppressed(lines, rec["dimension_line"])))
        if supp:
            suppressed += 1
            if tag == "dimensionless":
                dimensionless_split["suppressed"] += 1
            continue
        ctx = context_string(rec)
        dimensionful, allow = classify_context(ctx)

        strong = [h for h in dimensionful if h[1] == STRONG]

        if tag == "dimensionless":
            # Allowlist + no strong cue  -> genuinely dimensionless, clean.
            # Allowlist + strong cue     -> ambiguous (medium).
            # No allowlist + strong cue  -> mis-tagged (high).
            # No allowlist + weak only   -> ambiguous (medium).
            if not dimensionful or (allow and not strong):
                dimensionless_split[
                    "allowlisted" if allow else "unclassified"] += 1
                continue
            # SUGGESTION PRECEDENCE. `DIMENSIONFUL_CUES` is ordered so that the
            # compound/quotient rules (K_J = Hz/V, R_K = Ω, Φ₀ = Wb, µV, m⁻¹)
            # come FIRST and deliberately suggest `None` — no named Dimension
            # covers them. Picking the first non-None suggestion defeated
            # exactly those rules: `von_klitzing_1980_original` (25812.8 Ω) was
            # told to "use `Dimension.energy`" because its own excuse comment
            # says "not in length/time/energy basis", and both Josephson
            # constants (Hz/V) were told to use `Dimension.frequency`. The
            # accusation was right and the remedy was wrong, which is the more
            # dangerous half. The highest-precedence STRONG cue now wins
            # outright, `None` included.
            ordered = strong if strong else dimensionful
            suggested = ordered[0][0] if ordered else None
            why = "; ".join(w for _s, _st, w in dimensionful)
            dimensionless_split["flagged"] += 1
            if allow:
                findings.append({
                    "decl": rec["name"], "file": rec["file"],
                    "line": rec["line"],
                    "check": "mistagged-dimensionless-ambiguous",
                    "severity": "medium",
                    "detail": f"tagged dimensionless; prose carries a "
                              f"dimensionful cue ({why}) AND a dimensionless "
                              f"cue ({'; '.join(allow)}) — the tag may be "
                              f"right, but nothing in-source says which",
                    "suggested_dimension": suggested,
                    "experimentName": rec["fields"].get("experimentName", "")[:120],
                    "context_cue": why[:200]})
            elif not strong:
                findings.append({
                    "decl": rec["name"], "file": rec["file"],
                    "line": rec["line"],
                    "check": "mistagged-dimensionless-ambiguous",
                    "severity": "medium",
                    "detail": f"tagged dimensionless; the only dimensionful "
                              f"cue is a bare symbol ({why}), which is weak "
                              f"evidence — confirm by hand",
                    "suggested_dimension": suggested,
                    "experimentName": rec["fields"].get("experimentName", "")[:120],
                    "context_cue": why[:200]})
            else:
                findings.append({
                    "decl": rec["name"], "file": rec["file"],
                    "line": rec["line"], "check": "mistagged-dimensionless",
                    "severity": "high",
                    "detail": f"tagged `Dimension.dimensionless`, but the "
                              f"measurement denotes a dimensionful quantity: "
                              f"{why}"
                              + (f" — use `Dimension.{suggested}`"
                                 if suggested else
                                 " — no named Dimension covers it; either add "
                                 "one to Units.lean or record the convention "
                                 "with a `dimensionless-by-design` comment"),
                    "suggested_dimension": suggested,
                    "experimentName": rec["fields"].get("experimentName", "")[:120],
                    "context_cue": why[:200]})
            continue

        # Named tag: does the prose contradict it? Only STRONG cues may
        # contradict an explicit named tag — the author already made a
        # positive choice, so the bar for overruling it is higher — and any
        # cue at all (strong OR weak) that *supports* the tag clears it.
        # Without the weak-support clause, `sun_landauer_rate_measurement`
        # (tagged `frequency`, docstring mentioning T_eff = 5772 K) is flagged
        # as a temperature. Its own in-block comment says "ops/s is a rate ->
        # frequency", and the author is right.
        supporting = {s for s, _st, _w in dimensionful if s}
        suggestions = {s for s, _st, _w in strong if s}
        if not suggestions or tag in supporting:
            continue
        # ONLY ACCUSE A TAG THE LEXICON COULD HAVE EXONERATED. The clearance
        # test above is `tag in supporting` — but 12 of the 21 named
        # dimensions (area, volume, velocity, acceleration, momentum, force,
        # action, angularMomentum, charge, current_, amount_, luminosity_)
        # have NO cue rule that can ever suggest them, so they can never be
        # supported and were permanently accusable. Measured cost of the
        # asymmetry: a `Dimension.area`-tagged ttbar cross section whose
        # docstring says "at 13 TeV" — the standard way every cross section in
        # physics is written — was reported `high`, "the prose denotes an
        # energy". The tag was correct. Undersell beats oversell
        # (CLAUDE.md core principle 5): if the lexicon cannot speak for a tag,
        # it does not get to speak against it.
        if tag not in SUPPORTABLE_TAGS:
            continue
        tags = suggestions | {tag}
        exempt, sev, note = compat_note(tags)
        if exempt or len(suggestions) > 1:
            # >1 competing suggestion: the prose is too noisy to accuse.
            continue
        findings.append({
            "decl": rec["name"], "file": rec["file"], "line": rec["line"],
            "check": "mistagged-wrong-dimension",
            "severity": sev or "high",
            "detail": f"tagged `Dimension.{tag}` but the prose denotes "
                      f"{'; '.join(w for _s, _st, w in strong)}"
                      + (f" (soft convention: {note})" if note else ""),
            "suggested_dimension": sorted(suggestions)[0],
            "experimentName": rec["fields"].get("experimentName", "")[:120],
            "context_cue": "; ".join(w for _s, _st, w in strong)[:200]})

    total = sum(coverage.values())
    dimless = coverage.get("dimensionless", 0)
    cov = {
        "measurements_parsed": total,
        "by_dimension": dict(sorted(coverage.items(),
                                    key=lambda kv: (-kv[1], kv[0]))),
        "dimensionless_count": dimless,
        "dimensionless_fraction": round(dimless / total, 4) if total else 0.0,
        "dimensionless_breakdown": dimensionless_split,
        "suppressed": suppressed,
    }
    return findings, cov


# ============================================================
# CHECK 3 — comparison homogeneity
# ============================================================

MEAS_FIELD_REF_RE = re.compile(
    r"\b(?P<m>[A-Za-z_][\w'₀-₉]*)\.(?:value|uncertainty|interval|lower|upper"
    r"|consistentWith|addValues|subValues|scaleValue)\b")
MEAS_FUNC_REF_RE = re.compile(
    r"\bMeasurement\.(?:addValues|subValues)\s+(?P<a>[A-Za-z_][\w'₀-₉]*)"
    r"\s+(?P<b>[A-Za-z_][\w'₀-₉]*)")
REL_OP_RE = re.compile(r"[=<>≤≥≠+\-*/]|⊆|∈|∉")
THEOREM_HEAD_RE = re.compile(
    r"^(?P<indent>[ \t]*)" + ATTRS + MODIFIERS +
    r"(?P<kind>theorem|lemma|example)\s+(?P<name>[^\s:({\[⟨]*)")


def build_measurement_map(records):
    """base name -> dimension tag; ambiguous names are dropped."""
    m, ambiguous = {}, set()
    for rec in records:
        base = rec["name"].split(".")[-1]
        if base in m and m[base] != rec["dimension"]:
            ambiguous.add(base)
        m[base] = rec["dimension"]
    for a in ambiguous:
        m.pop(a, None)
    return m, sorted(ambiguous)


def check_comparisons(file_cache, meas_map):
    findings = []
    statements = 0
    for fp, (raw, clean) in sorted(file_cache.items()):
        rel = (os.path.relpath(fp, PROJECT_DIR)
               if fp.startswith(PROJECT_DIR) else fp)
        raw_lines = raw.split("\n")
        clean_lines = clean
        n = len(clean_lines)
        i = 0
        while i < n:
            m = THEOREM_HEAD_RE.match(clean_lines[i])
            if not m:
                i += 1
                continue
            decl_line = i + 1
            combined = clean_lines[i]
            j = i + 1
            colon, assign = find_split(combined)
            while assign is None and j < n and j < i + 60:
                if THEOREM_HEAD_RE.match(clean_lines[j]):
                    break
                combined += "\n" + clean_lines[j]
                j += 1
                colon, assign = find_split(combined)
            i = max(j, i + 1)
            if colon is None:
                continue
            end = assign if assign is not None else len(combined)
            concl = combined[colon + 1:end]
            statements += 1
            if is_suppressed(raw_lines, decl_line):
                continue
            name = m.group("name") or "<example>"
            for chunk in split_top_level(concl, "∧∨"):
                refs = {r.group("m") for r in MEAS_FIELD_REF_RE.finditer(chunk)}
                for r in MEAS_FUNC_REF_RE.finditer(chunk):
                    refs.add(r.group("a"))
                    refs.add(r.group("b"))
                known = {r: meas_map[r] for r in refs if r in meas_map}
                tags = set(known.values())
                if len(tags) < 2 or not REL_OP_RE.search(chunk):
                    continue
                exempt, sev, note = compat_note(tags)
                if exempt:
                    continue
                # A dimensionless factor multiplying a dimensioned quantity is
                # perfectly homogeneous (`m_p = m_e * (m_p/m_e)`). When the
                # only extra tag is `dimensionless` AND the conjunct contains
                # a product or quotient, the statement is probably fine — the
                # residual interest is whether the "dimensionless" operand
                # really is dimensionless (SpectralTest's `rydberg_constant`
                # is in m⁻¹). Report at medium, with that reading spelled out.
                if (tags - {"dimensionless"}) and "dimensionless" in tags \
                        and len(tags - {"dimensionless"}) == 1 \
                        and re.search(r"[*/]|·", chunk):
                    sev = "medium"
                    note = ("a dimensionless factor scaling a dimensioned "
                            "quantity is homogeneous — check instead whether "
                            "the dimensionless-tagged operand really is "
                            "dimensionless")
                findings.append({
                    "decl": name, "file": rel, "line": decl_line,
                    "check": "inhomogeneous-comparison",
                    "severity": sev or "high",
                    "detail": "statement relates measurements carrying "
                              "different Dimension tags: "
                              + ", ".join(f"{k} [{v}]"
                                          for k, v in sorted(known.items()))
                              + (f" (soft convention: {note})" if note else ""),
                    "tags": sorted(tags),
                    "statement_preview": re.sub(r"\s+", " ", chunk).strip()[:200],
                })
    return findings, statements


# ============================================================
# CHECK 4 — bound-vs-measurement provenance (ADVISORY)
# ============================================================

BOUND_RE = re.compile(r"^\s*theoreticalBound\s*:=\s*(?P<expr>.*?)\s*$")
MEASFIELD_RE = re.compile(r"^\s*measurement\s*:=\s*(?P<m>[\w'.₀-₉]+)")
NUMERIC_BOUND_RE = re.compile(r"^Set\.(?:Icc|Ico|Ioc|Ioo|Iic|Iio|Ici|Ioi)\s"
                              r"[^A-Za-z]*$")


def check_bounds(file_cache, meas_map):
    findings = []
    instances = 0
    for fp, (raw, clean) in sorted(file_cache.items()):
        rel = (os.path.relpath(fp, PROJECT_DIR)
               if fp.startswith(PROJECT_DIR) else fp)
        raw_lines = raw.split("\n")
        for i, line in enumerate(clean):
            bm = BOUND_RE.match(line)
            if not bm:
                continue
            expr = bm.group("expr")
            meas = None
            for k in range(max(0, i - 6), min(len(clean), i + 7)):
                mm = MEASFIELD_RE.match(clean[k])
                if mm:
                    meas = mm.group("m").split(".")[-1]
                    break
            if meas is None:
                continue
            instances += 1
            tag = meas_map.get(meas)
            if tag is None or is_suppressed(raw_lines, i + 1):
                continue
            other = {r.group("m") for r in MEAS_FIELD_REF_RE.finditer(expr)}
            other |= {t for t in re.findall(r"\b([A-Za-z_][\w'₀-₉]*)\b", expr)
                      if t in meas_map and t != meas}
            other_tags = {meas_map[o] for o in other if o in meas_map}
            if other_tags and other_tags != {tag}:
                exempt, _sev, note = compat_note(other_tags | {tag})
                if exempt:
                    continue
                findings.append({
                    "decl": meas, "file": rel, "line": i + 1,
                    "check": "bound-measurement-dimension-mismatch",
                    "severity": "medium", "advisory": True,
                    "detail": f"theoretical bound is built from measurements "
                              f"tagged {sorted(other_tags)} while the paired "
                              f"measurement `{meas}` is tagged `{tag}`"
                              + (f" ({note})" if note else ""),
                    "bound_preview": re.sub(r"\s+", " ", expr).strip()[:160]})
            elif tag != "dimensionless" and NUMERIC_BOUND_RE.match(
                    re.sub(r"\s+", " ", expr).strip() + " "):
                findings.append({
                    "decl": meas, "file": rel, "line": i + 1,
                    "check": "bare-numeric-bound-for-dimensionful-measurement",
                    "severity": "informational", "advisory": True,
                    "detail": f"measurement `{meas}` is tagged `{tag}` but the "
                              f"theoretical bound is a bare numeric interval "
                              f"with no unit provenance — the comparison is "
                              f"only meaningful in the measurement's implicit "
                              f"unit, which is nowhere machine-checked",
                    "bound_preview": re.sub(r"\s+", " ", expr).strip()[:160]})
    return findings, instances


# ============================================================
# Report assembly
# ============================================================

def run_scan(scan_root):
    files = find_lean_files(scan_root)
    file_cache = {}
    for fp in files:
        content = read_file(fp)
        if content is None:
            continue
        file_cache[fp] = (content, strip_comments(content).split("\n"))

    base_findings, resolved = check_base_table(file_cache)
    records = parse_measurements(file_cache)
    meas_findings, coverage = check_measurements(records, file_cache)
    meas_map, ambiguous = build_measurement_map(records)
    cmp_findings, statements = check_comparisons(file_cache, meas_map)
    bound_findings, instances = check_bounds(file_cache, meas_map)

    all_f = base_findings + meas_findings + cmp_findings + bound_findings
    by_sev = {}
    for f in all_f:
        by_sev[f["severity"]] = by_sev.get(f["severity"], 0) + 1

    report = {
        "generated": datetime.now(timezone.utc).isoformat(),
        "root": (os.path.relpath(scan_root, PROJECT_DIR)
                 if scan_root.startswith(PROJECT_DIR) else scan_root),
        "base_table_findings": base_findings,
        "measurement_findings": meas_findings,
        "comparison_findings": cmp_findings,
        "bound_findings": bound_findings,
        "coverage": coverage,
        "stats": {
            "files_scanned": len(file_cache),
            "named_dimensions_parsed": len(resolved),
            "si_table_entries": len(SI_TABLE),
            "measurements_parsed": len(records),
            "statements_scanned": statements,
            "testable_prediction_instances": instances,
            "ambiguous_measurement_names": ambiguous,
            "findings_total": len(all_f),
            "by_severity": by_sev,
            "gating_findings": by_sev.get("critical", 0) + by_sev.get("high", 0),
        },
    }
    return report


def print_human(report):
    s = report["stats"]
    print("=" * 72)
    print(f"DIMENSIONAL HOMOGENEITY — {s['findings_total']} findings "
          f"({s['by_severity'].get('critical', 0)} critical, "
          f"{s['by_severity'].get('high', 0)} high, "
          f"{s['by_severity'].get('medium', 0)} medium, "
          f"{s['by_severity'].get('informational', 0)} informational)")
    print(f"  scanned: {s['files_scanned']} files / "
          f"{s['named_dimensions_parsed']} named dimensions / "
          f"{s['measurements_parsed']} Measurements / "
          f"{s['statements_scanned']} statements")
    print("=" * 72)
    sections = [
        ("1. BASE TABLE / DIMENSION LEMMAS", report["base_table_findings"]),
        ("2. MEASUREMENT TAGS", report["measurement_findings"]),
        ("3. COMPARISON HOMOGENEITY", report["comparison_findings"]),
        ("4. BOUND PROVENANCE (advisory)", report["bound_findings"]),
    ]
    order = {"critical": 0, "high": 1, "medium": 2, "informational": 3}
    for title, fs in sections:
        if not fs:
            continue
        print(f"\n{title} — {len(fs)}")
        for f in sorted(fs, key=lambda x: (order.get(x["severity"], 9),
                                           x["file"], x["line"])):
            print(f"  {f['severity'].upper():14s} {f['file']}:{f['line']}  "
                  f"{f['decl']}  [{f['check']}]")
            print(f"      {f['detail']}")
    cov = report["coverage"]
    print("\n5. COVERAGE")
    print(f"  Measurements parsed: {cov.get('measurements_parsed', 0)}")
    for tag, cnt in cov.get("by_dimension", {}).items():
        print(f"      {tag:20s} {cnt}")
    print(f"  dimensionless fraction: "
          f"{cov.get('dimensionless_fraction', 0) * 100:.1f}%  "
          f"breakdown {cov.get('dimensionless_breakdown', {})}")
    if not report["stats"]["findings_total"]:
        print("\n  Clean: no dimensional inconsistencies detected.")
    print("\n" + "=" * 72)


# ============================================================
# Self-test
# ============================================================

SELF_TEST_POSITIVE = {
    "Dimension.pressure": "si-table-mismatch",
    "Dimension.charge": "si-table-mismatch",
    # Body on the following line — the shape Units.lean actually uses.
    "Dimension.volume": "si-table-mismatch",
    "Dimension.fraud_power_eq_force_add_time": "dimension-lemma-false",
    "Dimension.fraud_energy_time_component": "component-lemma-mismatch",
    "fraud_nb_critical_temp": "mistagged-dimensionless",
    "fraud_josephson_step_voltage": "mistagged-dimensionless",
    "fraud_penetration_depth_mistagged": "mistagged-wrong-dimension",
    "fraud_inhomogeneous_comparison": "inhomogeneous-comparison",
    "fraud_inhomogeneous_addvalues": "inhomogeneous-comparison",
}
SELF_TEST_NEGATIVE = [
    "Dimension.energy", "Dimension.force", "Dimension.velocity",
    "Dimension.time_", "Dimension.length_", "Dimension.dimensionless",
    "clean_cross_section_area",
    "Dimension.clean_force_add_velocity", "Dimension.clean_energy_time_component",
    "clean_dimensionless_ratio", "clean_energy_mass_natural_units",
    "clean_suppressed_scaled_units", "clean_angular_size",
    "clean_homogeneous_comparison", "clean_energy_mass_comparison",
]


def self_test(verbose=True):
    if not os.path.isfile(FIXTURE_PATH):
        print(f"SELF-TEST FAIL: fixture not found at {FIXTURE_PATH}",
              file=sys.stderr)
        return 1
    report = run_scan(os.path.dirname(FIXTURE_PATH))
    flagged = {}
    for key in ("base_table_findings", "measurement_findings",
                "comparison_findings", "bound_findings"):
        for f in report[key]:
            # informational rows are inventory, not accusations — a negative
            # control may legitimately appear there.
            if f["severity"] == "informational":
                continue
            flagged.setdefault(f["decl"], set()).add(f["check"])
    missing = [n for n in SELF_TEST_POSITIVE if n not in flagged]
    wrong_check = [f"{n}: expected {c}, got {sorted(flagged[n])}"
                   for n, c in SELF_TEST_POSITIVE.items()
                   if n in flagged and c not in flagged[n]]
    false_pos = [n for n in SELF_TEST_NEGATIVE if n in flagged]
    ok = not (missing or wrong_check or false_pos)
    if verbose:
        print("=" * 72)
        print(f"SELF-TEST — fixture {os.path.relpath(FIXTURE_PATH, PROJECT_DIR)}")
        print(f"  planted positives: {len(SELF_TEST_POSITIVE)}   "
              f"negative controls: {len(SELF_TEST_NEGATIVE)}   "
              f"flagged decls: {len(flagged)}")
        for n in missing:
            print(f"  MISSING POSITIVE : {n} ({SELF_TEST_POSITIVE[n]})")
        for n in wrong_check:
            print(f"  WRONG CHECK      : {n}")
        for n in false_pos:
            print(f"  FALSE POSITIVE   : {n} -> {sorted(flagged[n])}")
        print(f"  RESULT: {'PASS' if ok else 'FAIL'}")
        print("=" * 72)
    return 0 if ok else 1


# ============================================================
# Main
# ============================================================

def main():
    ap = argparse.ArgumentParser(
        description="Detect dimensional inconsistencies: wrong SI base-table "
                    "tuples, mis-tagged Measurements, inhomogeneous "
                    "comparisons, and bound provenance gaps.")
    ap.add_argument("--json", action="store_true",
                    help="Print the report JSON to stdout")
    ap.add_argument("--summary", action="store_true", help="Counts only")
    ap.add_argument("--gate", action="store_true",
                    help="Exit 1 on critical/high findings; exit 2 fail-closed "
                         "when nothing was scanned")
    ap.add_argument("--self-test", action="store_true",
                    help="Run the planted-fraud fixture and assert both that "
                         "positives are caught and controls are not flagged")
    ap.add_argument("--root", type=str, default=None,
                    help="Override Lean source root (corpus mode: skips "
                         "writing the production report)")
    args = ap.parse_args()

    if args.self_test:
        return self_test(verbose=not args.json)

    scan_root = args.root if args.root else LEAN_DIR
    corpus_mode = args.root is not None
    report = run_scan(scan_root)

    if not corpus_mode:
        with open(REPORT_PATH, "w") as fh:
            json.dump(report, fh, indent=2)

    gate_exit = 0
    if args.gate:
        if not report["stats"]["files_scanned"] or not report["stats"][
                "measurements_parsed"]:
            print("GATE FAIL (closed): no Lean files or no Measurement "
                  "literals scanned — missing or unreadable source tree",
                  file=sys.stderr)
            gate_exit = 2
        elif report["stats"]["gating_findings"]:
            gate_exit = 1

    if args.json:
        print(json.dumps(report, indent=2))
        return gate_exit
    if args.summary:
        s = report["stats"]
        cov = report["coverage"]
        print(f"Dimensional homogeneity: {s['findings_total']} findings "
              f"[{s['by_severity'].get('critical', 0)} critical / "
              f"{s['by_severity'].get('high', 0)} high / "
              f"{s['by_severity'].get('medium', 0)} medium / "
              f"{s['by_severity'].get('informational', 0)} info] over "
              f"{s['measurements_parsed']} Measurements "
              f"({cov.get('dimensionless_fraction', 0) * 100:.1f}% tagged "
              f"dimensionless)")
        return gate_exit

    print_human(report)
    return gate_exit


if __name__ == "__main__":
    sys.exit(main())
