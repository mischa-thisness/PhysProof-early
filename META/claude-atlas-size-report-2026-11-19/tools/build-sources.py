"""Record which commit each retained atlas build was made from, as its manifest states it.

Usage: python3 build-sources.py <repo> <estimate head> <label>=<atlas dir> ...

For each build, prints the manifest's `sources` block verbatim (the builder writes
`sources.gitHead` from `git rev-parse HEAD` at build time) and the manifest's sha256. For each
recorded gitHead it lists the Lean source files (the estimate's pathspec, `PhysProof/*.lean`)
that differ between that gitHead and <estimate head>. The builder does not record whether its
working tree was clean, so this file cannot say that either. Read-only: it runs `git diff`.
"""
import hashlib
import json
import subprocess
import sys
from pathlib import Path

repo, head = sys.argv[1], sys.argv[2]
out = {"estimateHead": head, "pathspec": "PhysProof/*.lean", "builds": {},
       "note": "sources.gitHead is git rev-parse HEAD in the builder's checkout at build time; "
               "whether that working tree was clean is not recorded by the builder"}
for arg in sys.argv[3:]:
    label, d = arg.split("=", 1)
    mp = Path(d) / "manifest.json"
    raw = mp.read_bytes()
    man = json.loads(raw)
    git_head = man["sources"]["gitHead"]
    diff = subprocess.run(["git", "-C", repo, "diff", "--name-only", "--no-renames", git_head, head, "--",
                           "PhysProof/*.lean"], capture_output=True, text=True, check=True).stdout.split()
    out["builds"][label] = {"hash": man["hash"], "manifestSha256": hashlib.sha256(raw).hexdigest(),
                            "sources": man["sources"],
                            "leanFilesChangedFromGitHeadToEstimateHead": len(diff)}
print(json.dumps(out, indent=1, sort_keys=True))
