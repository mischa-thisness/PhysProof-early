#!/usr/bin/env python3
"""Per-paper dependency manifests (s879, graph-data arc).

Each companion paper names its Lean anchors; the live import graph gives
their transitive closure. This script turns "Lean anchors" from a list
into a verifiable trust statement, per paper:

    * anchor modules (from the registry below; the papers-index skill is
      the human-readable authority — keep the two in sync when a paper
      lands or its anchors move)
    * transitive-closure size over .module-import-graph.json
    * summed axiom_count / sorry_count over the closure's node-bearing
      files (from .sorry-db) — the paper's HONEST DEBT: what its claims
      transitively rest on
    * the remaining-class nodes inside the closure (axiom-grade / sorry
      / non-done), named

Metrics NOT computed (honestly): kernel-pure fraction (no per-module
axiom-closure data exists outside the build; assert_pure_kernel guards
cover the headline chains in-file), and anything about the papers' prose.

Outputs .paper-manifests.json and (with --emit-asset) the dashboard
asset dashboard/src/assets/paper-manifests.js for the /paper-manifests
page. Re-run after regenerating the import graph.

Usage: python3 scripts/paper-manifests.py [--json] [--emit-asset] [--self-test]
"""

from __future__ import annotations

import argparse
import json
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IMPORT_GRAPH = ROOT / ".module-import-graph.json"
SORRY_DB = ROOT / ".sorry-db"
OUT = ROOT / ".paper-manifests.json"
ASSET = ROOT / "dashboard/src/assets/paper-manifests.js"

# Registry: slug -> (title, [anchor prefixes — a module name or a module
# PREFIX ending in '.' meaning the whole subtree]). Authority for the
# human story: .claude/skills/papers-index/SKILL.md.
PAPERS = {
    "awareness": ("The Participatory Proof",
                  ["PhysProof.Foundations.Awareness."]),
    "in-verse": ("The In-Verse Elephant, Compiled",
                 ["PhysProof.Foundations.Metatheory.RevElephantTaxonomy",
                  "PhysProof.Foundations.Metatheory.AwarenessRevElephantBridge",
                  "PhysProof.Foundations.Metatheory.SheafOfSorries",
                  "PhysProof.Foundations.Metatheory.HonestGaps"]),
    "chiang-reply": ("The Deepfake Medium, Compiled",
                     ["PhysProof.Foundations.Metatheory.ChiangTest"]),
    "validation-as-proof": ("Validation as Proof",
                            ["PhysProof.Validation.Measurement",
                             "PhysProof.Validation.Consistency",
                             "PhysProof.Validation.TestablePrediction",
                             "PhysProof.Validation.Falsifiability"]),
    "cyclic-universe": ("The Clock That Strikes Once",
                        ["PhysProof.Physics.Cosmology.CyclicUniverse.",
                         "PhysProof.Validation.CosmologyGravity.CyclicUniverseTest"]),
    "compression-intelligence": ("Compression Is Intelligence, Compiled",
                                 ["PhysProof.Foundations.InformationTheory.ShannonEntropy",
                                  "PhysProof.Foundations.InformationTheory.CrossEntropyKL",
                                  "PhysProof.Foundations.InformationTheory.SourceCoding",
                                  "PhysProof.Foundations.Metatheory.CompressionIntelligence"]),
    # proof-indigestion: its four ProofEconomy modules by name (narrowed from
    # the ProofEconomy. prefix when math-2-0 added five modules to that directory).
    "proof-indigestion": ("Proof Indigestion, Compiled",
                          ["PhysProof.Foundations.ProofEconomy.Pipeline",
                           "PhysProof.Foundations.ProofEconomy.Goodhart",
                           "PhysProof.Foundations.ProofEconomy.ExpositionChannel",
                           "PhysProof.Foundations.ProofEconomy.LiveRoad",
                           "PhysProof.Foundations.Metatheory.TaoICM",
                           "PhysProof.Validation.ProofEconomyTest"]),
    "language-of-thought": ("The Executable Alphabet, Compiled",
                            ["PhysProof.Foundations.Awareness.AlphabetRelativity",
                             "PhysProof.Foundations.Metatheory.LanguageOfThought",
                             "PhysProof.Validation.LanguageOfThoughtTest"]),
    "common-model": ("The Common Model, Compiled",
                     ["PhysProof.Foundations.Cognition.",
                      "PhysProof.Foundations.Metatheory.CommonModelCompiled",
                      "PhysProof.Validation.CognitiveArchitectureTest"]),
    "aware-sun": ("The Aware Sun, Compiled",
                  ["PhysProof.Foundations.Awareness.Core",
                   "PhysProof.Foundations.Awareness.Sun",
                   "PhysProof.Foundations.InformationThermodynamics.SolarComputeSubstrate",
                   "PhysProof.Foundations.InformationThermodynamics.GaiaSimulation",
                   "PhysProof.Validation.SolarComputeTest"]),
    "objectivity-geometry": ("Objectivity Costs Geometry",
                             ["PhysProof.Foundations.QuantumDarwinism.ObjectivityBound",
                              "PhysProof.Foundations.QuantumDarwinism.ObjectivitySharpness",
                              "PhysProof.Foundations.QuantumDarwinism.CausalRecords",
                              "PhysProof.Foundations.QuantumDarwinism.EmergenceChain",
                              "PhysProof.Validation.QuantumInfo.QuantumDarwinismTest"]),
    "einselection-coarse-grained": ("Einselection, Coarse-Grained",
                                    ["PhysProof.Foundations.QuantumDarwinism.Einselection",
                                     "PhysProof.Foundations.QuantumDarwinism.Redundancy",
                                     "PhysProof.Foundations.QuantumDarwinism.ObjectivityBound",
                                     "PhysProof.Foundations.QuantumDarwinism.BroadcastCircuit",
                                     "PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast",
                                     "PhysProof.Foundations.QuantumDarwinism.SynergyBroadcast",
                                     "PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy",
                                     "PhysProof.Foundations.QuantumDarwinism.SpectrumBroadcast",
                                     "PhysProof.Foundations.InformationTheory.JointDistribution",
                                     "PhysProof.Validation.CollectiveComputationTest"]),
    "extractable-fraction": ("The Extractable Fraction, Compiled",
                             ["PhysProof.Foundations.Interpretability.",
                              "PhysProof.Foundations.Metatheory.TegmarkIPAM",
                              "PhysProof.Validation.VericodingTest"]),
    # p-vs-np: its four Complexity modules by name (narrowed from the
    # Complexity. prefix, which by 2026-10-11 also swept in the later
    # CookLevin/ and QMA modules: 72 anchors instead of 6).
    "p-vs-np": ("The Polynomial Haystack, Compiled",
                ["PhysProof.Foundations.Complexity.PolyTime",
                 "PhysProof.Foundations.Complexity.BoundedVerificationAsymmetry",
                 "PhysProof.Foundations.Complexity.RandomSAT",
                 "PhysProof.Foundations.Complexity.PhysicalSearchBudget",
                 "PhysProof.Foundations.Metatheory.PvsNPCompiled",
                 "PhysProof.Validation.SATHardnessTest"]),
    # learning-curve (s917): exact modules only; the InformationTheory. prefix
    # would also sweep in ShannonEntropy, SourceCoding, JointDistribution, ...
    "learning-curve": ("The Steepness of the Learning Curve, Compiled",
                       ["PhysProof.Foundations.AlgorithmicInfo.KolmogorovUncomputable",
                        "PhysProof.Foundations.InformationTheory.CompressionProgress",
                        "PhysProof.Foundations.InformationTheory.BayesMixture",
                        "PhysProof.Foundations.InformationTheory.CuriosityRewards",
                        "PhysProof.Foundations.InformationTheory.PrequentialProgress",
                        "PhysProof.Foundations.InformationTheory.BayesLearnerProgress",
                        "PhysProof.Foundations.ItFromBit.ShortGapDetector",
                        "PhysProof.Foundations.Metatheory.SchmidhuberCompiled"]),
    # STOKE companion: exact local model; unrelated ItFromBit files are not anchors.
    "stochastic-superoptimization": ("Let Search Wander",
                                    ["PhysProof.Foundations.ItFromBit.CertifiedSuperoptimization"]),
    # math-2-0 (2026-10-11): exact modules; ProofEconomy/ also holds
    # proof-indigestion's four modules.
    "math-2-0": ("Math 2.0, Compiled",
                 ["PhysProof.Foundations.ProofEconomy.FilterPrecision",
                  "PhysProof.Foundations.ProofEconomy.RedBlueTeam",
                  "PhysProof.Foundations.ProofEconomy.Renewal",
                  "PhysProof.Foundations.ProofEconomy.Frontier",
                  "PhysProof.Foundations.ProofEconomy.LivingNetwork",
                  "PhysProof.Foundations.Metatheory.TaoMath2",
                  "PhysProof.Validation.Math2Test"]),
    # theophyseval-gemini-4-argon (2026-10-17): exact metatheory and validation
    # modules for Gemini 4 Argon's local evaluation of arXiv:2610.16733v1.
    "theophyseval-gemini-4-argon": ("TheoPhysEval, Compiled (Gemini 4 Argon)",
                                    ["PhysProof.Foundations.Metatheory.TheoPhysEvalGemini",
                                     "PhysProof.Validation.TheoPhysEvalGeminiTest"]),
    # theophyseval-claude (2026-10-17): the formal track of The Answer Key, Compiled.
    "theophyseval-claude": ("The Answer Key, Compiled",
                            ["PhysProof.Validation.TheoPhysEvalClaude.HiddenZero",
                             "PhysProof.Validation.TheoPhysEvalClaude.SLLOD",
                             "PhysProof.Validation.TheoPhysEvalClaude.ThreeHole",
                             "PhysProof.Validation.TheoPhysEvalClaude.Quivers",
                             "PhysProof.Validation.TheoPhysEvalClaude.PiSeries",
                             "PhysProof.Validation.TheoPhysEvalClaudeTest"]),
    # cluster-area-law (2026-11-06, s1054–s1059): the 22 window modules
    # (21 GridThreeBoxCluster* + GridDiagonalGround) plus GridIsoperimetry.lean
    # Sections 47–52.
    "cluster-area-law": ("The Four-Key Vault on the 3x3 Lattice",
                         ["PhysProof.Targets.GridIsoperimetry",
                          "PhysProof.Targets.GridThreeBoxClusterRegionInformation",
                          "PhysProof.Targets.GridThreeBoxClusterRegionEntanglement",
                          "PhysProof.Targets.GridThreeBoxClusterRegionReadout",
                          "PhysProof.Targets.GridThreeBoxClusterRegionClassification",
                          "PhysProof.Targets.GridThreeBoxClusterRegionDecoder",
                          "PhysProof.Targets.GridThreeBoxClusterDecoder",
                          "PhysProof.Targets.GridThreeBoxClusterPhaseLoss",
                          "PhysProof.Targets.GridThreeBoxClusterCoherentReadout",
                          "PhysProof.Targets.GridThreeBoxClusterCoherentRegionInformation",
                          "PhysProof.Targets.GridThreeBoxClusterCoherentRegionReadout",
                          "PhysProof.Targets.GridThreeBoxClusterCoherentRegionClassification",
                          "PhysProof.Targets.GridThreeBoxClusterRegionRecovery",
                          "PhysProof.Targets.GridThreeBoxClusterMixedRecovery",
                          "PhysProof.Targets.GridThreeBoxClusterRegionDephasing",
                          "PhysProof.Targets.GridThreeBoxClusterComplementaryInformation",
                          "PhysProof.Targets.GridThreeBoxClusterCodePrivacy",
                          "PhysProof.Targets.GridThreeBoxClusterRegionChannelPrivacy",
                          "PhysProof.Targets.GridThreeBoxClusterLogicalPauli",
                          "PhysProof.Targets.GridThreeBoxClusterLogicalSupport",
                          "PhysProof.Targets.GridThreeBoxClusterLogicalZSupport",
                          "PhysProof.Targets.GridThreeBoxClusterOperatorAccess",
                          "PhysProof.Physics.Quantum.GridDiagonalGround"]),
}


def file_to_module(rel: str) -> str:
    return rel[:-len(".lean")].replace("/", ".") if rel.endswith(".lean") else rel.replace("/", ".")


def build(import_graph, sorry_db, papers=PAPERS):
    mods = set(import_graph["modules"])
    direct = defaultdict(set)
    for e in import_graph["edges"]:
        direct[e["from"]].add(e["to"])
    node_by_module = defaultdict(list)
    for n in sorry_db.get("nodes", []):
        node_by_module[file_to_module(n.get("file", ""))].append(n)

    out = {}
    for slug, (title, prefixes) in papers.items():
        anchors = set()
        missing = []
        for p in prefixes:
            if p.endswith("."):
                found = {m for m in mods if m.startswith(p)}
                if not found:
                    missing.append(p)
                anchors |= found
            elif p in mods:
                anchors.add(p)
            else:
                missing.append(p)
        closure = set(anchors)
        stack = list(anchors)
        while stack:
            for nxt in direct.get(stack.pop(), ()):  # noqa: B905
                if nxt not in closure:
                    closure.add(nxt)
                    stack.append(nxt)
        ax = so = 0
        debt_nodes = []
        node_files = 0
        for m in sorted(closure):
            for n in node_by_module.get(m, ()):  # noqa: B905
                node_files += 1
                a = n.get("axiom_count") or 0
                s = n.get("sorry_count") or 0
                ax += a
                so += s
                if a > 0 or s > 0 or n.get("status") != "done":
                    debt_nodes.append({"id": n["id"], "axiom_count": a,
                                       "sorry_count": s,
                                       "status": n.get("status")})
        out[slug] = {
            "title": title,
            "anchor_modules": len(anchors),
            "closure_modules": len(closure),
            "node_bearing": node_files,
            "axiom_count_sum": ax,
            "sorry_count_sum": so,
            "debt_nodes": sorted(debt_nodes, key=lambda d: (-d["axiom_count"],
                                                            -d["sorry_count"])),
            "missing_anchors": missing,
        }
    return out


def self_test() -> int:
    ig = {"modules": ["PhysProof.A", "PhysProof.B", "PhysProof.C"],
          "edges": [{"from": "PhysProof.A", "to": "PhysProof.B"},
                    {"from": "PhysProof.B", "to": "PhysProof.C"}]}
    sdb = {"nodes": [
        {"id": "b", "file": "PhysProof/B.lean", "status": "done", "axiom_count": 2},
        {"id": "c", "file": "PhysProof/C.lean", "status": "done", "sorry_count": 1},
    ]}
    res = build(ig, sdb, {"t": ("T", ["PhysProof.A"]),
                          "gone": ("G", ["PhysProof.Nope"])})
    checks = [
        ("closure follows imports", res["t"]["closure_modules"] == 3),
        ("axiom debt summed", res["t"]["axiom_count_sum"] == 2),
        ("sorry debt summed", res["t"]["sorry_count_sum"] == 1),
        ("debt nodes named", [d["id"] for d in res["t"]["debt_nodes"]] == ["b", "c"]),
        ("missing anchor reported (positive control)",
         res["gone"]["missing_anchors"] == ["PhysProof.Nope"]),
    ]
    failures = 0
    for name, okc in checks:
        print("  %s  %s" % ("PASS" if okc else "FAIL", name))
        failures += 0 if okc else 1
    print("  %s" % ("all fixtures pass" if not failures else "%d FAILED" % failures))
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--emit-asset", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    res = build(json.load(open(IMPORT_GRAPH)), json.load(open(SORRY_DB)))
    json.dump(res, open(OUT, "w"), indent=1)
    if args.emit_asset:
        banner = ("// AUTO-GENERATED by scripts/paper-manifests.py — do not edit.\n"
                  "// Re-run: python3 scripts/paper-manifests.py --emit-asset\n")
        ASSET.write_text(banner + "export const PAPER_MANIFESTS = "
                         + json.dumps(res, indent=1) + ";\n")
        print("asset written: %s" % ASSET.relative_to(ROOT))
    if args.json:
        print(json.dumps(res, indent=1))
        return 0
    print("paper-manifests  (what each paper transitively rests on)")
    for slug, m in sorted(res.items(), key=lambda kv: -kv[1]["closure_modules"]):
        print("  %-28s closure %3d modules · axioms %3d · sorrys %2d · debt nodes %d%s"
              % (slug, m["closure_modules"], m["axiom_count_sum"],
                 m["sorry_count_sum"], len(m["debt_nodes"]),
                 ("  !! missing: " + ", ".join(m["missing_anchors"]))
                 if m["missing_anchors"] else ""))
    print("  report: %s" % OUT.name)
    return 0


if __name__ == "__main__":
    sys.exit(main())
