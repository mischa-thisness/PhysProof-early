"""Render META/.../README.md from the measurement JSONs, so every number in it is read, not typed."""
import json
import sys
from pathlib import Path

D = Path(sys.argv[1])
J = lambda name: json.loads((D / name).read_text())  # noqa: E731
f = lambda n: "{:,}".format(n) if isinstance(n, int) else str(n)  # noqa: E731

sm, sw = J("summary-main-39d4c5ba85c8.json"), J("summary-w3-13ef9987ec32.json")
cm, cw = J("compressor-main-39d4c5ba85c8.json"), J("compressor-w3-13ef9987ec32.json")
dl, d2 = J("delta-main-w3.json"), J("delta-main-w3-wave2group.json")
est = J("estimate-d1e7780fc-2bba46ffd.json")
src = J("build-sources.json")
gates = J("gate-runs.json")
mz, m7, mp = J("marginal-w3-zlib.json"), J("marginal-w3-zlib7z.json"), J("marginal-w3-producer.json")
f7, fp, fm = (J("marginal-w3-families-zlib7z.json"), J("marginal-w3-families-producer.json"),
              J("marginal-main-families-zlib7z.json"))
wave3 = (D / "wave3-modules.txt").read_text().split()
budget = sw["bytes"]["budget"]
runs = {r["mode"]: r for r in dl["reproduce"]["runs"]}
mode_of = {"zlib": "zlib only", "zlib+7z": "zlib + 7-Zip", "producer": "zlib + 7-Zip + Zopfli"}

L = []
w = L.append
w("# Atlas size report: what the 1 MiB transport holds, and what waves 2 and 3 cost")
w("")
w("Session 1062, 2026-11-19. Measured numbers for Mischa's pending decision between raising the atlas")
w("budget and compressing harder. Nothing here recommends either, and nothing was changed: no budget,")
w("no compressor, no atlas script, no stored data. The numbers below are read by `tools/render-readme.py`")
w("from the JSON files beside this README, which `scripts/atlas-size-report.py` wrote. The exceptions are")
w("the gate-run table (`tools/gate-runs.py`, from the gate logs), the build-source commits")
w("(`tools/build-sources.py`, from each manifest, into `build-sources.json`), the tool versions, the commit")
w("times quoted from `git log`, and the 1,255 raw keyword count (a receipt check).")
w("")
w("## Inputs")
w("")
sb = src["builds"]
w("| build | where | built from (manifest `sources.gitHead`) | generated | nodes | bin | stored .bin.gz |")
w("|---|---|---|---|---|---|---|")
w("| `39d4c5ba85c8` (main before waves 2-3) | main checkout `.proof-atlas` | `%s` | %s | %s | %s | %s |" % (
    sb["main"]["sources"]["gitHead"][:9], sm["generated"], f(sm["counts"]["nodes"]), f(sm["bytes"]["bin"]),
    f(sm["bytes"]["binGz"])))
w("| `13ef9987ec32` (wave-3 landing) | loop worktree `.proof-atlas` (gates6) | `%s` | %s | %s | %s | %s |" % (
    sb["w3"]["sources"]["gitHead"][:9], sw["generated"], f(sw["counts"]["nodes"]), f(sw["bytes"]["bin"]),
    f(sw["bytes"]["binGz"])))
w("")
w("Both were copied byte for byte (sha256 in the receipt) to untracked scratch before measuring, because the")
w("loop's next gate run overwrites its `.proof-atlas`. Decoded counts equal each manifest's counts (%s, %s),"
  % (sm["manifestAgrees"], sw["manifestAgrees"]))
w("and header + directory + padding + sections equals the container length in both (%s, %s)."
  % (sm["layout"]["ok"], sw["layout"]["ok"]))
w("")
w("## Which compressor made each run")
w("")
w("The builder's `compress_atlas_gzip` keeps the smallest of its zlib candidates, three 7-Zip runs")
w("(30 s timeout each) and, above 768 KiB, one optional Zopfli run (120 s timeout). The tool reruns that")
w("function on the retained bins in three modes that differ only in which external tools it may reach:")
w("")
w("| build | zlib only | zlib + 7-Zip | + Zopfli | stored | reproduced byte for byte by |")
w("|---|---|---|---|---|---|")
for name, c in (("`39d4c5ba85c8`", cm), ("`13ef9987ec32`", cw)):
    by = {r["mode"]: r for r in c["runs"]}
    w("| %s | %s | %s | %s | %s | %s (winner: %s) |" % (
        name, f(by["zlib"]["bytes"]), f(by["zlib+7z"]["bytes"]), f(by["producer"]["bytes"]), f(c["storedGz"]),
        mode_of[c["reproducedBy"]], by[c["reproducedBy"]]["winner"]))
w("")
w("Tools on this host: 7-Zip 26.06, Zopfli 0.2.3.post1 (the main checkout's `.venv/atlas-compression`),")
w("Python zlib 1.3.1.zlib-ng. Outputs are deterministic for fixed tools; the 7-Zip and Zopfli sizes above")
w("matched an earlier exploratory run exactly.")
w("")
w("The gate runs' bins were not retained, so their compressor can only be inferred from the script")
w("that ran them. The producer logs nothing when Zopfli succeeds or is absent, and the loop worktree")
w("has no `.venv/atlas-compression` (checked now: %s), so a run without" % (
    "present" if gates["loopWorktreeDefaultZopfliPathExistsNow"] else "absent"))
w("`PHYSPROOF_ATLAS_ZOPFLI_PYTHON` could not have used Zopfli. Whether its 7-Zip runs finished inside")
w("their 30 s timeout is not logged either.")
w("")
w("| gate run | script | Zopfli env set | hash | nodes | stored .bin.gz | budget |")
w("|---|---|---|---|---|---|---|")
for r in gates["runs"]:
    w("| %s | %s | %s | %s | %s | %s | %s |" % (
        r["run"], r["script"] or "(not found)", {True: "yes", False: "no", None: "?"}[r["zopfliEnvSet"]],
        r["hash"] or "(not written)", f(r["nodes"]) if r["nodes"] else "(not logged)", f(r["binGz"]),
        "pass" if r["budgetPass"] else "HARD FAIL"))
w("")
w("`gates-1115` (b57c04649ac7, no Zopfli) logged %s B for %s nodes; main's bin under zlib + 7-Zip gives"
  % (f(gates["runs"][1]["binGz"]), f(gates["runs"][1]["nodes"])))
w("%s B for the same node count. The two bins have different hashes, so this agreement is" % f(
    {r["mode"]: r for r in cm["runs"]}["zlib+7z"]["bytes"]))
w("recorded, not explained.")
w("")
w("## Bytes per node")
w("")
w("Same-mode slopes on the two retained builds (+%s nodes, main to wave 3):" % f(dl["counts"]["nodes"]))
w("")
w("| mode | main | wave 3 | delta | B per node | wave-3 headroom under %s B |" % f(budget))
w("|---|---|---|---|---|---|")
for mode in ("zlib", "zlib+7z", "producer"):
    r = runs[mode]
    w("| %s | %s | %s | %s | %s | %s |" % (mode_of[mode], f(r["old"]), f(r["new"]), f(r["delta"]), r["perNode"],
                                           f(r["newHeadroom"])))
w("")
w("Compressors differ in level (the same wave-3 bin is %s B under zlib only and %s B with Zopfli)," % (
    f(runs["zlib"]["new"]), f(runs["producer"]["new"])))
w("much less in slope (%s to %s B per node). At the measured slope, the Zopfli headroom is about %s nodes"
  % (runs["producer"]["perNode"], runs["zlib"]["perNode"],
     f(round(runs["producer"]["newHeadroom"] / runs["producer"]["perNode"]))))
w("and the 7-Zip-only headroom about %s nodes. Without both 7-Zip and Zopfli, the wave-3 bin is already"
  % f(round(runs["zlib+7z"]["newHeadroom"] / runs["zlib+7z"]["perNode"])))
w("%s B over the budget, so the budget verdict also depends on 7-Zip finishing inside its 30 s timeout."
  % f(-runs["zlib"]["newHeadroom"]))
w("A second, separate ceiling: node indices are u16 and the builder fails at 65,535 nodes; the wave-3")
w("build has %s nodes of index headroom." % f(sw["nodeIndex"]["headroom"]))
w("")
w("Steps between consecutive gate runs (stored sizes, compressor as inferred above):")
w("")
w("| from | to | nodes | stored gz | B per node | Zopfli env (from / to) |")
w("|---|---|---|---|---|---|")
seq = [r for r in gates["runs"] if r["nodes"]]
for a, b in zip(seq, seq[1:]):
    dn, dg = b["nodes"] - a["nodes"], b["binGz"] - a["binGz"]
    yn = {True: "yes", False: "no", None: "?"}
    same = "%s / %s" % (yn[a["zopfliEnvSet"]], yn[b["zopfliEnvSet"]])
    w("| %s | %s | %s | %s | %s | %s |" % (a["run"], b["run"], "{:+,}".format(dn), "{:+,}".format(dg),
                                           round(dg / dn, 1) if dn else "-", same))
w("")
w("Only steps with \"no / no\" share a compressor class, and even then a 7-Zip timeout could differ.")
w("These steps run from negative to above 40 B per node. The \"non-Zopfli marginal of about 31.6 B per")
w("node\" in this task's premise is (1,049,336 - 1,009,975) / 1,245: gates-1119-w3pre against")
w("gates-1119-land with the wave-3 landing's node count. It does not measure a compressor property:")
w("")
w("- gates-1119-w3pre hard-failed before writing, so its bin is gone and its node count was never logged;")
w("  1,245 assumes it had the landing's %s nodes." % f(sw["counts"]["nodes"]))
w("- No mode reproduces 1,049,336 B from the landing bin 13ef9987ec32 (zlib only %s, zlib + 7-Zip %s)," % (
    f(runs["zlib"]["new"]), f(runs["zlib+7z"]["new"])))
w("  so w3pre was a different bin. Its log time (22:25 local) precedes the wave-3 round-2 fix commits")
w("  (22:40-22:50) and merges (22:38-22:55).")
w("- On the retained builds the no-Zopfli slope is %s B per node (zlib + 7-Zip), next to %s with Zopfli."
  % (runs["zlib+7z"]["perNode"], runs["producer"]["perNode"]))
w("")
w("Bytes per node is an aggregate, not a per-declaration constant. Adding %s nodes rewrote the layout row"
  % f(dl["counts"]["nodes"]))
w("(POLR) of %s of the %s declarations both builds share (stars and plates not compared), and moved the"
  % (f(dl["names"]["commonNodesWithChangedRow"]["POLR"]), f(dl["names"]["common"])))
w("module and string-table indices (MODL, NAME) of %s: new modules and names enter ordered tables, so"
  % f(dl["names"]["commonNodesWithChangedRow"]["MODL"]))
w("later indices shift.")
w("")
w("## Where the bytes go (wave-3 build)")
w("")
w("Leave-one-family-out: zero a family's sections, rewrite their CRCs so the producer keeps the same block")
w("boundaries, recompress, and subtract. Zero bytes still cost a little, so each marginal slightly")
w("understates; marginals overlap, so they do not add up to the total.")
w("")
fam_name = {"STRB+STRO": "strings (names, files, labels)", "EOFF+ETGT": "declaration edges",
            "SOFF+STGT": "star (bedrock) edges", "POLR": "layout coordinates"}


def fam_label(g):
    if g in fam_name:
        return fam_name[g]
    if g.startswith("DPTH"):
        return "other node attributes (16 sections)"
    if g.startswith("EMPR"):
        return "empirical layer (4 sections)"
    if g.startswith("MNAM"):
        return "module tables (14 sections)"
    if g.startswith("CNAM"):
        return "clusters, regions, rings"
    return g


fz7 = {g["group"]: g for g in f7["groups"]}
fzp = {g["group"]: g for g in fp["groups"]}
fmm = {g["group"]: g for g in fm["groups"]}
w("| family | raw bytes | marginal, zlib + 7-Zip | marginal, + Zopfli | zlib + 7-Zip marginal on main | growth |")
w("|---|---|---|---|---|---|")
for g in sorted(fz7, key=lambda k: -fz7[k]["marginal"]):
    w("| %s | %s | %s | %s%s | %s | %s |" % (
        fam_label(g), f(fz7[g]["rawBytes"]), f(fz7[g]["marginal"]), f(fzp[g]["marginal"]),
        " (%s)" % fzp[g]["winner"] if fzp[g]["compressorSwitched"] else "", f(fmm[g]["marginal"]),
        "{:+,}".format(fz7[g]["marginal"] - fmm[g]["marginal"])))
w("")
w("Full sizes: zlib + 7-Zip %s B (winner %s), with Zopfli %s B (winner %s). A family marked with a winner"
  % (f(f7["full"]["bytes"]), f7["full"]["winner"], f(fp["full"]["bytes"]), fp["full"]["winner"]))
w("in parentheses dropped the variant below the 768 KiB Zopfli trigger, so its variant was packed by another")
w("candidate and that marginal mixes in the compressor switch.")
w("")
w("Top single sections (leave-one-section-out):")
w("")
s7 = {g["group"]: g for g in m7["groups"]}
sp = {g["group"]: g for g in mp["groups"]}
szl = {g["group"]: g for g in mz["groups"]}
std = {s["tag"]: s for s in sw["sections"]}
w("| section | raw bytes | standalone gzip-9 (estimate) | marginal, zlib only | marginal, zlib + 7-Zip | marginal, + Zopfli |")
w("|---|---|---|---|---|---|")
for g in sorted(s7, key=lambda k: -s7[k]["marginal"])[:14]:
    w("| %s | %s | %s | %s | %s | %s%s |" % (g, f(s7[g]["rawBytes"]), f(std[g]["standaloneGzip9"]), f(szl[g]["marginal"]),
                                         f(s7[g]["marginal"]), f(sp[g]["marginal"]),
                                         " (%s)" % sp[g]["winner"] if sp[g]["compressorSwitched"] else ""))
w("")
w("Sum of single-section marginals versus the full size: zlib only %s of %s; zlib + 7-Zip %s of %s;"
  % (f(mz["sumOfSingleMarginals"]), f(mz["full"]["bytes"]), f(m7["sumOfSingleMarginals"]), f(m7["full"]["bytes"])))
w("with Zopfli %s of %s. Every zero-filled variant kept the producer's section boundaries: %s, %s, %s."
  % (f(mp["sumOfSingleMarginals"]), f(mp["full"]["bytes"]), mz["allPathsPreserved"], m7["allPathsPreserved"],
     mp["allPathsPreserved"]))
w("")
w("## What waves 2 and 3 added")
w("")
m = dl["modules"]
w("- Nodes %s, declarations %s, modules %s, edges %s, star edges %s." % tuple(
    "{:+,}".format(dl["counts"][k]) for k in ("nodes", "decls", "modules", "edges", "starEdges")))
w("- %d new modules carry %s nodes; %d existing module changed by %+d (%s). Module deltas sum to the"
  % (len(m["added"]), f(m["addedNodes"]), len(m["changed"]), m["changedNodes"],
     ", ".join(c["module"] for c in m["changed"])))
w("  declaration delta: %s." % m["equalsDeclDelta"])
g3, g2 = dl["group"], d2["group"]
w("- Wave 3 (%d of %d listed modules found): %s nodes, %s edges, %s star edges, %s name bytes, %s raw bytes."
  % (g3["found"], g3["requested"], f(g3["nodes"]), f(g3["edges"]), f(g3["starEdges"]), f(g3["nameBytes"]),
     f(g3["rawBytes"])))
w("- Wave 2 (%d of %d listed modules found): %s nodes, %s edges, %s star edges, %s name bytes, %s raw bytes."
  % (g2["found"], g2["requested"], f(g2["nodes"]), f(g2["edges"]), f(g2["starEdges"]), f(g2["nameBytes"]),
     f(g2["rawBytes"])))
w("- Raw container growth %s B; largest section growth: %s." % (f(dl["bytes"]["bin"]), ", ".join(
    "%s %s" % (s["tag"], "{:+,}".format(s["delta"])) for s in dl["sections"][:4])))
w("- Stored gzip growth %s B, %s B per node, across two Zopfli runs." % (f(dl["bytes"]["binGz"]),
                                                                        dl["storedGzPerNode"]))
w("- Private declarations: %s flagged, %s stored under mangled `_private.` names (wave-3 build; main %s and %s)."
  % (f(sw["private"]["flagged"]), f(sw["private"]["mangledNames"]), f(sm["private"]["flagged"]),
     f(sm["private"]["mangledNames"])))
w("")
w("Largest new modules by nodes:")
w("")
for r in m["added"][:8]:
    w("- %s: %d" % (r["module"], r["nodes"]))
w("")
w("## Pre-build estimate, calibrated")
w("")
assert sb["main"]["sources"]["gitHead"].startswith(est["base"]) and sb["main"]["hash"] == est["budget"]["target"]
assert sb["w3"]["leanFilesChangedFromGitHeadToEstimateHead"] == 0 and src["estimateHead"] == est["head"]
w("`estimate --base %s --head %s` counts declarations with the builder's own `KEYWORD_RE`"
  % (est["base"], est["head"]))
w("after blanking comments, over `%s`. Both ends are recorded commits. Main's manifest records"
  % est["pathspec"])
w("`sources.gitHead` %s; the wave-3 manifest records %s, and %d `%s` files change from %s to %s"
  % (sb["main"]["sources"]["gitHead"][:9], sb["w3"]["sources"]["gitHead"][:9],
     sb["w3"]["leanFilesChangedFromGitHeadToEstimateHead"], src["pathspec"], sb["w3"]["sources"]["gitHead"][:9],
     est["head"]))
w("(%d change from %s to %s). Only whether each builder's working tree was clean is unrecorded."
  % (sb["main"]["leanFilesChangedFromGitHeadToEstimateHead"], est["base"], est["head"]))
w("")
w("")
w("- %d files, declaration delta %s (atlas declaration delta %s); %d `example` blocks seen and not counted;"
  % (len(est["files"]), "{:+,}".format(est["declarationDelta"]), "{:+,}".format(dl["counts"]["decls"]),
     est["examplesSeen"]))
w("  %d notation-like commands seen and not counted." % est["auxiliaryCommandsSeen"])
cal = est["calibration"]
w3cal = [c for c in cal["modules"] if c["module"] in wave3]
w("- Against the wave-3 build, per module: %d modules matched, %s keywords against %s atlas nodes, difference"
  % (cal["matched"], f(cal["keywordCount"]), f(cal["atlasNodes"])))
w("  histogram %s." % json.dumps(cal["differenceHistogram"]))
w("- The 25 wave-3 modules: %d matched, %s keywords, %s atlas nodes, every module exact: %s."
  % (len(w3cal), f(sum(c["keywordCount"] for c in w3cal)), f(sum(c["atlasNodes"] for c in w3cal)),
     all(c["difference"] == 0 for c in w3cal)))
for c in cal["modules"]:
    if c["difference"] or c["auxiliaryCommands"]:
        w("- %s: %d keywords, %d atlas nodes, %d notation-like command(s)."
          % (c["module"], c["keywordCount"], c["atlasNodes"], c["auxiliaryCommands"]))
w("  In RealComplexL2Jentzsch the two `local notation` lines each elaborate to one auxiliary")
w("  `_aux_..._macroRules_...` declaration, which the atlas keeps as an `other` node (decoded by name and line).")
w("  The `local macro` tactic in AlphaFromElectronGMinus2 added no node. So notation-like commands are a")
w("  stated blind spot of the count, not a fixed surcharge.")
w("- Without comment blanking the same regex counts 1,255 keyword lines in the 25 wave-3 files (docstrings and")
w("  commented-out code), 11 more than the atlas holds.")
bg, rate = est["budget"], est["bytes"][0]
assert bg["target"] == "39d4c5ba85c8" and len(bg["after"]) == 1
w("- Budget projection from main (`--budget-target` is the build at `--base`, before the delta): main's")
w("  headroom %s B minus %s declarations × %s B per node (%s B) projects %s B of headroom after the"
  % (f(bg["headroom"]), f(est["declarationDelta"]), rate["bytesPerNode"], f(rate["estimate"]),
     f(bg["after"][0]["headroomAfter"])))
w("  delta; the wave-3 build measures %s B. This check is in-sample: the rate comes from this same"
  % f(sw["bytes"]["headroom"]))
w("  transition, so the %d B gap tests only the declaration count (%s keywords against %s atlas"
  % (bg["after"][0]["headroomAfter"] - sw["bytes"]["headroom"], f(est["declarationDelta"]),
     f(dl["counts"]["decls"])))
w("  declarations), not the rate. The first stored run of the estimate passed the wave-3 build as")
w("  `--budget-target`, which subtracts the delta a second time from a build that already holds it.")
w("")
w("## Reproduce")
w("")
w("```sh")
w("T=scripts/atlas-size-report.py; ZP=/home/mischa/projects/PhysProof/.venv/atlas-compression/bin/python")
w("python3 $T summary <dir> --json")
w("python3 $T compressor <dir> --zopfli-python $ZP --json")
w("python3 $T delta <main dir> <w3 dir> --module-list wave3-modules.txt --reproduce zlib,zlib+7z,producer \\")
w("    --zopfli-python $ZP --json")
w("python3 $T marginal <w3 dir> --mode zlib+7z --jobs 6 --json            # also --mode zlib, producer")
w("python3 $T marginal <w3 dir> --mode producer --zopfli-python $ZP --sections 'STRB+STRO,...' --jobs 6 --json")
w("python3 $T estimate --base d1e7780fc --head 2bba46ffd --against <w3 dir> --measured <main dir> <w3 dir> \\")
w("    --budget-target <main dir> --json")
w("```")
w("")
w("## Limits")
w("")
w("- Bytes per node aggregates every change between two builds, including layout moves and text edits to")
w("  existing nodes. The gate-run steps show how noisy it is; only the two retained builds give same-mode")
w("  slopes, and that is one transition of 3,075 nodes, not a distribution over many.")
w("- Gate runs other than the two retained builds are inferred, not re-measured.")
w("- The estimate counts keyword lines. A declaration whose attribute list nests brackets (`@[a [b]]`) is")
w("  missed, and declarations generated by keyword-free commands (notation, some macros) are not counted.")
w("- Per-module raw bytes attribute node rows, edges, star edges and name strings exactly; they say nothing")
w("  about how those bytes compress inside the shared stream.")
print("\n".join(L))
