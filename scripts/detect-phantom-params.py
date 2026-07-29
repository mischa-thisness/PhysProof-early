#!/usr/bin/env python3
"""pexp-739-01 measurement: structures with an explicit parameter that occurs
in no field type ("rigid phantom parameter sites").

Definition (matches the s739 baseline of 2 = SpectralMeasure +
JointSpectralMeasure in PVMIntegration.lean): a *site* is one `structure`
declaration having at least one EXPLICIT `(name : Type)` binder whose name
appears in none of that declaration's field types.

v2 fixes two bugs found by reading v1's output against the source:
  * identifier matching was ASCII-only, so every Greek/fraktur parameter
    (𝔤, α, γ, ω, δ, ε, ι, Δ₀) read as unused — 8 of v1's 25 hits;
  * `structure` appearing as an English word inside a comment or docstring
    was parsed as a declaration ("structure on", "structure used").

Declared limits: regex parse, not elaboration; `extends` clauses approximated;
old-style `structure X := ...` (no `where`) skipped.
"""
import re
import pathlib

ROOT = pathlib.Path("/home/mischa/projects/PhysProof/PhysProof")

BINDER = re.compile(r"\(([^():]+?)\s*:\s*((?:[^()]|\([^()]*\))*)\)")
# Unicode-aware: \w covers Greek, fraktur, subscripts; add Lean's ' ! ?
IDENT = re.compile(r"[\w'!?]+", re.UNICODE)

sites = []
scanned = 0

for path in sorted(ROOT.rglob("*.lean")):
    lines = path.read_text(encoding="utf-8", errors="replace").split("\n")
    depth = 0  # block-comment nesting
    for i, line in enumerate(lines):
        raw = line
        in_comment_at_start = depth > 0
        depth += raw.count("/-") - raw.count("-/")
        if depth < 0:
            depth = 0
        if in_comment_at_start:
            continue
        m = re.match(
            r"\s*(?:@\[[^\]]*\]\s*)?(?:private\s+|protected\s+)?structure\s+"
            r"([A-Za-z_][\w'.]*)(\s.*)?$", raw)
        if not m:
            continue
        header = m.group(2) or ""
        j = i
        while "where" not in header and j + 1 < len(lines) and j - i < 12:
            j += 1
            header += " " + lines[j]
        if "where" not in header:
            continue
        scanned += 1
        params_src = header.split("where")[0]
        binders = []
        for bm in BINDER.finditer(params_src):
            binders.extend(bm.group(1).split())
        if not binders:
            continue
        # Collect the whole indented body VERBATIM (comment lines included) and
        # strip comments once, on the blob. v2 skipped comment-interior lines
        # here AND stripped on the blob, which left dangling `/--` openers that
        # then swallowed the fields after them — 2 of v2's 13 hits.
        fields, k = [], j + 1
        while k < len(lines):
            ln = lines[k]
            if ln.strip() == "":
                k += 1
                continue
            if not (ln.startswith(" ") or ln.startswith("\t")):
                break
            fields.append(ln)
            k += 1
        # strip doc/line comments from the field block BEFORE reading names:
        # a docstring that mentions the parameter must not count as a use.
        blob = "\n".join(fields)
        blob = re.sub(r"/-.*?-/", " ", blob, flags=re.DOTALL)
        blob = re.sub(r"--[^\n]*", " ", blob)
        field_types = [fl.split(":", 1)[1] if ":" in fl else fl
                       for fl in blob.split("\n")]
        used = set(IDENT.findall(" ".join(field_types)))
        phantom = [b for b in binders if b not in used]
        if phantom:
            sites.append((str(path.relative_to(ROOT.parent)), i + 1,
                          m.group(1), phantom))

print(f"structures scanned (with `where` header): {scanned}")
print(f"PHANTOM PARAMETER SITES: {len(sites)}")
for p, ln, nm, ph in sites:
    print(f"  {p}:{ln}  structure {nm}  phantom={ph}")
