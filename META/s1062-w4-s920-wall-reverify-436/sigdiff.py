#!/usr/bin/env python3
"""Compare the signature blocks of the eight open sorrys, and of the definitions their
statements read, at a git revision against the working tree.

Usage (from a checkout root):
    python3 META/s1062-w4-s920-wall-reverify-436/sigdiff.py <rev>

For a theorem the compared block runs from the declaration head to the line that holds
`:=`, inclusive, so the binders and the full statement are compared but the proof body is
not. For a `def` or `structure` the block is the head line plus every following line that
is blank or indented, up to the next line that starts in column 0, so the definition body
and every structure field (with its docstring) are compared. Trailing blank lines and
trailing whitespace are dropped; nothing else is normalised.
Prints SAME, CHANGED or ABSENT-AT-REV per item, with both texts when they differ.
Read-only: it runs `git show <rev>:<path>` and reads the working tree.
"""
import re
import subprocess
import sys

REV = sys.argv[1]

WALLS = [
    ("PhysProof/Foundations/Metatheory/Soundness.lean", "theorem self_verification_chain\n"),
    ("PhysProof/Geometry/FiberBundle/Connection.lean",
     "theorem horizontalLift_exists_unconditional\n"),
    ("PhysProof/Geometry/FiberBundle/Connection.lean", "theorem horizontalLift_unique\n"),
    ("PhysProof/Physics/QFT/Axioms/LCQFT.lean",
     "theorem haagKastler_is_lcqft_on_minkowski_unconditional\n"),
    ("PhysProof/Physics/QFT/Axioms/Reconstruction.lean",
     "theorem Wightman_massGap_implies_OS_massGap "),
    ("PhysProof/Physics/QFT/Constructive/LatticeLimit.lean",
     "theorem latticeGapSurvivesContinuumLimit_unconditional\n"),
    ("PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean", "theorem uv_stability "),
    ("PhysProof/Targets/GridAreaLaw.lean", "theorem uniform_area_law_unconditional "),
]

# Definitions the eight statements read (the statement text can be unchanged while one of
# these moves). Heads are matched at the start of a line.
DEFS = [
    ("PhysProof/Geometry/FiberBundle/Connection.lean", "structure HorizontalPath"),
    ("PhysProof/Geometry/FiberBundle/Connection.lean", "structure ConnectionForm"),
    ("PhysProof/Geometry/FiberBundle/Connection.lean", "def PathVelocityCoordsProperty"),
    ("PhysProof/Geometry/FiberBundle/Connection.lean", "noncomputable def pathVelocity_coords"),
    ("PhysProof/Geometry/FiberBundle/Connection.lean", "theorem pathVelocity_coords_property"),
    ("PhysProof/Geometry/FiberBundle/PrincipalBundle.lean", "structure PrincipalBundle"),
    ("PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean", "structure OSTheory"),
    ("PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean", "def OSTheory.hasMassGap"),
    ("PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean", "def SchwingerFunction"),
    ("PhysProof/Physics/QFT/Axioms/OsterwalderSchrader.lean", "noncomputable def trivialOSTheory"),
    ("PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean", "structure WightmanTheory"),
    ("PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean", "def WightmanTheory.hasMassGap"),
    ("PhysProof/Physics/QFT/Axioms/LCQFT.lean", "structure LocCovQFT where"),
    ("PhysProof/Physics/QFT/Axioms/LCQFT.lean", "structure LocMorphism"),
    ("PhysProof/Physics/QFT/Axioms/LCQFT.lean", "structure LocCovQFTTheory"),
    ("PhysProof/Physics/QFT/Axioms/LCQFT.lean", "structure GlobHypSpacetime"),
    ("PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean", "structure RGStep"),
    ("PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean",
     "structure BlockSpinTransformation"),
    ("PhysProof/Foundations/Metatheory/VExpr.lean", "structure VConstant"),
    ("PhysProof/Foundations/Metatheory/VExpr.lean", "structure VEnv"),
    ("PhysProof/Foundations/Metatheory/VExpr.lean", "def typeCheck"),
    ("PhysProof/Foundations/Metatheory/Soundness.lean", "abbrev HasType"),
    ("PhysProof/Foundations/Metatheory/Soundness.lean", "def verdictByte"),
    ("PhysProof/Foundations/ItFromBit/Interpreter.lean", "def bfRunOnInput"),
    ("PhysProof/Foundations/ItFromBit/GapDetector.lean", "def hasGap"),
    ("PhysProof/Foundations/ItFromBit/GapDetector.lean", "def encodeUnary"),
    ("PhysProof/Foundations/ItFromBit/GapDetector.lean", "def gapDetectorUnaryAST"),
    ("PhysProof/Physics/QFT/Constructive/RenormalizationGroup.lean",
     "structure BalabanStructuralPackage"),
    ("PhysProof/Targets/GridAreaLaw.lean", "def UniformAreaLaw"),
    ("PhysProof/Targets/GridAreaLaw.lean", "def boundary"),
    ("PhysProof/Physics/Quantum/GridState.lean", "def IsGridHamiltonian"),
    ("PhysProof/Physics/Quantum/GridState.lean", "def UniqueGround"),
    ("PhysProof/Physics/Quantum/GridState.lean", "def FullSystemGap"),
    ("PhysProof/Physics/Quantum/GridState.lean", "def vonNeumannEntropy"),
]


def show(rev, path):
    p = subprocess.run(["git", "show", f"{rev}:{path}"], capture_output=True, text=True)
    return p.stdout if p.returncode == 0 else None


def block(text, head):
    """The block starting at `head` (matched at a line start); see the module docstring."""
    if text is None:
        return None
    m = re.search(r"(?m)^" + re.escape(head), text)
    if m is None:
        return None
    lines = text[m.start():].split("\n")
    out = [lines[0].rstrip()]
    if head.startswith("theorem"):
        if ":=" not in lines[0]:
            for line in lines[1:]:
                out.append(line.rstrip())
                if ":=" in line or len(out) > 80:
                    break
    else:
        for line in lines[1:]:
            if line.strip() and not line[0].isspace():
                break
            out.append(line.rstrip())
        while out and out[-1] == "":
            out.pop()
    return "\n".join(out)


def report(items, label):
    print(f"## {label}")
    for path, head in items:
        old = block(show(REV, path), head)
        try:
            new = block(open(path).read(), head)
        except FileNotFoundError:
            new = None
        h = head.strip()
        if old is None and new is None:
            tag = "ABSENT-BOTH"
        elif old is None:
            tag = "ABSENT-AT-REV"
        elif new is None:
            tag = "ABSENT-NOW"
        else:
            tag = "SAME" if old == new else "CHANGED"
        print(f"{tag:14s} {h} | {path}")
        if tag in ("CHANGED", "ABSENT-AT-REV", "ABSENT-NOW"):
            print("  OLD:", (old or "<absent>").replace("\n", "\n       "))
            print("  NEW:", (new or "<absent>").replace("\n", "\n       "))


report(WALLS, f"open-sorry statements, {REV} vs working tree")
report(DEFS, f"definitions the statements read, {REV} vs working tree")
