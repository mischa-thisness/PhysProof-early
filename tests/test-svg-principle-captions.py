#!/usr/bin/env python3
"""Generated strip captions name the subject; they do not assert a result.

`svg_physics_common.principle_for` picks a strip's plain-language caption from
the decl's name, description and domain. It never sees the proof, so it cannot
tell a theorem from its refutation, and emit.sh asks for a celebration strip on
every `proved` event that names a target. Before 2026-11-16 `principle_for`
gave the refutation `free_scalar_not_hasMassGap` "the spectrum has a strictly
positive mass gap — no massless excitations" and
`naive_landauer_fails_imperfect_erasure` the kT·ln2 erasure slogan. That defect
was latent: no `proved` event had named either refutation, so no archived strip
shows it. The fallback defect was live: every decl with no domain keyword got
"this pushes the boundary of what has been rigorously proved", which 39 of the
41 celebration strips of session 1061 carry.

These tests pin four things:

* the no-keyword fallback says no summary exists and claims nothing
  (no "proved", "boundary" or "push");
* every keyword line and the `info` line has the subject form "about …" and
  none of the result phrases the old lines used;
* a statement and its refutation (`hasMassGap` / `free_scalar_not_hasMassGap`,
  `landauer_entropy_heat_bound` / `naive_landauer_fails_imperfect_erasure`, …)
  get the same caption, through `principle_for` and through the real
  celebration generator on a fixture `.sorry-db`;
* each new line fits the mobile twin's two caption rows and passes the
  plain-caption rule of scripts/smoke-session-svg.py.

The mutation controls rebuild the module from its source with one line put
back to its pre-2026-11-16 text (or with a polarity-sensitive rule added) and
check that the matching checker reports that exact violation; each mutant is
confirmed to load and to change `principle_for`'s output, so it cannot pass or
fail for an unrelated reason.

Scope: the remaining domain lines (spectral, holography, …) state textbook
principles and are not checked here; neither is the domain/motif choice of
`pick_domain`.
"""
from __future__ import annotations

import html
import importlib.util
import json
import re
import subprocess
import sys
import tempfile
import types
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"
MODULE_PATH = SCRIPTS / "svg_physics_common.py"
CELEBRATION = SCRIPTS / "generate-celebration-svg.py"


def _load(name: str, path: Path | None = None, source: str | None = None):
    """Load a module from a file or from source text. The module is registered
    in sys.modules before execution because @dataclass looks it up there."""
    if source is None:
        spec = importlib.util.spec_from_file_location(name, path)
        module = importlib.util.module_from_spec(spec)
        sys.modules[name] = module
        spec.loader.exec_module(module)
        return module
    module = types.ModuleType(name)
    module.__file__ = str(MODULE_PATH)
    sys.modules[name] = module
    exec(compile(source, str(MODULE_PATH), "exec"), module.__dict__)
    return module


C = _load("svg_physics_common_under_test", MODULE_PATH)
SMOKE = _load("smoke_session_svg_for_captions", SCRIPTS / "smoke-session-svg.py")

# Named (statement, refutation or failing variant) pairs. Only the first three
# pairs name real declarations on both sides. Pairs 1 and 2 are the same two
# decls, bare and namespaced: `HKTheory.hasMassGap` is a `def` (a Prop) in
# PhysProof/Physics/QFT/Axioms/HaagKastler.lean, and
# `TubeDensity.free_scalar_not_hasMassGap` is PhysProof/Physics/QFT/FreeField/
# TubeDensity/Refutation.lean:12. Pair 3 is `landauer_entropy_heat_bound` /
# `naive_landauer_fails_imperfect_erasure`, PhysProof/Foundations/
# InformationThermodynamics/LandauerErasure.lean:287 and :609 (checked against
# d1e7780fc). The other five pairs are synthetic names that drive each keyword
# route and the fallback: every right-hand `not_` / `_fails_` name is invented,
# and of the left-hand names only `chsh_lhv_sharp`, `spectral_gap_undecidable`
# and `transferL2_ne_zero` exist (`kraft_inequality` is a structure field,
# `reflection_positivity_qft` is not in the tree). The routing reads only the
# name string, so a synthetic name tests it as well as a real one.
PAIRS = (
    ("hasMassGap", "free_scalar_not_hasMassGap"),
    ("HKTheory.hasMassGap", "TubeDensity.free_scalar_not_hasMassGap"),
    ("landauer_entropy_heat_bound", "naive_landauer_fails_imperfect_erasure"),
    ("chsh_lhv_sharp", "not_chsh_lhv_sharp"),
    ("kraft_inequality", "kraft_inequality_fails_without_prefix_free"),
    ("spectral_gap_undecidable", "not_spectral_gap_undecidable"),
    ("reflection_positivity_qft", "not_reflection_positivity_qft"),
    ("transferL2_ne_zero", "not_transferL2_ne_zero"),
)

# Result phrases the pre-2026-11-16 lines used, plus generic result verbs.
RESULT_PHRASES = (
    "proved", "proves", "push", "strictly positive", "costs at least",
    "no algorithm", "obey", "must", "no local hidden-variable theory",
    "can reproduce", "turns euclidean", "no massless",
)
FRONTIER_BANNED = ("proved", "boundary", "push")


def subject_lines(mod) -> list[tuple[str, str]]:
    """(label, line) for every caption this change governs."""
    out = [("frontier", mod.PRINCIPLE["frontier"]), ("info", mod.PRINCIPLE["info"])]
    for keys, _domains, line in mod._SUBJECT_LINES:
        out.append(("keyword:" + "/".join(keys), line))
    return out


def frontier_violations(mod) -> list[str]:
    line = mod.PRINCIPLE["frontier"].lower()
    found = [w for w in FRONTIER_BANNED if w in line]
    return [f"FRONTIER-ASSERTS: fallback contains {w!r}" for w in found]


def subject_form_violations(mod) -> list[str]:
    out = []
    for label, line in subject_lines(mod):
        if label == "frontier":
            continue
        if not line.startswith("about "):
            out.append(f"NOT-A-SUBJECT: {label}: {line!r} does not start with 'about '")
        low = line.lower()
        for phrase in RESULT_PHRASES:
            if phrase in low:
                out.append(f"RESULT-PHRASE: {label}: {line!r} contains {phrase!r}")
    return out


def caption(mod, decl: str, domain: str | None = None) -> str:
    entry = {"decl_name": decl}
    return mod.principle_for(domain or mod.pick_domain(entry), entry)


def pair_violations(mod) -> list[str]:
    out = []
    for stmt, refutation in PAIRS:
        a, b = caption(mod, stmt), caption(mod, refutation)
        if a != b:
            out.append(f"PAIR-SPLIT: {stmt!r} -> {a!r} but {refutation!r} -> {b!r}")
        # The not-found path of generate-celebration-svg.py forces "frontier".
        fa, fb = caption(mod, stmt, "frontier"), caption(mod, refutation, "frontier")
        if fa != fb:
            out.append(f"PAIR-SPLIT(frontier): {stmt!r} -> {fa!r} but {refutation!r} -> {fb!r}")
    return out


class SubjectCaptions(unittest.TestCase):
    def test_frontier_fallback_claims_nothing(self):
        self.assertEqual(frontier_violations(C), [])
        self.assertEqual(C.PRINCIPLE["frontier"],
                         "no plain-language summary yet; the Lean statement is the claim")
        self.assertEqual(caption(C, "transferL2_ne_zero"), C.PRINCIPLE["frontier"])

    def test_keyword_and_info_lines_name_a_subject(self):
        self.assertEqual(subject_form_violations(C), [])

    def test_statement_and_refutation_share_a_caption(self):
        self.assertEqual(pair_violations(C), [])
        self.assertIn("mass gap", caption(C, "free_scalar_not_hasMassGap"))
        self.assertIn("Landauer", caption(C, "naive_landauer_fails_imperfect_erasure"))

    def test_lines_fit_the_mobile_rows_and_the_plain_caption_rule(self):
        # render_strip wraps the principle at 38 characters and keeps 2 rows.
        for label, line in subject_lines(C):
            with self.subTest(label=label):
                self.assertLessEqual(len(C._wrap(line, 38)), 2, line)
                self.assertGreaterEqual(len(line), 40, line)
                self.assertGreaterEqual(len(line.split()), 6, line)
                self.assertGreaterEqual(SMOKE._plain_ratio(line), 0.6, line)


class GeneratorEndToEnd(unittest.TestCase):
    """Run generate-celebration-svg.py, the live caller, on a fixture DB."""

    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory(prefix="physproof-captions-")
        db = {"sorrys": [
            {"decl_name": "HKTheory.hasMassGap", "status": "done", "proof_kind": "genuine",
             "file": "PhysProof/Physics/QFT/Axioms/HaagKastler.lean", "line": 1,
             "description": "the Haag-Kastler net has a mass gap"},
            {"decl_name": "TubeDensity.free_scalar_not_hasMassGap", "status": "done",
             "proof_kind": "genuine",
             "file": "PhysProof/Physics/QFT/FreeField/TubeDensity/Refutation.lean", "line": 12,
             "description": "hasMassGap is false on the free massive scalar net"},
        ]}
        cls.db = Path(cls.tmp.name) / "sorry-db.json"
        cls.db.write_text(json.dumps(db))

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def principle_text(self, target: str, viewport: str = "desktop") -> str:
        r = subprocess.run(
            [sys.executable, str(CELEBRATION), target, "--level", "intuitive",
             "--viewport", viewport, "--no-feature", "--db", str(self.db)],
            capture_output=True, text=True, timeout=60)
        self.assertEqual(r.returncode, 0, r.stderr)
        runs = re.findall(r'font-style="italic"[^>]*>([^<]*)</text>', r.stdout)
        self.assertTrue(runs, f"no caption run in the {target} strip")
        return html.unescape(" ".join(runs))

    def test_found_pair_renders_one_subject_caption(self):
        a = self.principle_text("hasMassGap")
        b = self.principle_text("free_scalar_not_hasMassGap")
        self.assertEqual(a, b)
        self.assertTrue(a.startswith("about the mass gap"), a)
        self.assertNotIn("strictly positive", a)

    def test_not_found_targets_share_a_caption_and_fall_back_neutrally(self):
        # Neither Landauer decl is in the fixture DB, so the generator forces
        # the "frontier" domain; the Landauer keyword line still applies.
        a = self.principle_text("naive_landauer_fails_imperfect_erasure")
        b = self.principle_text("landauer_entropy_heat_bound")
        self.assertEqual(a, b)
        self.assertTrue(a.startswith("about Landauer's principle"), a)
        self.assertNotIn("kT", a)
        self.assertEqual(self.principle_text("transferL2_ne_zero"), C.PRINCIPLE["frontier"])

    def test_mobile_twin_keeps_the_whole_caption(self):
        text = self.principle_text("free_scalar_not_hasMassGap", "mobile")
        self.assertEqual(text, caption(C, "free_scalar_not_hasMassGap"))


SOURCE = MODULE_PATH.read_text(encoding="utf-8")

OLD_FRONTIER = "this pushes the boundary of what has been rigorously proved"
OLD_MASS_GAP = "the spectrum has a strictly positive mass gap — no massless excitations"
OLD_INFO = "erasing one bit of information costs at least kT·ln2 of heat"


def mutant(name: str, old: str, new: str, count: int = 1):
    assert SOURCE.count(old) == count, f"mutation anchor for {name} not found {count}x"
    return _load(f"svg_physics_common_mutant_{name}", source=SOURCE.replace(old, new))


class MutationControls(unittest.TestCase):
    """Each checker must catch the defect it exists for."""

    def test_old_frontier_line_is_caught(self):
        m = mutant("frontier", '"no plain-language summary yet; the Lean statement is the claim"',
                   repr(OLD_FRONTIER).replace("'", '"'))
        self.assertEqual(caption(m, "transferL2_ne_zero"), OLD_FRONTIER)
        v = frontier_violations(m)
        self.assertEqual(sorted(v), sorted(f"FRONTIER-ASSERTS: fallback contains {w!r}"
                                           for w in FRONTIER_BANNED), v)

    def test_old_mass_gap_line_is_caught(self):
        m = mutant("massgap", '"about the mass gap: whether the spectrum has a gap above the vacuum"',
                   '"' + OLD_MASS_GAP + '"')
        self.assertEqual(caption(m, "free_scalar_not_hasMassGap"), OLD_MASS_GAP)
        v = subject_form_violations(m)
        self.assertTrue(any(x.startswith("NOT-A-SUBJECT: keyword:mass_gap/massgap") for x in v), v)
        self.assertTrue(any("'strictly positive'" in x for x in v), v)
        # The pair check alone does not see this defect: both members get the
        # same false line. The subject-form check is what catches it.
        self.assertEqual(pair_violations(m), [])

    def test_old_info_line_is_caught(self):
        m = mutant("info", '"about information: entropy, coding, computation and heat"',
                   '"' + OLD_INFO + '"')
        self.assertEqual(caption(m, "solomonoff_dominance"), OLD_INFO)
        v = subject_form_violations(m)
        self.assertTrue(any(x.startswith("NOT-A-SUBJECT: info:") for x in v), v)
        self.assertTrue(any("'costs at least'" in x for x in v), v)

    def test_polarity_sensitive_caption_is_caught(self):
        # A caption that reads the refutation's name ("not_", "fails") and says
        # something different for it splits the pair.
        hook = "    for keys, domains, line in _SUBJECT_LINES:\n"
        m = mutant("polarity", hook,
                   "    if 'not_' in hay or 'fails' in hay:\n"
                   "        return 'about a refuted statement'\n" + hook)
        self.assertNotEqual(caption(m, "free_scalar_not_hasMassGap"), caption(m, "hasMassGap"))
        v = pair_violations(m)
        self.assertTrue(any(x.startswith("PAIR-SPLIT: 'hasMassGap'") for x in v), v)
        self.assertTrue(any("naive_landauer_fails_imperfect_erasure" in x for x in v), v)


if __name__ == "__main__":
    unittest.main(verbosity=2)
