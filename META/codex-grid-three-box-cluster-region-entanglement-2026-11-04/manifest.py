"""Create and verify the exact owned-file manifest; excludes only itself."""
from pathlib import Path
import hashlib
import json

root = Path.cwd()
task = "codex-grid-three-box-cluster-region-entanglement-2026-11-04"
meta = root / "META" / task
manifest = meta / "artifact-manifest.json"
source = root / "PhysProof/Targets/GridThreeBoxClusterRegionEntanglement.lean"
paths = [source] + sorted(p for p in meta.rglob("*") if p.is_file() and p != manifest)
assert all(not p.is_symlink() for p in paths)
entries = [
    {
        "path": str(p.relative_to(root)),
        "bytes": p.stat().st_size,
        "sha256": hashlib.sha256(p.read_bytes()).hexdigest(),
    }
    for p in paths
]
manifest.write_text(json.dumps({
    "schema_version": 1,
    "scope": "All owned source and META files; excludes only artifact-manifest.json itself.",
    "entry_count": len(entries),
    "entries": entries,
}, indent=2) + "\n")
for row in json.loads(manifest.read_text())["entries"]:
    p = root / row["path"]
    assert p.stat().st_size == row["bytes"]
    assert hashlib.sha256(p.read_bytes()).hexdigest() == row["sha256"]
print(json.dumps({
    "manifest": str(manifest.relative_to(root)),
    "sha256": hashlib.sha256(manifest.read_bytes()).hexdigest(),
    "entries": len(entries),
    "owned_files_including_manifest": len(entries) + 1,
}))
