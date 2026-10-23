"""Owned-scope preservation and source-scanner receipts; no canonical reports."""
import hashlib
import json
import subprocess
from pathlib import Path

root = Path(__file__).resolve().parents[2]
meta = Path(__file__).resolve().parent
base = "17f197c73417a9710c358e8d4728b5e81f939bfa"
fock = "PhysProof/Physics/QFT/FreeField/FockSpace.lean"
sector = "PhysProof/Physics/QFT/FreeField/SymmetricL2Realization.lean"
old = subprocess.check_output(["git", "show", f"{base}:{fock}"], cwd=root)
new = (root / fock).read_bytes()
assert new.startswith(old), "existing Fock source changed"
addition = new[len(old):]
assert b"theorem inner_pureTensor" in addition
assert addition.count(b"theorem ") == 1
assert not any(t in addition for t in (b"sorry", b"axiom ", b"native_decide"))
receipt = {
    "base": base,
    "existing_fock_bytes_preserved": True,
    "fock_old_sha256": hashlib.sha256(old).hexdigest(),
    "fock_new_sha256": hashlib.sha256(new).hexdigest(),
    "fock_appended_bytes": len(addition),
    "fock_appended_sha256": hashlib.sha256(addition).hexdigest(),
    "sector_sha256": hashlib.sha256((root / sector).read_bytes()).hexdigest(),
    "retired_axioms": [],
    "new_axioms": [],
    "scope": "new realization module and appended Gram export only",
}
(meta / "preservation.json").write_text(json.dumps(receipt, indent=2) + "\n")
scanroot = meta / "scratch" / "scan-inputs"
scanroot.mkdir(parents=True, exist_ok=True)
(scanroot / "SymmetricL2Realization.lean").write_bytes((root / sector).read_bytes())
(scanroot / "FockGramExport.lean").write_bytes(addition)
scripts = ["axiom-discharge", "conditional-form", "exfalso-vacuous",
           "degenerate-witness", "unused-hypothesis"]
results = {}
for name in scripts:
    command = ["python3", f"scripts/detect-{name}.py", "--root", str(scanroot), "--json"]
    run = subprocess.run(command, cwd=root, capture_output=True, text=True)
    (meta / f"scan-{name}.json").write_text(run.stdout)
    (meta / f"scan-{name}.stderr").write_text(run.stderr)
    results[name] = {"exit_code": run.returncode, "command": command,
                     "report_sha256": hashlib.sha256(run.stdout.encode()).hexdigest()}
(meta / "scans.json").write_text(json.dumps(results, indent=2) + "\n")
print(json.dumps({"preservation": receipt, "scans": results}, indent=2))
