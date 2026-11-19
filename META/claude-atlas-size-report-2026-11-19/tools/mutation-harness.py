"""Plant one mutant at a time in a scratch copy of the tool; the unchanged test suite must fail."""
import shutil, subprocess, sys
from pathlib import Path
WT = Path(sys.argv[1]); MUT = WT / ".scratch-work" / "mut"
MUTANTS = {
    "M1 delta matches modules by index": (
        'old_by, new_by = {r["module"]: r for r in mo}, {r["module"]: r for r in mn}',
        'old_by, new_by = {str(i): r for i, r in enumerate(mo)}, {str(i): r for i, r in enumerate(mn)}'),
    "M2 zero-fill keeps the stale CRC": (
        '            struct.pack_into("<I", out, AF.HEADER_LEN + i * AF.TABLE_ROW + 20, zlib.crc32(bytes(length)) & 0xFFFFFFFF)',
        '            pass'),
    "M3 estimate does not blank comments": (
        '    for line in strip_comments(text).splitlines():', '    for line in text.splitlines():'),
    "M4 layout check always passes": (
        '"ok": table_end + pad + total == len(atlas.blob)}', '"ok": True}'),
    "M5 winner always zlib": ('            winner = call["tool"]', '            pass'),
    "M6 zlib mode lets tools run": ('rec = _Recorder(refuse=(mode == "zlib"))', 'rec = _Recorder(refuse=False)'),
    "M7 examples counted as declarations": ('        m = kw.match(line)', '        m = kw.match(line) or re.match(r"^\\s*(example)\\b", line)'),
    "M8 budget copied, not the producer's": ('    budget = P.GZ_BUDGET', '    budget = 1000000'),
    "M9 estimate ignores the source prefix": ('        pathspec = prefix + "*.lean"', '        pathspec = "*.lean"'),
    "M10 notation lines counted as declarations": ('        m = kw.match(line)\n', '        m = kw.match(line) or re.match(r"^\\s*(?:local\\s+)?(notation)\\b", line)\n'),
}
src = (WT / "scripts/atlas-size-report.py").read_text()
results = {}
for name, (old, new) in MUTANTS.items():
    assert src.count(old) == 1, (name, src.count(old))
    if MUT.exists(): shutil.rmtree(MUT)
    (MUT / "scripts").mkdir(parents=True); (MUT / "tests").mkdir()
    for f in ("atlas_format.py", "build-proof-atlas.py", "atlas-tour-narration.json"):
        shutil.copy(WT / "scripts" / f, MUT / "scripts" / f)
    (MUT / "scripts/atlas-size-report.py").write_text(src.replace(old, new))
    shutil.copy(WT / "tests/test-atlas-size-report.py", MUT / "tests/test-atlas-size-report.py")
    p = subprocess.run([sys.executable, str(MUT / "tests/test-atlas-size-report.py")], capture_output=True, text=True)
    failed = sorted({ln.split(" ")[0].rstrip(":") + " " + ln.split(" ")[1] for ln in p.stderr.splitlines() if ln.startswith(("FAIL:", "ERROR:"))})
    results[name] = (p.returncode, failed)
    print("%-40s rc=%d killed_by=%s" % (name, p.returncode, failed))
shutil.rmtree(MUT)
sys.exit(0 if all(rc != 0 for rc, _ in results.values()) else 1)
