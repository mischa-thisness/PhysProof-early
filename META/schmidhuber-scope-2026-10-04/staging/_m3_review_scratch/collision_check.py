#!/usr/bin/env python3
"""Review helper: for every name the staged file declares, look for a declaration
of the same short name anywhere under PhysProof/ (tracked tree), and report the
namespace context. Read-only (git grep)."""
import re
import subprocess
import sys

REPO = "/home/mischa/projects/PhysProof"
src = open(sys.argv[1], encoding="utf-8").read()
body = re.sub(r"/-.*?-/", "", src, flags=re.S)
body = re.sub(r"--.*", "", body)
names = re.findall(
    r"^(?:@\[[^\]]*\]\s*)?(?:noncomputable\s+)?(?:theorem|lemma|def|abbrev|instance|structure|inductive|class)\s+([A-Za-z_][\w'.₀-₉]*)",
    body, flags=re.M)
print(f"{len(names)} declared names")
hits_total = 0
for n in names:
    pat = r"^\s*(@\[[^]]*\]\s*)?(private\s+|protected\s+)?(noncomputable\s+)?(theorem|lemma|def|abbrev|instance|structure|inductive|class|axiom|opaque)\s+([A-Za-z_.]*\.)?" + re.escape(n) + r"(\s|$|:|\{|\(|\[)"
    r = subprocess.run(["git", "-C", REPO, "grep", "-nE", pat, "--", "PhysProof"],
                       capture_output=True, text=True)
    out = r.stdout.strip()
    if out:
        hits_total += 1
        print(f"SAME SHORT NAME in tree: {n}")
        for line in out.splitlines():
            print("    ", line[:200])
print(f"names with a same-short-name declaration in the tracked tree: {hits_total}")
# fully qualified namespace use
r = subprocess.run(["git", "-C", REPO, "grep", "-nE", r"InformationTheory\.Bayes(\.|\s|$)", "--", "PhysProof"],
                   capture_output=True, text=True)
print("occurrences of namespace PhysProof.InformationTheory.Bayes in tracked tree:",
      len(r.stdout.strip().splitlines()) if r.stdout.strip() else 0)
r = subprocess.run(["git", "-C", REPO, "grep", "-nE", r"^namespace .*\bBayes\b", "--", "PhysProof"],
                   capture_output=True, text=True)
print("namespaces ending in / containing 'Bayes':")
print(r.stdout.strip() or "    (none)")
r = subprocess.run(["git", "-C", REPO, "ls-files", "PhysProof/Foundations/InformationTheory/BayesMixture.lean"],
                   capture_output=True, text=True)
print("tracked file PhysProof/Foundations/InformationTheory/BayesMixture.lean exists:", bool(r.stdout.strip()))
r = subprocess.run(["git", "-C", REPO, "grep", "-nE", r"^id: bayes_mixture", "--", "."],
                   capture_output=True, text=True)
print("dashboard id 'bayes_mixture' in tracked tree (any path):")
print(r.stdout.strip() or "    (none)")
