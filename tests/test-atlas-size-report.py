#!/usr/bin/env python3
"""Fixture tests for scripts/atlas-size-report.py — no build, no network, no repository writes.

Every atlas here is written into a temporary directory, either by
atlas_format.write_fixture or by the small AtlasWriter builder below, so the
tests pin the tool's arithmetic without depending on a live .proof-atlas.
Each property that could silently go wrong has a mutation control: a broken
variant of the step under test must fail the same check.
"""
import gzip
import hashlib
import importlib.util
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "scripts"
sys.path.insert(0, str(SCRIPTS))
import atlas_format as AF  # noqa: E402

_spec = importlib.util.spec_from_file_location("atlas_size_report", SCRIPTS / "atlas-size-report.py")
R = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(R)
TOOL = [sys.executable, str(SCRIPTS / "atlas-size-report.py")]


def make_atlas(out_dir, modules, private=(), stored_gz=True, version=2):
    """A valid PATL atlas: `modules` is [(module name, number of declarations)].

    Declaration j of a module cites declaration j-1 of the same module and the
    single star `Real`; `private` lists (module index, decl index) pairs whose
    names are stored mangled with the PRIVATE flag. Returns (dir, blob).
    """
    os.makedirs(out_dir, exist_ok=True)
    st = AF.StringTable()
    decls = []
    for mi, (mname, n) in enumerate(modules):
        for j in range(n):
            name = "%s.d%d" % (mname, j)
            if (mi, j) in private:
                name = "_private.%s.0.d%d" % (mname, j)
            decls.append((mi, j, name))
    n_decl = len(decls)
    N = n_decl + 1
    star = n_decl
    POLR, NAME, MODL, FLG, DPTH = [], [], [], [], []
    EOFF, ETGT, SOFF, STGT = [0], [], [0], []
    first = {}
    for i, (mi, j, name) in enumerate(decls):
        first.setdefault(mi, i)
        POLR += list(AF.quant_polar(200 + 7 * (i % 50) + j, 0.01 * i))
        NAME.append(st.add(name))
        MODL.append(mi)
        FLG.append(AF.FLAG["PRIVATE"] if (mi, j) in private else 0)
        DPTH.append(min(j, 250))
        if j:
            ETGT.append(i - 1)
        EOFF.append(len(ETGT))
        STGT.append(star)
        SOFF.append(len(STGT))
    POLR += list(AF.quant_polar(30, 0.3))
    NAME.append(st.add("Real"))
    MODL.append(AF.NONE_U16)
    FLG.append(0)
    DPTH.append(AF.NONE_U8)
    EOFF.append(len(ETGT))
    SOFF.append(len(STGT))
    FANI = [0] * N
    for t in ETGT + STGT:
        FANI[t] += 1
    FANO = [EOFF[i + 1] - EOFF[i] for i in range(N)]
    kinds = [AF.KIND["theorem"]] * n_decl + [AF.KIND["star"]]
    M = len(modules)
    MNAM = [st.add(m) for m, _ in modules]
    MFIL = [st.add(m.replace(".", "/") + ".lean") for m, _ in modules]
    MCNT = [n for _, n in modules]
    MOFF = [0]
    for n in MCNT:
        MOFF.append(MOFF[-1] + n)
    RNAM, RSLG, RGLS = [st.add("Region")], [st.add("region")], [st.add("one region")]
    CNAM = [st.add("cluster")]
    strb, stro = st.encode()
    w = AF.AtlasWriter(version=version)
    w.add("POLR", "u16", 2, POLR)
    for tag, vals in (("DPTH", DPTH), ("HGHT", [0] * N), ("REGN", [0] * n_decl + [AF.NONE_U8]),
                      ("KIND", kinds), ("STAT", [AF.STATUS["KERNEL_PURE"]] * N), ("TRST", [0] * N), ("FLAG", FLG)):
        w.add(tag, "u8", 1, vals)
    w.add("CLUS", "u16", 1, [0] * n_decl + [AF.NONE_U16])
    w.add("MODL", "u16", 1, MODL)
    for tag, vals in (("LOC", [3] * N), ("FANI", FANI), ("FANO", FANO), ("BRTH", [900] * N), ("PROV", [0] * N),
                      ("LINE", [10 + i for i in range(N)])):
        w.add(tag, "u16", 1, vals)
    w.add("NAME", "u32", 1, NAME)
    w.add("EOFF", "u32", 1, EOFF)
    w.add("ETGT", "u16", 1, ETGT)
    w.add("SOFF", "u32", 1, SOFF)
    w.add("STGT", "u16", 1, STGT)
    w.add("MNAM", "u32", 1, MNAM)
    w.add("MFIL", "u32", 1, MFIL)
    w.add("MREG", "u8", 1, [0] * M)
    w.add("MCLU", "u16", 1, [0] * M)
    w.add("MPOS", "u16", 2, [100, 200] * M)
    w.add("MCNT", "u16", 1, MCNT)
    w.add("MTIR", "u8", 1, [0] * M)
    w.add("MPHS", "u8", 1, [1] * M)
    w.add("MBRT", "u16", 1, [900] * M)
    w.add("MLST", "u16", 1, [1000] * M)
    w.add("MOFF", "u32", 1, MOFF)
    w.add("MEOF", "u32", 1, [0] * (M + 1))
    w.add("METG", "u16", 1, [])
    w.add("MEWT", "u16", 1, [])
    w.add("CNAM", "u32", 1, CNAM)
    w.add("CREG", "u8", 1, [0])
    w.add("CANG", "f32", 2, [0.0, 6.0])
    w.add("CCNT", "u16", 1, [n_decl])
    w.add("COFF", "u16", 1, [0, 1])
    w.add("RNAM", "u32", 1, RNAM)
    w.add("RSLG", "u32", 1, RSLG)
    w.add("RGLS", "u32", 1, RGLS)
    w.add("RANG", "f32", 2, [0.0, 6.0])
    w.add("RCNT", "u16", 1, [n_decl])
    w.add("ROFF", "u16", 1, [0, 1])
    w.add("RING", "f32", 1, [110.0, 500.0, 1000.0])
    w.add_bytes("STRB", strb)
    w.add("STRO", "u32", 1, stro)
    blob = w.finish()
    (Path(out_dir) / ("atlas-%s.bin" % w.hash)).write_bytes(blob)
    if stored_gz:
        (Path(out_dir) / ("atlas-%s.bin.gz" % w.hash)).write_bytes(R.compress(blob, "zlib")[0])
    manifest = {"schema": AF.MANIFEST_SCHEMA, "version": version, "hash": w.hash,
                "bin": {"bytes": len(blob)},
                "counts": {"nodes": N, "decls": n_decl, "stars": 1, "plates": 0, "modules": M, "clusters": 1,
                           "regions": 1, "edges": len(ETGT), "starEdges": len(STGT), "moduleEdges": 0,
                           "maxDepth": max(DPTH[:n_decl]) if n_decl else 0}}
    (Path(out_dir) / "manifest.json").write_text(json.dumps(manifest))
    return out_dir, blob


def tree_digest(path):
    h = hashlib.sha256()
    for p in sorted(Path(path).rglob("*")):
        h.update(str(p.relative_to(path)).encode())
        if p.is_file():
            h.update(p.read_bytes())
    return h.hexdigest()


LEAN = """/-! module doc
theorem fake_in_module_doc : True := trivial -/
namespace X
/-- a docstring that mentions
theorem not_a_decl : True := trivial -/
private theorem a : True := trivial
protected def b := 1
noncomputable def c : Nat := 0
@[simp] lemma d : True := trivial
@[simp, norm_cast]
theorem e : True := trivial
private noncomputable abbrev f := 2
instance : Inhabited Nat := ⟨0⟩
structure S where
  x : Nat
example : True := trivial
-- theorem commented_out : True := trivial
def g := "/- not a comment"
theorem h : True := trivial
/- block
  /- nested -/
  theorem nested_hidden : True := trivial
-/
end X
"""
LEAN_EXPECTED = {"abbrev": 1, "def": 3, "instance": 1, "lemma": 1, "structure": 1, "theorem": 3}


class SizeReportTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    # ---------------------------------------------------------------- summary
    def test_summary_counts_equal_manifest_for_every_fixture_kind(self):
        for version in (1, 2):
            for empirical in (False, True):
                with self.subTest(version=version, empirical=empirical):
                    out = self.dir / ("fx-%d-%d" % (version, empirical))
                    AF.write_fixture(str(out), empirical=empirical, version=version)
                    s = R.summary(R.load_target(out), top=0)
                    manifest = json.loads((out / "manifest.json").read_text())
                    self.assertTrue(s["manifestAgrees"])
                    for key, value in manifest["counts"].items():
                        self.assertEqual(s["counts"][key], value, key)
                    self.assertTrue(s["layout"]["ok"])
                    self.assertEqual(sum(m["nodes"] for m in s["modules"]), manifest["counts"]["decls"])
                    self.assertEqual(sum(r["nodesByREGN"] for r in s["regions"]), manifest["counts"]["decls"])

    def test_summary_budget_is_the_producers_and_headroom_is_exact(self):
        out, _blob = make_atlas(self.dir / "a", [("A.Alpha", 30), ("B.Beta", 40)])
        s = R.summary(R.load_target(out), top=0)
        gz = next(Path(out).glob("*.bin.gz")).stat().st_size
        self.assertEqual(s["bytes"]["budget"], R.producer().GZ_BUDGET)
        self.assertEqual(s["bytes"]["binGz"], gz)
        self.assertEqual(s["bytes"]["headroom"], R.producer().GZ_BUDGET - gz)
        self.assertEqual(s["nodeIndex"]["cap"], AF.NONE_U16 - 1)

    def test_module_attribution_sums_to_the_container(self):
        out, _blob = make_atlas(self.dir / "a", [("A.Alpha", 30), ("B.Beta", 40), ("C.Gamma", 5)])
        atlas = R.load_target(out)
        rows, unassigned = R.modules(atlas)
        c = R.counts(atlas)
        self.assertEqual(unassigned, c["stars"] + c["plates"])
        self.assertEqual(sum(r["nodes"] for r in rows), c["decls"])
        self.assertEqual(sum(r["edges"] for r in rows), c["edges"])
        self.assertEqual(sum(r["starEdges"] for r in rows), c["starEdges"])
        self.assertEqual([r["nodes"] for r in rows], [r["mcnt"] for r in rows])

    def test_private_and_mangled_counts(self):
        out, _blob = make_atlas(self.dir / "a", [("A.Alpha", 6), ("B.Beta", 4)], private={(0, 1), (1, 3)})
        s = R.summary(R.load_target(out), top=0)
        self.assertEqual(s["private"], {"flagged": 2, "mangledNames": 2})
        by = {m["module"]: m for m in s["modules"]}
        self.assertEqual((by["A.Alpha"]["private"], by["B.Beta"]["mangledPrivate"]), (1, 1))

    def test_layout_check_catches_unaccounted_bytes(self):
        out, blob = make_atlas(self.dir / "a", [("A.Alpha", 8)], stored_gz=False)
        self.assertTrue(R.layout_check(R.load_target(out))["ok"])
        # mutation: trailing bytes the directory does not describe still parse, but must fail the check
        bad = self.dir / "bad" / "atlas-000000000000.bin"
        bad.parent.mkdir()
        bad.write_bytes(blob + b"\0" * 8)
        self.assertFalse(R.layout_check(R.load_target(bad))["ok"])

    def test_corrupt_section_is_refused_not_measured(self):
        out, blob = make_atlas(self.dir / "a", [("A.Alpha", 8)], stored_gz=False)
        _v, rows = AF.atlas_directory(blob)
        off = next(r[5] for r in rows if r[0] == "LOC")
        broken = bytearray(blob)
        broken[off] ^= 0xFF
        p = self.dir / "atlas-111111111111.bin"
        p.write_bytes(bytes(broken))
        with self.assertRaisesRegex(ValueError, "crc mismatch LOC"):
            R.load_target(p)

    # ---------------------------------------------------------------- delta
    def test_delta_of_an_atlas_with_itself_is_zero(self):
        AF.write_fixture(str(self.dir / "fx"), empirical=True, version=2)
        atlas = R.load_target(self.dir / "fx")
        d = R.delta(atlas, atlas)
        self.assertTrue(all(v == 0 for v in d["counts"].values()))
        self.assertEqual(d["bytes"]["bin"], 0)
        self.assertTrue(all(r["delta"] == 0 and r["standaloneGzip9Delta"] == 0 for r in d["sections"]))
        self.assertEqual((d["modules"]["added"], d["modules"]["removed"], d["modules"]["changed"]), ([], [], []))
        self.assertEqual((d["names"]["added"], d["names"]["removed"]), (0, 0))
        self.assertTrue(all(v == 0 for v in d["names"]["commonNodesWithChangedRow"].values()))

    def test_k_extra_nodes_in_one_module_give_plus_k_for_exactly_that_module(self):
        k = 7
        old, _ = make_atlas(self.dir / "old", [("A.Alpha", 12), ("B.Beta", 9)])
        new, _ = make_atlas(self.dir / "new", [("A.Alpha", 12), ("B.Beta", 9 + k)])
        d = R.delta(R.load_target(old), R.load_target(new))
        self.assertEqual(d["counts"]["nodes"], k)
        self.assertEqual(d["modules"]["changed"], [{"module": "B.Beta", "old": 9, "new": 9 + k, "delta": k}])
        self.assertEqual((d["modules"]["added"], d["modules"]["removed"]), ([], []))
        self.assertTrue(d["modules"]["equalsDeclDelta"])
        self.assertEqual((d["names"]["added"], d["names"]["addedInExistingModules"]), (k, k))

    def test_modules_are_matched_by_name_not_by_index(self):
        old, _ = make_atlas(self.dir / "old", [("A.Alpha", 12), ("B.Beta", 9)])
        new, _ = make_atlas(self.dir / "new", [("A.Aardvark", 4), ("A.Alpha", 12), ("B.Beta", 9)])
        o, n = R.load_target(old), R.load_target(new)
        d = R.delta(o, n)
        self.assertEqual(d["modules"]["added"], [{"module": "A.Aardvark", "nodes": 4}])
        self.assertEqual(d["modules"]["changed"], [])
        self.assertEqual(d["names"]["addedInNewModules"], 4)
        # mutation: an index-matched delta charges the inserted module's nodes to the wrong modules
        mcnt_old, mcnt_new = o.values("MCNT"), n.values("MCNT")
        by_index = [mcnt_new[i] - mcnt_old[i] for i in range(len(mcnt_old))]
        self.assertNotEqual(by_index, [0, 0])

    def test_delta_reproduce_is_same_mode_on_both_sides(self):
        old, _ = make_atlas(self.dir / "old", [("A.Alpha", 40)])
        new, _ = make_atlas(self.dir / "new", [("A.Alpha", 40), ("B.Beta", 25)])
        d = R.delta(R.load_target(old), R.load_target(new), reproduce=("zlib",))
        run = d["reproduce"]["runs"][0]
        self.assertTrue(run["oldIdenticalToStored"] and run["newIdenticalToStored"])
        self.assertEqual(run["delta"], d["bytes"]["binGz"])
        self.assertAlmostEqual(run["perNode"], run["delta"] / 25, places=3)

    def test_module_list_group(self):
        old, _ = make_atlas(self.dir / "old", [("A.Alpha", 10)])
        new, _ = make_atlas(self.dir / "new", [("A.Alpha", 10), ("B.Beta", 6), ("C.Gamma", 3)])
        d = R.delta(R.load_target(old), R.load_target(new), module_list=["B.Beta", "C.Gamma", "D.Missing"])
        g = d["group"]
        self.assertEqual((g["found"], g["nodes"], g["edges"], g["missing"]), (2, 9, 5 + 2, ["D.Missing"]))

    # ---------------------------------------------------------------- compressor
    def test_zlib_mode_never_starts_a_process(self):
        out, blob = make_atlas(self.dir / "a", [("A.Alpha", 50)], stored_gz=False)
        # the producer swallows any exception from its 7-Zip attempt, so count calls instead of raising
        with patch.object(subprocess, "run", side_effect=OSError("a subprocess ran")) as run:
            packed, winner, log = R.compress(blob, "zlib")
        run.assert_not_called()
        self.assertEqual(gzip.decompress(packed), blob)
        self.assertEqual(winner, "zlib")
        self.assertTrue(all(call.get("refused") for call in log))

    def test_identify_reproduces_and_a_flipped_byte_does_not(self):
        out, blob = make_atlas(self.dir / "a", [("A.Alpha", 50)])
        r = R.identify(R.load_target(out), modes=("zlib",))
        self.assertEqual(r["reproducedBy"], "zlib")
        gz = next(Path(out).glob("*.bin.gz"))
        data = bytearray(gz.read_bytes())
        data[len(data) // 2] ^= 1
        gz.write_bytes(bytes(data))
        self.assertIsNone(R.identify(R.load_target(out), modes=("zlib",))["reproducedBy"])

    def test_winner_is_the_tool_whose_payload_matches(self):
        payload = gzip.compress(b"x" * 1000, mtime=0)
        normalized = payload[:9] + b"\xff" + payload[10:]
        rec = R._Recorder(refuse=False)
        rec.calls = [{"tool": "7z", "returncode": 0, "stdout": payload}]
        self.assertEqual(R._winner(normalized, rec.calls), "7z")
        # mutation: one payload byte differs, so the output did not come from that tool
        other = bytearray(payload)
        other[12] ^= 1
        rec.calls = [{"tool": "7z", "returncode": 0, "stdout": bytes(other)}]
        self.assertEqual(R._winner(normalized, rec.calls), "zlib")

    # ---------------------------------------------------------------- marginal
    def test_zero_fill_keeps_the_producers_path_and_a_crc_free_fill_does_not(self):
        out, blob = make_atlas(self.dir / "a", [("A.Alpha", 60), ("B.Beta", 40)], stored_gz=False)
        _v, rows = AF.atlas_directory(blob)
        variant = R.zero_fill(blob, rows, ("LOC",))
        self.assertTrue(R._path_preserved(blob, variant))
        # mutation: zeroing without rewriting the CRC breaks the container, so the producer would
        # fall back to whole-buffer compression and the "marginal" would measure that switch
        mutant = bytearray(blob)
        off, length = next((r[5], r[6]) for r in rows if r[0] == "LOC")
        mutant[off:off + length] = bytes(length)
        self.assertFalse(R._path_preserved(blob, bytes(mutant)))
        self.assertEqual(R.producer()._patl_section_starts(bytes(mutant)), ())

    def test_marginal_accounting(self):
        out, _blob = make_atlas(self.dir / "a", [("A.Alpha", 120), ("B.Beta", 80)])
        m = R.marginal(R.load_target(out), mode="zlib")
        self.assertTrue(m["allPathsPreserved"])
        self.assertTrue(m["full"]["identicalToStored"])
        by = {g["group"]: g for g in m["groups"]}
        # PROV and TRST are all zero already: zeroing them changes nothing, so their marginal is exactly 0
        self.assertEqual((by["PROV"]["marginal"], by["TRST"]["marginal"]), (0, 0))
        self.assertGreater(by["STRB"]["marginal"], 0)
        self.assertEqual(m["sumOfSingleMarginals"] + m["remainder"], m["full"]["bytes"])
        g = R.marginal(R.load_target(out), mode="zlib", groups=[("STRB", "STRO")])
        self.assertEqual(g["groups"][0]["rawBytes"], by["STRB"]["rawBytes"] + by["STRO"]["rawBytes"])
        self.assertIsNone(g["remainder"])

    # ---------------------------------------------------------------- estimate
    def test_estimate_counts_modifiers_and_skips_comments_and_examples(self):
        f = self.dir / "Toy.lean"
        f.write_text(LEAN, encoding="utf-8")
        c = R.count_declarations(LEAN)
        self.assertEqual(c["byKeyword"], LEAN_EXPECTED)
        self.assertEqual((c["declarations"], c["examples"]), (10, 1))
        e = R.estimate(files=[str(f)], rates=[20.0], repo=str(self.dir))
        self.assertEqual((e["declarationDelta"], e["examplesSeen"]), (10, 1))
        self.assertEqual(e["bytes"][0]["estimate"], 200)

    def test_estimate_mutants_fail(self):
        P = R.producer()
        bare = re.compile(r"^\s*(theorem|lemma|def|abbrev|structure|class|instance|axiom|inductive|opaque)\b")
        with patch.object(P, "KEYWORD_RE", bare):
            self.assertLess(R.count_declarations(LEAN)["declarations"], 10)   # misses private/@[..]/noncomputable
        raw = sum(1 for ln in LEAN.splitlines() if P.KEYWORD_RE.match(ln))
        # without comment blanking, the module doc, the docstring and the nested comment each add one
        self.assertEqual(raw, 13)
        # without string handling the quoted "/-" would swallow `theorem h`
        self.assertEqual(R.count_declarations(LEAN.replace('"', " "))["declarations"], 9)

    def test_estimate_against_git_revisions(self):
        repo = self.dir / "repo"
        (repo / "P").mkdir(parents=True)
        git = ["git", "-C", str(repo), "-c", "user.name=t", "-c", "user.email=t@example.invalid",
               "-c", "core.hooksPath=/dev/null", "-c", "commit.gpgsign=false"]
        subprocess.run(git[:3] + ["init", "-q"], check=True)
        (repo / "P/Old.lean").write_text("theorem a : True := trivial\n")
        (repo / "P/Keep.lean").write_text("def x := 1\ndef y := 2\n")
        subprocess.run(git + ["add", "-A"], check=True)
        subprocess.run(git + ["commit", "-qm", "base"], check=True)
        base = subprocess.run(git[:3] + ["rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
        (repo / "P/Old.lean").unlink()
        (repo / "P/Keep.lean").write_text("def x := 1\ndef y := 2\nprivate def z := 3\nexample : True := trivial\n")
        (repo / "P/New.lean").write_text("@[simp] theorem n1 : True := trivial\nlemma n2 : True := trivial\n")
        (repo / "P/Sub").mkdir()
        (repo / "P/Sub/Deep.lean").write_text("local notation \"ε\" => (1 : Nat)\ndef deep := ε\n")
        (repo / "META").mkdir()
        (repo / "META/Receipt.lean").write_text("theorem outside_the_source_tree : True := trivial\n")
        subprocess.run(git + ["add", "-A"], check=True)
        subprocess.run(git + ["commit", "-qm", "head"], check=True)
        e = R.estimate(base=base, head="HEAD", repo=str(repo), prefix="P/")
        by = {r["file"]: r for r in e["files"]}
        self.assertEqual(sorted(by), ["P/Keep.lean", "P/New.lean", "P/Old.lean", "P/Sub/Deep.lean"])
        self.assertEqual((by["P/Old.lean"]["delta"], by["P/Keep.lean"]["delta"], by["P/New.lean"]["delta"],
                          by["P/Sub/Deep.lean"]["delta"]), (-1, 1, 2, 1))
        self.assertEqual((e["declarationDelta"], e["examplesSeen"], e["auxiliaryCommandsSeen"]), (3, 1, 1))
        self.assertEqual(by["P/New.lean"]["module"], "P.New")
        # mutation: with no source prefix the META receipt would be charged as an atlas node
        self.assertEqual(R.estimate(base=base, head="HEAD", repo=str(repo), prefix="")["declarationDelta"], 4)
        # the default prefix is the builder's own source directory
        self.assertEqual(R.source_prefix(), "PhysProof/")

    def test_estimate_calibration_against_an_atlas(self):
        out, _ = make_atlas(self.dir / "a", [("P.New", 3)])
        f = self.dir / "P" / "New.lean"
        f.parent.mkdir()
        f.write_text("theorem d0 : True := trivial\ntheorem d1 : True := trivial\n")
        e = R.estimate(files=[str(f)], repo=str(self.dir), against=str(out))
        self.assertEqual(e["calibration"]["modules"],
                         [{"module": "P.New", "keywordCount": 2, "atlasNodes": 3, "difference": 1,
                           "auxiliaryCommands": 0}])

    # ---------------------------------------------------------------- CLI and read-only
    def test_cli_is_read_only_and_json_agrees(self):
        old, _ = make_atlas(self.dir / "old", [("A.Alpha", 30)])
        new, _ = make_atlas(self.dir / "new", [("A.Alpha", 30), ("B.Beta", 12)])
        lean = self.dir / "T.lean"
        lean.write_text(LEAN, encoding="utf-8")
        before = tree_digest(self.dir)
        runs = [["summary", str(new), "--json"], ["delta", str(old), str(new), "--json", "--reproduce", "zlib"],
                ["marginal", str(new), "--mode", "zlib", "--jobs", "2", "--json"],
                ["compressor", str(new), "--modes", "zlib", "--json"],
                ["estimate", str(lean), "--bytes-per-node", "23", "--budget-target", str(new), "--json"]]
        outputs = []
        for args in runs:
            proc = subprocess.run(TOOL + args, capture_output=True, text=True, cwd=str(self.dir))
            self.assertEqual(proc.returncode, 0, args[0] + ": " + proc.stderr[-400:])
            outputs.append(json.loads(proc.stdout))
        self.assertEqual(tree_digest(self.dir), before)
        self.assertEqual(outputs[0]["counts"]["nodes"], 43)
        self.assertEqual(outputs[1]["counts"]["nodes"], 12)
        self.assertTrue(outputs[2]["allPathsPreserved"])
        self.assertEqual(outputs[3]["reproducedBy"], "zlib")
        self.assertEqual(outputs[4]["declarationDelta"], 10)


if __name__ == "__main__":
    unittest.main(verbosity=2)
