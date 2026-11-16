#!/usr/bin/env python3
"""Write coverage-proposals.json: optional concept-map records that use the six new ids.

Run from the worktree root after author-entries.py. Advisory only: the integrator decides
whether to merge these into dashboard/src/data/glossary-coverage.json. Shard workers'
module records take precedence; these rows only show where the new concepts belong.
Module hashes are of the files at BASE. Every term must be an existing entry id at BASE
or one of the six new ids; the script aborts otherwise.
"""
from __future__ import annotations

import hashlib
import json
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKTREE = HERE.parent.parent
BASE = "b5e30e24cb742c50eb70d94afa2e16f18c66271c"
NEW = ["clustering-of-correlations", "c-star-algebra", "schwartz-space", "forward-tube", "e8-root-system",
       "quantum-error-correcting-code"]


def show(path: str) -> bytes:
    return subprocess.run(["git", "-C", str(WORKTREE), "show", f"{BASE}:{path}"], check=True,
                          capture_output=True).stdout


EXISTING = {e["id"] for e in json.loads(show("dashboard/src/data/glossary-entries.json"))}

DOMAINS = {
    "PhysProof/Analysis/CStarAlgebra": (
        ["c-star-algebra", "unitary-operator", "self-adjoint-operator", "operator-exponential"],
        "Elementwise C*-algebra decompositions into unitary exponentials and strong convergence of "
        "exponentials under uniform operator bounds; no von Neumann closure or representation theorem."),
    "PhysProof/Physics/QFT/HKClustering": (
        ["clustering-of-correlations", "haag-kastler", "mass-gap", "spectral-gap", "free-field"],
        "Commutation clustering, Fredenhagen's abstract cluster theorem and its free-net instance, and the "
        "logical independence of HKTheory.hasMassGap from commutation clustering; separating nets are test "
        "models, not physical theories."),
    "PhysProof/Physics/QFT/FreeField/TubeDensity": (
        ["clustering-of-correlations", "mass-gap", "free-field", "haag-kastler"],
        "Density of a thin real timelike tube's one-particle vectors and the resulting refutation of the "
        "hasMassGap clustering predicate on the free massive net; the tube is a real spacetime region, not "
        "the analytic forward tube."),
}

HKC = "PhysProof/Physics/QFT/HKClustering/"
LG = "PhysProof/Algebra/LieGroup/"
MODULES = [
    (HKC + "Commutation.lean", ["clustering-of-correlations", "haag-kastler", "spectral-gap", "free-field"],
     "Defines HasCommutationClustering, Fredenhagen's premise as a predicate on HKTheory, feeds it from lab "
     "collars by covariance and locality, and proves the free scalar net satisfies it exactly for "
     "0 < Delta <= 2 pi m; no region-distance clustering follows."),
    (HKC + "Fredenhagen.lean", ["clustering-of-correlations", "spectral-gap", "pvm", "one-parameter-unitary-group",
                                "ground-state-vacuum"],
     "Abstract Fredenhagen theorem on a Hilbert space: spectrum in {0} u [m, inf) through a BorelPVM, a "
     "nondegenerate unit zero vector and commutation after time translation for |t| <= tau give the "
     "e^{-m tau} geometric-mean bound; no regions or nets."),
    (HKC + "Separation.lean", ["clustering-of-correlations", "mass-gap", "haag-kastler"],
     "Scalar-local and causally completed free nets show hasMassGap and commutation clustering are logically "
     "independent in both directions; the completed free net has no hasMassGap at any rate."),
    (HKC + "Relations.lean", ["clustering-of-correlations", "haag-kastler", "special-relativity"],
     "All-directions commutation clustering implies the lab-frame form for every theory; the converse needs "
     "a group law that HKTheory does not state and the free net satisfies."),
    (HKC + "WhiteNoise.lean", ["clustering-of-correlations", "mass-gap", "haag-kastler", "c-star-algebra"],
     "A commutative white-noise net with nonscalar local algebras: disjoint regions have zero truncated "
     "correlation, so hasMassGap holds at every positive rate, while commutation clustering fails at every "
     "rate; a separating test model, not a field theory."),
    (HKC + "FredenhagenFinal.lean", ["clustering-of-correlations", "spectral-gap", "self-adjoint-operator",
                                     "free-field", "fock-space"],
     "The free Hamiltonian as the integral of the energy PVM is self-adjoint with spectrum in "
     "{0} u [2 pi m, inf) and a nondegenerate vacuum; Fredenhagen's hypotheses hold non-vacuously on the free "
     "net, and the geometric-mean prefactor sharpens the older bound."),
    ("PhysProof/Physics/QFT/FreeField/FreeScalarFutureTubeCorrelation.lean",
     ["forward-tube", "free-field", "fock-space", "pvm", "analytic-continuation"],
     "Bounded operators on the free massive scalar Fock space for every z in the closed future tube of C^4, "
     "built from the joint momentum PVM with norm at most exp(-2 pi m sqrt(-<Im z, Im z>)); the "
     "vacuum-removed correlation of two Fock vectors is complex-differentiable on the open tube, obeys the "
     "same bound times the vacuum-removed norms, and has the real translation correlations as boundary "
     "values. One complex variable and one free model; the header disclaims the arbitrary-region HK "
     "majorant and a generic OS construction."),
    ("PhysProof/Physics/QFT/FreeField/TubeDensity/Refutation.lean",
     ["clustering-of-correlations", "mass-gap", "free-field", "haag-kastler"],
     "Composes the tube reduction with the density theorem: HKTheory.hasMassGap fails on the free massive "
     "scalar net for every mass and rate. Its tubes are real timelike regions, not the forward tube."),
    ("PhysProof/Analysis/CStarAlgebra/FourExponentialDecomposition.lean",
     ["c-star-algebra", "unitary-operator", "self-adjoint-operator", "operator-exponential"],
     "Every element of a unital C*-algebra is a sum of four exp(i h) unitaries of self-adjoint elements of the "
     "same algebra with coefficients bounded by its norm; the excluded logarithm edge at -1 is a control."),
    ("PhysProof/Analysis/CStarAlgebra/StrongExponentialApproximation.lean",
     ["c-star-algebra", "operator-exponential", "unitary-operator", "bounded-unbounded-operator"],
     "Uniform operator bounds turn strong convergence into strong convergence of powers and exponentials "
     "along any filter; exp(i Re x) is unitary in the algebra and in closed star subalgebras; no "
     "separability is assumed."),
    ("PhysProof/Analysis/Distribution/SchwartzCutoffApproximation.lean", ["schwartz-space", "distribution"],
     "Dilated smooth bump cutoffs are compactly supported, agree with f on growing balls and converge to f in "
     "every Schwartz seminorm on a finite-dimensional real inner-product space."),
    ("PhysProof/Analysis/Distribution/GraphRestrictionDensity.lean", ["schwartz-space"],
     "A smooth compactly supported function extends to a Schwartz function in one extra coordinate along any "
     "continuous graph; an analytic ingredient with no field or spectral premise."),
    ("PhysProof/Physics/QFT/Axioms/SchwartzOSTheory.lean",
     ["schwartz-space", "schwinger-functions", "reflection-positivity", "os-reconstruction",
      "clustering-of-correlations"],
     "A two-point Euclidean functional on real Schwartz tests with separate continuity, symmetry, reflection "
     "positivity, translation invariance and relative cluster decomposition has non-trivial inhabitants, "
     "escaping the earlier collapse; the witnesses are rank-zero or rank-one, not a mass-gap model."),
    ("PhysProof/Physics/QFT/Axioms/TemperedWightman.lean",
     ["schwartz-space", "wightman", "wightman-functions", "distribution"],
     "Adds weak and strong Schwartz-seminorm temperedness, Hermiticity and spin-representation laws to "
     "WightmanTheory, derives test-function linearity and two-point continuity; witnesses are the vacuum and "
     "a c-number mean field, not an interacting field."),
    (LG + "E8FiniteRoots.lean", ["e8-root-system"],
     "Explicit 112 plus 128 roots in doubled integer coordinates: count 240, squared length 2, closure under "
     "the eight simple reflections and spanning, by kernel-checked finite computation; no Lie algebra or group."),
    (LG + "E8RootSystem.lean", ["e8-root-system"],
     "Mathlib RootPairing on the 240 vectors with the dot product: root system, crystallographic, reduced and "
     "irreducible; reflection closure promoted from simple to all roots through an orbit certificate."),
    (LG + "E8SimpleBase.lean", ["e8-root-system"],
     "The eight explicit simple roots form a base whose Cartan matrix is CartanMatrix.E8."),
    (LG + "E8CartanGeometry.lean", ["e8-root-system"],
     "LDL factorization of the E8 Cartan matrix: determinant one and positive definite; finite linear algebra "
     "without dimension or group claims."),
    (LG + "E8SimpleRootGeometry.lean", ["e8-root-system"],
     "Eight explicit vectors realize the Cartan matrix, form a basis, and their reflections preserve the "
     "integer span; root geometry only."),
    (LG + "E8GeckRootIdentification.lean", ["e8-root-system", "lie-group-algebra"],
     "Self-adjoint real Cartan action, spanning real eigenspaces, identification of the actual root system "
     "with the constructed 240-root system by Cartan matrices, and dimension 248 of the split real algebra."),
    ("PhysProof/Foundations/Pregeometry/ThreeQutritErasureCode.lean",
     ["quantum-error-correcting-code", "density-operator", "entanglement", "density-matrix"],
     "Explicit ZMod 3 three-qutrit encoder: isometry, recovery of every logical density matrix and reference "
     "entanglement from any two shares, single shares maximally mixed, no single-share decoder."),
    ("PhysProof/Foundations/Pregeometry/ThreeQutritOperatorReconstruction.lean",
     ["quantum-error-correcting-code", "tensor-network"],
     "Logical operators represented on each share pair through the encoder; representatives preserve products "
     "and adjoints and differ off the code; single-site operators compress to scalars; finite example only."),
    ("PhysProof/Targets/GridThreeBoxClusterDecoder.lean",
     ["quantum-error-correcting-code", "cptp-map", "density-operator"],
     "An actual CPTP decoder on three sites recovers every normalized logical ket of the fixed two-dimensional "
     "cluster code; mixed or reference inputs and general codes are not covered."),
    ("PhysProof/Targets/GridThreeBoxClusterLogicalPauli.lean", ["quantum-error-correcting-code", "pauli-matrices"],
     "Logical X and Z actions on the coherent cluster span; X needs support at least three, and a single-site "
     "Z acting logically blocks a distance-three reading."),
    ("PhysProof/Targets/GridThreeBoxClusterCodePrivacy.lean", ["quantum-error-correcting-code", "density-operator"],
     "Exact region criterion under which every pure state of the fixed span has the same reduced matrix up to "
     "its norm; finite privacy, not a recovery theorem."),
    ("PhysProof/Targets/GridThreeBoxClusterErasure.lean",
     ["density-operator", "observable-measurement", "quantum-error-correcting-code"],
     "Omitting either repeated-bit site makes the cluster and partner reduced matrices equal on every region, "
     "so every POVM has equal outcome laws; fixed-state discrimination, not a recovery map."),
]


def main() -> None:
    allowed = EXISTING | set(NEW)
    rows = []
    for path, terms, rationale in MODULES:
        bad = [t for t in terms if t not in allowed]
        if bad:
            sys.exit(f"unknown concept ids for {path}: {bad}")
        rows.append({"path": path, "sha256": hashlib.sha256(show(path)).hexdigest(),
                     "required_concepts": terms, "new_concepts_used": [t for t in terms if t in NEW],
                     "coverage_rationale": rationale})
    domains = {}
    for path, (terms, scope) in DOMAINS.items():
        bad = [t for t in terms if t not in allowed]
        if bad:
            sys.exit(f"unknown concept ids for {path}: {bad}")
        domains[path] = {"terms": terms, "scope": scope}
    fallback = {p: {"terms": [t for t in r["terms"] if t in EXISTING], "scope": r["scope"]}
                for p, r in domains.items()}
    out = {
        "schema_version": 1,
        "base_revision": BASE,
        "status": ("Advisory. Integrator's choice. Insert the six entry fragments first; the records below then "
                   "name only existing ids. If another shard worker supplies records for the same paths, prefer "
                   "theirs and add only the new ids that fit."),
        "source_domains_with_new_ids": domains,
        "source_domains_existing_ids_only": fallback,
        "advisory_module_concept_links": rows,
        "summary": {"source_domains": len(domains), "modules": len(rows),
                    "modules_using_new_ids": sum(bool(r["new_concepts_used"]) for r in rows)},
    }
    (HERE / "coverage-proposals.json").write_text(json.dumps(out, indent=1, ensure_ascii=False) + "\n")
    print(json.dumps(out["summary"]))


if __name__ == "__main__":
    main()
