#!/usr/bin/env python3
"""Compare anonymous `example` blocks (comment-stripped, whitespace-normalised) between two files."""
import re, sys
sys.path.insert(0, '.')
from declchunks import strip_comments
STOP = re.compile(r"^(theorem|lemma|def|abbrev|structure|class|instance|axiom|inductive|opaque|example|namespace|section|end\b|open|variable|#|assert_|set_option|attribute|noncomputable|private|protected|@\[)")
def examples(path):
    lines = strip_comments(open(path, encoding='utf-8').read()).split("\n")
    out = []; i = 0
    while i < len(lines):
        if lines[i].startswith("example"):
            j = i + 1
            while j < len(lines) and not STOP.match(lines[j]): j += 1
            out.append((i + 1, " ".join(" ".join(lines[i:j]).split())))
            i = j
        else: i += 1
    return out
a = examples(sys.argv[1]); b = examples(sys.argv[2])
sa = {t for _, t in a}
print(f"{sys.argv[1]}: {len(a)} examples; {sys.argv[2]}: {len(b)} examples")
for ln, t in b:
    print(f"  THEIRS example @line {ln}: {'IDENTICAL in OURS' if t in sa else 'NOT in OURS'} :: {t[:150]}")
