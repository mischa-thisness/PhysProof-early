import importlib.util, sys, re
ROOT = "/home/mischa/projects/PhysProof"
D = ROOT + "/META/s919-scope/repair/degenerate-relabel"
spec = importlib.util.spec_from_file_location("dk", ROOT + "/scripts/detect-kernel-trust-extension.py")
dk = importlib.util.module_from_spec(spec); spec.loader.exec_module(dk)
files = ["CompactSimple","Spin10Model","GrandUnification","Soundness","TransferMatrix",
         "CPTTheorem","ReflectionPositivity","Reconstruction","ThermodynamicLimit"]
ok = True
for b in files:
    views = []
    for kind in ("pristine", "patched"):
        txt = open(f"{D}/{kind}/{b}.lean", encoding="utf-8").read()
        code, _ = dk.split_code_and_prose(txt)
        toks = re.sub(r"\s+", " ", code).strip()
        views.append(toks)
    same = views[0] == views[1]
    ok &= same
    print(f"{b}: code view {'IDENTICAL' if same else 'DIFFERS'} ({len(views[0])} chars)")
print("ALL IDENTICAL" if ok else "SOME DIFFER")
