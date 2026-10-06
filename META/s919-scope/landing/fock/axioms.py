"""Print each `#print axioms` result and the SCAN line of a compile log on one line."""
import re
import sys

text = open(sys.argv[1]).read()
priv = r"_private\.META\.«s919-scope»\.landing\.fock\.FockSpace(Pristine|Patched)\.0\."
for m in re.finditer(r"^'[^\n]*?' (?:depends on axioms: \[[^\]]*\]|does not depend on any axioms)",
                     text, re.M | re.S):
    print(re.sub(priv, "[priv]", " ".join(m.group(0).split())))
for m in re.finditer(r"SCAN[^\n]*(?:\n [^\n]*)*", text):
    print(re.sub(priv, "[priv]", " ".join(m.group(0).split())))
