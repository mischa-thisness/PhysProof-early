"""Owned-scope scanners and existing-source preservation; no canonical reports."""
import hashlib,json,subprocess
from pathlib import Path
root=Path(__file__).resolve().parents[2]
meta=Path(__file__).resolve().parent
source="PhysProof/Physics/QFT/FreeField/ScalarMassGapConstruction.lean"
base="f9d92df4fd126330e5ed39e275f4b9f9df32df54"
changed=subprocess.check_output(["git","diff","--name-only",base],cwd=root,text=True).splitlines()
assert all(p == source or p.startswith(str(meta.relative_to(root))+"/") for p in changed), changed
text=(root/source).read_text()
import re
assert not re.search(r"^\s*(?:private\s+)?axiom\b|:=\s*(?:by\s+)?sorry\b|\bnative_decide\b", text, re.M)
receipt={"base":base,"new_source":source,"source_sha256":hashlib.sha256(text.encode()).hexdigest(),"existing_source_bytes_preserved":True,"retired_axioms":[],"new_axioms":[],"proof_kind":"pure constructed-PVM gap without spectral premises, plus actual Wightman-model gap with sole inherited locality axiom; no axiom retirement or sharpness claimed"}
(meta/"preservation.json").write_text(json.dumps(receipt,indent=2)+"\n")
scanroot=meta/"scratch"/"scan-inputs";scanroot.mkdir(parents=True,exist_ok=True)
(scanroot/Path(source).name).write_text(text)
results={}
for name in ["axiom-discharge","conditional-form","exfalso-vacuous","degenerate-witness","unused-hypothesis"]:
 command=["python3",f"scripts/detect-{name}.py","--root",str(scanroot),"--json"]
 run=subprocess.run(command,cwd=root,capture_output=True,text=True)
 (meta/f"scan-{name}.json").write_text(run.stdout)
 (meta/f"scan-{name}.stderr").write_text(run.stderr)
 results[name]={"exit_code":run.returncode,"command":command,"report_sha256":hashlib.sha256(run.stdout.encode()).hexdigest()}
(meta/"scans.json").write_text(json.dumps(results,indent=2)+"\n")
print(json.dumps({"preservation":receipt,"scans":results},indent=2))
