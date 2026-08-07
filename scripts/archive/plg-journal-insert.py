#!/usr/bin/env python3
"""plg-journal-insert.py — fold upgraded journal analogies back into the journals.

Reads <scratchpad>/plg-journal/out/<idx>.json ({file, analogy, confidence,
breaks}) and replaces the journal's `## In plain language` section body + the
`Analogy confidence: N/100` trailer (and a `Breaks down where: …` line when
confidence < 60, per docs/PLAIN-LANGUAGE-PROTOCOL.md). Idempotent and surgical:
only the section between `## In plain language` and the confidence trailer is
rewritten; everything else in the journal is untouched. A breaks clause is
required when confidence < 60 (the honesty valve) — such an entry is rejected if
it lacks one.

Usage: python3 scripts/plg-journal-insert.py <scratchpad-dir> [--dry-run]
"""
import json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
scratch = sys.argv[1] if len(sys.argv) > 1 else "."
DRY = "--dry-run" in sys.argv[2:]
out_dir = os.path.join(scratch, "plg-journal", "out")

# section body + trailer + optional breaks line
SEC = re.compile(
    r"(## In plain language\s*\n)(.*?)(\nAnalogy confidence:\s*\d+\s*/\s*100[ \t]*"
    r"(?:\nBreaks down where:[^\n]*)?)",
    re.S)


def main():
    if not os.path.isdir(out_dir):
        print(f"no out dir: {out_dir}")
        return 1
    done = rej = miss = 0
    rows = []
    for name in sorted(os.listdir(out_dir), key=lambda s: int(re.sub(r"\D", "", s) or -1)):
        if not name.endswith(".json"):
            continue
        g = json.load(open(os.path.join(out_dir, name)))
        f = g.get("file", "")
        path = os.path.join(ROOT, f)
        analogy = (g.get("analogy") or "").strip()
        conf = g.get("confidence")
        breaks = (g.get("breaks") or "").strip().replace("\n", " ")
        if not f or not os.path.isfile(path):
            miss += 1; rows.append((name, f, "no file")); continue
        if not analogy or not isinstance(conf, int) or not (0 <= conf <= 100):
            rej += 1; rows.append((name, f, "bad analogy/confidence")); continue
        if conf < 60 and not breaks:
            rej += 1; rows.append((name, f, "conf<60 needs breaks")); continue
        if "## In plain language" in analogy or "Analogy confidence" in analogy:
            rej += 1; rows.append((name, f, "analogy leaks section markers")); continue
        text = open(path, encoding="utf-8").read()
        if not SEC.search(text):
            rej += 1; rows.append((name, f, "no PLG section found")); continue
        trailer = f"\nAnalogy confidence: {conf}/100"
        if conf < 60:
            trailer += f"\nBreaks down where: {breaks}"
        repl = lambda m: m.group(1) + analogy + trailer
        new = SEC.sub(repl, text, count=1)
        if new == text:
            rej += 1; rows.append((name, f, "no change")); continue
        if not DRY:
            open(path, "w", encoding="utf-8").write(new)
        done += 1; rows.append((name, f, f"conf {g.get('current_confidence','?')}→{conf}"))
    tag = "[dry-run] " if DRY else ""
    print(f"{tag}upgraded={done} rejected={rej} missing={miss}")
    for n, f, why in rows[:8] if (rej or miss) else []:
        print(f"  {n} {f}: {why}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
